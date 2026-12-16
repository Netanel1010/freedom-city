# FREEDOM CITY • South Quay

**0.4.3 experimental · Echo Isle**
An offline single-player 3D life game in English and Hebrew. Meet Pip, build a home for a creature at Sunyard, bring a disused ferry back to life and find the signal across the bay. The neighbourhood also has work, a market, apartments, vehicles, festival challenges and Parallel Lives.

![The neighbourhood in the browser](docs/echo/pip.png)

## התחלה מהירה

ב־Windows מחלצים את חבילת Windows ומפעילים את Freedom City.exe. אפשר לשחק ללא חיבור לרשת. גרסת 0.4 שומרת בנפרד. בדפדפן פותחים את כתובת האתר אחרי פרסום ולוחצים על ״לשחק עכשיו״. לבדיקת האתר במחשב ראו [הוראות הפעלה ופרסום](docs/WEB.md).

לכו ישר מהדירה ואספו עצים, אבנים ופירות עם E. הציעו לפיפ פרי. פתחו סדנה עם B והכינו לוחות פעמיים. בחצר השמש בחרו קן, כוונו למשבצת פנויה והניחו אותו עם E. קחו את הרכב למזח הישן, תקנו את המעבורת וצאו לאי ההד. אם רוצים לשחק בקצב רגוע, בחרו ״חיים חופשיים״ בתפריט ההשהיה. אין חובה להשלים משימות.

## Play

* **Windows x64** — extract the entire Windows ZIP, then run `Freedom City.exe`. The game pack is embedded. The build is unsigned. Keep the notices with the game. Each player has their own local progress.
* **Web** — open the hosted site and press **Play now**. Click in the game to capture the mouse. No account or installer. Use a desktop keyboard and mouse. Opening HTML as a local file cannot load the game. The site package has no public address until you publish it.
* **Developers** — open `game/project.godot` with Godot 4.7.2 and press F5. See [building, hosting and testing](docs/WEB.md).

## First trip

1. Walk forward on the pavement. Pick up wood, stone and berries with E. Approach Pip by the crossing and offer a berry. Watch for the stone Pip gives you.
2. Open **B → Make 2 boards** twice. Follow the gold marker to Sunyard opposite your block. Stand inside the grass, look into the plot, choose **B → Build → Nest** and rotate with R. Place with E. A companion you have befriended can settle beside the nest.
3. Collect more wood for a berry patch. Water it or gather materials until the crop is ripe. Walk or drive to Echo pier. Fix the ferry using two boards and two stones. Interact again to cross.
4. Look for prisms beside the arch. Extra plans include a mist collector for the garden and an upgrade for the car. Return by the landing. Make a manual save or compare two paths with P.
5. For an open-ended visit choose **Free Life** from pause. Pick rules for hunger, energy, yield, challenge timing, weather, rent, day duration and collision damage. Use **B → Arts at the pier** for the older music and drawing activities.

## Controls

| Default | Action |
|---|---|
| WASD, mouse | Walk, steer and look around |
| Shift, Alt, Ctrl | Sprint, walk slowly, crouch |
| Space, F, L, C | Jump or handbrake, enter or leave car, headlights, camera |
| E, B | Interact or place, open field kit with stocks and plans |
| R, Z, Esc | Rotate preview, undo recent construction with refund, cancel or pause |
| Tab, M, J, P | Bag, map, festival, Parallel Lives |
| F3, F4 | Live FPS, two-second frame statistics |
| Escape, arrows, Enter | Pause, navigate and select. Use Settings to change keys and mouse sensitivity |

R and Z are fixed construction shortcuts. Avoid assigning them to other actions. Some browsers reserve keys. Use Settings → Graphics → Show FPS if F3 is intercepted. Fullscreen on Web is in the page header on the landing and pause screens.

## Save safety

Windows 0.4.3 shares `%APPDATA%\FreedomCity-04` with 0.4.0 through 0.4.2. Older 0.3 saves stay separate. Use **Esc → Save game → Export save** to write a new JSON and **Esc → Load game → Import save** to transfer a browser save into a free slot. Select the imported slot to play it. Web imports and exports the same JSON via pause. Never publish saves. There is no cloud sync. Let the game finish saving before closing the tab.

## Project guide

* [Automatic GitHub Pages deployment from main](docs/WEB.md#github-pages)
* [Automatic Windows releases from tags](docs/WEB.md#windows-releases)
* [Static hosting and build instructions](docs/WEB.md)
* [Architecture, graphics presets, limitations and roadmap](docs/ECHO.md)
* [Test results, hardware, performance and playtest checklist](docs/QA04.md)
* [Release notes](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Credits](docs/ASSET_LICENSES.md)

## Licence

אפשר להוריד ולשחק בחינם. הקוד זמין ברישיון GPLv3 בלבד. לאיורים, לסמל ולתמונות המשחק יש [תנאים נפרדים](docs/ASSET_LICENSES.md).

Copyright © 2026 Netanel1010. You may redistribute and modify the original program under the [GNU General Public License, version 3 only](LICENSE) (`GPL-3.0-only`). The program comes without warranty. This includes the code that generates graphics and audio. The [asset register](docs/ASSET_LICENSES.md) sets out the separate terms for standalone artwork and branding. See also the [Godot notices](licenses/GODOT_NOTICES.txt) and [Heebo licence](game/ui/Heebo-OFL.txt).

Find the matching project source in `Freedom-City-Source.zip` inside the Windows package or through **Controls → Source** on the Web landing screen.
