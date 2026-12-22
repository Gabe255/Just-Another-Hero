extends Node
## Original sound effects synthesized at startup (no audio files): hits, swings, blast, landings, wind, UI blips.
const RATE=22050
var sounds={}
var pool=[]
var wind=AudioStreamPlayer.new()
var music={}
var intensity=0.0
var heat=0.0 # 0..1, the current combo
var warmth=0.0
var duck=0.0
var rng=RandomNumberGenerator.new()

func _ready():
 rng.seed=7
 sounds.swing=make(.17,func(t,n,f):return n.call(lerpf(.12,.5,t/.17))*sin(PI*t/.17)*.55)
 sounds.dash=make(.2,func(t,n,f):return n.call(lerpf(.5,.15,t/.2))*sin(PI*t/.2)*.5)
 sounds.hit=make(.2,func(t,n,f):return (sin(f.call(130.0,48.0,t,.05))*exp(-t*22)*.9+n.call(.9)*exp(-t*70)*.6))
 sounds.heavy=make(.42,func(t,n,f):return (sin(f.call(95.0,32.0,t,.09))*exp(-t*9)*.95+n.call(.6)*exp(-t*28)*.7))
 sounds.blast=make(.5,func(t,n,f):return (fmod(f.call(900.0,140.0,t,.18)/TAU,1.0)*2-1)*exp(-t*6)*.38+n.call(.7)*exp(-t*12)*.35)
 sounds.thud=make(.32,func(t,n,f):return sin(f.call(75.0,28.0,t,.08))*exp(-t*13)+n.call(.2)*exp(-t*30)*.5)
 sounds.takeoff=make(.6,func(t,n,f):return n.call(lerpf(.08,.6,t/.6))*sin(PI*t/.6)*.5)
 sounds.alert=make(.2,func(t,n,f):return signf(sin(TAU*(880.0 if t<.09 else 1320.0)*t))*.16*(1.0 if fmod(t,.1)<.085 else 0.0))
 sounds.click=make(.035,func(t,n,f):return sin(TAU*1500*t)*exp(-t*120)*.4)
 sounds.combo=make(.09,func(t,n,f):return sin(TAU*lerpf(660,990,t/.09)*t)*exp(-t*25)*.35)
 sounds.boom=make(.8,func(t,n,f):return n.call(lerpf(.5,.05,minf(t*3,1)))*exp(-t*4.5)*1.1+sin(f.call(70.0,30.0,t,.2))*exp(-t*6)*.6)
 sounds.charge=make(.62,func(t,n,f):return (sin(f.call(140.0,880.0,t,.5))*.35+n.call(lerpf(.05,.5,t/.62))*.35)*(t/.62))
 sounds.clatter=make(.34,func(t,n,f):return (signf(sin(TAU*410*t))*.13+sin(TAU*1130*t)*.2+n.call(.8)*.35)*exp(-fmod(t,.11)*34)*exp(-t*5))
 sounds.glass=make(.5,func(t,n,f):return (sin(TAU*(3100+900*sin(t*90))*t)*.2+n.call(1.0)*.4)*exp(-fmod(t,.07)*30)*exp(-t*6))
 sounds.horn=make(.5,func(t,n,f):return (fmod(392*t,1.0)+fmod(494*t,1.0)-1)*.3*minf(1,t*40)*minf(1,(.5-t)*20))
 sounds.spray=make(1.4,func(t,n,f):return n.call(.75)*.3*minf(1,t*20)*exp(-t*2.2))
 sounds.slam=sounds.boom
 sounds.flutter=make(.9,func(t,n,f):return n.call(.55)*pow(absf(sin(TAU*11*t+sin(t*40)*.4)),3)*exp(-t*2.6)*.7)
 sounds.coin=make(.28,func(t,n,f):return (sin(TAU*(1568 if t<.06 else 2093)*t)+.4*sin(TAU*(3136 if t<.06 else 4186)*t))*exp(-t*13)*.22)
 sounds.woof=make(.34,func(t,n,f):
  var a=f.call(430.0,190.0,fmod(t,.18),.07) # two short barks
  return (sin(a)+.5*sin(a*2)+n.call(.4)*.5)*exp(-fmod(t,.18)*22)*.5)
 var wail=[0.0]
 sounds.siren=make(2.4,func(t,n,f):
  wail[0]+=TAU*lerpf(610,1180,.5-.5*cos(TAU*t/2.4))/RATE
  return (sin(wail[0])*.5+sin(wail[0]*2)*.16)*.42)
 sounds.siren.loop_mode=AudioStreamWAV.LOOP_FORWARD
 sounds.siren.loop_end=int(2.4*RATE)
 sounds.page=make(.16,func(t,n,f):return n.call(lerpf(.9,.2,t/.16))*exp(-t*20)*.6+sin(f.call(160.0,60.0,t,.05))*exp(-t*26)*.6)
 sounds.success=make(.55,func(t,n,f):return sin(TAU*[523.0,659.0,784.0,1047.0][mini(int(t/.12),3)]*t)*exp(-fmod(t,.12)*10)*.3)
 sounds.ah=vowel([730.0,1090.0])
 sounds.eh=vowel([530.0,1840.0])
 sounds.oh=vowel([450.0,800.0])
 sounds.robot=make(.07,func(t,_n,_f):return signf(sin(TAU*210*t))*.12*(1.0 if fmod(t,.012)<.008 else .4)+sin(TAU*840*t)*.08)
 add_child(chatter)
 var w=make(2.0,func(t,n,f):return n.call(.06)*.6)
 w.loop_mode=AudioStreamWAV.LOOP_FORWARD
 w.loop_end=int(2.0*RATE)
 wind.stream=w
 wind.volume_db=-60
 add_child(wind)
 for k in ["patrol","action"]:
  var m=load("res://assets/audio/%s.wav"%k).duplicate()
  m.loop_mode=AudioStreamWAV.LOOP_FORWARD
  m.loop_end=int(m.get_length()*m.mix_rate)
  var mp=AudioStreamPlayer.new()
  mp.stream=m
  mp.volume_db=-60
  add_child(mp)
  music[k]=mp
 for i in 8:
  var p=AudioStreamPlayer.new()
  add_child(p)
  pool.append(p)

# Build a 16-bit mono clip. shape(t, noise(cutoff 0..1), sweep(from,to,t,tau)) returns -1..1.
func make(length,shape):
 var low=[0.0] # arrays: GDScript lambdas capture locals by value
 var phase=[0.0]
 var data=PackedByteArray()
 data.resize(int(length*RATE)*2)
 var noise=func(cut):
  low[0]+=(rng.randf_range(-1,1)-low[0])*clampf(cut,.01,1.0)
  return low[0]/maxf(sqrt(cut),.1)
 var sweep=func(a,b,t,tau):
  phase[0]+=TAU*lerpf(b,a,exp(-t/tau))/RATE
  return phase[0]
 for i in int(length*RATE):
  var t=float(i)/RATE
  var edge=minf(1.0,(length-t)*60) # fade the tail to avoid clicks
  data.encode_s16(i*2,int(clampf(shape.call(t,noise,sweep)*edge,-1,1)*32000))
 var clip=AudioStreamWAV.new()
 clip.format=AudioStreamWAV.FORMAT_16_BITS
 clip.mix_rate=RATE
 clip.data=data
 return clip

# Talk sounds: a short vowel per syllable, pitched per character. No recordings, no words.
const VOICES={"JORDAN":1.12,"YOU":1.0,"PATCH":1.3,"PROFESSOR":.8,"HEAVYWEIGHT":.56,"CRASHOUT":.92,"THE DIRECTOR":.72,"NOCTURNAL":.62,"DAYBREAK":.86,"THUG":.78,"ROBBER":.84}
var chatter=AudioStreamPlayer.new()
var syllables=0
var syllable_time=0.0
var tone=1.0
var robot=false

func vowel(formants):
 return make(.085,func(t,_n,_f):
  var v=0.0
  for h in range(1,15):
   var hz=145.0*h
   var weight=.12/h
   for f in formants:weight+=exp(-pow((hz-f)/130.0,2))*.5
   v+=sin(TAU*hz*t)*weight
  return v*.34*sin(PI*minf(t/.085,1)))

func speak(who,line):
 who=who.to_upper()
 robot=who=="PATCH"
 tone=VOICES.get(who,.82+float(posmod(who.hash(),60))*.01)
 syllables=clampi(int(line.length()/4.2),2,26)
 syllable_time=0.0

func hush():syllables=0

func _process(dt):
 if syllables<=0:return
 syllable_time-=dt
 if syllable_time>0:return
 syllables-=1
 syllable_time=.082 if rng.randf()>.16 else .19 # small breaths between words
 chatter.stream=sounds["robot" if robot else ["ah","eh","oh"][rng.randi()%3]]
 chatter.pitch_scale=tone*(rng.randf_range(.98,1.02) if robot else rng.randf_range(.9,1.13))*(.9 if syllables==0 else 1.0)
 chatter.volume_db=-15
 chatter.play()

func play(name,pitch=1.0,volume=0.0):
 if not sounds.has(name):return
 for p in pool:
  if not p.playing:
   p.stream=sounds[name]
   p.pitch_scale=pitch*rng.randf_range(.94,1.06)
   p.volume_db=volume
   p.play()
   return

# Wind rises with speed; silent when standing still.
func set_speed(speed):
 var k=smoothstep(8.0,48.0,speed)
 if k<=0.01:
  if wind.playing:wind.stop()
  return
 if not wind.playing:wind.play()
 wind.volume_db=lerpf(-30,-4,k)
 wind.pitch_scale=lerpf(.8,1.6,k)

# Two original loops (tools/music.py) crossfaded by how intense things are: 0 calm patrol, 1 fight.
func drop():duck=1.4

func set_music(action,dt):
 duck=maxf(0,duck-dt)
 warmth=move_toward(warmth,heat,dt*.6)
 intensity=move_toward(intensity,1.0 if action else 0.0,dt*.5)
 for k in music:
  var mp=music[k]
  if not mp.playing:mp.play()
  var mix=intensity if k=="action" else 1.0-intensity
  # The fight track swells with the combo, goes silent while the super gathers, then slams back in.
  var level=mix*(.12 if duck>.75 else 1.0)
  mp.volume_db=linear_to_db(maxf(level,.001))-14+(6.0*warmth if k=="action" else 0.0)+(3.5 if duck>0 and duck<=.75 else 0.0)
