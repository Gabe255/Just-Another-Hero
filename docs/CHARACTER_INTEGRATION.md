# Character integration (dev/claude-integration)

- **Crowd:** street pedestrians use `assets/street_npcs/Ped*.glb` (Commuter, Elder, Jogger, Student, Kid), plus some tinted Civilian rigs. Chosen per seed by `NPC.crowd_asset`.
- **Children:** `npc.child` is true for PedKid. Kids can never be hurt or targeted. Villain attacks only hit the hero, and nothing in the game damages civilians.
- **Robbers:** use the Robber Olive, Bomber and Track models. The robber carries a separate `Pistol.glb` on the `GunHand` bone, and a takedown knocks it to the pavement.
- **HeroLink:**
  - Flashpoint answers robberies: he blocks the escape and the player still makes the stop.
  - Partners that have a model (Daybreak, Flashpoint) appear at the scene with a Land animation.
- **Supervillains:**
  - Outside the regular rotation, from day 2: Nocturnal at night (hovers, violet bolts) and The Director by day.
  - Each hit makes them teleport. They attack only the hero. 5 or 7 hits wins; the fight fails after 150 s.
  - Wins are saved in `villains_beaten`.
- **Tests:** `--verify` and `--verify --touch` both pass with 0 failures, including new checks for kids, the pistol, Flashpoint and both villains.
