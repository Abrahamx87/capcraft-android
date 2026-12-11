"""Automatic subtitles on a clip with speech: what the sheet offers, and what it makes."""
import time

from device import dump, scroll_tap
from explore import attempt, open_editor


def run(d):
    open_editor(d)
    attempt(d, "subtitles tab", lambda: d.tap_text("Subtítulos", exact=True))
    time.sleep(2)
    dump(d, "subs-menu")
    attempt(d, "auto subs", lambda: d.tap_text("Subtítulos automáticos"))
    time.sleep(3)
    dump(d, "subs-sheet")
