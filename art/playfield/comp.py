import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from PIL import Image
from lib import *
from route import R_
from mana import well
import gems,lantern,miner,carts,spots
shots=json.load(open(A+'/data/shots43.json'))
near=lambda x,y:float(np.hypot(*(R_-(x,y)).T).min())
I=json.load(open(A+'/../raw/set1/cut/index.json')); INS=json.load(open(A+'/data/ins42.json')); R=random.Random(4)
def img(n,x,y,w,rot=0,flip=False,h=None,extra=''):   # centre, width in table units
    iw,ih=I[n]; h=h or w*ih/iw; return f'<image href="../raw/set1/cut/{n}.png" x="{-w/2:.1f}" y="{-h/2:.1f}" width="{w:.1f}" height="{h:.1f}" preserveAspectRatio="none" transform="translate({x:.1f} {y:.1f}) rotate({rot:.1f}){" scale(-1 1)" if flip else ""}" {extra}{CF if n.startswith('rocks2') else ''}/>'
CF=' style="filter:hue-rotate(13deg) saturate(.62) brightness(1.04)"'
G=lambda f,b,e='':f'<g filter="url(#{f})" {e}>{b}</g>'
ROCK=[n for n in I if n.startswith(('rocks1','rocks2'))]; big=[n for n in ROCK if min(I[n])>170]; small=[n for n in ROCK if min(I[n])<=170]
BRD=[n for n in I if n in('props0_6','props0_7','props0_8','props0_9','props3_2','props3_8','props1_6')]
# --- cave floor with a broken edge
def low(x): return 1548+15*math.sin(x/37)+9*math.sin(x/13)-.0000000085*abs(x-CX)**4-.0006*(x-CX)**2
def jag(a,b,n,k): return [(a[0]+(b[0]-a[0])*i/n+R.uniform(-k,k),a[1]+(b[1]-a[1])*i/n+R.uniform(-k,k)) for i in range(n)]
fl=[(16,290),(868,290),(868,2162),(16,2162)]
pts=' '.join('%.1f,%.1f'%p for p in fl)
floor=f'<linearGradient id="lg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#000"/><stop offset="1" stop-color="#fff"/></linearGradient><mask id="lm" maskUnits="userSpaceOnUse" x="0" y="1380" width="952" height="800"><rect x="0" y="1400" width="952" height="150" fill="url(#lg)"/><rect x="0" y="1549" width="952" height="620" fill="#fff"/></mask><clipPath id="fc"><polygon points="{pts}"/></clipPath><polygon points="{pts}" fill="#000" filter="url(#ds)" stroke="{INK}" stroke-width="9" stroke-linejoin="round"/><g clip-path="url(#fc)"><g filter="url(#fl)"><image href="../raw/set1/floor0.png" x="8" y="285" width="912" height="1305" preserveAspectRatio="none"/></g><g filter="url(#fl2)" mask="url(#lm)"><image href="../raw/set1/floor3.png" x="-890" y="1180" width="910" height="1365" preserveAspectRatio="none" transform="scale(-1 1)"/></g>'
def glow(x,y,r,c,o): return f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r}" fill="{rgb(c)}" opacity="{o}" filter="url(#big)"/>'
ar=dict(zip(('teal','violet','cobalt'),arms(150)))
LOAD={c:carts.places()[f'Cart{c}2'] for c in('Teal','Purple','Cobalt')}
floor+='<g style="mix-blend-mode:screen">'+glow(*LOAD['Teal'],150,TEAL,.30)+glow(*LOAD['Purple'],150,VIO,.36)+glow(*LOAD['Cobalt'],140,COB,.34)+glow(400,470,120,VIO,.25)+glow(690,560,100,COB,.22)+glow(437,1730,190,VIO,.2)+glow(437,1915,120,COB,.16)+'</g>'
# a blue seam in the rock: everything above the crack that runs from the left orbit down to the Mana Well, and on under the
# wooden deck. The rock keeps its texture, only its color turns blue; past the crack it fades back into the purple
SEAM=[(112,676),(168,700),(252,746),(335,728),(419,811),(438,885),(475,894),(512,941),(549,1006),(633,1039),(705,1075)]
_sp=' '.join(f'{x},{y}' for x,y in SEAM+[(800,1000),(880,620),(880,250),(60,250),(40,640)])
floor+=('<filter id="seam" x="-10%" y="-10%" width="120%" height="120%"><feGaussianBlur stdDeviation="9"/></filter>'
        f'<polygon points="{_sp}" fill="#4f72c9" opacity=".14" filter="url(#big)" style="mix-blend-mode:color"/>'
        f'<polygon points="{_sp}" fill="#4f72c9" opacity=".26" filter="url(#seam)" style="mix-blend-mode:color"/>')
floor+=f'<polygon points="{pts}" fill="none" stroke="#05030a" stroke-width="46" opacity=".55" filter="url(#sh)"/></g>'
# --- mine cart tracks made of the painted planks
def track(p,wide=60,gap=17):
    seg=np.r_[0,np.cumsum(np.hypot(*np.diff(p,axis=0).T))]; N=max(3,int(seg[-1]/27)); S=np.linspace(0,seg[-1],N); q=np.stack([np.interp(S,seg,p[:,i]) for i in(0,1)],1); t=np.gradient(q,axis=0); t/=np.hypot(*t.T)[:,None]; n=np.stack((-t[:,1],t[:,0]),1); o=''
    for a,u in zip(q,t): b=R.choice(BRD); o+=img(b,a[0],a[1],R.uniform(16,20),math.degrees(math.atan2(u[1],u[0]))+R.choice((0,180))+R.uniform(-6,6),R.random()<.5,wide*R.uniform(.94,1.12))
    o=G('ds2',o); r=''
    pf=p[::3]; tf=np.gradient(pf,axis=0); tf/=np.hypot(*tf.T)[:,None]; nf=np.stack((-tf[:,1],tf[:,0]),1)
    for s in(-1,1): g=pf+nf*s*gap; r+=PL(g,INK,9.5)+PL(g,'#59606f',6)+PL(g,'#7d8799',4)+PL(g+L*1.1,'#c9d1de',1.5)
    for a,m in list(zip(q,n))[::2]:
        for s in(-1,1): c=a+m*s*(gap+6.5); r+=f'<circle cx="{c[0]:.1f}" cy="{c[1]:.1f}" r="2.6" fill="#8a5638" stroke="{INK}" stroke-width="1.6"/>'
    return o+G('ds3',r)
rails=track(R_,64,17)
def stop():   # where the left shot comes out the rails end: a timber buffer across them, and rocks the carts knocked loose
    e=R_[0]; u=R_[0]-R_[8]; u/=np.hypot(*u); n=np.array((-u[1],u[0])); a=math.degrees(math.atan2(u[1],u[0])); Q=random.Random(17)
    o=''.join(img('props0_6',*(e-u*7+n*s*27),15,a,False,24) for s in(-1,1))      # the two posts
    o+=img('props3_0',*(e+u*2),20,a,False,84)                                     # the beam
    rocks=[(e+n*s*(42+Q.uniform(0,14))+u*Q.uniform(-22,6),Q.uniform(14,26)) for s in(-1,1) for _ in range(3)]
    return G('ds2',''.join(img(Q.choice(small),x,y,w,Q.uniform(-40,40),Q.random()<.5) for (x,y),w in rocks))+G('ds',f'<g style="filter:brightness(1.7) saturate(.95)">{o}</g>')
# --- flush timber floor under the upper flipper shot: no shadow, boards run along the shot
DK=np.array([(284,432),(356,352),(632,352),(648,411),(652,503),(706,532),(806,630),(792,706),(766,796),(640,728),(509,636),(380,524)],float)
LONG=['props3_0','props2_2','props3_1']; a=math.radians(37.5); u=np.array((math.cos(a),math.sin(a))); v=np.array((-u[1],u[0])); c0=np.array((540.,560.)); dk=''; t=-330
while t<330:
    w=R.uniform(33,41); q=-460+R.uniform(0,170)
    while q<460:
        l=R.uniform(190,300); c=c0+u*(q+l/2)+v*(t+w/2); dk+=img(R.choice(LONG),c[0],c[1],w*1.3,37.5-90+R.choice((0,180))+R.uniform(-.5,.5),R.random()<.5,l+6); q+=l
    t+=w
dp=' '.join('%.0f,%.0f'%tuple(p) for p in DK); fr=''; N=len(DK)
for i in range(N):
    p,q=DK[i],DK[(i+1)%N]; d=np.hypot(*(q-p)); m=(p+q)/2; fr+=img(R.choice(('props3_0','props2_2','props3_1')),m[0],m[1],19,math.degrees(math.atan2(*(q-p)[::-1]))+90,False,d+15)
nails=''.join(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="4.2" fill="#7d8799" stroke="{INK}" stroke-width="2"/><circle cx="{x-1:.0f}" cy="{y-1.3:.0f}" r="1.4" fill="#d5dce8"/>' for x,y in DK)
deckart=f'<clipPath id="dc"><polygon points="{dp}"/></clipPath><polygon points="{dp}" fill="#6b4a33" stroke="{INK}" stroke-width="24" stroke-linejoin="round"/><g clip-path="url(#dc)"><g style="filter:brightness(1.95) saturate(.92)">{dk}</g></g><g style="filter:brightness(1.6)">{fr}</g>{nails}'
# --- plank walkways down both outlanes to the drain
def deck(P,wide,step=23,j=.06):
    P=np.array(P,float); seg=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]; S=np.arange(0,seg[-1],step); q=np.stack([np.interp(S,seg,P[:,i]) for i in(0,1)],1); t=np.gradient(q,axis=0); o=''
    for a,u in zip(q,t): o+=img(R.choice(BRD),a[0]+R.uniform(-2,2),a[1],step*R.uniform(1.05,1.2),math.degrees(math.atan2(u[1],u[0]))+R.choice((0,180))+R.uniform(-3,3),R.random()<.5,wide*R.uniform(1-j,1+j))
    return G('ds2',o)
walk=deck([(62,1712),(130,1748),(250,1830),(392,1925)],124,21,.1)+deck([(812,1712),(744,1748),(625,1830),(482,1925)],124,21,.1)+deck([(50,1410),(50,1745)],72,21)+deck([(822,1410),(822,1745)],72,21)
# --- energy on the lanes: wild lightning on both outlanes, a calm teal vein on both inlanes
VAR=os.environ.get('VAR','B')
bolts=''
def vein(P):
    V=random.Random(12); q=[]
    for a,b in zip(P,P[1:]):
        for i in range(5): q.append((a[0]+(b[0]-a[0])*i/5+V.uniform(-4.5,4.5),a[1]+(b[1]-a[1])*i/5))
    q.append(P[-1]); o=PL(q,'#19d8e6',30,'opacity=".30" filter="url(#gl)" style="mix-blend-mode:screen"')+PL(q,INK,9)+PL(q,'#1e9fb0',5.4)+PL(q,'#b9fbff',2)
    for i in range(3,len(q)-2,4):
        s_=1 if i%8==3 else -1; e=[q[i],(q[i][0]+9*s_,q[i][1]+9),(q[i][0]+12*s_,q[i][1]+21)]; o+=PL(e,INK,6)+PL(e,'#1e9fb0',3)+PL(e,'#b9fbff',1)
    return o
IN=[(130,1452),(128,1530),(134,1620),(146,1690),(190,1735),(250,1775)]
# --- rocks: packed border, rubble on the broken edge
def pile(P,s0,s1,src): return ''.join(img(R.choice(src),x+R.uniform(-8,8),y+R.uniform(-8,8),R.uniform(s0,s1),R.uniform(-28,28),R.random()<.5) for x,y in P)
B=[]
for row in range(4):
    d=row*42
    for y in range(300,1400,44): l,r=edges(y); B.append((3-row,l-26-d,y+R.uniform(-9,9))); B.append((3-row,r+26+d,y+R.uniform(-9,9)))
for row in range(8):
    for x in range(-10,880,50): B.append((0,x+25*(row%2),300-row*44+12*math.sin(x/60)))
B=[b for b in B if near(b[1],b[2])>62]
B.sort(key=lambda q:q[0]); bd='<clipPath id="pc"><rect x="0" y="0" width="866" height="2162"/></clipPath><g clip-path="url(#pc)">'+''.join(G('ds2',pile([(x,y) for k,x,y in B if k==m and x<862],58,92,big)) for m in range(4))+'</g>'
rub=[]; 
for y in range(320,1400,30):
    l,r=edges(y); rub+=[(l+12+R.uniform(0,12),y),(r-12-R.uniform(0,12),y+12)]
rub=[q for q in rub if near(*q)>44]; edge=G('ds2',pile(rub,15,38,small))
stray=G('ds2',pile([(118,1440),(148,1462),(752,1448),(722,1474),(282,1700),(262,1722),(300,1738),(590,1700),(612,1722),(566,1742),(330,1672),(548,1668),(360,1850),(520,1848)],12,30,small)+pile([(700,950),(740,872),(300,1112),(262,1088),(335,1060),(372,1084),(618,1012),(300,765),(596,1108),(590,848),(745,905)],11,27,small))
def spill():   # a rock fall below the right helix: from the curved guide, over the square corner of the cave floor and that of the wooden deck. Small rocks where it ends
    Q=random.Random(31); P=[]
    end=np.array([(536,346),(576,357),(612,354),(630,396),(622,450),(638,512),(684,556),(742,588),(800,606)],float)      # where it ends on the deck
    seg=np.r_[0,np.cumsum(np.hypot(*np.diff(end,axis=0).T))]; e=np.stack([np.interp(np.linspace(0,seg[-1],60),seg,end[:,i]) for i in(0,1)],1)
    for y in range(298,610,17):
        for x in range(540,846,17):
            q=np.array((x+Q.uniform(-8,8),y+Q.uniform(-8,8))); k=np.hypot(*(e-q).T); i=int(k.argmin()); t=e[min(i+1,59)]-e[max(i-1,0)]; o=q-e[i]
            if t[0]*o[1]-t[1]*o[0]<0: P.append((*q,min(66,17+k[i]*.62)*Q.uniform(.85,1.2)))
    P+=[(x+Q.uniform(-9,9),y+Q.uniform(-9,9),Q.uniform(46,72)) for y in range(0,600,26) for x in range(846,960,26)]     # and out to the guide
    P+=[(*(e[Q.randrange(60)]+(Q.uniform(-20,4),Q.uniform(-2,16))),Q.uniform(9,16)) for _ in range(16)]     # a few that rolled further
    P.sort(key=lambda p:-p[2]); return G('ds2',''.join(img(Q.choice(small if w<24 else big),x,y,w,Q.uniform(-40,40),Q.random()<.5) for x,y,w in P))
GEO=[(346,352),(348,300),(351,245),(366,211),(391,200),(416,211),(432,245),(436,290),(444,326),(452,350),(424,341),(398,347),(372,341)]    # the floor under the center crystal, inside its guide
def geode():   # it is the inside of a geode: small crystals all around, blue in the middle, and a broken crust of rock where the ball comes in
    Q=random.Random(7); pt=' '.join(f'{x},{y}' for x,y in GEO); o=''
    ring=[(391+a*math.sin(t),272+b*math.cos(t),w,-math.degrees(t),a) for a,b,w,n in((52,82,50,15),(34,56,46,11),(14,30,44,6)) for t in(2*math.pi*(i+.5*(a==34))/n for i in range(n))]
    for x,y,w,r,a in ring+[(391,272,44,0,0)]: o+=img(Q.choice(('crystal3_violet','crystal3_violet','crystal2_violet') if a>20 else ('crystal3_cobalt','crystal3_violet','crystal3_cobalt')),x+Q.uniform(-4,4),y+Q.uniform(-4,4),w*Q.uniform(.85,1.15),r+Q.uniform(-25,25),Q.random()<.5)     # the points face the middle
    top=[(x,336+9*math.sin(x/11)+Q.uniform(-4,4),Q.uniform(11,18)) for x in range(350,452,9)]; low=[(x,350+Q.uniform(-4,4),Q.uniform(20,34)) for x in range(342,460,13)]
    crust=''.join(img(Q.choice(small),x+Q.uniform(-4,4),y,w,Q.uniform(-60,60),Q.random()<.5) for x,y,w in top+low)
    return (f'<clipPath id="geo"><polygon points="{pt}"/></clipPath><polygon points="{pt}" fill="#1a0c2e" stroke="#07050a" stroke-width="14" stroke-linejoin="round"/>'
            f'<g clip-path="url(#geo)">{G("ds2",o)}<polygon points="{pt}" fill="none" stroke="#0a0416" stroke-width="22" opacity=".6" filter="url(#sh)"/></g>{G("ds2",crust)}')
def wob(a):
    q=np.array(a).T; t=np.gradient(q,axis=0); n=np.stack((-t[:,1],t[:,0]),1)/(np.hypot(*t.T)[:,None]+1e-6); k=np.array([R.uniform(3,11)*(1 if i%2 else -1)*(R.random()<.75) for i in range(len(q))]); return q+n*k[:,None]+t*np.array([R.uniform(-.3,.3) for _ in q])[:,None]
crack=''
# --- crystals, props
cx,cy,cw,ch=carts.box(); HW,HX,HY=104,584,1482   # the helmet: width, middle
SIGN_H=76   # every painted sign is this tall, so their boards and letters look the same size
def board(name,x,y,rot):   # a sign from set8, nailed up crooked
    w,h=Image.open(f'{A}/../raw/set8/cut/{name}.png').size; W=SIGN_H*w/h; return G('ds',f'<image href="../raw/set8/cut/{name}.png" x="{-W/2:.1f}" y="{-SIGN_H/2:.1f}" width="{W:.1f}" height="{SIGN_H}" preserveAspectRatio="none" transform="translate({x} {y}) rotate({rot})" style="filter:brightness(1.1)"/>')
cr=board('sign',278,1497,-7)+board('crystals',615,955,11)+G('ds',f'<image href="../raw/set6/cut/carts.png" x="{cx:.1f}" y="{cy:.1f}" width="{cw:.1f}" height="{ch:.1f}" preserveAspectRatio="none" style="filter:brightness(1.08)"/><image href="../raw/set6/cut/helmet.png" x="{HX-HW/2:.1f}" y="{HY-HW*284/333/2:.1f}" width="{HW}" height="{HW*284/333:.1f}" preserveAspectRatio="none" style="filter:brightness(1.08)"/>')
sm=G('ds',''.join(img('crystal2_'+c,x,y,w,r) for c,x,y,w,r in(('violet',132,1262,62,-30),('teal',792,1300,66,40),('violet',816,708,54,10),('cobalt',800,420,60,70))))
BR='style="filter:brightness(1.25) saturate(1.12)"'
def spark(n,x,y,w,rot):   # one crystal piece, blue below and pink above
    a=img(n,x,y,w,rot,False,None,'style="filter:hue-rotate(-38deg) saturate(1.2) brightness(1.15)"'); b=img(n,x,y,w,rot,False,None,'style="filter:hue-rotate(42deg) saturate(1.25) brightness(1.2)"')
    k=f'sp{x}{y}'; return f'<linearGradient id="{k}g" x1="0" y1="1" x2="0" y2="0"><stop offset=".3" stop-color="#000"/><stop offset=".75" stop-color="#fff"/></linearGradient><mask id="{k}" maskUnits="userSpaceOnUse" x="{x-w}" y="{y-w}" width="{2*w}" height="{2*w}"><rect x="{x-w}" y="{y-w}" width="{2*w}" height="{2*w}" fill="url(#{k}g)"/></mask>{a}<g mask="url(#{k})">{b}</g>'
def stats():   # behind the playfield multiplier: a crystal behind 2X, 3X and 4X, each one a different piece
    o=''
    for n,piece,w in(('Bonus2X','crystal1_violet',78),('Bonus3X','crystal2_violet',70),('Bonus4X','crystal3_violet',74)):
        x,y=INS[n]['x'],INS[n]['y']; o+=img(piece,x,y-9,w,0,False,None,'style="filter:saturate(.22) brightness(1.7) contrast(1.06)"')
    return G('ds',o)
LN=json.load(open(A+'/data/lantern.json'))
pr=G('ds',f'<image href="../props/lantern.png" x="{LN["x"]}" y="{LN["y"]}" width="{LN["w"]}" height="{LN["h"]}" preserveAspectRatio="none" {BR}/>'+'')+G('ds',img('props1_5',458,1748,122,38)+img('props1_5',416,1748,122,-38,True))
plank=G('ds',img('props3_0',437,1610,66,90.6,False,250))
# --- dark seat under every insert so it reads over busy art
R2=random.Random(21)
def rubble():
    P=[]
    for x0,s in((0,1),(874,-1)):
        X_=lambda x:x0+s*x
        for y in range(1402,1735,21): w=R2.choice((20,24,30,38,46)); P.append((X_(26-w*.22+R2.uniform(-2,4)),y+R2.uniform(-5,5),w))
        for row,n in((2,9),(1,11),(0,15)):
            for k in range(n): t=(k+R2.uniform(-.3,.3))/(n-1); w=R2.choice((20,26,34,44,54)) if row<2 else 60; P.append((X_(24+t*285-row*13),1742+t*212+row*20+R2.uniform(-6,4)+w*.12,w))
        for k in range(12): t=R2.random(); P.append((X_(40+t*250+R2.uniform(-4,14)),1722+t*186+R2.uniform(-8,10),R2.uniform(9,17)))
        for k in range(5): P.append((X_(R2.uniform(36,72)),R2.uniform(1410,1720),R2.uniform(8,13)))
    P.sort(key=lambda p:-p[2]); return G('ds2',''.join(img(R2.choice(small if w<18 else big),x,y,w,R2.uniform(-40,40),R2.random()<.5) for x,y,w in P))
lanes=rubble()
if VAR=='B':
    lanes+=G('ds2','<image href="../props/fuse.png" x="0" y="1380" width="952" height="620" preserveAspectRatio="none" style="filter:brightness(1.12)"/>')
    tnt=lambda x,f:img('new10_5' if 0 else TN,x,1902,94,-12 if f else 12,f,None,'style="filter:brightness(1.35) saturate(1.1)"')
    TN=next(n for n in('new9_2',) if n in I); lanes+=G('ds',tnt(357,True)+tnt(517,False))
sign=board('keepout',437,1758,0)
# on-theme shot markers: rope at the shaft, rock spill and shovel at the center orbit, steel beams at the right lane
def beam(x,y,l,rot,w=17):
    t=img('props1_2',0,0,w*1.5,0,False,l*1.1,'style="filter:grayscale(1) brightness(3.1) contrast(.85)"'); h=l/2; k=w/2
    riv=''.join(f'<circle cx="{a}" cy="{b:.0f}" r="1.9" fill="#aab2c2" stroke="{INK}" stroke-width="1.3"/>' for a in(-k+3.4,k-3.4) for b in np.linspace(-h+9,h-9,5))
    rust=''.join(f'<ellipse cx="{RB.uniform(-k,k):.0f}" cy="{RB.uniform(-h,h):.0f}" rx="{RB.uniform(3,6):.1f}" ry="{RB.uniform(6,14):.1f}" fill="#9a5226" opacity=".42"/>' for _ in range(6))
    return f'<g transform="translate({x} {y}) rotate({rot})"><clipPath id="bm{x}"><rect x="{-k}" y="{-h}" width="{w}" height="{l}"/></clipPath><rect x="{-k}" y="{-h}" width="{w}" height="{l}" fill="#6f7889" stroke="{INK}" stroke-width="6"/><g clip-path="url(#bm{x})">{t}<rect x="{-k}" y="{-h}" width="{w}" height="{l}" fill="#7f8aa0" opacity=".45"/>{rust}<rect x="{-2.6}" y="{-h}" width="5.2" height="{l}" fill="#2b2f3a" opacity=".75"/><rect x="{-k}" y="{-h}" width="1.8" height="{l}" fill="#dbe2ee" opacity=".8"/></g>{riv}</g>'
RB=random.Random(5)
def marks():
    # two ropes beside the arrow of the hoist, parallel to it. The picture holds both, each leaning its own way
    x,y,h=shots['ShotHoist'][2:]; a=math.radians(h); up=np.array((math.sin(a),-math.cos(a))); rt=np.array((-up[1],up[0])); o=''
    for i,(cut,top,foot,side) in enumerate((('0,560 235,560 383,990 0,990',(216,626),(319,939),-44),('235,560 952,560 952,990 383,990',(296,616),(405,915),51))):
        top,foot=np.array(top),np.array(foot); lean=math.degrees(math.atan2(*(foot-top))); to=np.array((x,y))-up*71+rt*side
        o+=(f'<clipPath id="rope{i}"><polygon points="{cut}"/></clipPath><g transform="translate({to[0]:.1f} {to[1]:.1f}) rotate({h}) scale(1 1.1) rotate({lean:.1f}) translate({-foot[0]} {-foot[1]})">'
            f'<image clip-path="url(#rope{i})" href="../props/rope43.png" x="0" y="560" width="952" height="420" preserveAspectRatio="none" style="filter:brightness(1.15)"/></g>')
    o=G('ds',o+img('props0_4',*(np.array((x,y))-up*71-rt*44+(11,26)),52,-30))
    P=[]; Q=random.Random(9)
    for cx,n in((532,30),(634,24)):
        for k in range(n): t=Q.random()**1.5; P.append((cx+Q.uniform(-24,24)*(1-.4*t),352+t*165,Q.uniform(26,50)*(1-.62*t)))
    P.sort(key=lambda p:-p[2]); o+=G('ds2',''.join(img(Q.choice(small if w<19 else big),x,y,w,Q.uniform(-40,40),Q.random()<.5) for x,y,w in P))
    TB='style="filter:brightness(1.7) saturate(1.1)"'
    o+=G('ds',img('new9_3',531,497,150,122,False,None,TB)+beam(716,628,128,15)+beam(735,646,112,20.5,15))
    o+=G('ds2',img('props0_6',656,686,34,-52.5,False,134,'style="filter:brightness(1.75) saturate(.95)"'))
    return o
KEY=os.environ.get('KEY','wb')
def seat():
    o='';bl='';wh=''
    for n,d in INS.items():
        if n.startswith('Lane'): continue   # the outlanes are small diamonds (spots.py), the inlanes have no inserts
        if 'rad' in d:
            c=lambda r,f:f'<circle cx="{d["x"]}" cy="{d["y"]}" r="{r}" fill="{f}"/>'; bl+=c(d['rad']+6.6,'#07050a'); wh+=c(d['rad']+3.2,'#fff')+c(d['rad']+.6,INK)
        else: q=[(d['x']+a,d['y']+b) for a,b in d['pts']]; bl+=P(q,'#07050a','#07050a',13.5); wh+=P(q,'#fff','#fff',6.6)+P(q,INK,INK,1.4)
    for g in gems.places().values(): q=gems.outline(*g); bl+=P(q,'#07050a','#07050a',14); wh+=P(q,'#fff','#fff',7)+P(q,INK,INK,1.4)
    for m in carts.places().values(): q=carts.outline(m); bl+=P(q,'#07050a','#07050a',11); wh+=P(q,'#fff','#fff',5.5)+P(q,INK,INK,1.2)
    for x,y in miner.places().values():
        c=lambda r,f:f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r}" fill="{f}"/>'; r=miner.RADIUS; bl+=c(r+4.6,'#07050a'); wh+=c(r+2.3,'#fff')+c(r+.5,INK)
    for n in lantern.SIGNS: q=lantern.sign(n); bl+=P(q,'#07050a','#07050a',14); wh+=P(q,'#fff','#fff',7)+P(q,INK,INK,1.4)
    for n in spots.SHAPES: q=spots.outline(n); bl+=P(q,'#07050a','#07050a',13); wh+=P(q,'#fff','#fff',6.5)+P(q,INK,INK,1.4)
    for n,(sz,c,x,y,h) in shots.items():
        if n in spots.SHAPES+spots.NONE: continue
        l,w=(40,23) if sz=='Large' else (27,16.5); a=math.radians(h); u=np.array((math.sin(a),-math.cos(a))); v=np.array((-u[1],u[0])); e=np.array((x,y)); T=[e+u*l,e-u*l+v*w,e-u*l-v*w]; big=sz=='Large'; bl+=P(T,'#07050a','#07050a',(21.5 if big else 18) if KEY=='wb' else (17 if big else 14)); wh+=P(T,'#fff','#fff',10 if big else 8.5)+P(T,INK,INK,2.5) if KEY=='wb' else ''
    return f'<g opacity=".8" filter="url(#sh)">{o}{bl}</g>'+bl+o+wh
# --- unprinted wood under every plastic, guide and fixed machine, with a black keyline
BARE=json.load(open(A+'/data/bare.json'))
BARE|={'P'+k:[p['pts'],13] for k,p in json.load(open(A+'/data/plastics.json')).items()}     # the plastics over the rubbers, see plastics.py
def bare():
    f=lambda p:' '.join('%.1f,%.1f'%tuple(q) for q in p)
    k=''.join(f'<polygon points="{f(p)}" fill="#07050a" stroke="#07050a" stroke-width="{w}" stroke-linejoin="round"/>' for p,w in BARE.values())
    c=''.join(f'<polygon points="{f(p)}"/>' for p,w in BARE.values())
    e=''.join(f'<polygon points="{f(p)}" fill="none" stroke="#07050a" stroke-width="{w}" stroke-linejoin="round"/>' for p,w in BARE.values())
    return f'{k}<clipPath id="bare">{c}</clipPath><g clip-path="url(#bare)"><image href="wood.jpg" width="{W}" height="{H}" preserveAspectRatio="none"/></g>{e}'
cg=coreglow(88,.85)
title='<ellipse cx="478" cy="1000" rx="175" ry="92" fill="#8a4dff" opacity=".42" filter="url(#big)" style="mix-blend-mode:screen"/>'+img('title37',478,1000,326,0,False,None,'style="filter:brightness(1.1) saturate(1.2)"')
D='''<defs>'''+''.join(f'<filter id="{i}" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="{d}" dy="{d*1.5}" stdDeviation="{b}" flood-color="#08040e" flood-opacity="{o}"/></filter>' for i,d,b,o in(('ds',5,7,.75),('ds2',2.5,3,.7),('ds3',1.5,1.5,.7)))+'''<filter id="dsk" x="-5%" y="-5%" width="110%" height="125%"><feDropShadow dx="5" dy="20" stdDeviation="13" flood-color="#04020a" flood-opacity=".92"/></filter><filter id="gl"><feGaussianBlur stdDeviation="9"/></filter><filter id="sh" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="6"/></filter><filter id="big" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="30"/></filter><filter id="fl"><feColorMatrix values="1.75 .14 .12 0 .045  .06 1.38 .08 0 .025  .10 .08 1.62 0 .065  0 0 0 1 0"/></filter><filter id="fl2"><feColorMatrix values="1.5 .12 .16 0 .05  .05 1.12 .08 0 .025  .10 .10 1.55 0 .075  0 0 0 1 0"/></filter></defs>'''
open(A+'/'+os.environ.get('OUT','M4')+'.html','w').write(f'<body style="margin:0;background:#000"><svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" style="display:block;isolation:isolate">{D}<image href="wood.jpg" width="{W}" height="{H}" preserveAspectRatio="none"/>{floor}{crack}{deckart}{bolts}{edge}{bd}<g style="filter:brightness(1.3)">{rails}</g>{stop()}{stray}{spill()}{geode()}<g style="filter:brightness(1.22)">{plank}{pr}</g><g style="filter:brightness(1.2) saturate(1.08)">{sm}{cr}{stats()}</g>{well(os.environ.get('HOT')=='1')}<g><rect x="861" y="560" width="68" height="1185" fill="#1b1416" opacity=".8"/></g>{marks()}{sign}{lanes}{bare()}{seat()}</svg>'); print('ok')
