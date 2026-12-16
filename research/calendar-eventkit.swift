import EventKit
import Foundation

func name(_ status: EKAuthorizationStatus) -> String {
    switch status {
    case .notDetermined: return "notDetermined"
    case .restricted: return "restricted"
    case .denied: return "denied"
    case .authorized: return "authorized"
    case .fullAccess: return "fullAccess"
    case .writeOnly: return "writeOnly"
    @unknown default: return "unknown"
    }
}

print("events=\(name(EKEventStore.authorizationStatus(for: .event)))")
print("reminders=\(name(EKEventStore.authorizationStatus(for: .reminder)))")
