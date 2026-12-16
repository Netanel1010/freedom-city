# Echo Isle • project notes

## Architecture

Godot 4.5.1 and GDScript run both builds. game/main.gd initializes the world, switches between menus and physical play, handles inputs and dispatches updates. Actors are in actors, static geometry, weather and lighting in city. The physics step integrates movement and steering. A camera sphere cast shortens follow distance near geometry. Island limits have a separate physics bit so they block walking while the camera can pull back over the sea.

* core/life.gd owns each life. core/storage.gd validates a v3 payload and SHA-256 envelope, migrates earlier versions, checks the temporary write, backs up valid prior data and attempts recovery. The checksum detects damage, not malicious changes. Device preferences live separately in core/controls.gd.
* quay/data.gd defines resources, friends, grid limits, plan costs and saved fields. adventure.gd handles collection, crafting, spending, placement, ferry access, plot growth and recovery. art.gd batches static meshes, tracks plants, animates creatures and shows feedback. Extend a plan in data, update bounds and unlocks, implement its model and collision, then test placement, save, removal and refund.
* ui/hud.gd draws menus and navigation. quay/menus.gd contains the field kit and rules. quay/monitor.gd reports two-second frame windows. The 1% low uses the reciprocal of the mean duration of the slowest 1% of sampled process frames. It is an in-game estimate.
* festival and dusk retain sports, tasks, music and art. sound/score.gd synthesizes music and effects. core/web_port.gd bridges page controls, download, import and read-only test telemetry. web is the site shell. tools contains the packager, local server and browser tests.
* QA scripts use the actual game systems. Native fixtures also reposition actors to test individual interactions. The browser walk uses keyboard and pointer input.

## Graphics and accessibility

| Mode | Scale on selection | Main changes |
|---|---|---|
| Potato | 50% | 110 m view, simpler water, reduced rain, minimal motion, shadows off |
| Very low | 67% | 164 m view with similar reductions |
| Low | 85% | Long view, reduced rain and water, shadows off |
| Medium | 100% | Full water, lamps and short shadows |
| High | 100% | 2× MSAA, medium shadows and native SSAO |
| Ultra | 100% | 4× MSAA, longer shadows and native SSAO |

Native defaults to High with VSync. Web uses a conservative GPU-name check and starts at Medium with 85% scale or Low with 70%, with shadows off until changed. A saved choice overrides first-run defaults. Web uses a smaller shadow map and omits native SSAO and FXAA. Resolution scale, shadows, reduced motion, frame limit and FPS display can be adjusted separately. Frame choices include unlimited, 30, 60, 75, 90, 120, 144, 165, 170, 180, 240 and 360. Browser compositor, refresh rate, power policy and tab visibility affect effective FPS. Use fullscreen from the site header for Web. Motion effects off reduces resource animation, particles and speed-based camera changes. Music, ambience and effects have independent controls.

## Scope and next steps

The first route connects the apartment block, 24 resource locations, Pip and three related creature variants, seven plans, one 8×7 building plot, a repair objective and a small island. A ferry transition moves the player between landings. Plant growth advances by watering or other actions. The mist collector helps crops. Creatures approach, react to fruit and give a stone. Pip can move to a nest. These are early systems. The cabin is exterior scenery. Other limitations include grid construction, short scripted reactions, limited automation, a single district and no multiplayer. The arts mode remains optional. Enjoyment and the 10–15 minute pacing target need independent human testing.

First priorities are a weaker integrated GPU test, Safari testing, embedded storage checks and profiling the busy yard. Next add alternate construction sites, interior interactions, companion tasks and another restoration chain. Preserve a stable save migration at each step. Defer larger districts and complex automation until they fit the frame and memory budgets.
