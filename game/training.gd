extends "res://job.gd"
## Practice waves on the stadium pitch. No crime, no reward, just a best score to beat.
const TITLE="Training"
const ALERT="TRAINING   /   How many waves can you last?"
const SHORT="training"
const DONE="GOOD SESSION!"
const PAGE="PRACTICE MAKES HERO"
const AT=Vector3(-82,0,0)
const ORDER=["brawler","kicker","shield","shooter","jet","bruiser","brawler","shield","jet","nemesis"]
var wave=0
var gap=1.5
var start_hp=100

func begin():hero.recovered.connect(fell)

func fell():
 var best=int(events.city.data.training)
 events.city.data.training=maxi(best,wave-1)
 events.finish("fail","Training over   /   %d wave%s cleared   /   best %d"%[wave-1,"" if wave==2 else "s",maxi(best,wave-1)])

func work(dt):
 if hero.position.distance_to(AT)>60:
  fell()
  return
 if muscles and not muscles.standing().is_empty():
  muscles.tick(dt)
  return
 gap-=dt
 if gap>0:return
 if muscles:muscles.queue_free()
 wave+=1
 gap=2.2
 hero.hp=mini(100,hero.hp+15)
 var roster=[]
 for i in mini(7,2+wave/2):roster.append(ORDER[(i*3+wave)%mini(ORDER.size(),2+wave)])
 muscle(AT+Vector3(0,0,-5),roster)
 game.notify("Wave %d"%wave)

func marker():return AT+Vector3.UP*3
func objective():return "Wave %d   /   %d left   /   leave the pitch to stop"%[maxi(1,wave),muscles.standing().size() if muscles else 0]
