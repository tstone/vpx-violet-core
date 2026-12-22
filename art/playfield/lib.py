import numpy as np, math, json, sys, random
W,H=952,2162; CX,CY=437,1325; L=np.array((-.5,-.866)); INK='#1b1422'
A=__file__.replace('\\','/').rsplit('/',1)[0]
shots=json.load(open(A+'/data/shots23.json'))
def rgb(c): return '#%02x%02x%02x'%tuple(int(max(0,min(255,v))) for v in c)
def mul(c,k): return tuple(v*k for v in c)
def mix(a,b,t): return tuple(x+(y-x)*t for x,y in zip(a,b))
def P(pts,fill,stroke=None,sw=0,extra=''): return '<polygon points="%s" fill="%s"%s %s/>'%(' '.join('%.1f,%.1f'%tuple(p) for p in pts),fill,f' stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round"' if stroke else '',extra)
def PL(pts,c,w,extra=''): return '<polyline points="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="round" stroke-linecap="round" %s/>'%(' '.join('%.1f,%.1f'%tuple(p) for p in pts),c,w,extra)
def area(p): x,y=p[:,0],p[:,1]; return .5*abs(np.dot(x,np.roll(y,-1))-np.dot(y,np.roll(x,-1)))
def bevel(p,w,c,sw=3):           # chunky carved stone or plank: lit edges, flat top
    p=np.array(p,float); m=p.mean(0); r=np.hypot(*(p-m).T).mean(); k=max(.25,1-w/r); q=m+(p-m)*k; o=[P(p,rgb(c),INK,sw)]
    for i in range(len(p)):
        a,b=p[i],p[(i+1)%len(p)]; e=b-a; n=np.array((e[1],-e[0])); n=n/(np.hypot(*n)+1e-6); n=n if np.dot(n,(a+b)/2-m)>0 else -n; o.append(P([a,b,q[(i+1)%len(p)],q[i]],rgb(mul(c,.82+.5*np.dot(n,L)))))
    o.append(P(q,rgb(mul(c,1.1)))); return ''.join(o)
def voronoi(rng,s,box,jit=.42):
    x0,y0,x1,y1=box; pts=[]; 
    for j in range(int((y1-y0)/s)+3):
        for i in range(int((x1-x0)/s)+3): pts.append((x0+(i-1+(j%2)*.5)*s+rng.uniform(-jit,jit)*s,y0+(j-1)*s+rng.uniform(-jit,jit)*s))
    pts=np.array(pts); out=[]
    for p in pts:
        d=np.hypot(*(pts-p).T); c=[p+np.array(v)*s*1.6 for v in((-1,-1),(1,-1),(1,1),(-1,1))]
        for q in pts[(d>0)&(d<3.2*s)]:
            m=(p+q)/2; n=q-p; r=[]
            for i in range(len(c)):
                a,b=c[i-1],c[i]; da,db=np.dot(a-m,n),np.dot(b-m,n)
                if (da<0)!=(db<0): r.append(a+(b-a)*da/(da-db))
                if db<0: r.append(b)
            c=r
            if len(c)<3: break
        if len(c)>2: out.append((p,np.array(c)))
    return out
def rocks(rng,s,box,col,w=.2,sw=3):   # col(p) -> colour or None
    o=[]
    for p,c in voronoi(rng,s,box):
        k=col(p)
        if k is None or area(c)<s*s*.08: continue
        o.append(bevel(c,s*w,mul(k,rng.uniform(.86,1.14)),sw))
    return ''.join(o)
def crystal(x,y,h,l,w,c,glow=True):   # h: 0 = up the table, + = right
    a=math.radians(h); u=np.array((math.sin(a),-math.cos(a))); v=np.array((-u[1],u[0])); T=lambda s,t:np.array((x,y))+u*s*l+v*t*w; b1,s1,tip,s2,b2=T(0,-.34),T(.7,-.5),T(1,-.06),T(.74,.5),T(0,.34); r0,r1=T(0,-.04),T(.68,-.08); lf=-v@L*1; k=lambda n:.72+.42*float(np.dot(n,L))
    o=P([b1,s1,tip,s2,b2],rgb(c),INK,7); o+=P([b1,s1,r1,r0],rgb(mix(mul(c,k(-v)),(255,255,255),.10)))+P([r0,r1,s2,b2],rgb(mul(c,k(v))))+P([s1,tip,r1],rgb(mix(c,(255,255,255),.45)))+P([r1,tip,s2],rgb(mul(c,.95)))
    return o+P([T(.12,-.27),T(.62,-.38),T(.6,-.3),T(.12,-.2)],'#ffffff',extra='opacity=".45"')+PL([r0,r1,tip],rgb(mix(c,(255,255,255),.6)),1.6)
TEAL,VIO,COB=(48,205,215),(150,78,235),(48,108,240)
COL={'Teal':TEAL,'Violet':VIO}
def bez(a,c,b,n=24): t=np.linspace(0,1,n)[:,None]; return (1-t)**2*np.array(a)+2*t*(1-t)*np.array(c)+t*t*np.array(b)
def paths(r0=60,names=None,ext=0):
    o={}
    for n,(sz,cn,x,y,h) in shots.items():
        if names and n not in names: continue
        a=math.radians(h); d=np.array((math.sin(a),-math.cos(a))); e=np.array((x,y),float); dist=np.hypot(*(e-(CX,CY))); u=(e-(CX,CY))/dist; b=e+d*ext; c=e-d*dist*.45; s=np.array((CX,CY))+u*r0; o[n]=(bez(s,c,b),cn,sz)
    return o
FAN={'ShotLeftOrbit':-62,'ShotHoist':-34,'ShotLeftRamp':-14,'ShotScoop':4,'ShotRightOrbit':20,'ShotRightLane':42}
def fan(r0,names=None,ext=0):      # main shots leave the core evenly spread, so they never bunch up
    o={}
    for n,a0 in FAN.items():
        if names and n not in names: continue
        _,cn,x,y,h=shots[n]; a=math.radians(h); d=np.array((math.sin(a),-math.cos(a))); e=np.array((x,y),float)-d*34; t=math.radians(a0); u=np.array((math.sin(t),-math.cos(t))); s0=np.array((CX,CY))+u*r0; D=np.hypot(*(e-s0)); g=np.linspace(0,1,26)[:,None]; o[n]=((1-g)**3*s0+3*g*(1-g)**2*(s0+u*D*.4)+3*g*g*(1-g)*(e-d*D*.4)+g**3*(e+d*ext),cn,'Large')
    return o
def stubs(l1=120,l2=66):           # short streaks behind the shots that do not start at the core
    o={}
    for n,(sz,cn,x,y,h) in shots.items():
        if n in FAN or n in('ShotUpperLoop','ShotKicker'): continue
        a=math.radians(h); d=np.array((math.sin(a),-math.cos(a))); big=sz=='Large'; e=np.array((x,y),float)-d*(36 if big else 24); l=l1 if big else l2; o[n]=(np.linspace(e-d*l,e,12),cn,sz)
    return o
def vein(rng,p,c,w,cut=True):
    q=p.copy(); t=np.gradient(q,axis=0); n=np.stack((-t[:,1],t[:,0]),1)/(np.hypot(*t.T)[:,None]+1e-6); j=np.array([rng.uniform(-1,1)*w*.9 for _ in q]); j[0]=j[-1]=0; q=q+n*j[:,None]; o=''
    if cut: o+=PL(q,INK,w*2.3)+PL(q,rgb(mul(c,.35)),w*1.6)
    o+=PL(q,rgb(c),w*2.6,'filter="url(#gl)" opacity=".75"')+PL(q,rgb(c),w)+PL(q,rgb(mix(c,(255,255,255),.75)),w*.35)
    for i in range(4,len(q)-3,5):
        s=rng.choice((-1,1)); e=q[i]+n[i]*s*w*rng.uniform(2.5,4.5)+t[i]*.8; m=(q[i]+e)/2+t[i]*.3; o+=PL([q[i],m,e],INK,w*.9)+PL([q[i],m,e],rgb(c),w*.35)
    return o
def rail(rng,p,wide=58,gap=17):
    seg=np.r_[0,np.cumsum(np.hypot(*np.diff(p,axis=0).T))]; N=max(3,int(seg[-1]/25)); S=np.linspace(0,seg[-1],N); q=np.stack([np.interp(S,seg,p[:,i]) for i in(0,1)],1); t=np.gradient(q,axis=0); t/=np.hypot(*t.T)[:,None]; n=np.stack((-t[:,1],t[:,0]),1); o=PL(q,'#000',wide*.95,'opacity=".28" filter="url(#sh)"')
    for a,u,v in zip(q,t,n):
        r=rng.uniform(-.09,.09); u2=u*math.cos(r)+v*math.sin(r); v2=-u*math.sin(r)+v*math.cos(r); h=wide/2*rng.uniform(.9,1.08); o+=bevel([a-u2*8-v2*h,a+u2*8-v2*h,a+u2*8+v2*h,a-u2*8+v2*h],3.5,mul((134,86,50),rng.uniform(.85,1.15)),2.5)
    for s in(-1,1): g=q+n*s*gap; o+=PL(g,INK,9)+PL(g,'#8b92a3',5.5)+PL(g+L*1.2,'#d5dbe6',1.8)
    return o
def beam(rng,a,b,w,c=(128,80,46)):
    a,b=np.array(a,float),np.array(b,float); u=(b-a)/np.hypot(*(b-a)); v=np.array((-u[1],u[0]))*w/2; o=bevel([a-v,b-v,b+v,a+v],6,c,4) if 0 else P([a-v,b-v,b+v,a+v],rgb(c),INK,5)
    up=v if np.dot(v,L)>0 else -v; o+=P([a+up,b+up,b+up*.62,a+up*.62],rgb(mul(c,1.3)))+P([a-up,b-up,b-up*.62,a-up*.62],rgb(mul(c,.6)))
    for k in range(5): s=rng.uniform(.02,.7); e=s+rng.uniform(.12,.28); z=rng.uniform(-.5,.5); o+=PL([a+(b-a)*s+v*z,a+(b-a)*e+v*z],rgb(mul(c,.62)),2)
    return o
def plate(x,y,r=17): return P([(x+r*math.cos(k*math.pi/3),y+r*math.sin(k*math.pi/3)) for k in range(6)],'#767d8c',INK,4)+f'<circle cx="{x}" cy="{y}" r="{r*.42}" fill="#c2c8d4" stroke="{INK}" stroke-width="2"/>'
def noise(th,s): return 1+.09*math.sin(3*th+s)+.06*math.sin(7*th+2.1*s)+.04*math.sin(13*th+s*.7)
def edges(y): # rough inner limits of the side rock
    return 128+16*math.sin(y/71)+12*math.sin(y/29+1), 800+16*math.sin(y/63+2)+11*math.sin(y/27)
GOLD=(176,124,58); BRN=(118,78,46)
def border(rng,wide=0,top=330):
    def col(p):
        x,y=p; l,r=edges(y); d=min(x-l-wide,r-wide-x,y-top-22*math.sin(x/60))
        if x>872 or y>1400+14*math.sin(x/9): return None
        if d>0: return None
        return mix(GOLD,BRN,min(1,-d/75))
    return rocks(rng,46,(0,0,890,2000),col)
def loose(rng,n,reg):
    o=''
    for _ in range(n*6):
        x,y=rng.uniform(120,810),rng.uniform(330,1560)
        if not reg(x,y) : continue
        r=rng.uniform(5,15); k=rng.randint(5,7); o+=bevel([(x+r*rng.uniform(.75,1.1)*math.cos(a),y+r*rng.uniform(.7,1.05)*math.sin(a)) for a in np.linspace(0,2*math.pi,k,endpoint=False)],r*.35,mul(mix(GOLD,BRN,rng.random()),rng.uniform(.9,1.1)),2.5); n-=1
        if n<=0: break
    return o
def arms(d): return [(CX+d*math.sin(math.radians(a)),CY-d*math.cos(math.radians(a))) for a in(300,60,180)]
def coreglow(r,o=.8): return f'<circle cx="{CX}" cy="{CY}" r="{r}" fill="#8f5bff" opacity="{o}" filter="url(#big)"/><circle cx="{CX}" cy="{CY}" r="{r*.55}" fill="#d9c8ff" opacity="{o}" filter="url(#big)"/>'
