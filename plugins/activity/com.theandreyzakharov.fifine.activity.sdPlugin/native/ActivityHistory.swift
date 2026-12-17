import Foundation
import SQLite3

struct ActivityRow: Codable, Equatable {
    let day:String, bundle:String, seconds:Double
}
private struct Backup: Codable {
    let format:String, version:Int, rows:[ActivityRow]
}
enum HistoryError: LocalizedError {
    case invalid, tooLarge, database
    var errorDescription: String? {
        switch self {
        case .invalid:return "Invalid activity backup or history selection."
        case .tooLarge:return "Maximum: 50,000 daily records and 16 MB per JSON backup."
        case .database:return "Could not access the local activity database."
        }
    }
}

extension ActivityRecorder {
    static let retentionOptions=[0,7,30,90,365]
    private func statement<T>(_ sql:String,_ values:[String]=[],_ read:(OpaquePointer)throws->T) throws -> T {
        var s:OpaquePointer?
        guard sqlite3_prepare_v2(db,sql,-1,&s,nil)==SQLITE_OK,let s else { throw HistoryError.database }
        defer { sqlite3_finalize(s) }
        for (i,value) in values.enumerated() {
            let code=sqlite3_bind_text(s,Int32(i+1),(value as NSString).utf8String,-1,
                                       unsafeBitCast(-1,to:sqlite3_destructor_type.self))
            guard code==SQLITE_OK else { throw HistoryError.database }
        }
        return try read(s)
    }
    @discardableResult private func change(_ sql:String,_ args:[String]=[]) throws -> Int {
        try statement(sql,args) { s in
            guard sqlite3_step(s)==SQLITE_DONE else { throw HistoryError.database }
            return Int(sqlite3_changes(db))
        }
    }
    private func transaction<T>(_ work:()throws->T) throws->T {
        try change("BEGIN IMMEDIATE")
        do { let result=try work();try change("COMMIT");return result }
        catch { _ = try? change("ROLLBACK");throw error }
    }

    var retentionDays:Int {
        (try? statement("SELECT value FROM activity_options WHERE key='retentionDays'") {
            sqlite3_step($0)==SQLITE_ROW ? Int(sqlite3_column_int($0,0)) : 0
        }) ?? 0
    }
    func pruneHistory(days:Int,at now:Date) throws {
        guard Self.retentionOptions.contains(days) else { throw HistoryError.invalid }
        guard days>0,let first=Calendar.current.date(byAdding:.day,value:1-days,
                                                       to:Calendar.current.startOfDay(for:now)) else { return }
        try change("DELETE FROM activity WHERE day<?",[Self.dayString(first)])
    }
    func setRetention(_ days:Int,at now:Date=Date()) throws {
        guard Self.retentionOptions.contains(days) else { throw HistoryError.invalid }
        try transaction {
            try change("INSERT OR REPLACE INTO activity_options(key,value) VALUES('retentionDays',?)",[String(days)])
            try pruneHistory(days:days,at:now)
        }
    }

    func removeHistory(bundle:String?,day:String?=nil) throws {
        if let day {
            guard let bundle,!bundle.isEmpty,Self.validDay(day) else { throw HistoryError.invalid }
            try change("DELETE FROM activity WHERE bundle=? AND day=?",[bundle,day])
            if day==Self.dayString(Date()) { resetSession(bundle) }
        } else if let bundle {
            guard !bundle.isEmpty else { throw HistoryError.invalid }
            try change("DELETE FROM activity WHERE bundle=?",[bundle]);resetSession(bundle)
        } else { try change("DELETE FROM activity");resetSession() }
    }

    private func rows() throws -> [ActivityRow] {
        try statement("SELECT day,bundle,seconds FROM activity ORDER BY day,bundle LIMIT 50001") { s in
            var out=[ActivityRow]()
            while true {
                switch sqlite3_step(s) {
                case SQLITE_ROW:
                    guard out.count<50_000 else {throw HistoryError.tooLarge}
                    guard let d=sqlite3_column_text(s,0),let b=sqlite3_column_text(s,1) else {throw HistoryError.database}
                    out.append(ActivityRow(day:String(cString:d),bundle:String(cString:b),seconds:sqlite3_column_double(s,2)))
                case SQLITE_DONE:return out
                default:throw HistoryError.database
                }
            }
        }
    }

    func exportHistory(csv:Bool) throws -> Data {
        let records=try rows()
        if csv {
            func field(_ s:String)->String {
                // Quote CSV and neutralize spreadsheet formulas, including
                // leading whitespace. JSON is the lossless machine backup.
                let candidate=s.trimmingCharacters(in:.whitespacesAndNewlines)
                let prefix=candidate.first.map { "=+-@".contains($0) } == true ? "'" : ""
                return "\"" + prefix + s.replacingOccurrences(of:"\"",with:"\"\"") + "\""
            }
            let lines=records.map { field($0.day)+","+field($0.bundle)+","+String($0.seconds) }
            return Data(("day,bundle,seconds\r\n"+lines.joined(separator:"\r\n")+"\r\n").utf8)
        }
        let encoder=JSONEncoder();encoder.outputFormatting=[.sortedKeys]
        let data=try encoder.encode(Backup(format:"fifine.activity-days",version:1,rows:records))
        guard data.count<=16*1024*1024 else {throw HistoryError.tooLarge}
        return data
    }

    // Strict, atomic, insert-only merge. Existing day/application values win:
    // importing twice cannot add activity twice or overwrite local history.
    func importHistory(_ data:Data,at now:Date=Date()) throws -> Int {
        guard data.count<=16*1024*1024 else {throw HistoryError.tooLarge}
        guard let b=try? JSONDecoder().decode(Backup.self,from:data),
              b.format=="fifine.activity-days",b.version==1 else {throw HistoryError.invalid}
        guard b.rows.count<=50_000 else {throw HistoryError.tooLarge}
        let days=retentionDays
        let first=days>0 ? Calendar.current.date(byAdding:.day,value:1-days,to:Calendar.current.startOfDay(for:now))
            .map(Self.dayString) : nil
        return try transaction {
            var added=0
            for row in b.rows {
                guard Self.validDay(row.day), !row.bundle.isEmpty, row.bundle.utf8.count<=255,
                      !row.bundle.unicodeScalars.contains(where:CharacterSet.controlCharacters.contains),
                      row.seconds.isFinite, (0...93_600).contains(row.seconds) else { throw HistoryError.invalid }
                if let first,row.day<first {continue}
                added += try change("INSERT INTO activity(day,bundle,seconds) VALUES(?,?,?) ON CONFLICT(day,bundle) DO NOTHING",
                                    [row.day,row.bundle,String(row.seconds)])
            }
            return added
        }
    }
}
