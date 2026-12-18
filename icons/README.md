# Key artwork

[Full gallery of individual PNGs and GIFs](gallery/multicolor.md) · [Artwork shipped in the plugin bundles](gallery/bundled.md)

Looking for covers for built-in folders, pages, scenes or app launchers? The [standalone animated key-art library](key-art/) contains separate GIF and PNG files in these same seven palettes.

Each collection includes the 12 emblems and 44 action PNGs, organized by plugin. All are 126 × 126, with pure black negative space. Pick a folder for static artwork, or choose **Appearance → Icon palette** for the corresponding animated LCD key. The static files do not animate by themselves. Display data stays legible in white; use the Text color for an explicit override. Actual album art, canvas files and Image Key pictures are never recolored.

| Palette | Audio | Battery | GitHub | Spotify | System |
| --- | --- | --- | --- | --- | --- |
| [Multicolor](multicolor/) | ![audio](multicolor/audio/plugin.png) | ![battery](multicolor/battery/plugin.png) | ![github](multicolor/github/plugin.png) | ![spotify](multicolor/spotify/plugin.png) | ![system](multicolor/system/plugin.png) |
| [White](white/) | ![audio](white/audio/plugin.png) | ![battery](white/battery/plugin.png) | ![github](white/github/plugin.png) | ![spotify](white/spotify/plugin.png) | ![system](white/system/plugin.png) |
| [Blue](blue/) | ![audio](blue/audio/plugin.png) | ![battery](blue/battery/plugin.png) | ![github](blue/github/plugin.png) | ![spotify](blue/spotify/plugin.png) | ![system](blue/system/plugin.png) |
| [Lilac](lilac/) | ![audio](lilac/audio/plugin.png) | ![battery](lilac/battery/plugin.png) | ![github](lilac/github/plugin.png) | ![spotify](lilac/spotify/plugin.png) | ![system](lilac/system/plugin.png) |
| [Pink](pink/) | ![audio](pink/audio/plugin.png) | ![battery](pink/battery/plugin.png) | ![github](pink/github/plugin.png) | ![spotify](pink/spotify/plugin.png) | ![system](pink/system/plugin.png) |
| [Red](red/) | ![audio](red/audio/plugin.png) | ![battery](red/battery/plugin.png) | ![github](red/github/plugin.png) | ![spotify](red/spotify/plugin.png) | ![system](red/system/plugin.png) |
| [Green](green/) | ![audio](green/audio/plugin.png) | ![battery](green/battery/plugin.png) | ![github](green/github/plugin.png) | ![spotify](green/spotify/plugin.png) | ![system](green/system/plugin.png) |

The same source geometry generates all seven sets. Accent pairs live in **palettes.json**, which the inspector also reads at build time. Regenerate via **python3 scripts/generate-icons.py** and compare via **python3 scripts/generate-icons.py --check**. The folders are outside the independently packaged bundles, so choosing a palette does not install hundreds of duplicate assets.
