#!/usr/bin/env python3
"""Drive the real audio binary against a fake deck and in-memory device routes."""
import json
from pathlib import Path
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "tests"))
from protocol import emit, handshake, png, run, wait

bundle, = Path(__file__).resolve().parents[1].glob("*.sdPlugin")
manifest = json.loads((bundle / "manifest.json").read_text())
action = next(entry["UUID"] for entry in manifest["Actions"] if entry["UUID"].endswith(".toggleOutput"))
context = "audio-pair"


def route(uid, default=False):
    return dict(uid=uid, name="Same Display Name", input=False, output=True, transport=0,
                isDefaultInput=False, isDefaultOutput=default, isDefaultSystemOutput=False)


def check(sock, _manifest):
    handshake(sock)
    settings = dict(headphonesUID="usb-1", speakersUID="usb-2", appearance={"motion": "off"})
    emit(sock, action, context, "willAppear", settings=settings)
    png(wait(sock, context, "setImage")["image"])
    emit(sock, action, context, "sendToPlugin", requestPreview=True)
    headphones = png(wait(sock, context, "sendToPropertyInspector", "keyPreview")["keyPreview"])

    def status(expected):
        while True:
            state = wait(sock, context, "sendToPropertyInspector", "activeOutputGlyph")
            if state["message"] == expected:
                routes = [device["uid"] for device in state["devices"] if device["isDefaultOutput"]]
                assert len(routes) == 1
                return routes[0], state["activeOutputGlyph"]

    emit(sock, action, context, "keyUp")
    assert status("Active") == ("usb-2", "speaker")
    emit(sock, action, context, "sendToPlugin", requestPreview=True)
    speakers = png(wait(sock, context, "sendToPropertyInspector", "keyPreview")["keyPreview"])
    assert speakers != headphones, "the same-named devices must have different role images"
    emit(sock, action, context, "keyUp")
    assert status("Active") == ("usb-1", "headphones")

    emit(sock, action, context, "sendToPlugin", settings={"speakersUID": "not-connected"})
    assert wait(sock, context, "setSettings")["speakersUID"] == "not-connected"
    emit(sock, action, context, "keyUp")
    assert status("Other output unavailable") == ("usb-1", "headphones")

    emit(sock, action, context, "sendToPlugin", settings={"speakersUID": "usb-1"})
    wait(sock, context, "setSettings")
    emit(sock, action, context, "keyUp")
    assert status("Choose two different outputs")[0] == "usb-1"


with tempfile.TemporaryDirectory() as home:
    (Path(home) / "audio-fixture.json").write_text(json.dumps([route("usb-1", True), route("usb-2")]))
    run(bundle, manifest, home, check)
print("Headphones ↔ Speakers: mock keyUp, stable UIDs, route confirmation, distinct images and offline fallback passed.")
