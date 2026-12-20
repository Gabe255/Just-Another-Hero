# District NPC expansion

The original 18 Westbrook residents retain their existing schedules and crowd indices. Twelve additional named residents now have authored walking corridors across Central District, The Strip, Iron Harbor, Bayview, Evergreen Park and University District. They reuse the existing NPC state machine, distance tiers, hero reactions, separate identity recognition and persistent memory. Each district has civilian conversation lines; residents pause at route endpoints and wait longer at night.

Outer residents do not use Westbrook-specific crosswalks, doors or vehicle yielding. Their routes are authored from the existing district geometry, not generated from a navigation mesh. No changes to character assets, save format or protagonist models. This is the first outer-district population pass, not full city-wide traffic or interior scheduling. Full render/physics verification and performance profiling remain required; the environment has no Godot executable.

Regression assertions cover all six districts, local endpoints, resident count, memory and assigned paths. Run the existing Godot verifier before merging.
