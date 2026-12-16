# Launch, host and rebuild • 0.5.0

## בדיקה מקומית

בתיקיית הפרויקט אפשר ללחוץ על **Play-Web.cmd**. הקובץ מפעיל את Python הקיים במחשב, מגיש רק את תיקיית האתר בכתובת http://127.0.0.1:8064/ ופותח דפדפן. להשאיר את חלון השרת פתוח בזמן המשחק ולסגור עם Ctrl+C. אם משתמשים בחבילת האתר לבדה, מחלצים אותה ומפעילים מתוכה את הפקודה הבאה.

```powershell
python -m http.server 8064 --bind 127.0.0.1
```

הכתובת המקומית עובדת במחשב שמפעיל את השרת. כדי לשלוח קישור לחברים, הפעילו פעם אחת את הפרסום האוטומטי.

## GitHub Pages

לאחר דחיפה ל־`main`, פתחו את **Actions → Build and publish Freedom City → Verify GitHub GPLv3 detection**. הבדיקה קוראת את סיווג הרישיון של GitHub עבור אותו commit. היא פועלת בנפרד מהפרסום.

1. במאגר פתחו **Settings → Pages → Build and deployment**. בשדה **Source** בחרו **GitHub Actions**. קובץ התהליך כבר כלול בפרויקט. אין צורך ליצור תבנית נוספת או ענף נפרד.
2. העלו את השינויים בפקודה `git push origin main`. ודאו שהקובץ `.github/workflows/pages.yml` כלול ב־commit.
3. פתחו **Actions → Build and publish Freedom City** ועקבו אחרי השלבים **build** ו־**deploy**. לאחר ההצלחה פתחו את הקישור שמופיע תחת **deploy** ונסו לשחק לפני ששולחים אותו.
4. עדכונים שיגיעו ל־`main` ייבנו אוטומטית. אם הפעלתם את Pages אחרי העלאת התהליך, בחרו **Run workflow** ובחרו `main`. אם רואים את הגרסה הישנה אחרי עדכון, סגרו את הלשוניות של המשחק ופתחו את הקישור מחדש.

The [workflow](../.github/workflows/pages.yml) runs on pushes to `main` and manual launches on that branch. First enable [GitHub Actions as the Pages source](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site). The repository must support Pages and allow Actions. A published site can be publicly accessible. Keep secrets and personal data out of the site.

The Ubuntu build checks Godot downloads against pinned hashes. The first run downloads the complete template archive, then caches only the editor archive and single-thread Web template. It imports the source, runs the base, adventure, festival, evening and driving tests, exports Web, packages the game and launches Chromium under a project subpath. Only a successful build can publish `release/site`. The deploy job uses GitHub's built-in Pages and OIDC permissions. No personal access token or deployment branch is needed. Check the failed step's log if a build stops. The previous successful deployment stays available if the build fails.

To repeat the browser check after packaging, install Python Playwright 1.65.2 in a development environment, run `python -m playwright install --only-shell chromium`, then `python tools/smoke_pages.py`. The check uses an isolated loopback server and browser profile.

## Windows releases

דחיפה ל־`main` מעדכנת את האתר. דחיפת תג חדש מפעילה בנייה נפרדת של גרסת Windows. ודאו שהגרסה שאתם רוצים לפרסם כוללת את [קובץ התהליך](../.github/workflows/windows-release.yml). בדקו את ה־commit הנוכחי ובחרו מספר גרסה שטרם פורסם. לדוגמה, ב־Git Bash אפשר להריץ

```bash
git switch main
git push origin main
git log -1 --oneline
git tag -a v0.5.0 -m "Freedom City 0.5.0"
git push origin refs/tags/v0.5.0
```

עקבו ב־**Actions → Publish Windows release**. בסיום יופיעו ב־**Releases** קובץ ZIP למחשב וקובץ SHA256SUMS.txt. חלצו את החבילה כולה והפעילו את Freedom City.exe. תג כמו `v0.5.0-beta.1` יפרסם גרסת ניסיון. גם גרסת ניסיון תהיה גלויה למי שיש לו גישה למאגר.

Push one new tag at a time. Use a unique version for each release. GitHub [limits push events for multiple tags](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#push). The workflow ignores deleted and moved tags. Tags matching `vMAJOR.MINOR.PATCH` or `MAJOR.MINOR.PATCH` create regular releases. All other tags create prereleases, with filesystem-safe identifiers for unusual names. The tagged commit determines the game content. The displayed version is stamped into a build copy only. The workflow leaves the source branch and the website unchanged.

The Windows runner verifies the official Godot 4.7.2 editor and export template, embeds the game icon, builds the unsigned x64 executable, checks notices, extracts the ZIP and runs six headless suites from the extracted copy. Only the separate publishing job receives write access. It verifies the checksum and uses [GitHub CLI](https://cli.github.com/manual/gh_release_create) with the built-in token. The repository must allow Actions to create releases. No personal access token is needed. If publishing fails, inspect the Actions log and check Releases for a partial draft before retrying. Existing releases are never overwritten by this workflow.

## Manual distribution to other hosts

**Use the contents of Freedom-City-0.5.0-Web.zip** or the matching `release/site/` directory, including `.nojekyll`. Keep every filename and its case. No backend, accounts or API tokens. A new upload can replace a deployed build. Back up any existing site first.

| Destination | Manual publication |
|---|---|
| itch.io | Choose HTML for the project type, upload the Web ZIP with index.html at the archive root, and enable browser play. Try the fullscreen launch option. Check embedded keyboard focus, pointer lock and storage. A direct top-level host can work better for storage. |
| Netlify | Deploy the extracted site directory as static files using manual drag and drop. No server build step. |
| Cloudflare Pages | Direct-upload the extracted site directory. The largest file is under 11 MB. [Hosting limits](https://developers.cloudflare.com/pages/platform/limits/) |

These are preparation instructions. No remote service was configured or tested. Share only after opening the published URL yourself. The source ZIP is independent from the site and Windows packages. No Git LFS setup is needed for these source assets.

## Runtime

* Serve with HTTP for loopback or HTTPS for public use. JavaScript must be executable with the correct MIME type. Serve the two .bin files unchanged as application/octet-stream. **Do not label them Content-Encoding gzip**. They contain application-level gzip decoded by DecompressionStream. Set Content-Type application/wasm only for a raw Godot .wasm export. The custom loader supplies the engine bytes to Godot's WebAssembly initializer. A restrictive CSP must permit same-origin workers and Wasm compilation. Avoid SPA redirects that substitute HTML for missing binaries.
* This export uses WebGL 2, WebAssembly, Godot Compatibility, one thread and no GDExtension. No cross-origin isolation or SharedArrayBuffer is required. A future threaded export requires a compatible host and secure context with Cross-Origin-Opener-Policy set to same-origin and Cross-Origin-Embedder-Policy set to require-corp, plus compatible external assets and a new loader. See [Godot Web export](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_web.html).
* Use a current desktop browser with hardware acceleration, Pointer Lock, gzip DecompressionStream and JavaScript. Fullscreen and mouse capture depend on browser permissions. Embedded frames need fullscreen permission and sandbox permission allow-pointer-lock. Click the game to recapture after menus. Press Esc to release and pause. Keyboard shortcuts reserved by a browser or OS may require rebinding. No touch controller.
* The page requests the compressed engine and pack in parallel after Play. The meter measures those two response bodies, then scene setup continues. A local service worker caches resources by content version. For offline use complete one full online launch and allow caching to finish. The manifest allows installation where offered. Some private windows, embedded frames and storage policies can disable persistence or caching. An updated service worker may wait for older tabs to close. Use separate origins for independent games. Avoid clearing site data without exporting saves first.
* Play opens the latest autosave or starts a new life. Press Escape → Save for a manual slot. Wait a few seconds for storage sync. Export save downloads current progress to a JSON file. Import save validates it and proposes a free slot in Load. Three full manual slots block import. Switch host, port, origin, profile or computer by exporting first. Saves contain the two lives, not device settings or external postcard files. In Windows choose Esc → Load game → Import save, then select the new slot. Use Esc → Save game → Export save for the reverse trip. Browser storage is local and can be evicted.

## Build from source

Use the [Godot 4.7.2 stable standard build](https://godotengine.org/download/archive/4.7.2-stable/) and matching export templates. Players only need the game package. The source archive excludes the toolchain. In a fresh checkout on Windows, put the two extracted editor binaries in `.tools/4.7.2/`. Copy `templates/windows_release_x86_64.exe` and the intact `templates/web_nothreads_release.zip` from the official TPZ into that same directory. Verify their hashes against the workflows. Never mix versions. The Windows build stamps the game icon on a temporary template copy. For a manual export from the editor, prepare the preset's icon-stamped copy first with `python -c "import sys; sys.path.insert(0,'tools'); import windows_release as w; w.stamp_template(w.TOOLS/'freedom_city_release_x86_64.exe')"`.

Use Python 3.11+ with Pillow. These PowerShell commands assume a fresh output tree. The Windows script builds and tests the portable archive locally without contacting GitHub. Use a new output directory for each build.

```powershell
$godot = (Resolve-Path .tools/4.7.2/Godot_v4.7.2-stable_win64_console.exe).Path
New-Item -ItemType Directory -Force .tools/web47
& $godot --headless --path game --import
& $godot --headless --path game --export-release Web "../.tools/web47/index.html"
python tools/package_web.py
$env:GITHUB_REF_NAME = 'v0.5.0'
python tools/windows_release.py
Expand-Archive release/tagged/Freedom-City-0.5.0-Windows-x64.zip release/windows-0.5.0
python tools/verify_notices.py release/site release/windows-0.5.0
python tools/release.py
python tools/serve.py
```

The Web packager checks the engine loader before adapting it to compressed assets. The Windows ZIP includes the icon, guide and notices. The local packager refuses to overwrite existing archives. Keep the previous version when testing updates.

## Source and artwork

Keep `LICENSE` as the only licence file at the repository root. [Licensee's filename rules](https://github.com/licensee/licensee/blob/main/lib/licensee/project_files/license_file.rb) also match a root file named `ASSET_LICENSES.md`. Keep that register in `docs/`. Both packagers copy it to the top level of the player distribution.

Keep `Freedom-City-Source.zip` alongside the executable or at the site root. The launcher's Controls dialog links to this file on demand. Official packages include matching source, build scripts, notices and build inputs. The standalone source release also includes documentation screenshots. The original code uses GPL-3.0-only. Review [separate artwork terms](ASSET_LICENSES.md) before publishing your own build. Replace reserved images and branding unless you have permission. When packaging from a checkout, stage reviewed new source files first. The packager rejects untracked source candidates.

For a fork, replace the absolute social card URL in web/index.html with your own address. The 1280 × 640 file is docs/media/social.jpg. It is excluded from the offline cache.

## Automated tests

Use a dedicated test output directory. With Godot on PATH, first make the output directory and pass its absolute path with forward slashes as one argument. QA uses a separate user://qa directory. Keep QA files out of commits. Older-format checks are conditional on synthetic legacy.json and legacy2.json files in the output directory.

```powershell
$qa = (Resolve-Path .tools/web47).Path.Replace('\','/')
godot --headless --path game --fixed-fps 60 -- --qa --adventure "--out=$qa"
godot --path game --resolution 1280x720 --disable-vsync -- --qa --perf --quay "--out=$qa"
python tools/test_web.py chrome walk
python tools/test_web.py msedge drive
python tools/test_web.py firefox measure
python tools/test_web.py chrome offline
python tools/check_site.py
```

Omit --adventure for base tests or replace it with --festival, --evening, --welcome or --roadtest. Add --shots in a graphical run for captures. Benchmarks use real time without fixed FPS. Browser tests require Python Playwright, the selected browser channel or its Playwright Firefox binary, and the packaged release/site. They start a loopback server and a fresh context. The query ?test=1 opens the menu and adds read-only state telemetry. Ordinary visitors enter directly. Offline and check_site use the normal launcher.
