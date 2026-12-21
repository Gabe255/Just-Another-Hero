# New Haven environment handoff

`dev/map-overhaul` starts at Claude integration commit `cd49630`. Review the [Westbrook comparison](../tests/city/comparison.jpg), the [six surrounding districts](../tests/city/districts.jpg) and the [capture report](../tests/city/README.md). All views are from the game scene. The city still uses the original playable footprint.

## Navigation and collision

Godot coordinates below are in metres, Y up. No entrance, mission, resident route, traffic path, or original Westbrook building roof moved. No hero, movement, input, mission, interior, crowd or traffic simulation scripts need replacement. The map loads from the existing patrol scene.

| Place | What to test |
| --- | --- |
| Westbrook main avenue | Run north from Z 15 at X 0 across the low and high construction barriers. Original heights remain 0.8 and 1.28. |
| 25 Mews | Walk west at Z 25 from X −10.4 to −27 under the apartments. |
| East Cut | Walk east at Z −15 from X 10.4 to 27. Run up the neighboring wall at Z −17. |
| Service streets | The uninterrupted rear wall at X ±25.5 above the passage lintels supports side probes. Parking bays start beyond the alley. |
| Roof circuit | Original roofs, fire escape landings, crates, tower platforms and AC collision remain. The large double fan units at X ±18 add 1.16 m landing surfaces. |
| Central | Stepped or split tower crowns have box collision. Kestrel Tower retains its existing footprint and elevation. |
| Iron Harbor | Land at (125, 30.8, −12) on the gantry. The two crane decks and new warehouse clerestories have solid tops. |
| University | Land on the open south side of the clock gallery at (−82, 16, 60.4). The four clock faces follow the in-game time. Booth tables leave the cross paths free. |

The two cuts divide only the bottom 3.66 m of four building shells. Each leaves a 3.1 m opening, with narrower decorative trim. New handrails, balcony ornaments, foliage, signs, shop displays, sloping gables, wires and parked background cars are visual detail. Use the original marked parked vehicles for lifting. Decorative elements can intersect the player at close range. Distant office towers are scenery beyond the district boundaries. The kit adds no new enterable interiors or missions.

## Art and import

* [Borough.blend](../blender/environment/Borough.blend) contains 18 named, editable kit meshes with common origins. Isolate a single object in Blender's Outliner to work on it. Use Material Preview to see vertex color. Make a copy before regenerating the source, which replaces both generated files.
* [build_kit.py](../blender/environment/build_kit.py) authors the kit in metres with +Z forward and Y up, converting to Blender coordinates when writing vertices. Each module contains closed mesh islands. It checks manifold edges and recalculates normals before export. The GLB uses one material and uncompressed geometry. Optional Draco is unavailable on the test host.
* [borough.gd](../game/borough.gd) shares imported meshes between mobile vehicles and static MultiMesh cells. GLB names, local pivots and UV.x are part of the interface. The four finish codes are 0.25 for lamps, 0.5 for body paint, 0.75 for glass, and 1 for opaque enamel. Keep these values if re-exporting. Import settings generate mesh LODs and shadow meshes. Vertex alpha alone was lost on opaque GLB export during visual review.
* [westbrook.gd](../game/westbrook.gd) batches storefronts, lighted windows and details. [districts.gd](../game/districts.gd) places the other six neighborhoods. Large forms stay visible. Small decoration uses 48 or 85 m range bands per cell. Kit objects use their own ranges. The existing lite preset skips lamp pools and dynamic shadows and caps near-detail ranges after the global size-based pass. The clock only drives material and light changes at dusk and dawn, plus campus hand rotation.
* [block.gd](../game/block.gd) wires up the shells and the time of day. Vehicle pivots remain at Y 0.53. Keep the single imported car mesh as their child. External systems can carry, rotate and reparent these pivots.

## Reproduce

Run from the repository root. The first command regenerates the assets and is optional. Blender 4.3.2 and Godot 4.7.2 were used.

```sh
blender -b -t 2 --python-exit-code 1 -P blender/environment/build_kit.py
python3 tests/borough_kit.py
godot --headless --path game --import
godot --headless --path game --fixed-fps 60 --script ../tests/map_collision.gd
godot --headless --path game --fixed-fps 60 -- --verify
godot --headless --path game --fixed-fps 60 -- --verify --touch
```

On a machine with a graphics display, capture PNGs and print per-view wall times using the following command. Pass individual shot names in place of `--all` to select views. Use `--lite` after the separator for the native lite preset. Leave out `--perf` for quick visual checks.

```sh
export MAP_CAPTURE="$(mktemp -d)"
godot --path game --rendering-method gl_compatibility --audio-driver Dummy \
  --resolution 960x540 --fixed-fps 60 --script "$PWD/tests/map_review.gd" -- --all --perf
```
