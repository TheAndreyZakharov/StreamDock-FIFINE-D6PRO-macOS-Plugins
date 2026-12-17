"""Exercise the real Codex Limits WebSocket entrypoint using test-only JSON."""
import argparse
from io import BytesIO
import json
import math
import os
from pathlib import Path
import sys
import tempfile
import time

from PIL import Image, ImageChops

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tests"))
from protocol import ROOT, emit, handshake, png, run, wait

ACTION = "com.theandreyzakharov.fifine.aiusage.dual"
BASE = {"appearance": {"motion": "off", "accent": "#6f4aff"}}
LAYOUT = "semicircles"


def image(data):
    return Image.open(BytesIO(png(data))).convert("RGB")


def assert_band(pixel, expected):
    r, g, b = pixel
    good = {
        "gray": max(pixel) - min(pixel) <= 3 and r in range(20, 180),
        "green": g > 150 and g > r + 75 and g > b + 35,
        "yellow": r > 175 and g > 160 and b < 135,
        "orange": r > 170 and 100 < g < 190 and r > g + 45 and b < 125,
        "red": r > 170 and r > max(g, b) + 75,
    }
    assert good[expected], (expected, pixel)


def arc(frame, radius, progress, expected):
    theta = (1 - progress) * math.pi
    point = (round(63 + radius * math.cos(theta)), 125 - round(52 + radius * math.sin(theta)))
    assert_band(frame.getpixel(point), expected)


def frame_status(sock, key):
    status = wait(sock, key, "sendToPropertyInspector", "shortRemaining")
    assert status["accountPresent"] is False and status["executable"] == ""
    assert "resetCreditsAvailable" in status
    return (status["shortRemaining"], status["longRemaining"], status["resetCreditsAvailable"])


def badge(frame, count):
    corner = frame.crop((5, 7, 28, 22))
    first, second = frame.getpixel((11, 13)), frame.getpixel((21, 13))
    if count is None:
        assert corner.getbbox() is None, "unsupported count or spinning art leaked into the header"
    elif count == 0:
        assert first == second == (0, 0, 0), "zero marker is not hollow"
        assert any(r > 180 and r > g + 70 and r > b + 70 for r,g,b in corner.getdata()), "no red zero marker"
    elif count in (1,2):
        assert_band(first, "green")
        if count == 2:
            assert_band(second, "green")
        else:
            assert second == (0, 0, 0)
    else:
        assert any(g > 175 and g > r + 70 and g > b + 35 for r,g,b in corner.getdata()), "numeric count absent"


def check_layout(sock, manifest, short, long, credits, capture):
    handshake(sock)
    context = "codex-dual"
    regular = (short, long) == (92, 8)
    emit(sock, ACTION, context, "willAppear", settings=BASE if regular else dict(BASE, layout=LAYOUT))
    frame = image(wait(sock, context, "setImage")["image"])
    if regular:
        # Previously saved rings, bars and concentric keys still work;
        # absence of a setting is pixel-identical to explicit side-by-side.
        emit(sock, ACTION, context, "didReceiveSettings", settings=dict(BASE, layout="rings"))
        explicit = image(wait(sock, context, "setImage")["image"])
        assert ImageChops.difference(frame, explicit).getbbox() is None
        badge(explicit, credits)
        masks = [explicit.tobytes()]
        for layout in ("bars", "concentric", LAYOUT):
            emit(sock, ACTION, context, "sendToPlugin", settings={"layout": layout})
            assert wait(sock, context, "setSettings") == dict(BASE, layout=layout)
            frame = image(wait(sock, context, "setImage")["image"])
            badge(frame, credits)
            masks.append(frame.tobytes())
        assert len(set(masks)) == 4
        # Reopen with the host's persisted settings, not transient plugin state.
        emit(sock, ACTION, context, "willDisappear")
        context = "codex-dual-restored"
        emit(sock, ACTION, context, "willAppear", settings=dict(BASE, layout=LAYOUT))
        restored = image(wait(sock, context, "setImage")["image"])
        assert ImageChops.difference(frame, restored).getbbox() is None

    assert frame.size == (126, 126)
    assert all(frame.getpixel(p) == (0, 0, 0) for p in ((0, 0), (125, 0), (0, 125), (125, 125)))
    assert any(min(p) >= 210 for p in frame.crop((47, 80, 79, 115)).getdata()), "missing white numbers"
    emit(sock, ACTION, context, "propertyInspectorDidAppear")
    assert frame_status(sock, context) == (short, long, credits)
    badge(frame, credits)
    emit(sock, ACTION, context, "sendToPlugin", requestPreview=True)
    preview = image(wait(sock, context, "sendToPropertyInspector", "keyPreview")["keyPreview"])
    assert ImageChops.difference(frame, preview).getbbox() is None

    for remaining, radius, y in [(short, 45, 125 - 36), (long, 33, 125 - 19)]:
        band = ("gray" if remaining is None else "green" if remaining >= 75 else
                "yellow" if remaining >= 40 else "orange" if remaining >= 15 else "red")
        assert_band(frame.getpixel((9, y)), band)
        if remaining in (None, 0):
            for progress in (0.08, 0.5, 0.92):
                arc(frame, radius, progress, "gray")
        else:
            arc(frame, radius, remaining / 200, band)
            if remaining < 100:
                arc(frame, radius, (1 + remaining / 100) / 2, "gray")
            else:
                arc(frame, radius, 0.93, band)
    assert frame.getpixel((63, 125 - 91)) == (0, 0, 0), "semicircles touch"

    if regular:
        # A tap still toggles exact reset times, not quota or artwork.
        emit(sock, ACTION, context, "keyDown")
        emit(sock, ACTION, context, "keyUp")
        exact = image(wait(sock, context, "setImage")["image"])
        delta = ImageChops.difference(frame, exact).getbbox()
        assert delta and delta[0] >= 85 and delta[1] >= 74, delta
        emit(sock, ACTION, context, "keyDown")
        emit(sock, ACTION, context, "keyUp")
        again = image(wait(sock, context, "setImage")["image"])
        assert ImageChops.difference(frame, again).getbbox() is None
    if (short,long) == (58,29):
        # The other three actions show the same account-wide credit count.
        # Even with 60 Hz selected no decorative frames should repeat.
        for action in manifest["Actions"]:
            if action["UUID"] == ACTION:
                continue
            uid = action["UUID"]
            name = uid.rsplit(".",1)[1]
            emit(sock, uid, name, "willAppear", settings={"appearance":{"motion":"experimental60"}})
            badge(image(wait(sock,name,"setImage")["image"]),credits)
            emit(sock, uid, name, "sendToPlugin",requestPreview=True)
            badge(image(wait(sock,name,"sendToPropertyInspector","keyPreview")["keyPreview"]),credits)
            emit(sock, uid, name, "willDisappear")
        from motion import collect
        emit(sock, ACTION, context, "didReceiveSettings",
             settings={"layout":LAYOUT,"appearance":{"motion":"experimental60"}})
        badge(image(wait(sock,context,"setImage")["image"]),credits)
        assert not collect(sock,0.25), "decorative frames on a static limit key"
    if capture:
        frame.save(capture / f"codex-semicircles-{short}-{long}.png")
    emit(sock, ACTION, context, "willDisappear")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("fixture_bundle", type=Path)
    parser.add_argument("--capture", type=Path, help="Save synthetic 126px previews")
    args = parser.parse_args()
    manifest_file, = (ROOT / "plugins/ai_usage").glob("*.sdPlugin/manifest.json")
    manifest = json.loads(manifest_file.read_text())
    if args.capture:
        args.capture.mkdir(parents=True, exist_ok=True)

    # An absolute time well away from the next minute prevents edge flakiness.
    now = time.time()
    reset = int(now + 40)
    def window(remaining, duration, expires):
        return {"usedPercent": 100 - remaining, "windowDurationMins": duration, "resetsAt": expires}

    cases = [(92,8,None),(58,29,2),(75,74,0),(40,39,1),(15,14,3),
             (0,None,None),(None,100,120),(None,None,None)]
    for short, long, credits in cases:
        limits = {}
        if short is not None:
            limits["primary"] = window(short, 300, reset + 2 * 3600)
        if long is not None:
            limits["secondary"] = window(long, 10080, reset + 4 * 86400 + 9 * 3600)
        fixture = {"rateLimits":limits}
        if credits is not None:
            fixture["rateLimitResetCredits"] = {"availableCount":credits,"credits":None}
        os.environ["FIFINE_CODEX_LAYOUT_FIXTURE"] = json.dumps(fixture)
        with tempfile.TemporaryDirectory(prefix="fifine-codex-layout-") as home:
            run(args.fixture_bundle, manifest, home,
                lambda sock, m: check_layout(sock, m, short, long, credits, args.capture))
    os.environ.pop("FIFINE_CODEX_LAYOUT_FIXTURE")
    print("Codex Limits: 126px layout compatibility, exact reset times, and static reset-credit badges passed.")


if __name__ == "__main__":
    main()
