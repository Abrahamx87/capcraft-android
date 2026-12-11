"""Opens the app and reports what is on screen."""
import time


def run(d):
    d.launch()
    d.shot("launch")
    time.sleep(4)
    d.shot("home")
    print("ON SCREEN:", d.texts())
