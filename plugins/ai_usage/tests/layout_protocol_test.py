"""Exercise the real Codex Limits WebSocket entrypoint using test-only JSON."""
import argparse
import colorsys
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


def assert_meter(pixel, remaining, light=False):
    # Original Battery Overview HSV, independent of the selected violet accent.
    expected = tuple(round(c * 255) for c in colorsys.hsv_to_rgb(
        0.34 * remaining / 100, 0.84, 0.58 if light else 0.96))
    assert all(abs(a - b) <= 8 for a, b in zip(pixel, expected)), (remaining, pixel, expected)


def arc(frame, radius, progress, expected, center=52):
    theta = (1 - progress) * math.pi
    point = (round(63 + radius * math.cos(theta)), 125 - round(center + radius * math.sin(theta)))
    pixel = frame.getpixel(point)
    if isinstance(expected, int):
        assert_meter(pixel, expected)
    else:
        assert_band(pixel, expected)


def frame_status(sock, key):
    status = wait(sock, key, "sendToPropertyInspector", "shortRemaining")
    assert status["accountPresent"] is False and status["executable"] == ""
    assert "resetCreditsAvailable" in status
    return (status["shortRemaining"], status["longRemaining"], status["resetCreditsAvailable"])


def badge(frame, count, title=True):
    corner = frame.crop((5, 7, 28, 22) if title else (5, 2, 31, 12))
    y = 13 if title else 7
    first, second = frame.getpixel((11, y)), frame.getpixel((21, y))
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
        pixel = frame.getpixel((9, y))
        if remaining is None:
            assert_band(pixel, "gray")
        else:
            assert_meter(pixel, remaining)
        if remaining in (None, 0):
            for progress in (0.08, 0.5, 0.92):
                arc(frame, radius, progress, "gray")
        else:
            arc(frame, radius, remaining / 200, remaining)
            if remaining < 100:
                arc(frame, radius, (1 + remaining / 100) / 2, "gray")
            else:
                arc(frame, radius, 0.93, remaining)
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


def white_pixels(frame, crop):
    return sum(min(p) >= 210 for p in frame.crop(crop).getdata())


def equal_face(a, b, name):
    delta = ImageChops.difference(a, b).getbbox()
    assert not delta, (name, delta)


def check_reflow(frame, name, mode, short, long):
    assert frame.size == (126, 126)
    assert all(frame.getpixel(p) == (0, 0, 0) for p in ((0, 0), (125, 0), (0, 125), (125, 125)))
    assert white_pixels(frame, (34, 6, 92, 18)) == 0, (name, mode, "title not removed")
    if mode == "semicircles":
        arc(frame, 52, short / 200, short, center=57)
        arc(frame, 38, long / 200, long, center=57)
        for crop in ((16, 80, 118, 93), (16, 98, 118, 112)):
            assert white_pixels(frame, crop) > 25, (mode, crop)
    elif mode == "bars":
        for y, percent in ((43, short), (94, long)):
            assert_meter(frame.getpixel((14, y)), percent)
            assert_meter(frame.getpixel((8 + math.floor(percent * 1.06), y)), percent)
            assert frame.getpixel((12 + math.floor(percent * 1.06), y)) == (64, 64, 64)
            assert white_pixels(frame, (20, y - 25, 106, y - 14)) > 35
    elif mode == "rings":
        for x, percent in ((32, short), (94, long)):
            assert_meter(frame.getpixel((x, 16)), percent)
            assert white_pixels(frame, (x - 20, 86, x + 20, 104)) > 8
    elif mode == "concentric":
        assert_meter(frame.getpixel((63, 12)), short)
        assert_meter(frame.getpixel((63, 23)), long)
        for crop in ((37, 44, 89, 55), (37, 65, 89, 76)):
            assert white_pixels(frame, crop) > 25, (mode, crop)
    elif name == "single":
        assert_meter(frame.getpixel((63, 11)), short if mode == "short" else long)
        assert white_pixels(frame, (34, 36, 92, 58)) > 120 and white_pixels(frame, (22, 93, 103, 106)) > 18
    elif name == "countdown":
        for y in (99, 113):
            assert white_pixels(frame, (16, y-7, 119, y+7)) > 40, (mode,y)
    else:
        for crop in ((20, 20, 106, 38), (20, 49, 106, 72), (12, 95, 114, 108)):
            assert white_pixels(frame, crop) > 35, (name, crop)


def check_titles(sock, manifest, short, long, count, capture, stale=False):
    # Independent host contexts: one key keeps a title while the other is edited.
    prefix = ACTION.rsplit(".", 1)[0] + "."
    variants = [
        ("dual", "layout", layout) for layout in ("rings", "bars", "concentric", "semicircles")
    ] + [
        (name, "window", choice) for name in ("single", "countdown") for choice in ("short", "long")
    ] + [("overview", None, None)]
    anchor = "title-anchor"
    anchor_action = prefix + "overview"
    emit(sock, anchor_action, anchor, "willAppear", settings=BASE)
    anchor_frame = image(wait(sock, anchor, "setImage")["image"])

    for name, field, mode in variants:
        action = prefix + name
        key = f"title-{name}-{mode}"
        settings = dict(BASE, **({field: mode} if field else {}))
        emit(sock, action, key, "willAppear", settings=settings)
        default = image(wait(sock, key, "setImage")["image"])
        assert white_pixels(default, (34, 6, 92, 18)) > 55, (name, mode, "default title missing")

        explicitly_on = dict(settings, appearance=dict(BASE["appearance"], showTitle=True))
        emit(sock, action, key, "didReceiveSettings", settings=explicitly_on)
        on = image(wait(sock, key, "setImage")["image"])
        equal_face(default, on, name)
        if not stale and short is not None and long is not None:
            alter = dict(BASE["appearance"], showTitle=True, title="CUSTOM")
            emit(sock, action, key, "didReceiveSettings", settings=dict(settings, appearance=alter))
            custom = image(wait(sock, key, "setImage")["image"])
            head = (0, 0, 126, 19)
            bbox = ImageChops.difference(on.crop(head), custom.crop(head)).getbbox()
            assert bbox and bbox[0] >= 27, (name, mode, bbox)
            equal_face(on.crop((0, 19, 126, 126)), custom.crop((0, 19, 126, 126)), name)

        appearance = dict(BASE["appearance"], showTitle=False)
        if not stale and short is not None and long is not None:
            appearance["title"] = "CUSTOM"
        persisted = dict(settings, appearance=appearance)
        emit(sock, action, key, "sendToPlugin", settings={"appearance": appearance})
        assert wait(sock, key, "setSettings") == persisted, (name, mode, "other settings overwritten")
        off = image(wait(sock, key, "setImage")["image"])
        assert white_pixels(off, (34, 6, 92, 18)) == 0, (name, mode, "toggle did not hide title")
        badge(off, None if stale else count, title=False)
        if short is not None and long is not None:
            check_reflow(off, name, mode, short, long)
        elif name == "countdown":
            for y in (99,113):
                assert white_pixels(off,(16,y-7,119,y+7)) > 8, (name,y)
        elif mode == "semicircles":
            arc(off, 52, 0.5, "gray", center=57)
            assert white_pixels(off, (16, 80, 118, 114)) > 30
        else:
            assert white_pixels(off, (26, 39, 100, 68)) > 65, (name, mode, "unavailable reading clipped or absent")
            assert white_pixels(off, (25, 84, 101, 103)) > 20, (name, mode, "unavailable status absent")
        if stale:
            assert any(r > 180 and g > 55 and b < 180 for r, g, b in off.crop((45, 115, 81, 124)).getdata())
            assert frame_status(sock, key) == (short, long, None)

        emit(sock, action, key, "sendToPlugin", requestPreview=True)
        preview = image(wait(sock, key, "sendToPropertyInspector", "keyPreview")["keyPreview"])
        equal_face(off, preview, name)
        emit(sock, anchor_action, anchor, "sendToPlugin", requestPreview=True)
        other = image(wait(sock, anchor, "sendToPropertyInspector", "keyPreview")["keyPreview"])
        equal_face(anchor_frame, other, "overview")

        emit(sock, action, key, "willDisappear")
        key += "-restored"
        emit(sock, action, key, "willAppear", settings=persisted)
        restored = image(wait(sock, key, "setImage")["image"])
        equal_face(off, restored, name)
        if capture and (short, long, count) == (58, 29, 2) and not stale:
            stem = f"codex-title-{name}" + (f"-{mode}" if mode else "")
            on.save(capture / f"{stem}-on.png")
            off.save(capture / f"{stem}-off.png")
        if capture and mode == "semicircles" and (count == 0 or stale or short is None):
            suffix = "stale" if stale else "zero-credit" if count == 0 else "empty"
            off.save(capture / f"codex-title-semicircles-{suffix}-off.png")
        emit(sock, action, key, "willDisappear")

    if not stale and (short, long, count) == (58, 29, 2):
        # Even maximum text and meter strokes leave the credit row and footer clear.
        for mode in ("rings", "semicircles"):
            settings = dict(BASE, layout=mode)
            settings["appearance"] = dict(BASE["appearance"], showTitle=False, size=120, stroke=8)
            emit(sock, ACTION, mode, "willAppear", settings=settings)
            off = image(wait(sock, mode, "setImage")["image"])
            check_reflow(off, "dual", mode, short, long)
            badge(off, count, title=False)
            emit(sock, ACTION, mode, "willDisappear")

        settings = dict(BASE, layout="bars")
        settings["appearance"] = dict(BASE["appearance"], showTitle=False, background="#ffffff")
        emit(sock, ACTION, "light", "willAppear", settings=settings)
        off = image(wait(sock, "light", "setImage")["image"])
        assert off.getpixel((0, 0)) == (255, 255, 255)
        assert_meter(off.getpixel((14, 43)), short, light=True)
        assert_meter(off.getpixel((14, 94)), long, light=True)
        assert off.getpixel((11, 7))[1] > off.getpixel((11, 7))[0], "credit badge missing on white"
        if capture:
            off.save(capture / "codex-title-dual-bars-light-off.png")
        emit(sock, ACTION, "light", "willDisappear")
    emit(sock, anchor_action, anchor, "willDisappear")


def check_decoration(sock, manifest, available):
    from motion import collect

    handshake(sock)
    variants = [(a["UUID"], {}) for a in manifest["Actions"]]
    variants += [(ACTION, {"layout": layout}) for layout in ("bars", "concentric", LAYOUT)]
    for action, options in variants:
        base = dict(options, **BASE)
        key, other = "decoration-key", "decoration-sibling"
        for context in (key, other):
            emit(sock, action, context, "willAppear", settings=base)
        on = image(wait(sock, other, "setImage")["image"])
        plain = dict(BASE["appearance"], showDecoration=False, motion="experimental60")
        emit(sock, action, key, "sendToPlugin", settings={"appearance": plain})
        saved = wait(sock, key, "setSettings")
        assert saved == dict(base, appearance=plain)
        off = image(wait(sock, key, "setImage")["image"])
        assert frame_status(sock, key) == ((58,29,2) if available else (None,None,None))
        name = action.rsplit(".", 1)[1]
        if available or options.get("layout") == LAYOUT or name == "countdown":
            equal_face(on, off, (name, options, "functional meters/credits changed"))
        else:
            assert white_pixels(off, (30, 49, 96, 75)) > white_pixels(on, (30, 49, 96, 75))
            assert white_pixels(off, (14, 88, 113, 103)) > 25, (name, "status missing")
        for context, expected in ((key, off), (other, on)):
            emit(sock, action, context, "sendToPlugin", requestPreview=True)
            preview = image(wait(sock, context, "sendToPropertyInspector", "keyPreview")["keyPreview"])
            equal_face(expected, preview, (name, context))
        emit(sock, action, key, "willDisappear")
        emit(sock, action, key, "willAppear", settings=saved)
        equal_face(off, image(wait(sock, key, "setImage")["image"]), (name, "restored"))
        assert not collect(sock, 0.21), (name, "decoration-free frames repeated")
        emit(sock, action, key, "willDisappear")
        emit(sock, action, other, "willDisappear")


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
        if (short, long, credits) in ((58, 29, 2), (75, 74, 0), (None, None, None)):
            with tempfile.TemporaryDirectory(prefix="fifine-codex-title-") as home:
                def title_check(sock, m):
                    handshake(sock)
                    check_titles(sock, m, short, long, credits, args.capture)
                run(args.fixture_bundle, manifest, home, title_check)
        if (short, long, credits) in ((58, 29, 2), (None, None, None)):
            with tempfile.TemporaryDirectory(prefix="fifine-codex-decoration-") as home:
                run(args.fixture_bundle, manifest, home,
                    lambda sock, m: check_decoration(sock, m, short is not None))

    short, long = 58, 29
    os.environ["FIFINE_CODEX_LAYOUT_FIXTURE"] = json.dumps(dict(
        rateLimits={"primary": window(short, 300, reset + 7200),
                    "secondary": window(long, 10080, reset + 500000)},
        rateLimitResetCredits={"availableCount": 2}, _fixtureAgeSeconds=360))
    with tempfile.TemporaryDirectory(prefix="fifine-codex-stale-") as home:
        def stale_check(sock, m):
            handshake(sock)
            check_titles(sock, m, short, long, None, args.capture, stale=True)
        run(args.fixture_bundle, manifest, home, stale_check)
    os.environ.pop("FIFINE_CODEX_LAYOUT_FIXTURE")
    print("Codex Limits: all four actions, 126px title/decoration reflow and persistence, intact quota layouts and credit badges, no plain-key animation.")


if __name__ == "__main__":
    main()
