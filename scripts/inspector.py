"""Embed the common inspector in each independently installable bundle."""
import json
import sys
from pathlib import Path

sources = {
    'activity': 'Core Graphics • NSWorkspace • SQLite',
    'aiusage': 'Codex CLI • Local App Server',
    'audio': 'CoreAudio • System defaults',
    'battery': 'IOKit • HID • Connected Bluetooth',
    'calendar': 'EventKit • Calendar / Reminders permission',
    'github': 'GitHub GraphQL • Keychain',
    'imagekey': 'ImageIO • Local images and GIFs',
    'media': 'ImageIO • AVFoundation',
    'rgb': 'D6 Pro HID • Experimental',
    'spotify': 'Spotify desktop • Automation • HTTPS artwork',
    'system': 'Mach • IOKit • Optional HID temperatures • getifaddrs',
    'weather': 'Open-Meteo • HTTPS',
}
bundle = Path(sys.argv[1])
name = bundle.stem.split('.')[-1]
manifest = json.loads((bundle / 'manifest.json').read_text())
metadata = {
    'russianLabels': json.loads((Path(__file__).resolve().parents[1] / 'shared/ru-inspector.json').read_text()),
    'palettes': json.loads((Path(__file__).resolve().parents[1] / 'icons/palettes.json').read_text()),
    'name': manifest['Name'], 'version': manifest['Version'],
    'description': manifest['Description'], 'source': sources[name],
    'minimum': manifest['OS'][0]['MinimumVersion'],
    'folder': {'aiusage': 'ai_usage', 'imagekey': 'image_key'}.get(name, name),
}
script = (Path(__file__).resolve().parents[1] / 'shared/inspector.js').read_text()
(bundle / 'inspector/deck.js').write_text(script.replace('/* METADATA */ null', json.dumps(metadata)))
