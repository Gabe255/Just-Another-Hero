"""Verify the Blender static kit contract with only Python's standard library."""
import json
import math
from pathlib import Path
import struct

PATH = Path(__file__).resolve().parents[1] / "game/assets/city/Borough.glb"
EXPECTED = set("Cab Wagon Tank Chiller Vent Bench Bin Barrier Linden Palm Cup "
               "Bakery Vinyl Grocer Diner Books Arcade Gear".split())


def verify(path):
    blob = path.read_bytes()
    magic, version, size, count, fmt = struct.unpack_from("<4sIII4s", blob)
    assert (magic, version, size, fmt) == (b"glTF", 2, len(blob), b"JSON")
    model = json.loads(blob[20:20+count])
    length, header = struct.unpack_from("<I4s", blob, 20+count)
    assert header == b"BIN\0" and len(blob) == 28+count+length
    data = memoryview(blob)[28+count:]

    def read(index):
        acc = model["accessors"][index]
        view = model["bufferViews"][acc["bufferView"]]
        start = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
        components = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}
        fmt = "<" + components[acc["type"]] * {5126: "f", 5123: "H", 5125: "I"}[acc["componentType"]]
        stride = view.get("byteStride", struct.calcsize(fmt))
        return [struct.unpack_from(fmt, data, start + i*stride) for i in range(acc["count"])]

    names = [node["name"] for node in model["nodes"] if "mesh" in node]
    assert set(names) == EXPECTED and len(names) == len(EXPECTED)
    assert len(model["materials"]) == 1 and len(model["meshes"]) == len(EXPECTED)
    total = 0
    for mesh in model["meshes"]:
        name = mesh["name"]
        primitive, = mesh["primitives"]
        attrs = primitive["attributes"]
        verts, normals, uv, colors = [read(attrs[key]) for key in
                                      ("POSITION", "NORMAL", "TEXCOORD_0", "COLOR_0")]
        assert len(verts) == len(normals) == len(uv) == len(colors) > 0
        assert all(math.isfinite(v) for row in verts + normals + colors for v in row)
        assert all(.98 < math.hypot(*n) < 1.02 for n in normals)
        classes = {pair[0] for pair in uv}
        assert classes <= {.25, .5, .75, 1.} and 1. in classes, name
        if name in ("Cab", "Wagon"):
            assert classes == {.25, .5, .75, 1.}, name
            assert abs(min(v[1] for v in verts)) < .01
        indices = [v[0] for v in read(primitive["indices"])]
        assert primitive.get("mode", 4) == 4 and len(indices) % 3 == 0
        assert max(indices) < len(verts)
        for i in range(0, len(indices), 3):
            triangle = indices[i:i+3]
            assert len({uv[j][0] for j in triangle}) == 1, name
        total += len(indices)//3
        print(f"PASS {name}  {len(indices)//3} triangles")
    print(f"{len(names)} modules, {total} source triangles, one material")


if __name__ == "__main__":
    verify(PATH)
