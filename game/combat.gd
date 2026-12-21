extends RefCounted
## One buffered press, separate anticipation, contact and recovery for each move.
const MOVES = {
 "Jab": [.065, .24, "L"],
 "Cross": [.083, .29, "R"],
 "Launcher": [.12, .43, "L"],
 "Blast": [.06, .45, "R"]
}
const CHAIN = ["Jab","Cross","Launcher"]
var move := ""
var elapsed := 0.0
var chain := 0
var window := 0.0
var buffered := ""
var buffer_time := 0.0
var contacted := false
var hold := 0.0 # pauses the swing while the hero dashes in
var next_hold := 0.0

func clear():
 move = ""
 elapsed = 0
 chain = 0
 window = 0
 buffered = ""
 buffer_time = 0
 contacted = false
 hold = 0.0
 next_hold = 0.0

func hand() -> String:
 return MOVES[move][2] if move!="" else "R"

func extension() -> float:
 if move=="": return 0
 var hit: float = MOVES[move][0]
 var finish: float = MOVES[move][1]
 return smoothstep(0,hit,elapsed)*(1.0-smoothstep(hit+.055,finish,elapsed))

# 0..1 pull-back before the fist flies; peaks halfway to contact.
func windup() -> float:
 if move=="" or contacted: return 0.0
 return sin(PI*clampf(elapsed/MOVES[move][0],0,1))*.9+(.1 if hold>0 else 0.0)

func step(dt: float, request: String, cancel: bool) -> bool:
 if cancel:
  clear()
  return false
 window -= dt
 if window<=0: chain=0
 buffer_time -= dt
 if request!="":
  buffered=request
  buffer_time=.18
 if move!="":
  if hold>0: hold -= dt
  else: elapsed += dt
  if elapsed>=MOVES[move][1]:
   move=""
 if move=="" and buffer_time>0:
  if buffered=="blast":
   move="Blast"
   chain=0
  else:
   move=CHAIN[chain]
   chain=(chain+1)%CHAIN.size()
   window=.66
  elapsed=dt
  hold=next_hold
  next_hold=0.0
  contacted=false
  buffer_time=0
 if move!="" and not contacted and elapsed>=MOVES[move][0]:
  contacted=true
  return true
 return false
