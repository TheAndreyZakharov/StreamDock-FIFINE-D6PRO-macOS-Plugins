"""Drive a live setting change through the native SDK using a synthetic player."""
import json
from pathlib import Path
import select
import sys
import tempfile
import time

from io import BytesIO
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tests"))
from protocol import ROOT, emit, handshake, png, receive, run, wait

bundle, = (ROOT / "plugins/spotify").glob("*.sdPlugin")
manifest = json.loads((bundle / "manifest.json").read_text())
action = manifest["Actions"][0]["UUID"]
context = "equalizer-test"
settings = {"enabled": True, "layout": "combined",
            "appearance": {"accent": "#218754", "motion": "fluid"}}


def check_release(sock, _manifest):
    handshake(sock)
    emit(sock, action, context, "willAppear", settings=settings)
    assert wait(sock, context, "sendToPropertyInspector", "statusCode")["statusCode"] == "disabled"


def check(sock, _manifest):
    handshake(sock)
    emit(sock, action, context, "willAppear", settings=settings)
    png(wait(sock, context, "setImage")["image"])
    assert wait(sock, context, "sendToPropertyInspector", "statusCode")["statusCode"] == "playing"

    def preview(key=context):
        emit(sock, action, key, "sendToPlugin", requestPreview=True)
        return png(wait(sock, key, "sendToPropertyInspector", "keyPreview")["keyPreview"])

    on = preview()
    emit(sock, action, context, "sendToPlugin", settings={"animateEqualizer": False})
    assert wait(sock, context, "setSettings") == dict(settings, animateEqualizer=False)
    off = preview()
    assert off != on, "turning off the bars must change the actual composite"
    deadline = time.monotonic() + 0.6
    late_frames = []
    while select.select([sock], [], [], max(0, deadline - time.monotonic()))[0]:
        packet = receive(sock)
        if packet["event"] == "setImage":
            late_frames.append(png(packet["payload"]["image"]))
    assert len(late_frames) <= 1 and all(frame == off for frame in late_frames), late_frames[:1]

    # A different key's settings stay untouched, and re-enabling restores the
    # exact default preview rather than altering artwork, title or colors.
    other = "second-key"
    emit(sock, action, other, "willAppear", settings=settings)
    assert preview(other) == on
    assert preview() == off
    plain_style = dict(settings["appearance"], showDecoration=False)
    emit(sock, action, context, "sendToPlugin", settings={"appearance":plain_style})
    saved = wait(sock, context, "setSettings")
    assert saved == dict(settings, appearance=plain_style, animateEqualizer=False)
    plain = preview()
    assert plain != off and on == preview(other)
    pixels = Image.open(BytesIO(plain)).convert("RGB")
    assert all(max(p)-min(p) < 3 for p in pixels.getdata()), "cover or colored decoration leaked"
    for box in ((8,46,117,65),(8,74,117,91),(8,101,117,115)):
        assert sum(min(p)>180 for p in pixels.crop(box).getdata()) > 18, box
    emit(sock, action, context, "sendToPlugin", settings={"animateEqualizer": True})
    assert wait(sock, context, "setSettings") == dict(saved, animateEqualizer=True)
    assert preview() == plain, "equalizer bypassed decoration preference"
    emit(sock, action, context, "willDisappear")
    emit(sock, action, context, "willAppear", settings=saved)
    assert preview() == plain
    emit(sock, action, context, "sendToPlugin", settings={"appearance":settings["appearance"]})
    assert wait(sock, context, "setSettings") == dict(settings, animateEqualizer=False)
    assert preview() == off, "old equalizer choice lost when showing decoration"
    emit(sock, action, context, "sendToPlugin", settings={"animateEqualizer": True})
    assert wait(sock, context, "setSettings") == dict(settings, animateEqualizer=True)
    assert preview() == on
    emit(sock, action, context, "willDisappear")
    emit(sock, action, other, "willDisappear")


if len(sys.argv) != 2:
    raise SystemExit(f"Usage: {sys.argv[0]} <fixture-binary-directory>")
fixture_bundle = Path(sys.argv[1])
paths = ("spotify-fixture.json", "spotify-fixture-cover.png")
release_bytes = (bundle / manifest["CodePathMac"]).read_bytes()
fixture_bytes = (fixture_bundle / manifest["CodePathMac"]).read_bytes()
for name in paths:
    assert name.encode() not in release_bytes, f"Fixture reader linked into release: {name}"
    assert name.encode() in fixture_bytes, f"Fixture binary missing reader: {name}"
with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    (root / "spotify-fixture.json").write_text(json.dumps({
        "state": "playing", "title": "Synthetic track", "artist": "Local test", "id": "synthetic"
    }))
    Image.new("RGB", (160, 160), (112, 43, 140)).save(root / "spotify-fixture-cover.png")
    run(bundle, manifest, directory, check_release)
    run(fixture_bundle, manifest, directory, check)
print("Spotify: production ignored fixture; per-key album art/decoration and equalizer restore independently; no recurring disabled cover frames.")
