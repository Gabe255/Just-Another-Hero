"""Draws the posters and boards that hang in the shops: game/assets/city/posters.jpg, a 7 x 2 sheet."""
from PIL import Image, ImageDraw, ImageFont
from math import sin,cos,tau,pi
import random
from pathlib import Path
R=Path(__file__).resolve().parents[1]/"game"
F=str(R/"assets/fonts/OpenSans-ExtraBoldItalic.ttf")
W,H,Q=220,300,3
random.seed(2)
INK="#0d0f1a"
sheet=Image.new("RGB",(W*7,H*2))
def page(bg):
    im=Image.new("RGB",(W*Q,H*Q),bg);d=ImageDraw.Draw(im);return im,d
def P(d,pts,c):d.polygon([(x*Q,y*Q) for x,y in pts],fill=c)
def O(d,x,y,r,c,ry=None):ry=ry or r;d.ellipse([(x-r)*Q,(y-ry)*Q,(x+r)*Q,(y+ry)*Q],fill=c)
def B(d,x,y,w,h,c,r=0):d.rounded_rectangle([x*Q,y*Q,(x+w)*Q,(y+h)*Q],r*Q,fill=c)
def T(d,s,y,c,size=60,x=W/2,shadow=None):
    f=ImageFont.truetype(F,size*Q)
    while f.getlength(s)>(W-24)*Q and size>8:size-=1;f=ImageFont.truetype(F,size*Q)
    if shadow:d.text(((x+2.5)*Q,(y+2.5)*Q),s,font=f,fill=shadow,anchor="mm")
    d.text((x*Q,y*Q),s,font=f,fill=c,anchor="mm")
def rays(d,x,y,c,n=16,o=0):
    for k in range(n):
        a=tau*k/n+o;P(d,[(x,y),(x+500*cos(a),y+500*sin(a)),(x+500*cos(a+pi/n),y+500*sin(a+pi/n))],c)
def L(d,pts,c,w):d.line([(x*Q,y*Q) for x,y in pts],fill=c,width=int(w*Q),joint="curve")
def rocket():
    im,d=page("#22307e");rays(d,150,40,"#2c3d9c")
    for k in range(40):O(d,random.uniform(0,W),random.uniform(0,H),random.uniform(.6,2),"#fff1c4")
    O(d,40,250,70,"#f2873a");O(d,26,236,14,"#d86a24");O(d,64,226,8,"#d86a24")
    P(d,[(92,206),(76,268),(104,236),(118,280),(124,230),(148,252),(134,196)],"#ffb238");P(d,[(100,204),(100,244),(114,226),(126,240),(128,198)],"#fff0a0")
    P(d,[(150,58),(172,96),(166,150),(138,208),(94,196),(96,140),(116,94)],"#fff4df");P(d,[(150,58),(172,96),(142,104),(116,94)],"#e8434a");P(d,[(96,150),(66,190),(74,220),(96,196)],"#e8434a");P(d,[(164,156),(170,206),(150,226),(138,206)],"#c22f3a")
    O(d,134,128,17,INK);O(d,134,128,12,"#7fdcff");O(d,130,123,4,"#ffffff");T(d,"ROCKET",28,"#ffd23c",46,shadow=INK);T(d,"DERBY 3",282,"#ffd23c",40,shadow=INK);return im
def band():
    im,d=page("#151421");rays(d,110,130,"#2a1f3d",20);O(d,110,130,84,"#e83a63")
    P(d,[(124,44),(66,146),(104,146),(84,228),(160,112),(118,112),(146,44)],INK);P(d,[(120,50),(74,140),(110,140),(94,208),(150,118),(110,118),(138,50)],"#ffd23c")
    T(d,"STATIC",254,"#f6f0e2",44);T(d,"KINGS",284,"#e83a63",34);return im
def cup():
    im,d=page("#f2dfbf");O(d,110,170,86,"#e8a15c")
    for k in (-1,0,1):L(d,[(110+k*24+7*sin(j*.7+k),96-j*7) for j in range(9)],"#ffffff",7)
    P(d,[(62,126),(158,126),(146,222),(74,222)],"#1f4f4a");O(d,110,126,48,"#fff8ea",11);O(d,110,127,41,"#5a3322",8);L(d,[(154,146),(182,150),(178,190),(148,196)],"#1f4f4a",10);O(d,110,232,72,"#fff8ea",10);O(d,110,176,20,"#f2dfbf");P(d,[(100,182),(110,160),(120,182)],"#1f4f4a")
    T(d,"SLOW DOWN",276,"#1f4f4a",30);return im
def cat():
    im,d=page("#fbf3dc");T(d,"LOST CAT",32,"#d23a42",42);B(d,26,58,168,160,"#8ec9e6",4)
    P(d,[(66,120),(70,74),(98,100)],"#e88a34");P(d,[(154,120),(150,74),(122,100)],"#e88a34");O(d,110,138,52,"#e88a34",46);O(d,110,218,62,"#e88a34",30);B(d,26,218,168,40,"#fbf3dc")
    for s in (-1,1):O(d,110+s*21,130,11,"#fdf6c9");O(d,110+s*21,131,4.5,INK,9);[L(d,[(110+s*20,152+k*6),(110+s*58,146+k*10)],INK,1.6) for k in range(3)]
    P(d,[(103,148),(117,148),(110,156)],"#d2566a");L(d,[(98,164),(110,158),(122,164)],INK,2.4);T(d,"BEANS",240,INK,38)
    for k in range(9):L(d,[(18+k*23,270),(18+k*23,300)],"#b9ae92",1.2)
    B(d,0,268,220,1.2,"#b9ae92");return im
def hawk():
    im,d=page("#b8283a");rays(d,110,140,"#c93a4a",14);P(d,[(44,196),(58,110),(96,72),(150,74),(186,112),(204,150),(166,146),(158,176),(128,212)],INK);P(d,[(54,190),(66,116),(100,82),(146,82),(172,110),(140,120),(120,150),(124,200)],"#f8efdc");P(d,[(150,104),(196,144),(158,138),(148,160),(136,128)],"#ffb930");O(d,136,106,9,INK);O(d,138,104,4,"#ffd23c");L(d,[(116,92),(150,100)],INK,6)
    T(d,"HAWKS",256,"#f8efdc",56,shadow=INK);return im
def soda():
    im,d=page("#f7b42f");rays(d,110,150,"#ffc850",18);P(d,[(92,54),(128,54),(130,100),(150,134),(150,232),(140,244),(80,244),(70,232),(70,134),(90,100)],"#b81f38");P(d,[(78,140),(88,140),(88,232),(78,226)],"#e8596a");B(d,90,38,40,18,"#e9eef5",4);B(d,68,152,84,48,"#fff4df");T(d,"NOVA",177,"#b81f38",28)
    for k in range(14):O(d,random.uniform(20,200),random.uniform(20,280),random.uniform(2,5),"#fff1c4")
    T(d,"COLA",272,INK,44);return im
def comet():
    im,d=page("#3a1d63");O(d,150,210,120,"#5b2c8c");O(d,160,220,86,"#7f43b8");P(d,[(200,26),(84,120),(98,146),(120,150)],"#ffd9f0");P(d,[(186,44),(90,122),(104,140)],"#ff8ac0");O(d,96,136,24,"#ffffff");O(d,96,136,17,"#ffe27a")
    for k in range(36):O(d,random.uniform(0,W),random.uniform(0,170),random.uniform(.6,1.8),"#ffffff")
    T(d,"COMET CLUB",272,"#ffe27a",40,shadow=INK);return im
def skyline():
    im,d=page("#ff8f4a");O(d,110,150,70,"#ffd76a")
    for k in range(5):B(d,0,160+k*12,220,4,"#ff8f4a")
    x=0
    while x<220:
        w=random.randint(16,34);h=random.randint(60,150);B(d,x,262-h,w-2,h,"#7a2f6a")
        x+=w
    x=0
    while x<220:
        w=random.randint(20,40);h=random.randint(30,90);B(d,x,262-h,w-2,h,"#2a1a4a");[B(d,x+4+a*7,268-h+b*10,3,5,"#ffd76a") for a in range((w-6)//7) for b in range((h-10)//10) if random.random()<.5];x+=w
    B(d,0,258,220,42,"#1b1035");T(d,"WESTBROOK",279,"#ffd76a",40);return im
def heart():
    im,d=page("#d9f4ec");O(d,82,120,40,"#ea4a5c");O(d,138,120,40,"#ea4a5c");P(d,[(46,138),(174,138),(110,212)],"#ea4a5c");L(d,[(10,146),(74,146),(88,112),(106,184),(122,128),(132,146),(210,146)],"#ffffff",7);T(d,"BREATHE",256,"#11706a",42);return im
def owl():
    im,d=page("#12383a");O(d,164,56,32,"#f6e6a8");O(d,152,50,30,"#12383a")
    P(d,[(62,110),(72,74),(96,98),(124,98),(148,74),(158,110),(162,200),(110,228),(58,200)],"#c98a4a");O(d,110,186,38,"#e9c08a",36)
    for s in (-1,1):O(d,110+s*24,128,24,"#fff4df");O(d,110+s*24,128,13,INK);O(d,106+s*24,123,4,"#ffffff")
    P(d,[(102,140),(118,140),(110,156)],"#ffb238");P(d,[(34,214),(110,196),(186,214),(186,232),(110,216),(34,232)],"#fff4df");T(d,"STAY UP. READ.",268,"#f6e6a8",30);return im
def call():
    im,d=page("#1f3f8f");rays(d,110,130,"#284ea8",14);O(d,110,130,74,"#ffd23c");L(d,[(80,96),(84,136),(112,168),(146,172)],INK,26);O(d,82,96,17,INK);O(d,148,172,17,INK)
    for r in (22,38):d.arc([(130-r)*Q,(108-r)*Q,(130+r)*Q,(108+r)*Q],290,360,fill=INK,width=6*Q)
    T(d,"SEE IT?",238,"#ffffff",40);T(d,"CALL IT IN",272,"#ffd23c",34);return im
def tape():
    im,d=page("#ee7b3c");rays(d,110,120,"#f58d50",12,.2);B(d,28,80,164,104,INK,8);B(d,38,90,144,56,"#fff1cf",3);[ (O(d,x,118,15,INK),O(d,x,118,7,"#fff1cf")) for x in (78,142)];B(d,62,158,96,26,"#3b3f63",3);T(d,"J-ROD",226,INK,54);T(d,"BEATS, VOL. 2",268,"#fff1cf",26);return im
def menu():
    im=Image.new("RGB",(W*2*Q,H*Q),"#7a4a30");d=ImageDraw.Draw(im);B(d,8,8,W*2-16,H-16,"#1c2423",3)
    f=lambda s:ImageFont.truetype(F,s*Q)
    for k,(n,p) in enumerate([("DRIP","2"),("LATTE","4"),("HARBOR FOG","5"),("CROISSANT","3"),("DECAF","no")]):
        d.text((34*Q,(48+k*48)*Q),n,font=f(27),fill="#f6eeda",anchor="lm");d.text((270*Q,(48+k*48)*Q),p,font=f(27),fill="#ffd27a",anchor="mm");L(d,[(34+f(27).getlength(n)/Q+10,54+k*48),(248,54+k*48)],"#5d6b69",2)
    for k in (-1,0,1):L(d,[(354+k*16+5*sin(j*.8+k),116-j*7) for j in range(8)],"#f6eeda",3)
    L(d,[(312,132),(396,132),(386,196),(322,196),(312,132)],"#f6eeda",4);L(d,[(394,146),(414,150),(410,176),(389,178)],"#f6eeda",4);L(d,[(300,212),(408,212)],"#f6eeda",4);return im
for k,fn in enumerate([rocket,band,cup,cat,hawk,soda,comet,skyline,heart,owl,call,tape]):
    sheet.paste(fn().resize((W,H),Image.LANCZOS),((k%7)*W,(k//7)*H))
sheet.paste(menu().resize((W*2,H),Image.LANCZOS),(5*W,H))
sheet.save(R/"assets/city/posters.jpg",quality=88)
