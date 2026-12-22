# Engineering Hall and interior dressing

The existing eight room IDs, exterior door points, item IDs, shopping logic and saves are unchanged. The new campus door is on the east face of Engineering at the end of the quad path. Walk west to the double doors, press Use, then go straight between the lockers and desks. Use by the board starts a short exchange with Bennett. The front door leads back outside.

The campus and shop scripts build on demand during Interiors.open(). The room owns every new prop, cutaway batch and collision shape. Closing the room unloads them. Shots use the native Compatibility renderer. In docs/screens/codex, 13 means 1 pm, 22 means 10 pm. Campus and lecture have only after shots because the hall and class did not previously exist.

| Room | Details | Existing Use interactions |
| --- | --- | --- |
| Parkside Market | Suspended herbs at Rosa's till, cooler awning, hanging fruit | Checkout, samples |
| Harbor Coffee | Roaster flues, copper pendants, new shelving, sound wave by the mic | Order, listen |
| Sunrise Corner Store | Hanging spice jars, bottle displays, striped canopy | Shop, pet the cat |
| Westbrook Apartments 4B | Acoustic panels, photos, herbs, gamepad and study notes | Fridge, TV, wardrobe, sleep and existing home activities |
| Pixel Palace | Ceiling track, prize rack behind Dot | Rocket Derby, claw |
| Loop St Pharmacy | Numberless pickup drawers, packets, files and pharmacy crosses | Shop, pulse check |
| 4th Precinct | Mail slots, clock, shift paperwork and desk lamps | Sergeant, case board, cell |
| Night Owl Books | Returns stacks, trailing plants, hanging reading lights | Shop, comics |

Run from the repository root with Godot 4.7.2 after importing the project.

```sh
godot --headless --path game --fixed-fps 60 --script ../tests/interiors.gd
godot --headless --path game --fixed-fps 60 --script ../tests/interiors.gd -- --lite
mkdir -p /tmp/places
CAPTURE=/tmp/places godot --path game --rendering-method gl_compatibility --resolution 960x540 --audio-driver Dummy --fixed-fps 60 --script ../tests/places_capture.gd -- campus rooms
```

The test checks the street prompt and exit in each location, lights at both hours, room cleanup, the physical walk to class and lecture dispatch. It does not exercise every optional activity, every camera angle or device performance.
