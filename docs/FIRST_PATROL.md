# First patrol • pre-production handoff

At main 7e55a67 the README, PROJECT_VISION and ignore rules were the entire project. Preserve them. Master specification v1 supplies Jordan, the two origin paths and the thirteen-chapter outline as working direction. City names and launch hardware remain provisional. No gameplay or main scene ships in this foundation.

## Proposed playable milestone • Closing Time

A self-contained 8–12 minute patrol in one University District block. This is a proposed side story outside the origin introductions. No story chapter depends on it.

1. Start at home as the student. Jordan is planning dinner when CityWatch flags a store disturbance. “If you’re going out anyway, we’re out of milk.” Choose either origin, change privately and leave through the rooftop. Save the departure state.
2. Reach the open shop by sprinting over a barrier, swinging across the street or flying. Preserve velocity through a missed ledge. Pedestrians react and traffic stops near the scene. The clerk identifies a trapped courier and two thieves with malfunctioning drones.
3. Rescue the courier or interrupt the drones first. A shield protects bystanders. A timed parry opens a close attack and an aerial blast interrupts a second drone. Echo arrives on a timer and holds one exit. Reporting on the phone dispatches simulated responders. If the player leaves, Echo resolves the incident with different credit.
4. Return to the clerk, receive the appropriate news post and go home. Jordan has already ordered groceries. Resume after saving without duplicating rewards. Free roam continues with an independently spawned rescue or theft at another location.

## Build sequence and ownership

- First implement one CharacterBody3D with a SpringArm3D camera and input actions shared across devices. Input feeds timestamped commands to one physics tick. Movement owns velocity, combat requests impulses and AnimationTree follows resolved state. Origin resources select tether or grapple, effects, audio and animations. Keep all eleven assists from spec §11 independent. Test a missed jump into flight before adding tricks.
- Add buffered light, heavy, dodge, guard, parry and blast with explicit cancel windows. Test two coordinated enemies and one protectable civilian before building the block. No grind or traversal meter.
- Review original silhouettes, materials and animation on both heroes against approved sheets. Use isolated Blender masters, GLB exports and the Godot benchmark street. Compare day, night and rain inside and out. Obtain director review before scaling production.
- Build the apartment, store and street as adjacent scenes. Keep persistent IDs outside loaded scenes. An incident service owns reported, active, assisted and resolved transitions. NPCs, dispatch, Echo, news and reputation subscribe to the same incident ID. Award credit once. Test two simultaneous events and unloading a scene.
- Save versioned profile, origin, names, settings, incident IDs and mission state to user:// via a temporary file. Validate before replacement, retain backup and refuse unknown versions without overwriting. Exercise interruption and recovery.
- Wire the mission and repeat it with both origins. Defer city scale until streaming and frame-time evidence exists. Compatibility is a starting configuration only. Compare Mobile and Forward+ on chosen targets. iPad access for review does not decide platform support.

## Test assignments and exit evidence

| Role | Required evidence before acceptance |
| --- | --- |
| Combat Tester | Capture input and hit timestamps for parry, dodge cancel, aerial interrupt and a failed guard. Include feedback on feel. |
| Movement Tester | Record both routes, failed ledge, recovery and assists off with speed traces. |
| World Explorer | Trace shop entry, bystander evacuation, dispatch and offscreen resolution. |
| Story Reviewer | Compare both dialogue paths, player names and Jordan’s callback after reload. |
| Visual Reviewer | Compare turns, wing clearance, daylight, night, rain and interior captures against references. |
| Bug Hunter | Run both origins without mouse, including phone, text entry, remapping, disconnect, resume and corrupt saves. Record hardware, renderer, resolution and median/p95 frame times over repeated routes. |

Require keyboard and physical Xbox, PlayStation and standard pad runs. Record unavailable devices as untested. Target 16.7 ms or fallback 33.3 ms per frame. No city expansion until director playtest and evidence review. Log branch, SHA, reproduction steps, expected and observed result, links and remaining risks for each handoff.

## Foundation verification

Run `sh tools/check.sh` on Linux from the repository root. Blender 4.3.2 generated a disposable weighted block, rendered a 256-square PNG, reopened the blend and exported an uncompressed GLB. Godot 4.7.2 measured 0.588 radians of bone rotation after half a second. Draco unavailable. No connected controller. This verifies the asset path only.
