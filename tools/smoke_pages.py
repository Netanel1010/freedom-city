"""Start the actual public Web export under a GitHub Pages project path."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from shutil import copytree
from tempfile import TemporaryDirectory
from threading import Thread

from playwright.sync_api import sync_playwright


SITE = Path(__file__).resolve().parents[1] / "release" / "site"


def check_game(url):
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(
            headless=True,
            args=["--use-gl=angle", "--use-angle=swiftshader"],
        )
        try:
            page = browser.new_page(viewport={"width": 800, "height": 450})
            errors = []
            page.on("pageerror", lambda exc: errors.append(str(exc)))
            page.on("console", lambda msg: errors.append(msg.text) if msg.type == "error" else None)
            page.on("response", lambda r: errors.append(f"{r.status} {r.url}") if r.status >= 400 else None)
            page.goto(url)
            page.locator("#play").click()
            page.wait_for_function(
                """() => window.Quay?.info?.mode === 'play' ||
                    document.querySelector('#meter').hidden""",
                timeout=120_000, polling=250,
            )
            if page.locator("#start").is_visible():
                raise RuntimeError(page.locator("#phase").inner_text())
            page.wait_for_function("() => Quay.info.fps > 0", timeout=60_000, polling=250)
            # Give software WebGL a fully focused canvas before sending a real key.
            page.locator("#game").focus()
            print("Before Escape", page.evaluate("[Quay.info,Quay.software,Quay.tier]"), flush=True)
            page.keyboard.press("Escape")
            try:
                page.wait_for_function("() => Quay.info.mode === 'pause'", timeout=90_000, polling=250)
            except Exception:
                print("Last game state", page.evaluate("Quay.info"), errors, flush=True)
                raise
            if errors:
                raise RuntimeError("\n".join(errors))
            print("PASS: game loaded under /freedom-city/, rendered frames and responded to Escape")
        finally:
            browser.close()


def main():
    with TemporaryDirectory() as root:
        copytree(SITE, Path(root) / "freedom-city")
        handler = partial(SimpleHTTPRequestHandler, directory=root)
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            Thread(target=server.serve_forever, daemon=True).start()
            try:
                check_game(f"http://127.0.0.1:{server.server_port}/freedom-city/")
            finally:
                server.shutdown()


if __name__ == "__main__":
    main()
