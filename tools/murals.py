"""Paints the four wall murals from the cutouts of tools/murals.gd: python3 tools/murals.py CUTS_DIR"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
from math import sin,cos,tau,pi
from pathlib import Path
import numpy as np, random, sys
R=Path(__file__).resolve().parents[1]/"game";C=Path(sys.argv[1]);F=str(R/"assets/fonts/OpenSans-ExtraBoldItalic.ttf");W,H,Q=1024,512,2
random.seed(8)
def rgb(h):return tuple(int(h[i:i+2],16) for i in (1,3,5))
def fig(name,scale,cx,top,pal,keep=.0,flip=False):
    """Stencil: brightness picks one of the paints, a halftone screen joins the steps, a dark keyline holds the edge."""
    m=Image.open(C/(name+".png")).convert("RGBA")
    if flip:m=m.transpose(Image.FLIP_LEFT_RIGHT)
    m=m.crop(m.getbbox());k=scale*H*Q/m.height;m=m.resize((int(m.width*k),int(m.height*k)),Image.LANCZOS)
    a=np.asarray(m).astype(float);lum=(a[...,:3]@[.3,.59,.11])/255
    y,x=np.mgrid[:m.height,:m.width];dots=(np.sin((x+y)*tau/14)*np.sin((x-y)*tau/14))*.07
    n=len(pal);step=np.clip(((lum**.8+dots)*n).astype(int),0,n-1);p=np.array([rgb(c) for c in pal],float)[step]
    glow=(a[...,2]>170)&(a[...,0]<140)&(a[...,1]>150) # the hero's light stays light
    p=p*(1-keep)+a[...,:3]*keep;p[glow]=a[...,:3][glow]
    out=Image.fromarray(np.dstack([p,a[...,3]]).astype("uint8"),"RGBA")
    al=out.getchannel("A");key=Image.new("RGBA",out.size,(0,0,0,0));big=al.filter(ImageFilter.MaxFilter(13));pad=Image.new("RGBA",out.size,rgb("#0d0f1a")+(0,));pad.putalpha(big)
    return pad,out,int(cx*Q-m.width/2),int(top*Q)
def put(im,f):
    pad,out,x,y=f;im.paste(pad,(x,y),pad);im.paste(out,(x,y),out)
def base(bg):im=Image.new("RGB",(W*Q,H*Q),bg);return im,ImageDraw.Draw(im)
def P(d,pts,c):d.polygon([(x*Q,y*Q) for x,y in pts],fill=c)
def O(d,x,y,r,c):d.ellipse([(x-r)*Q,(y-r)*Q,(x+r)*Q,(y+r)*Q],fill=c)
def rays(d,x,y,c,n=18,o=0.):
    for k in range(n):a=tau*k/n+o;P(d,[(x,y),(x+1400*cos(a),y+1400*sin(a)),(x+1400*cos(a+pi/n),y+1400*sin(a+pi/n))],c)
def T(im,s,x,y,size,c,shade="#0d0f1a",tilt=0,anchor="lm"):
    f=ImageFont.truetype(F,size*Q);l=Image.new("RGBA",im.size,(0,0,0,0));d=ImageDraw.Draw(l)
    for k in range(size//9*Q,-1,-1):d.text((x*Q+k,y*Q+k),s,font=f,fill=shade if k else c,anchor=anchor,stroke_width=0 if not k else 3*Q,stroke_fill=shade)
    d.text((x*Q,y*Q),s,font=f,fill=c,anchor=anchor);l=l.rotate(tilt,center=(x*Q,y*Q),resample=Image.BICUBIC);im.paste(l,(0,0),l)
def skyline(d,y,c,lit,seed,hi=150):
    r=random.Random(seed);x=-10
    while x<W:
        w=r.randint(34,82);h=r.randint(40,hi);P(d,[(x,y-h),(x+w,y-h),(x+w,H),(x,H)],c)
        for i in range(8,w-10,13):
            for j in range(10,h+80,17):
                if r.random()<.32:P(d,[(x+i,y-h+j),(x+i+6,y-h+j),(x+i+6,y-h+j+8),(x+i,y-h+j+8)],lit)
        x+=w+r.randint(0,10)
def drip(d,x,y,l,w,c):P(d,[(x-w,y),(x+w,y),(x+w*.7,y+l),(x-w*.7,y+l)],c);O(d,x,y+l,w*.95,c)
def aged(im,name,seed):
    im=im.resize((W,H),Image.LANCZOS);a=np.asarray(im).astype(float);r=np.random.default_rng(seed)
    mist=np.asarray(Image.fromarray((r.random((H//32,W//32))*255).astype("uint8")).resize((W,H),Image.BICUBIC))/255.
    a*=(.93+.1*mist+.035*(r.random((H,W))-.5))[...,None];Image.fromarray(np.clip(a,0,255).astype("uint8")).save(R/f"assets/city/mural_{name}.jpg",quality=86);print(name)
# You: starts as chalk on a wall and gets painted as the story goes
for who,bg,ray,pal,acc in [(0,"#ffb52e","#ff9a1f",["#0d0f1a","#29306b","#5a6ad0","#a8b8ff","#fff4dc"],"#ff4f6d"),(1,"#ff6a4d","#f04f3a",["#0d0f1a","#1f3b57","#3f86a6","#9fdfe8","#fff4dc"],"#ffd23c")]:
    im,d=base(bg);rays(d,700,240,ray);O(d,700,236,214,"#fff4dc");O(d,700,236,196,acc);skyline(d,470,"#7a2352" if who==0 else "#7a1f3d","#ffd98a",3+who,170)
    for k in range(-2,12):drip(d,80+k*97+random.randint(-20,20),0,random.randint(20,90),random.uniform(3,6),ray)
    put(im,fig("you%d"%who,1.36,700,18,pal,.12));T(im,"JUST",52,150,104,"#fff4dc",tilt=5);T(im,"ANOTHER",50,250,104,"#fff4dc",tilt=5);T(im,"HERO?",50,356,122,"#ffd23c" if who else "#ff4f6d",tilt=5);aged(im,"you%d"%who,who)
# Daybreak: the poster child, painted long before you showed up
im,d=base("#2f6fe0");rays(d,300,210,"#4a8cf2",22);O(d,300,210,205,"#ffe27a");O(d,300,210,178,"#ffc93c");skyline(d,480,"#1a3f97","#ffd98a",9,120)
for x,y,s in [(640,96,34),(860,70,26),(560,420,30),(960,400,38)]:[O(d,x+k*s*.9,y+abs(k)*s*.16,s*(1-.18*abs(k)),"#dff0ff") for k in (-2,-1,0,1,2)]
put(im,fig("daybreak",1.5,300,10,["#5a2f14","#c9821e","#ffc93c","#fff0c2","#ffffff"],.25));T(im,"LOOK",570,190,128,"#ffffff",tilt=4);T(im,"UP.",570,322,150,"#ffe27a",tilt=4);aged(im,"daybreak",5)
# The neighbours: nobody in this one can fly
im,d=base("#2aa198");rays(d,512,520,"#33b3a6",26,pi);skyline(d,330,"#1f7f7a","#ffe08a",21,150)
for k in range(11):
    x=40+k*96;r=random.Random(k);P(d,[(x-3,500),(x+3,500),(x+3,410),(x-3,410)],"#1c5f3a")
    for j in range(12):a=tau*j/12;O(d,x+30*cos(a),400+30*sin(a),13,"#ffd23c")
    O(d,x,400,20,"#6b3a1f")
for n,s,x,t,fl in [("elder",1.0,230,120,False),("student",1.05,770,104,True),("jordan",1.18,512,64,False),("kid",.86,372,226,False)]:put(im,fig(n,s,x,t,["#10222b","#1d5a68","#e8623c","#ffb14a","#fff4dc"],.3,fl))
P(d,[(0,436),(W,424),(W,H),(0,H)],"#0d0f1a");T(im,"THIS BLOCK LOVES YOU BACK",512,470,58,"#ffd23c",anchor="mm");aged(im,"block",7)
