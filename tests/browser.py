"""Local export smoke. Serve the Web build on loopback port 8765 first."""
from playwright.sync_api import sync_playwright
import sys
with sync_playwright() as pw:
    browser = pw.chromium.launch(executable_path="/usr/bin/chromium", args=["--enable-unsafe-swiftshader","--use-gl=angle","--use-angle=swiftshader"])
    touch = "--touch" in sys.argv
    p = browser.new_page(viewport={"width":1152,"height":648},has_touch=touch)
    p.on("console",lambda m:print(m.text[:220],flush=True) if m.type in ["error","log"] else None)
    p.goto("http://127.0.0.1:8765/")
    p.wait_for_function("!document.getElementById('status')",timeout=60000)
    p.wait_for_timeout(2500)
    def shot(name):
        p.screenshot(path="tests/"+name+".png")
    shot("menu-touch" if touch else "menu")
    if touch:
        p.touchscreen.tap(233,206)
    else:
        p.keyboard.press("Enter")
    p.wait_for_timeout(1600)
    shot("patrol-touch" if touch else "patrol")
    if touch:
        p.touchscreen.tap(993,55)
    else:
        p.keyboard.press("Tab")
    p.wait_for_timeout(1300)
    shot("dispatch-touch" if touch else "dispatch")
    browser.close()
