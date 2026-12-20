# Verified environment (cloud session, 2026-12-20)

Re-run anytime: `GODOT=/path/to/godot tools/verify_env/run.sh` (prints PASS/FAIL per check).

| Check | Result |
|---|---|
| Blender 4.0.2 (apt) headless Python scripts | PASS |
| Save `.blend` | PASS |
| Render PNG preview (Cycles, CPU) | PASS |
| Export GLB with mesh, material, 2-bone armature, skin, 1 action | PASS (re-import keeps bones + action) |
| Godot 4.3-stable loads that GLB at runtime (Skeleton3D, AnimationPlayer "Bend") | PASS |
| Godot renders frames under xvfb: Vulkan (Forward+) and OpenGL3 (Compatibility) | PASS, both on llvmpipe (software) |
| Push to GitHub | PASS (branch pushes from this session) |

## Setup the session needs (not persistent across fresh containers)
- `apt-get install -y blender python3-numpy mesa-vulkan-drivers libvulkan1 xvfb`
- Godot 4.3-stable Linux binary (official download).
- Cycles denoiser is not in this Blender build: scripts must set `scene.cycles.use_denoising = False`.
- EEVEE fails (no EGL): render previews with Cycles CPU.

## Limits (honest)
- No GPU. All rendering is software: fine for screenshots and correctness, useless for FPS numbers.
  **Performance targets (60/30 FPS) can only be measured on the director's real devices.**
- 4 CPU cores, 15 GB RAM. Detailed Cycles renders are slow; keep preview samples low.
- No physical controller here. Controller support is testable only via simulated input events;
  real Xbox/PlayStation/Odin/Thor behaviour must be confirmed by the director.
- No Godot export templates installed yet (needed for web/Android builds).
