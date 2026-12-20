"""Optional touch smoke test. Install Playwright and Chromium, then build with tools/saturday.py."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from functools import partial
from pathlib import Path
from threading import Thread
import shutil

from playwright.sync_api import sync_playwright


def run(page, url):
    page.goto(url)
    box = page.locator('canvas').bounding_box()
    session = page.context.new_cdp_session(page)

    def point(x, y):
        return box['x'] + box['width'] * x / 420, box['y'] + box['height'] * y / 780

    def tap(x, y):
        page.touchscreen.tap(*point(x, y))

    def drag(x, y, end_x, end_y):
        for i in range(6):
            a, b = point(x + (end_x - x) * i / 5, y + (end_y - y) * i / 5)
            session.send('Input.dispatchTouchEvent', {
                'type': 'touchStart' if not i else 'touchMove',
                'touchPoints': [{'x': a, 'y': b}]
            })
        session.send('Input.dispatchTouchEvent', {'type': 'touchEnd', 'touchPoints': []})

    def expect(text):
        page.wait_for_function('s => document.querySelector("output").textContent.includes(s)',
                               arg=text, timeout=9000)
        print('PASS', text)

    expect('Freeze')
    drag(270, 450, 230, 590)
    expect('Freeze')
    for channel in range(3):
        tap(110, 290)
        drag(270, 450, 230, 590)
        expect('Battery cover')
        drag(210, 390, 210, 510)
        expect('Swap in')
        drag(85, 466, 178, 400)
        if channel == 0:
            tap(210, 738)
            tap(74, 710)
            expect('match is back')
            tap(210, 740)
        drag(337, 460, 235, 405)
        expect('Pick a channel')
        tap(74 + channel * 136, 710)
        expect('CUSHION')
        if channel == 0:
            expect('Pillow to')
            tap(210, 740)
            drag(198, 300, 209, 440)
        else:
            if channel == 2:
                page.wait_for_function('() => age >= 1.75')
            tap(210, 738)
        expect('Last-second legend' if channel == 2 else 'You ducked')
        tap(210, 738)
        expect('Steal the remote')


if __name__ == '__main__':
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=shutil.which('chromium'))
        page = browser.new_page(viewport={'width': 390, 'height': 844}, has_touch=True, is_mobile=True)
        errors = []
        page.on('pageerror', lambda error: errors.append(str(error)))
        directory = Path(__file__).resolve().parents[1] / "build" / "saturday"
        handler = partial(SimpleHTTPRequestHandler, directory=directory)
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as http:
            Thread(target=http.serve_forever, daemon=True).start()
            try:
                run(page, f"http://127.0.0.1:{http.server_port}/")
            finally:
                http.shutdown()
        assert not errors, errors
        browser.close()
