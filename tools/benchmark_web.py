"""Run the public Web benchmark locally in a temporary browser profile."""
import json
import sys
from probe import run, out, snap

browser = sys.argv[1] if len(sys.argv) > 1 else "chrome"
preset = sys.argv[2] if len(sys.argv) > 2 else "potato"
assert preset in ("potato", "high")
with run(browser, offline=True) as page:
    page.goto(page.url + "?benchmark=" + preset)
    page.click("#play")
    page.wait_for_function("Quay.report", timeout=240000, polling=500)
    result = page.evaluate("Quay.report")
    print(json.dumps(result, indent=2))
    (out / f"{browser}-{preset}.json").write_text(json.dumps(result, indent=2), encoding="utf8")
    snap(page, "benchmark-" + browser)
    assert result["actions_ok"] and len(result["scenes"]) == 8
    assert page.locator("#out").is_visible()
    with page.expect_download(timeout=10000) as export:
        page.locator("#out").click()
    assert export.value.suggested_filename.startswith("Freedom-City-benchmark-")
    assert json.loads(export.value.path().read_text(encoding="utf8")) == result
    print("PASS local benchmark export")
