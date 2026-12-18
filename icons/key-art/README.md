# Animated covers for StreamDock keys

91 original drawings in each of seven palettes, on solid black. These files dress up native folders, navigation keys, scenes, app launchers and other actions. They do not replace those actions or install a plugin.

![Ten examples in motion](packs/motion-preview.gif)

[Static preview and all seven palettes](packs/preview.png) · [Individual PNGs and GIFs](../gallery/multicolor.md)

| Ready-to-use palette | Sample |
| --- | --- |
| [Multicolor](packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/) | Cyan navigation, green battery, coral calendar and other category colors |
| [White](packs/com.theandreyzakharov.fifine.keyart.white.sdIconPack/icons/) | Neutral white and cool silver |
| [Blue](packs/com.theandreyzakharov.fifine.keyart.blue.sdIconPack/icons/) | Sky blue |
| [Lilac](packs/com.theandreyzakharov.fifine.keyart.lilac.sdIconPack/icons/) | Lavender |
| [Pink](packs/com.theandreyzakharov.fifine.keyart.pink.sdIconPack/icons/) | Rose |
| [Red](packs/com.theandreyzakharov.fifine.keyart.red.sdIconPack/icons/) | Coral red |
| [Green](packs/com.theandreyzakharov.fifine.keyart.green.sdIconPack/icons/) | Mint green |

Each palette includes:

- **navigation/**: previous and next page, previous and next scene, scene picker, two back arrows, home, menu, up/down, open folder.
- **folders/**: device batteries, system metrics, calendar, network, sound, work, study, development, media, games, smart home, VPN/security, servers, automation and apps.
- **device/**: separate power ON/OFF, VPN on/off, settings, server, battery, Activity Monitor, CPU, RAM, network, throughput, temperature, Wi-Fi, Bluetooth, headphones, speaker and mic.
- **apps/**: Siri, Maps, Calendar, Reminders, Notes, Clock, Mail, Messages, Telegram, Discord, Slack, Finder, Safari, Chrome, Firefox, Terminal, VS Code, GitHub, Docker, Music, Spotify, Podcasts, Camera, Photos, Zoom, OBS, YouTube, and utility covers. These are original stylized artwork, not official application icons.


### Power ON and OFF

![Power ON and OFF, shown using the actual GIF frames](packs/power-preview.gif)

In every palette, look in **icons/device/** for **power-on** and **power-off**. In the multicolor pack:

| State | Animated | Still |
| --- | --- | --- |
| ON | [GIF](packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-on.gif) | [PNG](packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-on.png) |
| OFF | [GIF](packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-off.gif) | [PNG](packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/power-off.png) |

A bright, solid power symbol and a sweeping accent mark ON. A dimmer symbol with a split lower ring and a softer glint marks OFF. Large white labels stay still, so the pair reads even in the same palette or without animation. These covers don't control or detect power; assign them to an action you've configured.

### VPN shields

![VPN on and off, shown using the actual GIF frames](packs/vpn-preview.gif)

[VPN ON GIF](packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/vpn-on.gif) · [VPN OFF GIF](packs/com.theandreyzakharov.fifine.keyart.multicolor.sdIconPack/icons/device/vpn-off.gif)

The GIFs have no outer ring: a soft highlight follows the shield outline beneath a fixed **VPN** wordmark. A small **ON** or **OFF** sits underneath, and OFF keeps its diagonal slash in every palette, including white. The multicolor shields are green for ON and red for OFF. The standalone still PNGs retain their previous ring artwork.

## Use a cover

1. Configure the ordinary action you want on the key. For a scene, use FIFINE's native [Scene Shift](https://help.fifinedesign.com/en/articles/13242918-d6-scenes-setup-for-more-customized-keys). For a battery folder, put the battery actions inside the folder as usual.
2. Right-click the button icon, choose **Upload Local File** ([FIFINE instructions](https://help.fifinedesign.com/en/articles/13242892-general-function-for-customizing-the-hotkeys-in-d6-stream-controller)) and choose a GIF from the matching palette and category. Use the side-by-side PNG when you prefer a still icon. To retrieve a file from the GitHub browser, open the file and download its raw version, not a screenshot.
3. For example, use **folders/folder-battery.gif**, **folders/folder-system.gif**, **folders/folder-calendar.gif** and **navigation/back.gif** together. The VPN GIFs' labels and crossed shield distinguish the two states even in the same palette. Assign the files to separate states of an action that actually knows VPN state, or choose manually. The file alone cannot read or change your VPN.

The per-palette folders also follow the upstream [Stream Dock icon-pack template](https://github.com/MiraboxSpace/Icon-Pack-Template). If your version exposes **Open Icon Library**, the unpacked **.sdIconPack** folders can be placed there and the app restarted. **Upload Local File** does not require pack discovery.

Files are opaque 128 × 128, with smooth 1.6 second loops authored at 30 samples/s. GIF encodes timing in centiseconds and identical holds may be merged. This is source timing, not measured LCD refresh. Upstream [recommends 10–20 fps](https://creator.key123.vip/en/stream-dock/icon-pack/icon-specs.html) for icon packs; there is an optional 20 fps export below if needed. This artwork is separate from the plugin-rendered 126 × 126 states and needs no plugin update or device setup.

## Rebuild or verify

From the repository root with Pillow 9.1+:

    python3 -B scripts/generate-key-art.py --check
    python3 -B scripts/generate-key-art.py --zip-dir dist/key-art-zips
    python3 -B scripts/generate-key-art.py --fps 20 --output dist/key-art-20 --zip-dir dist/key-art-20-zips

The geometry and motions are in **art.py**, the categories and colors in **catalog.py**; single-color variants use [the existing suite palettes](../palettes.json). The generator checks the GIF loop, centered art on opaque pure black, timing, changing frames, the loop seam, all matching PNGs and pack references. Power checks confirm fixed lettering, different solid/split shapes and visible motion. VPN checks confirm the steady wordmark and state labels, a visible OFF slash, and a quiet trace contained in the shield. To update only individual motifs, use e.g. `--only power-on --only power-off` with the existing pack's frame rate. The ZIPs include per-palette and combined downloads with SHA-256 sums. No device, user account, or Control Deck settings are touched by generation or offline verification.
