# Street pedestrians

Source: `blender/supporting/pedestrian.py -- <Variant> export front three side back face`.
GLBs are in `game/assets/supporting/`: PedCommuter, PedElder, PedJogger, PedStudent, PedKid.
They use the same 52-bone rig as Civilian.glb, so they can replace the recoloured Civilian crowd directly.

- Clips: Idle, Walk, Run, Talk, Phone, Wave, Cheer, Cower, Hit, Punch, Kick (Fly is shared and unused).
- **PedKid (about 1.15 m): kids can never be hurt or killed.**
  - The NPC code must make it immune to damage, knockback, ragdoll and death.
  - Its GLB has no Hit, Punch or Kick clips on purpose.
  - In danger it plays Cower or Run.
