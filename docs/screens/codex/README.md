# Places and wardrobe review

Godot 4.7.2, Linux, native Compatibility renderer, Mesa llvmpipe, 960 × 540. Each pair uses the same viewpoint. These are game renders from the private checkout. The shots compare the starting environment with the changes on `codex/places`.

![Jordan's five outfits](jordan-after.png)

| View | Original | Updated |
| --- | --- | --- |
| Jordan | [Before](jordan-before.png) | [After](jordan-after.png) |
| Powered lab | [Before](lab0-before.png) | [After](lab0-after.png) |
| Armored lab | [Before](lab1-before.png) | [After](lab1-after.png) |
| Engineering entrance | [Before](quad-before.png) | [After](quad-after.png) |
| Half court | [Before](court-before.png) | [After](court-after.png) |
| Westbrook | [Before](west-before.png) | [After](west-after.png) |
| Service lane | [Before](service-before.png) | [After](service-after.png) |
| Street level | [Before](street-before.png) | [After](street-after.png) |
| Roof gardens | [Before](roofs-before.png) | [After](roofs-after.png) |
| Central District | [Before](central-before.png) | [After](central-after.png) |
| The Strip | [Before](strip-before.png) | [After](strip-after.png) |
| Iron Harbor | [Before](harbor-before.png) | [After](harbor-after.png) |
| Evergreen Park | [Before](evergreen-before.png) | [After](evergreen-after.png) |
| Bayview | [Before](bay-before.png) | [After](bay-after.png) |

## Inside

[Room details and controls](../../CODEX_INTERIORS.md). The new hallway and classroom have no earlier interior.

| Place | Day before | Day after | Night before | Night after |
| --- | --- | --- | --- | --- |
| Campus | — | [View](campus13.png) | — | [View](campus22.png) |
| Lecture | — | [View](lecture13.png) | — | [View](lecture22.png) |
| Market | [View](market13-before.png) | [View](market13-after.png) | [View](market22-before.png) | [View](market22-after.png) |
| Coffee | [View](coffee13-before.png) | [View](coffee13-after.png) | [View](coffee22-before.png) | [View](coffee22-after.png) |
| Corner | [View](corner13-before.png) | [View](corner13-after.png) | [View](corner22-before.png) | [View](corner22-after.png) |
| Apartment | [View](apartment13-before.png) | [View](apartment13-after.png) | [View](apartment22-before.png) | [View](apartment22-after.png) |
| Arcade | [View](arcade13-before.png) | [View](arcade13-after.png) | [View](arcade22-before.png) | [View](arcade22-after.png) |
| Pharmacy | [View](pharmacy13-before.png) | [View](pharmacy13-after.png) | [View](pharmacy22-before.png) | [View](pharmacy22-after.png) |
| Books | [View](books13-before.png) | [View](books13-after.png) | [View](books22-before.png) | [View](books22-after.png) |
| Police | [View](police13-before.png) | [View](police13-after.png) | [View](police22-before.png) | [View](police22-after.png) |

## Integration

- Jordan still spawns in his original varsity jacket until Claude connects the calendar. Call `preload("res://jordan.gd").outfit(day)` where the named NPC's model is resolved. Day 1 is hoodie, then varsity, flannel, puffer and sweats. The import root script drops only the legacy headset on these five models. The existing roster's forced model selection takes precedence over a path passed into NPC.setup.
- The four new cuts use the original Jordan recipe in art/roster-claude at ca5f0e7. Run tools/jordan_wardrobe.py in a scratch copy of that branch as documented in the script. Rename each generated PedJordan.glb to its new basename before welding in a staging directory with tools/split_clothes.py. Carry over the new palette entries and preserve the checked-in import options.
- All 52 GLB joints and all 12 animation clips agree with the varsity source by name, hierarchy, channels and sample counts. The maximum measured difference in clip samples was below 0.0000004. The face importer appends four expression controls in mesh traversal order. Resolve them by name as avatar.gd does.
- Lab detail belongs to the cutscene set. The scanner and rotor are independent batches. Street additions use the existing MultiMesh cells, with smaller details skipped in lite mode. Exterior collision boxes cover freestanding solids. Decoration on walls and trim uses the supporting surface.
- No calendar wiring, changes to mission coordinates, new web build, hardware or Safari performance certification. Screen review covers the listed angles. Check camera clearance and frame times on target devices before release.

## Validation

Each pushed revision passed the three requested suites. The final run passed 428 verification, 86 collision and 117 city-life checks. An intermediate map run failed the dog-owner reaction once. The unchanged check passed on the final run. The original branch also emitted resource cleanup diagnostics and dummy-renderer null material messages at wardrobe preview time. These are still present.

The additional room and place tests passed in both standard and lite mode. Touch verification and combat flow passed during the map pass. Run these commands at the repository root after importing the project.

```sh
godot --headless --path game --fixed-fps 60 -- --verify
godot --headless --path game --fixed-fps 60 --script ../tests/map_collision.gd
godot --headless --path game --fixed-fps 60 --script ../tests/city_life.gd
godot --headless --path game --fixed-fps 60 --script ../tests/places.gd
godot --headless --path game --fixed-fps 60 --script ../tests/places.gd -- --lite
mkdir -p /tmp/places
CAPTURE=/tmp/places godot --path game --rendering-method gl_compatibility --resolution 960x540 --audio-driver Dummy --fixed-fps 60 --script ../tests/places_capture.gd -- lab campus rooms street blocks
CAPTURE=/tmp/places godot --path game --rendering-method gl_compatibility --resolution 960x540 --audio-driver Dummy --fixed-fps 60 --script ../tests/jordan_review.gd
```
