# Westbrook combat pass

Branch `dev/combat-flow` builds on `dev/map-overhaul` at `de105ae`. It keeps the original rig files, movement inputs and save format. Claude's traversal changes were tested in a throwaway integration copy. They are not bundled into this branch.

## Try it at the courier encounter

| Action | How to play | What to watch for |
| --- | --- | --- |
| Pulse | Connect with a jab, cross or Comet. Press Blast during the cyan cue. | Both palms fire. The targeted drone takes two points and a nearby unobstructed drone can stagger. A whiff earns no bonus. |
| Counter | Guard just before the shot. Release Guard and press Strike within 0.88 game seconds of the reflection. | A charged right hand follows the reflected beam. The counter can finish a four-point drone. Holding guard early only blocks. |
| Comet | Start a fresh strike in flight or mid-jump. Face a drone within nine metres. | The hero closes the height gap and punches. A flying hero stays in flight. With combat targeting disabled, the attack has no automatic pull. Guard or dodge to cancel. |
| Launcher | Chain three strikes on the ground. | A finishing blow sends the disabled shell tumbling. Control stays live throughout the camera accent. |

Default keyboard controls are J for Strike, K for Blast and L for Guard. Gamepads use the west face button and right and left shoulders respectively. Touch uses the existing actions. The short follow-up prompt follows bindings. Turning effects off suppresses the new cuffs, contact flash, hit-stop and finishing camera accent.

## In-engine pose review

Left column shows Powered Human and right shows Armored Hero. The rows show Pulse, Counter, the dive and aerial impact. Captures use a separate review camera with HUD hidden. These are fixed-step stills from the running patrol scene. They do not measure frame rate or prove that the timing feels good on a physical controller.

![Both hero combat poses](contact.jpg)

The initial aerial test measured the hand joint 1.118 m and 0.821 m from the drone center at contact. Correcting the shoulder rotation for actual body pitch and changing the approach height brought those distances to 0.419 m and 0.273 m in the same setup. Combat still uses range, facing and line of sight. The measurements check animation alignment, not per-bone collision.

## Reproduce with Godot 4.7.2

Run from the repository root. Use an empty folder for optional native captures. No export is needed.

```sh
godot --headless --path game --import
godot --headless --path game --fixed-fps 60 --script ../tests/combat_flow.gd
godot --headless --path game --fixed-fps 60 -- --verify
godot --headless --path game --fixed-fps 60 -- --verify --touch --lite
export COMBAT_CAPTURE="$(mktemp -d)"
godot --path game --resolution 960x540 --audio-driver Dummy --fixed-fps 60 --script ../tests/combat_flow.gd
```

The test uses a fresh temporary profile. Its negative cases include a missed strike, a solid wall, early guard, an expired counter, a dash cancel, a guard cancel and manual targeting. The active combat test prints center distances even on intentional misses. The synthetic inputs do not certify physical devices.

## Executed checks

| Checkout | Suite | Passed | Failed |
| --- | --- | ---: | ---: |
| Combat branch | [Combat flow](flow.txt) | 40 | 0 |
| Combat branch | [Patrol](patrol.txt) | 225 | 0 |
| Combat branch | [Touch and lite](mobile.txt) | 228 | 0 |
| Local integration with Claude traversal at `2b28d6b` | [Patrol and traversal](leap.txt) | 233 | 0 |
| Same integration | [Map collision](leap-map.txt) | 72 | 0 |
| Same integration | [Combat flow](leap-combat.txt) | 40 | 0 |

The combined patrol run reported four WAV stream and playback objects at shutdown. The same type of intermittent warning appears in the [earlier map baseline](../city/control-audio.txt). The traversal suite tests climbing, mantling, wall-running and wall jumps. The rooftop leap change was present in the merge, but the suite has no dedicated assertion for that specific leap. No builds or physical-device tests were run.
