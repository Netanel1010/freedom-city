# Release history

## 0.5.1 • Rendering and construction
- Combine rigid game geometry by material and spatial region while keeping animated joints, geometry detail and collisions.
- Reuse construction meshes and keep unaffected plots and collision bodies in place when editing.
- Identify the renderer in benchmark reports and omit unsupported GPU timings. The original eight benchmark scenes remain comparable.

## 0.5.0 • First Steps (local candidate)
- Reworked Potato with tiled scenery, lighter water and shaders, distant actor models and selective animation updates. Added physics interpolation, calibration and optional adaptive quality.
- Detect known software renderers in the Web launcher, suggest checking acceleration and start fresh profiles on Potato.
- Added an eight-scene Windows and Web benchmark with local JSON reports and a double-click Windows launcher. See [results and limitations](docs/QA05.md).
- Added ten contextual steps, a nest shortcut, bag material counts, blocked-placement guidance, text sizes, camera levelling and basic controller input. Older saves start with the introduction off.
- Reattached the second eye, brow and ear to the head. Added catchlights and a small smile.
- Replaced the sped-up wind loop with soft filtered rain and scattered droplets. Added room and shore mixing, master, vehicle and weather controls and gentler feedback.
- Updated the player guide, key art and sharing image. Both build paths now run the First Steps test.

## 0.4.3 • Code and artwork licensing
- Released the original code under GPL-3.0-only and documented separate terms for standalone artwork and branding.
- Included matching source in both distributions and added a GitHub licence detection check.

## 0.4.2 • Godot 4.7
- Upgraded the Windows and single-thread Web builds to Godot 4.7.2. Kept GodotPhysics3D and the existing 0.4 save directory.
- Updated the engine notices, verified template hashes and separate versioned tool directories for both GitHub Actions workflows.
- Extended Pages checks to five game suites and made browser console errors fail the launch test.
- Added a bilingual message while the browser prepares the first 3D frame.

## 0.4.1 • Save transfer and publishing
- Added Windows JSON import and export compatible with browser saves. Import preserves occupied slots and backups.
- Added automatic builds, game tests, Chromium verification and Pages deployment from main.
- Added the project licence and checks for the Godot and Heebo notices in distributions.

## 0.4.0 • Experimental • Echo Isle
- Added an island, ferry restoration, four friendly creatures, gathering, seven build plans, crops and prism upgrades.
- Added per-life Free Life rules, a field journal, revised movement, very low graphics tiers and F4 statistics.
- Separated Windows saves and added v3 validation and migration for earlier saves.
- Added a single-thread Godot Web build with a bilingual launcher, browser save transfer, offline cache and WebGL compatibility settings.

## 0.3.0 • After work
- Added lanterns, music, drawing and postcards.

## 0.2.0 • Harbour Festival
- Added festival activities and associated progress.
