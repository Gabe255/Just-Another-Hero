"""Finds backpack, hood, drawstrings and torn knees of the street models, then welds each body into ONE surface (25 pieces used to
cost 75 draws a person). UV.x says which garment a vertex belongs to; the colours live in game/assets/street_npcs/people.gd.
Run: python3 tools/split_clothes.py   (edits game/assets/street_npcs/Ped*.glb and Robber*.glb in place; welded files are skipped)"""
import glob, json, struct
import numpy as np
T = {5121: "u1", 5123: "<u2", 5125: "<u4", 5126: "<f4"}
N = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}

def read(j, b, i):
    a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]
    assert not v.get("byteStride")
    t = np.dtype(T[a["componentType"]])
    return np.frombuffer(b, t, a["count"] * N[a["type"]], v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, N[a["type"]]).copy()

def pieces(pos, tri):
    seen = {}; ids = np.array([seen.setdefault(tuple(p), len(seen)) for p in np.round(pos, 4)])
    up = list(range(len(seen)))
    def top(x):
        while up[x] != x: up[x] = up[up[x]]; x = up[x]
        return x
    for a, b, c in ids[tri]:
        r = top(a); up[top(b)] = r; up[top(c)] = r
    return np.array([top(x) for x in ids[tri[:, 0]]])

def garment(name, lo, hi):
    narrow = hi[0] - lo[0] < .1
    if name in ("Navy_Fabric", "Denim_Fabric") and ((narrow and hi[2] > .13) or (lo[2] < -.2 and hi[2] < -.05)): return "Pack_Fabric"
    if name == "Gun_Metal" and lo[1] > 1.25: return "Pack_Fabric"
    if name == "Navy_Fabric" and hi[1] > 1.55 and lo[2] < -.15 and hi[0] - lo[0] > .2: return "Hood_Fabric"
    if name == "Dark_Suit" and hi[1] < .7: return "Rip_Fabric"
    if name == "Silver_Metal" and hi[1] > 1.45 and narrow: return "String_Fabric"

def weld(j, b):
    """One primitive, only the vertices it uses, and a fresh buffer."""
    keep = {}; out = {k: [] for k in ("POSITION", "NORMAL", "TEXCOORD_0", "JOINTS_0", "WEIGHTS_0")}; idx = []; base = 0; table = []
    for m in j["meshes"]:
        for p in m["primitives"]:
            mat = j["materials"][p["material"]]; name = mat["name"]
            c = [v * 12.92 if v < .0031308 else 1.055 * v ** (1 / 2.4) - .055 for v in mat["pbrMetallicRoughness"].get("baseColorFactor", [1, 1, 1])[:3]]
            kind = .6 if name.endswith("_Metal") else 1.0 if name.endswith(("_Fabric", "_Suit")) else .8
            row = [name, "".join("%02x" % round(v * 255) for v in c), kind]
            if row not in table: table.append(row)
            tri = read(j, b, p["indices"]).ravel(); used, tri = np.unique(tri, return_inverse=True)
            for k in out:
                a = read(j, b, p["attributes"][k])[used] if k != "TEXCOORD_0" else np.tile([(table.index(row) + .5) / 32, .5], (len(used), 1))
                out[k].append(a.astype("<u2" if k == "JOINTS_0" else "<f4"))
            idx.append(tri + base); base += len(used)
    assert len(table) <= 32
    nb = bytearray(); views = []; accs = []
    def add(a, kind, target=None):
        while len(nb) % 4: nb.append(0)
        views.append({"buffer": 0, "byteOffset": len(nb), "byteLength": a.nbytes, **({"target": target} if target else {})}); nb.extend(a.tobytes())
        code = {"<u2": 5123, "<u4": 5125, "<f4": 5126, "|u1": 5121}[a.dtype.str]
        accs.append({"bufferView": len(views) - 1, "componentType": code, "count": len(a), "type": kind, **({"min": a.min(0).tolist(), "max": a.max(0).tolist()} if kind in ("VEC3", "SCALAR") and a.dtype.str == "<f4" else {})})
        return len(accs) - 1
    kinds = {"POSITION": "VEC3", "NORMAL": "VEC3", "TEXCOORD_0": "VEC2", "JOINTS_0": "VEC4", "WEIGHTS_0": "VEC4"}
    attrs = {k: add(np.concatenate(v), kinds[k], 34962) for k, v in out.items()}
    flat = np.concatenate(idx); prim = {"attributes": attrs, "indices": add(flat.astype("<u2" if base < 65536 else "<u4"), "SCALAR", 34963), "material": 0}
    def move(i): # animation keys and bind matrices are carried over byte for byte
        if i not in keep:
            a = j["accessors"][i]; v = j["bufferViews"][a["bufferView"]]; o = v.get("byteOffset", 0) + a.get("byteOffset", 0)
            size = a["count"] * {"SCALAR": 1, "VEC3": 3, "VEC4": 4, "MAT4": 16}[a["type"]] * np.dtype(T[a["componentType"]]).itemsize
            while len(nb) % 4: nb.append(0)
            views.append({"buffer": 0, "byteOffset": len(nb), "byteLength": size}); nb.extend(b[o:o + size])
            accs.append({**{k: x for k, x in a.items() if k != "byteOffset"}, "bufferView": len(views) - 1}); keep[i] = len(accs) - 1
        return keep[i]
    for sk in j.get("skins", []): sk["inverseBindMatrices"] = move(sk["inverseBindMatrices"])
    for an in j.get("animations", []):
        for sm in an["samplers"]: sm["input"] = move(sm["input"]); sm["output"] = move(sm["output"])
    j["meshes"] = [{"name": j["meshes"][0].get("name", "Body"), "primitives": [prim]}]; j["materials"] = [{"name": "Welded_NoInk", "pbrMetallicRoughness": {"metallicFactor": 0}}]
    j["bufferViews"] = views; j["accessors"] = accs
    return nb, table

# Tailored bodies (blender/supporting/outfits.py, robber_heavy.py) have no backpack or hood to look for.
OLD = ("PedCommuter", "PedElder", "PedJogger", "PedKid", "PedStudent", "RobberBomber", "RobberOlive", "RobberTrack")
TABLE = "game/assets/street_npcs/people.gd"
people = {}
for line in open(TABLE).read().splitlines(): # people welded on an earlier run keep their row
    if line.startswith(' "'): people[line.split('"')[1]] = json.loads(line.split(":", 1)[1].rstrip(",}"))
for f in sorted(glob.glob("game/assets/street_npcs/Ped*.glb") + glob.glob("game/assets/street_npcs/Robber*.glb")):
    d = open(f, "rb").read()
    n = struct.unpack("<I", d[12:16])[0]
    j = json.loads(d[20:20 + n]); b = bytearray(d[28 + n:])
    names = [m["name"] for m in j["materials"]]
    if names == ["Welded_NoInk"]: print(f, "already welded"); continue
    assert f.split("/")[-1][:-4] not in OLD or "Pack_Fabric" in names or len(j["meshes"]) == 1
    skin = [p for m in j["meshes"] for p in m["primitives"] if names[p["material"]] == "Skin_Skin"]
    k = 1.82 / max(read(j, b, p["attributes"]["POSITION"])[:, 1].max() for p in skin)
    got = {}
    for m in j["meshes"] if "Pack_Fabric" not in names else []:
        for p in list(m["primitives"]):
            name = names[p["material"]]
            pos = read(j, b, p["attributes"]["POSITION"]); raw = read(j, b, p["indices"]); tri = raw.reshape(-1, 3)
            part = pieces(pos, tri); keep = np.ones(len(tri), bool); out = {}
            for c in np.unique(part):
                q = pos[tri[part == c].ravel()] * k
                g = garment(name, q.min(0), q.max(0))
                if g and f.split("/")[-1][:-4] in OLD: out.setdefault(g, []).append(part == c); keep &= part != c
            def put(faces):
                while len(b) % 4: b.append(0)
                data = tri[faces].astype(raw.dtype).tobytes()
                j["bufferViews"].append({"buffer": 0, "byteOffset": len(b), "byteLength": len(data), "target": 34963}); b.extend(data)
                j["accessors"].append({"bufferView": len(j["bufferViews"]) - 1, "componentType": j["accessors"][p["indices"]]["componentType"], "count": int(faces.sum()) * 3, "type": "SCALAR"})
                return len(j["accessors"]) - 1
            for g, masks in out.items():
                j["materials"].append({**j["materials"][p["material"]], "name": g})
                m["primitives"].append({**p, "material": len(j["materials"]) - 1, "indices": put(np.any(masks, 0))})
                got[g] = got.get(g, 0) + len(masks)
            if out:
                if keep.any(): p["indices"] = put(keep)
                else: m["primitives"].remove(p)
    b, people[f.split("/")[-1][:-4]] = weld(j, b)
    while len(b) % 4: b.append(0)
    j["buffers"][0]["byteLength"] = len(b)
    s = json.dumps(j, separators=(",", ":")).encode(); s += b" " * (-len(s) % 4)
    open(f, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(s) + len(b)) + struct.pack("<I4s", len(s), b"JSON") + s + struct.pack("<I4s", len(b), b"BIN\0") + b)
    print(f.split("/")[-1], round(k, 3), got)

rows = ",\n".join(' "%s":%s' % (k, json.dumps(v, separators=(",", ":"))) for k, v in people.items())
open(TABLE, "w").write("extends RefCounted\n# Written by tools/split_clothes.py: garment, colour, finish (.6 metal, .8 skin and paint, 1 cloth), in palette order.\nconst TABLE={\n" + rows + "}\n")
