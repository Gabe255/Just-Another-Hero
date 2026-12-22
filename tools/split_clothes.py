"""Gives backpack, hood, drawstrings and torn knees of the street models their own surfaces, so npc.gd can take them off.
Run: python3 tools/split_clothes.py   (edits game/assets/street_npcs/Ped*.glb and Robber*.glb in place, safe to run twice)"""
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

for f in sorted(glob.glob("game/assets/street_npcs/Ped*.glb") + glob.glob("game/assets/street_npcs/Robber*.glb")):
    d = open(f, "rb").read()
    n = struct.unpack("<I", d[12:16])[0]
    j = json.loads(d[20:20 + n]); b = bytearray(d[28 + n:])
    names = [m["name"] for m in j["materials"]]
    if "Pack_Fabric" in names: print(f, "already split"); continue
    skin = [p for m in j["meshes"] for p in m["primitives"] if names[p["material"]] == "Skin_Skin"]
    k = 1.82 / max(read(j, b, p["attributes"]["POSITION"])[:, 1].max() for p in skin)
    got = {}
    for m in j["meshes"]:
        for p in list(m["primitives"]):
            name = names[p["material"]]
            pos = read(j, b, p["attributes"]["POSITION"]); raw = read(j, b, p["indices"]); tri = raw.reshape(-1, 3)
            part = pieces(pos, tri); keep = np.ones(len(tri), bool); out = {}
            for c in np.unique(part):
                q = pos[tri[part == c].ravel()] * k
                g = garment(name, q.min(0), q.max(0))
                if g: out.setdefault(g, []).append(part == c); keep &= part != c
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
    while len(b) % 4: b.append(0)
    j["buffers"][0]["byteLength"] = len(b)
    s = json.dumps(j, separators=(",", ":")).encode(); s += b" " * (-len(s) % 4)
    open(f, "wb").write(struct.pack("<4sII", b"glTF", 2, 28 + len(s) + len(b)) + struct.pack("<I4s", len(s), b"JSON") + s + struct.pack("<I4s", len(b), b"BIN\0") + b)
    print(f.split("/")[-1], round(k, 3), got)
