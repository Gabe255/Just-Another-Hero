#!/usr/bin/env python3
"""Batch build new character drafts and verify structural GLB compatibility.
No runtime dependencies beyond Blender and Python's standard library.
"""
import argparse
import json
from pathlib import Path
import shutil
import struct
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
GROUPS={
 "supporting":("Daybreak","Flashpoint"),
 "street_npcs":("RobberStreet","RobberBomber","RobberTrack"),
 "roster":("TheDirector","CastHenchman","Nocturnal","Blackout","Crashout","Glitch",
 "Mirage","Heavyweight","DeadChannel","Copycat","Echo","Overkill","Frostbite",
 "Astra","GoldStandard","Rubberband"),
}
def validate(path):
 raw=path.read_bytes()
 magic,version,total,size,kind=struct.unpack_from("<4sIII4s",raw)
 assert magic==b"glTF" and version==2 and total==len(raw) and kind==b"JSON",path
 data=json.loads(raw[20:20+size])
 assert data.get("meshes") and data.get("skins"),path
 nodes=data["nodes"]
 names={nodes[i].get("name") for skin in data["skins"] for i in skin["joints"]}
 required={"Hips","Spine","Spine1","Spine2","Head","Neck"}
 for suffix in (".L",".R"):
  required.update(k+suffix for k in ("Shoulder","UpperArm","ForeArm","Hand","UpLeg","Leg","Foot"))
 assert required<=names,(path,required-names)
 assert any(a.get("name")=="Idle" for a in data.get("animations",[])),path
 assert any("JOINTS_0" in p["attributes"] and "WEIGHTS_0" in p["attributes"]
            for mesh in data["meshes"] for p in mesh["primitives"]),path
 return len(names)

def main():
 p=argparse.ArgumentParser()
 p.add_argument("names",nargs="*")
 p.add_argument("--blender",default="blender")
 p.add_argument("--check-only",action="store_true")
 p.add_argument("--no-renders",action="store_true")
 p.add_argument("--list",action="store_true")
 a=p.parse_args()
 mapping={name:group for group,items in GROUPS.items() for name in items}
 if a.list:
  print("\n".join(mapping));return
 chosen=a.names or list(mapping)
 if set(chosen)-mapping.keys():p.error("Unknown models: "+", ".join(set(chosen)-mapping.keys()))
 if not a.check_only and not shutil.which(a.blender):p.error("Blender is not installed")
 for name in chosen:
  group=mapping[name]
  out=ROOT/"game/assets"/group/(name+".glb")
  blend=ROOT/"blender"/group/(name+".blend")
  if not a.check_only:
   script=ROOT/"blender"/group/"build.py"
   subprocess.run([a.blender,"-b","-t","4","--python-exit-code","1","--python",str(script),
                   "--",name,"export"]+([] if a.no_renders else ["front","three","side","back","face"]),
                  cwd=ROOT,check=True)
  if not blend.is_file():raise FileNotFoundError(blend)
  print(f"{name}: {validate(out)} joints; GLB structural checks passed")
if __name__=="__main__":main()
