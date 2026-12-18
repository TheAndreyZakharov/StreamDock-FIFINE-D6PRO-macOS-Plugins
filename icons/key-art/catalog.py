"""Stable asset IDs, render categories, tags and full-color accents."""
GROUPS = {
    "Navigation": """page-prev page-next scene-prev scene-next scene-grid back back-compact
        home up down menu folder-open""",
    "Folders": """folder-battery folder-system folder-calendar folder-network folder-audio
        folder-work folder-study folder-dev folder-media folder-games folder-home folder-security
        folder-server folder-automation folder-apps""",
    "Device and network": """vpn-on vpn-off power-on power-off settings server battery monitor cpu memory network
        bandwidth thermometer wifi bluetooth headphones speaker mic""",
    "Apps and utilities": """siri assistant maps calendar reminders notes clock mail messages
        telegram discord slack browser safari chrome firefox finder files terminal code vscode
        github docker music spotify podcasts camera video zoom photos obs youtube weather focus
        lock cloud download upload search trash calculator books game smart-home automation tools""",
}
NAMES = {
    "page-prev":"Previous page", "page-next":"Next page", "scene-prev":"Previous scene",
    "scene-next":"Next scene", "scene-grid":"Scene picker", "back":"Back • ring",
    "back-compact":"Back • bent arrow", "folder-open":"Open any folder",
    "folder-battery":"Folder • device batteries", "folder-system":"Folder • system metrics",
    "folder-calendar":"Folder • calendar", "folder-network":"Folder • network & speed",
    "folder-audio":"Folder • audio", "folder-work":"Folder • work",
    "folder-study":"Folder • study", "folder-dev":"Folder • development",
    "folder-media":"Folder • media", "folder-games":"Folder • games",
    "folder-home":"Folder • smart home", "folder-security":"Folder • security & VPN",
    "folder-server":"Folder • servers", "folder-automation":"Folder • automation",
    "folder-apps":"Folder • apps", "up":"Scroll up", "down":"Scroll down",
    "vpn-on":"VPN on • shield and solid ring", "vpn-off":"VPN off • crossed shield and dashed ring",
    "power-on":"Power on • solid power symbol", "power-off":"Power off • split power symbol",
    "mic":"Microphone", "maps":"Maps", "cpu":"CPU", "memory":"Memory / RAM",
    "monitor":"Activity Monitor", "wifi":"Wi-Fi", "mail":"Mail",
    "vscode":"VS Code", "github":"GitHub", "spotify":"Spotify", "obs":"OBS Studio",
    "youtube":"YouTube", "books":"Books", "game":"Games", "smart-home":"Smart Home",
    "code":"Code editor", "video":"Video call", "clock":"Clock / timer",
}
ACCENTS = {
    "sky": ("#4bbcff","#a5e8ff"), "mint": ("#36df8b","#acedb1"),
    "grape": ("#a18aff","#edbaff"), "rose": ("#ff648b","#ffc0d4"),
    "sun": ("#ffb044","#fff0a2"), "sea": ("#39ded7","#8cfae3"),
    "ruby": ("#ff545b","#ffae94"),
}
TINTS = {
    "sky": """page-prev page-next folder-system folder-dev browser safari cpu
        monitor mail telegram finder files vscode zoom bluetooth""",
    "mint": """folder-battery folder-home battery vpn-on power-on messages reminders github
        spotify lock smart-home download""",
    "grape": """scene-prev scene-next scene-grid folder-games folder-automation discord
        focus game memory podcasts assistant obs settings""",
    "rose": """folder-calendar folder-media calendar music camera photos back-compact
        notes mic video""",
    "sun": """folder-work folder-study books clock maps weather thermometer firefox calculator""",
    "sea": """folder-network folder-server folder-audio network wifi bandwidth server
        headphones speaker terminal docker cloud upload search code""",
    "ruby": """vpn-off power-off folder-security youtube trash""",
}
TINT_BY_ID = {key:style for style,ids in TINTS.items() for key in ids.split()}
SPECIAL = {"siri":("#4dd9ff","#f26dff"),"chrome":("#54e494","#ffd170"),
           "slack":("#e56cff","#43d8cb"),"photos":("#fa7ca1","#ffdc91")}

def records():
    return [(group,key,NAMES.get(key,key.replace("-"," ").title()))
            for group,ids in GROUPS.items() for key in ids.split()]

def colors(key):
    return SPECIAL.get(key,ACCENTS[TINT_BY_ID.get(key,"sky")])
