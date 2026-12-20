"""Shared loader: the locked pair generator as text, retargeted to a new character's outputs.
Edits are asserted so a change in the locked source fails loudly instead of drifting."""
from pathlib import Path

class Patch:
    def __init__(self, name):
        self.root = Path.cwd()
        self.src = (self.root / "blender/pair/build.py").read_text()
        self.swap("model=args[0]", f"model='{name}'")
        self.swap("args=sys.argv[sys.argv.index('--')+1:]", f"args=['{name}']+sys.argv[sys.argv.index('--')+1:]")
        self.swap("out/'game/assets/heroes'/f'{model}.glb'", "out/'game/assets/supporting'/f'{model}.glb'", 2)
        self.swap("out/'blender/pair'/f'{model}.blend'", "out/'blender/supporting'/f'{model}.blend'")
        self.swap("out/'docs/art/turns'/f'{model}_{tag}.png'", "out/'docs/art/supporting'/f'{model}_{tag}.png'")
        for d in ("game/assets/supporting", "blender/supporting", "docs/art/supporting"):
            (self.root / d).mkdir(parents=True, exist_ok=True)

    def swap(self, old, new, count=1):
        found = self.src.count(old)
        assert found == count, f"expected {count}x, found {found}: {old[:70]!r}"
        self.src = self.src.replace(old, new)

    def palette(self, colors):
        self.swap("mats={}\n", "colors.update(" + repr(colors) + ")\nmats={}\n")

    def before(self, anchor, code):
        self.swap(anchor, code + anchor)

    def run(self, label):
        exec(compile(self.src, label, "exec"), {"__name__": "__main__"})
