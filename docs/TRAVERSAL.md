# Traversal contract (Claude, dev/claude-traversal)

What the hero's parkour expects from city geometry. Codex: keep these true when reworking the city.

- **Collision layer 1** on every walkable or climbable surface (walls, roofs, awnings, balconies, ledges). The hero raycasts layer 1 only.
- **Climbable wall**: any vertical face. Sprint into it (or hold jump against it) to climb; the climb ends with a mantle once the wall is clear 1.55 m **and** 2.6 m above the feet.
- **Overhangs** (awnings, balconies) up to ~1.7 m deep are handled: the climber swings out past the edge and mantles onto it. Deeper overhangs block climbing.
- **Wall run**: needs a wall within 1.5 m beside the hero while sprinting in the air. Long flat facades work best; gaps under 1 m are fine.
- **Roofs** need a flat collision top so landings register as floor (slopes over 45° count as walls).
- **Camera**: the camera spring arm only collides with layer 1. Trees, signs and props without collision let the camera pass through them; give large props layer-1 collision or keep them off sidewalks next to walls.
- **City edge**: on foot the hero is clamped to x -129..300, z -129..129 (`hero.gd`). Update it if the ground grows.

Tested by `verify.gd` → `traversal_checks()`: both heroes climb + mantle the nearest tall wall from spawn and wall-run + kick off it. The wall is found by raycast, so layout changes don't break the test unless no tall wall is within 45 m of spawn.
