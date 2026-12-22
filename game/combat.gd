extends RefCounted
## One buffered press. Each move owns its windup, contact tick, recovery and lead hand.
const MOVES = {
 "Jab": [.065, .24, "L"],
 "Cross": [.083, .29, "R"],
 "Launcher": [.12, .43, "L"],
 "Hook": [.09, .3, "R"],
 "Kick": [.1, .34, "L"],
 "Spin": [.17, .48, "R"],
 "Blast": [.06, .45, "R"],
 "Pulse": [.105, .43, "R"],
 "Counter": [.068, .32, "R"],
 "Comet": [.092, .34, "R"],
 "Backfist": [.075, .27, "L"],
 "Knee": [.09, .3, "R"],
 "Elbow": [.08, .28, "R"],
 "Roundhouse": [.12, .38, "L"],
 "Axe": [.17, .47, "R"]
}
const CHAIN = ["Jab","Cross","Launcher","Hook","Kick","Spin"]
const OTHER = ["Backfist","Knee","Launcher","Elbow","Roundhouse","Axe"] # the next combo uses the other book
const HEAVY = ["Counter","Comet","Launcher","Pulse","Spin","Axe"]
const LEGS = ["Kick","Spin","Knee","Roundhouse","Axe"]
var book := 0
var move := ""
var elapsed := 0.0
var chain := 0
var window := 0.0
var buffered := ""
var buffer_time := 0.0
var contacted := false
var hold := 0.0
var started := false
var pulse_time := 0.0
var counter_time := 0.0
var pace := 1.0 # powered is quick, armor is heavy

func clear():
 move = ""
 elapsed = 0
 chain = 0
 window = 0
 buffered = ""
 buffer_time = 0
 contacted = false
 hold = 0.0
 started = false
 pulse_time = 0
 counter_time = 0

func confirm(action: String):
 if action=="Parry":
  counter_time=.88
 elif action in ["Jab","Cross","Comet","Hook","Kick","Backfist","Knee","Elbow","Roundhouse"]:
  pulse_time=.62

func ranged() -> bool:
 return move in ["Blast","Pulse"]

func kicking() -> bool:
 return move in LEGS

func hand() -> String:
 return MOVES[move][2] if move!="" else "R"

func extension() -> float:
 if move=="":return 0
 var hit: float = MOVES[move][0]
 var finish: float = MOVES[move][1]
 return smoothstep(0,hit,elapsed)*(1.0-smoothstep(hit+.055,finish,elapsed))

func windup() -> float:
 if move=="" or contacted:return 0.0
 return sin(PI*clampf(elapsed/MOVES[move][0],0,1))*.9+(.1 if hold>0 else 0.0)

func begin(request: String, aerial: bool):
 started=true
 if request=="blast":
  move="Pulse" if pulse_time>0 else "Blast"
  chain=0
 elif counter_time>0:
  move="Counter"
  chain=0
 elif aerial and chain==0:
  move="Comet"
  chain=1
 else:
  move=(OTHER if book==1 else CHAIN)[chain]
  chain=(chain+1)%CHAIN.size()
  if chain==0:book=1-book
 window=.66 if chain else 0.0
 contacted=false
 pulse_time=0
 counter_time=0
 buffer_time=0
 buffered=""

func step(dt: float, request: String, cancel: bool, aerial=false, guarding=false) -> bool:
 started=false
 counter_time=maxf(0,counter_time-dt)
 pulse_time=maxf(0,pulse_time-dt)
 if cancel:
  var remaining=counter_time if guarding else 0.0
  clear()
  counter_time=remaining
  return false
 if hold<=0:window-=dt
 if window<=0:
  if chain>2:book=1-book
  chain=0
 buffer_time-=dt
 if request!="":
  buffered=request
  buffer_time=.18
 if move!="":
  if hold>0:hold=maxf(0,hold-dt)
  else:elapsed+=dt*(1.0 if ranged() else pace)
  # A confirmed hit may flow into the alternate finisher during recovery.
  var link=buffer_time>0 and buffered=="blast" and pulse_time>0 and elapsed>=MOVES[move][0]+.067
  # Mashing flows: a queued strike cuts the recovery short once this one has landed.
  if contacted and buffer_time>0 and buffered=="strike" and chain>0 and elapsed>=MOVES[move][0]+.1:link=true
  if elapsed>=MOVES[move][1] or link:move=""
 if move=="" and buffer_time>0:
  begin(buffered,aerial)
  elapsed=dt
 if move!="" and not contacted and elapsed>=MOVES[move][0]:
  contacted=true
  return true
 return false
