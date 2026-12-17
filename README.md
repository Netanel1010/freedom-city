<p align="center"><img src="docs/media/hero.jpg" alt="Freedom City promotional illustration of Pip and the player above South Quay" width="100%"></p>
<p align="center">
  <a href="https://netanel1010.github.io/freedom-city/"><img src="docs/media/play.svg" alt="Play in browser" width="332"></a>
  <a href="https://github.com/Netanel1010/freedom-city/releases/latest"><img src="docs/media/windows.svg" alt="Download for Windows" width="332"></a>
</p>

# FREEDOM CITY
**Your City. Your Choices. Your Future.**

[![Web deployment](https://github.com/Netanel1010/freedom-city/actions/workflows/pages.yml/badge.svg)](https://github.com/Netanel1010/freedom-city/actions/workflows/pages.yml)
[![Windows release](https://github.com/Netanel1010/freedom-city/actions/workflows/windows-release.yml/badge.svg)](https://github.com/Netanel1010/freedom-city/actions/workflows/windows-release.yml)
[![Godot 4.7.2](docs/media/godot.svg)](game/project.godot)
[![Code GPL-3.0-only](docs/media/license.svg)](LICENSE)

A single-player 3D life sim on the coast. Head out from your apartment, share a berry with Pip and turn an empty garden into a home. Fix the ferry to reach Echo Isle, or just drive along the waterfront as the lights come on.

**Free to play · English and Hebrew · No account · Offline on Windows**

<div dir="rtl">
עיר חוף קטנה בקצב שלכם. אספו פירות, הכירו את פיפ ובנו לו קן. אפשר לצאת להפלגה, לפתוח עסק או פשוט להקשיב לגלים. בחרו ״חיים חופשיים״ כדי לשחק בלי רעב או שכר דירה.
</div>

## Make the quay your own

| | |
| --- | --- |
| ![The player on the South Quay boardwalk](docs/media/boardwalk.jpg) | ![A drive through town](docs/media/drive.jpg) |
| **Start close to home.** Meet four creatures, make boards, plant fruit and build at Sunyard. | **Take the long way.** Pick a car colour, try the timed circuit or help the neighbours. |
| ![Setting out on Echo Isle](docs/media/island.jpg) | ![The lighthouse and ferry pier in late afternoon](docs/media/coast.jpg) |
| **Follow the tide.** Repair the pier and look for the crystals that unlock new plans. | **Unwind.** Float lanterns, compose a pond melody or try a different choice in Parallel Lives. |

*The banner is generated promotional art. The gallery shows the actual game, including in-engine camera views.*

[Settings guide in English](docs/SETTINGS-EN.md) · [מדריך ההגדרות בעברית](docs/SETTINGS-HE.md)

## Your first few minutes

1. **Browser** · Open [the game](https://netanel1010.github.io/freedom-city/) and select Play. Click the game for mouse look. **Windows** · Get the Windows x64 ZIP from the [latest release](https://github.com/Netanel1010/freedom-city/releases/latest), extract the whole folder and run `Freedom City.exe`.
2. Walk straight ahead from the apartment. Pick up wood, stone and fruit, then offer Pip a berry. Check your bag. Make two boards, head to Sunyard and place a nest. **Z** returns the materials if you change your mind.
3. **Esc → Save game** gives you a manual slot. Choose **Continue** for the autosave or **Load game** to revisit a slot. Export a save before clearing browser data. Transfer files between editions using Export and Import.

This branch includes [First Steps in 0.5.0](CHANGELOG.md). The buttons always open the deployed site and latest stable Windows release. Their versions can differ from this branch.

| Action | Default controls |
| --- | --- |
| Move or steer · look · camera | WASD · mouse · C |
| Run · jump or handbrake · enter or leave car | Shift · Space · F |
| Interact or place · bag · craft and build | E · Tab · B |
| Rotate · cancel preview · undo | R · Esc · Z |
| Map · festival · Parallel Lives | M · J · P |
| Skip or replay first steps · settings | F1 · Esc |
| FPS · frame statistics | F3 · F4 |

**Play at your pace.** Free Life lets you switch off hunger, energy drain, rent and vehicle damage. Adjust text, camera assistance, mouse speed, motion, bindings and six sound levels in Settings. [More about the island and workshop](docs/ECHO.md)

<details>
<summary><strong>Platforms, graphics and performance</strong></summary>

- **Windows x64** with a Vulkan-capable GPU and driver for the default Forward+ build. The portable ZIP runs locally. Keyboard and mouse recommended.
- **Desktop browser** with WebGL 2, WebAssembly and hardware acceleration. Use an up-to-date Chrome, Edge or Firefox with pointer lock and gzip decoding. If you see a software rendering notice, check browser graphics acceleration. Offline reload and persistent saves depend on browser storage. Safari, touch-only play and physical gamepads have not been validated.
- **Slow computer?** Try Graphics → Potato, shadows off and a 30 FPS target in Adaptive mode. The frame limit is independent. Try 37.5% internal scale manually if necessary. Higher settings restore geometry, shadows and effects. Disable VSync and the frame limit for uncapped Windows testing.
- An older integrated GPU with 4 GB of system memory remains an unverified target. Run `Benchmark.cmd` in the extracted Windows folder to test your PC. [Measured results, hardware and benchmark instructions](docs/QA05.md)

</details>

<details>
<summary><strong>Development and next steps</strong></summary>

Open `game/project.godot` in Godot 4.7.2 Standard and run the main scene. The same GDScript drives the Windows and single-threaded Web builds. With matching templates and the development tools in place, follow the [build and test guide](docs/WEB.md#build-from-source). Pages follows main and Windows releases follow tags. No publishing is needed to play locally.

Next priorities are older integrated GPUs, guided play sessions with families, and better controller prompts. See [release history](CHANGELOG.md) and [contributing](CONTRIBUTING.md).

</details>

## Code and artwork

© 2026 Netanel1010. The original code is [GPL-3.0-only](LICENSE). Standalone artwork, branding and screenshots have [separate terms](docs/ASSET_LICENSES.md). Official packages include matching source, [Godot notices](licenses/GODOT_NOTICES.txt) and the [Heebo licence](game/ui/Heebo-OFL.txt).
