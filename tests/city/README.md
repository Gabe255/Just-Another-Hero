# New Haven visual review

[Compare Westbrook side by side](comparison.jpg) · [District gallery](districts.jpg) · [All 16 original renders](views/) · [Integration and reproduction](../../docs/MAP_HANDOFF.md)

**Left is the original map. Right is the rebuild.** Each row uses the same fixed camera and city time. The first Westbrook pass exposed a lost vertex alpha channel, dark shop displays and a roof cap hiding the deck. The revised kit uses UV finish codes, localized light pools and a recessed cap. A second review of the outer districts led to pitched Bayview roofs, a visible fountain surface and brighter Strip windows.

![Westbrook before and after](comparison.jpg)

## Same-camera rendering cost

Godot 4.7.2, native Compatibility, Mesa llvmpipe software rendering, 960 × 540 at 1.0 scale. Base commit `cd49630` and the revised project were run consecutively with the same [camera script](../map_review.gd). Five warmup frames, then an untimed PNG and 24 frame intervals per view. The table uses the upper middle sample for the median and nearest-rank p95. The fixed simulation delta does not set these measured wall times.

The patrol scene is active with game physics paused, hero and HUD hidden, and the resident visibility tier set from the camera. Draw calls and primitives are renderer counters across passes. They are not unique mesh counts. These short static samples measure rendering cost on this host. They cannot establish frame rate during gameplay or on a phone, tablet, browser or console.

| Westbrook | Median ms | p95 ms | Draw calls | Submitted primitives |
| --- | ---: | ---: | ---: | ---: |
| [avenue](views/avenue.png) | 585.22 → 481.18 | 655.02 → 551.99 | 2,075 → 1,283 | 1,124,234 → 662,916 |
| [market](views/market.png) | 534.17 → 425.22 | 726.84 → 480.10 | 1,463 → 822 | 1,189,954 → 647,992 |
| [coffee](views/coffee.png) | 507.37 → 477.17 | 976.20 → 508.97 | 1,134 → 848 | 1,047,036 → 668,912 |
| [roofs](views/roofs.png) | 464.87 → 508.20 | 502.26 → 689.79 | 1,699 → 937 | 920,536 → 513,522 |
| [alley](views/alley.png) | 430.20 → 402.51 | 453.95 → 494.03 | 2,396 → 1,064 | 1,064,270 → 581,948 |
| [crossing](views/crossing.png) | 494.82 → 409.60 | 571.91 → 515.29 | 1,927 → 861 | 1,076,706 → 476,072 |

[Original measurements](control.txt) · [Final measurements including the other districts](final.txt)

## Other districts

From top left, City Hall, The Strip, Iron Harbor, Bayview, Evergreen Park and the University quad. The [water tower](views/tower.png), [Mews passage](views/mews.png), [boardwalk](views/pier.png) and [evening skyline](views/skyline.png) have separate views.

![The six surrounding districts](districts.jpg)

## Regression evidence

[Kit contract](kit.txt) · [Traversal and collision](collision.txt) · [Standard](standard.txt) · [Simulated touch](touch.txt) · [Original touch shutdown log](control-audio.txt)

The resident checks cast three rays along each district route. The parkour checks feed actions to the real character controller. Device buttons and touch events in the game suite are synthetic. No browser build or physical-device test was performed.

The final runs passed 72 map checks, 225 standard checks and 228 simulated touch checks, each exiting with status zero. Both full game runs reported four live objects at shutdown. The verbose touch run identified two WAV streams and two playback objects. The original commit reproduced the same warning under the same touch test. This branch leaves audio unchanged.

Across the six paired views, mean draw calls fell 45.6% and mean submitted primitives fell 44.7%. The average of the six frame-time medians decreased 10.4%. The roof median rose 9.3%, and p95 increased on the roof and alley. Profile those from a moving camera on target hardware before increasing detail distances.

[Street gameplay](lite-touch.png) and [flight gameplay](lite-flight.png) are additional live captures using the existing street script on the native lite preset at 1152 × 648, with the touch HUD enabled.

```sh
export PATROL_CAPTURE="$(mktemp -d)"
godot --path game --resolution 1152x648 --rendering-method gl_compatibility --audio-driver Dummy \
  --fixed-fps 60 --script "$PWD/tests/street_capture.gd" -- --lite --touch
```
