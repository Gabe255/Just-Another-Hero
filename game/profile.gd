extends RefCounted

var path = "user://patrol-v1.json"
var error = ""
var data = {"version":1,"origin":-1,"rep":0,"xp":0,"patrol_rewarded":false,"incident":{},"bindings":{},"assists":{},
 "deadzone":0.2,"camera":1.0,"flight":1.0,"rumble":0.4,"resolution":0.7 if OS.has_feature("web") else 1.0}

func decode(file):
 if not FileAccess.file_exists(file): return null
 var d = JSON.parse_string(FileAccess.get_file_as_string(file))
 if not d is Dictionary or d.get("version") != 1: return null
 if not d.get("streetwear",false) is bool:return null
 d.get_or_add("streetwear",false)
 if not d.get("effects",true) is bool:return null
 d.get_or_add("effects",true)
 # Added after release: older saves get defaults instead of being rejected.
 # Every new key needs a default here, or the file on disk fails its own check and saving stops.
 for extra in [["difficulty",1],["comics",0]]:
  if not typeof(d.get_or_add(extra[0],extra[1])) in [TYPE_INT,TYPE_FLOAT]:return null
 if int(d.difficulty) not in [0,1,2]:return null
 d.get_or_add("xp",0)
 d.get_or_add("patrol_rewarded",false)
 # Living-city state (wallet, bag, clock, suspicion, Jordan): older saves start fresh, wrong types are rejected.
 if not d.get("city",{}) is Dictionary:return null
 d.get_or_add("city",{})
 for k in data:
  if not d.has(k) or typeof(d[k]) != typeof(data[k]) and not (typeof(data[k]) in [TYPE_INT,TYPE_FLOAT] and typeof(d[k]) in [TYPE_INT,TYPE_FLOAT]): return null
 if int(d.origin) not in [-1,0,1]: return null
 for v in d.assists.values():
  if not v is bool: return null
 for v in d.bindings.values():
  if not v is Array or v.size()!=2 or not v[0] is float or not v[1] is float: return null
 if not d.incident.is_empty():
  for k in ["rescued","reported","closed"]:
   if not d.incident.get(k) is bool: return null
  var hp = d.incident.get("hp")
  if not hp is Array or hp.size()!=2 or not hp[0] is float or not hp[1] is float: return null
 return d

func read():
 for suffix in ["",".tmp",".bak"]:
  if FileAccess.file_exists(path+suffix):
   var d = decode(path+suffix)
   if d:
    data=d
    return true
   error="Unreadable checkpoint retained. Saving disabled."
 return false

func write():
 if error!="": return false
 var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
 if not f: return false
 f.store_string(JSON.stringify(data))
 f.flush()
 f.close()
 if not decode(path+".tmp"): return false
 if FileAccess.file_exists(path):
  if not decode(path) or DirAccess.rename_absolute(path,path+".bak")!=OK: return false
 return DirAccess.rename_absolute(path+".tmp",path)==OK

# Starting a new game over an unreadable save: keep the broken files (renamed, never deleted) and save again.
func discard_broken():
 for suffix in ["",".tmp",".bak"]:
  if FileAccess.file_exists(path+suffix):DirAccess.rename_absolute(path+suffix,path+suffix+".broken")
 error=""
