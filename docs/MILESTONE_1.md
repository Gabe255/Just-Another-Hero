# Milestone 1: "Is it fun to be a hero?" (proposed)

Goal: the smallest complete slice that proves the core loop, built on placeholder art first,
then a style benchmark. This is a gameplay test, not a tech demo.

## M1a: Feel (placeholder capsules, grey-box block)
1. Godot project, input map, gamepad + keyboard, device prompts. **Test:** simulated input drives every action.
2. Hero controller: run, sprint, jump, vault, wall run, ledge grab, landing roll, flight, super-speed. Momentum kept between states.
3. Adaptive recovery + per-assist toggles. **Test:** scripted "missed jump" lands in ledge/flight, not a stall.
4. Third-person camera with collision.
5. Save/load (versioned, safe write).

## M1b: Fight
6. Light/heavy/air attacks, dodge, block/parry, one energy ability per origin, input buffer, hit-stop.
7. Two enemy types that coordinate (one melee, one ranged). One that can surrender.

## M1c: Style benchmark (needs director-approved concept art in `references/`)
8. Toon material, outlines, halftone shadows, impact frames, speed lines.
9. Benchmark scene: both heroes, one detailed street, one interior, a few NPCs, day/night, rain.
   **Director approves the look before any mass asset production.**

## M1d: Living block
10. One neighbourhood block, one enterable store, the apartment, Jordan.
11. Incident director with 2 incident types (one combat, one rescue), civilian reactions, phone report to police.
12. One other hero (e.g. Flashpoint) who sometimes arrives first.
13. One short story mission start to end.

## Open decisions (director)
- Target platforms: PC only first? Android handhelds (Odin 3 / Thor)? Web?
- Approved concept art for both suits and the protagonist (none in repo yet).
- Which origin is default for testing.
