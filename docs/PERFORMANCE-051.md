# Freedom City 0.5.1 performance validation

## Dell baseline supplied by the player

Dell Inspiron 15 3521, Core i3-3217U, Intel HD Graphics 4000, 4 GB DDR3, Windows. The 0.5.0 Potato tours at 1280×720 completed all actions. They averaged 11.46 FPS on the regular Windows path and 12.12 FPS in Compatibility through ANGLE/Direct3D 11. These are arithmetic means of eight per-scene results. The Compatibility build stop averaged 10.31 FPS, reported 549.55 draw calls, 72.27 ms CPU render time, 33.09 ms physics process time and a 4.16 FPS 1% low. At that frame count the 1% low represents one frame. Both Dell reports contained invalid GPU timestamps.

The CPU renderer timings and higher overhead in the densely populated stops make submission and scene churn worth targeting first. Aggregate timing counters can overlap and may include waiting. The old data cannot isolate GPU utilization, CPU contention, memory bandwidth, or paging.

## Controlled local comparisons

Windows, Godot 4.7.2, Core i5-12600K and RTX 4070. Compatibility used desktop OpenGL at 1280×720, Potato, scale 50%, no VSync or frame cap. The Vulkan runs used High and 2560×1440. The shipped 0.5.0 binary was the control. The native comparisons used the local candidate through the Godot executable and the same tour. Each entry is one short run. Clocks, scheduling and shader state can vary, and local packaging overlapped part of the High candidate run. FPS values are engine frame rates.

| Stage | Startup nodes | Draws/frame (8-stop mean) | Walk draws | Build draws | Mean FPS | Mean p95 frame ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Compatibility 0.5.0 | 4,155 | 350.12 | 458.60 | 548.20 | 435.16 | 3.27 |
| Rigid scenery, pickups, critters and player/owned-car joints batched | 3,354 | 215.04 | 273.48 | 306.63 | 533.37 | 3.09 |
| Final candidate, including nearby NPC and traffic batching and construction reuse | 2,805 | 196.08 | 245.68 | 268.10 | 536.62 | 2.93 |
| Vulkan High 0.5.0 | 3,712 | 646.88 | 727.58 | 1,088.35 | 384.29 | 3.66 |
| Vulkan High candidate | 2,377 | 419.96 | 461.88 | 686.28 | 388.09 | 3.90 |

All five tours passed action checks and reported 229 collision shapes at start. Mean Compatibility renderer CPU time moved from 1.03 ms to 0.80 ms. Mean per-scene 1% low changed from 212.16 to 201.05 FPS. High's 1% low changed from 183.26 to 166.38 FPS. Fewer submissions are repeatable at comparable viewpoints. Neither run establishes a frame-pacing improvement at High. Mean renderer allocations in Compatibility rose from 53.4 to 57.9 MB after batching. Baked meshes store transformed vertices and indices. These counters do not show total process RAM. Peak RAM on the Dell remains unmeasured.

Profiler stages did not change the quality preset, scale, camera or test route. The final pass retains existing spatial MultiMeshes and exact source geometry in new batches. AABB frustum culling uses 24 m regions for selected rigid outdoor props and individual bounds for interactive props and joints. Colour and emission handling are separate. A single large world mesh would reduce granularity. The existing distant proxies keep traffic and NPC routes live and now use an inner and outer distance threshold. Geometry reduction, more aggressive draw distance, collision unloading, general occlusion culling and asynchronous chunk streaming were deferred. The measured gain came from submission and lifecycle changes, and a streaming or occlusion rewrite would need its own measured cost and transition/collision validation. No new view-distance cut was introduced.

## Construction isolation

A headless profiling script populated 32 plots, changed one existing plot per edit for 31 edits and timed the artwork/collision synchronization. File I/O and rendering were excluded. Identical test data were used on an archived 0.5.0 checkout and the candidate.

| Metric | 0.5.0 | Candidate |
| --- | ---: | ---: |
| Median sync time | 3.714 ms | 0.269 ms |
| p95 sync time | 5.600 ms | 0.432 ms |
| Edits preserving the untouched model and collision body | 0 of 31 | 31 of 31 |
| Remaining static bodies in the adventure art subtree | 54 | 54 |

Both standalone profiling runs emitted the same object cleanup warning during teardown. The packaged Windows tests passed all six suites with 219 assertions. The graphical welcome suite passed 32 checks. The local visual comparison caught a colour conversion difference in the first batch implementation. The corrected front capture matched the earlier outfit and skin colours visually. Full play sessions on the Dell and extended transition/stutter checks are pending.

## Distribution checks

The exported Windows executable completed the tour on ANGLE/Direct3D 11 with the local RTX 4070. It reported `opengl3_angle`, eight null GPU times, zero GPU timing samples and 268.16 draws per frame in construction. Its 105.11 FPS mean is a local diagnostic. There is no matching 0.5.0 RTX ANGLE run in this report.

The exported Web package completed the same tour in local Chrome 158 and exported JSON matching the report in memory. At 1280×720 in Potato, the 0.5.1 run averaged 108.16 FPS and 195.97 draws. The historical 0.5.0 Chrome run averaged 47.35 FPS and 349.65 draws. The old test session was separate and Chrome exposes a generic WebGL device. Use the 547 to 268 change in construction draw calls as the direct workload comparison. Both reported 83,689,472 bytes of Wasm heap capacity. Chrome's renderer and launch time still need verification on the Dell. Windows, Web and source ZIPs were checked against SHA-256 and their notices were verified. The local packages are separate from the published version.

## Retest on the Dell

Extract the new 0.5.1 Windows ZIP to a separate folder. From Git Bash in that folder run the same arguments as the 0.5.0 Compatibility test.

```bash
./"Freedom City.exe" --rendering-method gl_compatibility --resolution 1280x720 --disable-vsync -- --qa --tour --potato
```

Attach the newest JSON in `%APPDATA%\FreedomCity-04\benchmarks`. A run of `Benchmark.cmd` measures the regular renderer as before. The benchmark still measures walking, gathering, Pip, construction, driving, park, rain and island in the same order. Format 2 adds renderer and driver names, valid GPU sample counts and maximum synchronous interaction time where an action is scripted. Compatibility GPU timestamps are reported as unavailable. On supported paths only finite, plausible positive timestamp deltas contribute to the mean. The user-supplied baseline and these local tests do not establish 30 or 60 FPS on the Dell.
