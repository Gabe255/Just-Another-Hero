# Robber pistol

- Prop: `game/assets/supporting/Pistol.glb` (source `blender/supporting/pistol.py`). Separate mesh, not skinned.
- Robbers (Olive, Bomber, Track) carry two attach bones:
  - `GunHand`: in the right fist.
  - `GunHolster`: right-hip holster.
- In Godot, put the pistol under a `BoneAttachment3D` on either bone, with an identity transform. It is already aligned.
- Clips:
  - `Draw` (16 frames): move the prop from GunHolster to GunHand at frame 7.
  - `Holster` (16 frames): move it from GunHand to GunHolster at frame 10.
  - `GunIdle`, `Aim`, `Shoot`: gun stays in hand.
  - `Surrender`: drop or hide the gun.
