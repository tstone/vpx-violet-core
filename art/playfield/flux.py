import numpy as np, math, random, zlib, struct, os
from lib import P,PL,bevel,rgb,mul,mix,INK
MX,MY=696,1112; TG=[(703,1021),(740,1059),(765,1106),(776,1157)]; A=os.path.dirname(os.path.abspath(__file__))
pt=lambda r,b:(MX+r*math.sin(math.radians(b)),MY-r*math.cos(math.radians(b)))   # bearing: 0 up the table, clockwise
brg=[math.degrees(math.atan2(x-MX,MY-y)) for x,y in TG]
def png(fn,a): h,w=a.shape[:2]; raw=b''.join(b'\0'+(a[i]*255).clip(0,255).astype(np.uint8).tobytes() for i in range(h)); c=lambda t,d:struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)); open(fn,'wb').write(b'\x89PNG\r\n\x1a\n'+c(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0))+c(b'IDAT',zlib.compress(raw,6))+c(b'IEND',b''))
def swirl(fn,hot):
    n=720; g=(np.arange(n)+.5)/n*160-80; X,Y=np.meshgrid(g,g); r=np.hypot(X,Y); t=np.arctan2(Y,X); w=t*3+r*.115+.5*np.sin(t*5+r*.09)+.28*np.sin(t*11-r*.2)
    v=.5+.5*np.sin(w); v=v*.75+.25*(.5+.5*np.sin(t*7+r*.21+1)); tones=np.array([(.10,.03,.22),(.27,.08,.52),(.50,.20,.86),(.22,.66,.86),(.60,.97,.98)]) if hot else np.array([(.07,.03,.15),(.16,.06,.32),(.30,.13,.54),(.17,.36,.52),(.34,.62,.70)])
    e=np.array([.26,.50,.74,.90]); k=np.digitize(v,e); c=tones[k]; d=np.min([np.abs(v-q) for q in e[:3]],0); line=np.clip(1-d/.022,0,1)[...,None]*.75; c=c*(1-line)+np.array((.04,.015,.09))*line
    c=c*np.clip(1.25-np.clip((r-58)/14,0,1)*.7,0,1.2)[...,None]; png(fn,np.dstack([c.clip(0,1),np.ones_like(r)]))
def arcband(r0,r1,b0,b1,n=40): return [pt(r1,b) for b in np.linspace(b0,b1,n)]+[pt(r0,b) for b in np.linspace(b1,b0,n)]
def bolt(a,b,rng,amp=6,n=6):
    a,b=np.array(a,float),np.array(b,float); d=b-a; m=np.array((-d[1],d[0]))/np.hypot(*d); return [tuple(a+d*i/n+m*(0 if i in(0,n) else amp*(1 if i%2 else -1)*rng.uniform(.5,1))) for i in range(n+1)]
SW=os.environ.get('SW','A'); ON='brightness(1.75) saturate(1.35)'; OFF='brightness(.92) saturate(1.05)'
def pic(n,f): return f'<image href="../raw/set1/cut/{n}.png" x="{MX-110}" y="{MY-110}" width="220" height="220" style="filter:{f}"/>'
def well(H):
    H=os.environ.get('HOT','0'); hot='s' in H   # HOT: s = swirl, 1-4 = bolts
    R=random.Random(9); o=f'<circle cx="{MX}" cy="{MY}" r="96" fill="#7a3dff" opacity=".42" filter="url(#big)" style="mix-blend-mode:screen"/>'
    o+=pic('flux_rim','hue-rotate(-22deg) brightness(1.62) saturate(1.2)')+pic('flux_sw'+SW,ON if hot else OFF)
    # power lines from the targets
    for k,(x,y) in enumerate(TG):
        if k in(1,2): continue
        hot=str(k+1) in H
        a=pt(math.hypot(x-MX,y-MY)+4,brg[k]); z=pt(58,brg[k]); q=bolt(a,z,R,6 if k in(0,3) else 4,6 if k in(0,3) else 4)
        if hot: o+=''.join(PL(q,'#7ff6ff',w,'opacity=".14"') for w in (26,21,17,13))
        o+=PL(q,INK,8)+PL(q,'#37c6dc' if hot else '#2a6c80',4.6)+PL(q,'#f2ffff' if hot else '#5fa9b8',1.8)
    # iron collar
    c=lambda r,w,f,x='':f'<circle cx="{MX}" cy="{MY}" r="{r}" fill="none" stroke="{f}" stroke-width="{w}" {x}/>'
    if 0: o+=c(43,12,'#7ff6ff','opacity=".8" filter="url(#sh)"')
    o+=c(54,21,INK)+c(54,16,'#596274')+c(60.4,2,'#8d98ab')+c(47.6,2.4,'#363c49')
    if 0: o+=f'<circle cx="{MX}" cy="{MY}" r="26" fill="#d8ffff" opacity=".75" filter="url(#sh)"/>'
    o+=f'<circle cx="{MX}" cy="{MY}" r="18" fill="#6d7789" stroke="{INK}" stroke-width="3.5"/>'+c(12.5,2,'#a5b0c2')+f'<circle cx="{MX}" cy="{MY}" r="6" fill="#39404e"/>'
    for b in range(158,345,26): x,y=pt(54,b); o+=f'<circle cx="{x:.1f}" cy="{y:.1f}" r="4.2" fill="#99a4b6" stroke="{INK}" stroke-width="2"/><circle cx="{x-1:.1f}" cy="{y-1.4:.1f}" r="1.4" fill="#e0e6ef"/>'
    # charge segments, one facing each target
    for k,b in enumerate(brg):
        hot=str(k+1) in H
        c=arcband(46.5,61.5,b-13,b+13,12); 
        if hot: o+=''.join(P(c,'#59ecff','#59ecff',w,'opacity=".14"') for w in (26,20,14))
        o+=P(c,'#07050a','#07050a',7)+P(c,'#fff','#fff',3)+P(c,'#8ffaff' if hot else '#246e7c',INK,1.2); m=pt(54,b); u=math.radians(b)
        z=[(1.8,-7),(-4.2,1.2),(-.6,1.2),(-1.8,7),(4.2,-1.6),(.7,-1.6)]; o+=P([(m[0]+p*math.cos(u)-q*math.sin(u),m[1]+p*math.sin(u)+q*math.cos(u)) for p,q in z],'#0b2a33' if hot else '#072028')
    # hazard sign curved under the well
    B0,B1=138,292; o+=P(arcband(82,101,B0,B1),'#07050a','#07050a',6)+P(arcband(82,101,B0,B1),'#e2a21c',INK,2)
    for b in np.arange(B0,B1,7.2):
        if b<B1-3.4: o+=P([pt(82,b),pt(101,b+3.6),pt(101,b+7.2 if b+7.2<B1 else B1),pt(82,min(b+3.6,B1))],'#17111d')
    o+=P(arcband(83.5,99.5,166,264),'#17111d',INK,2)
    a=pt(96.5,260); z=pt(96.5,170); o+=f'<path id="fw" d="M{a[0]:.1f},{a[1]:.1f} A96.5,96.5 0 0 0 {z[0]:.1f},{z[1]:.1f}" fill="none"/><text font-family="Impact" font-size="16" letter-spacing="3.2" fill="{"#cfa6ff" if 1 else ""}" text-anchor="middle"><textPath href="#fw" startOffset="50%">FLUX WELL</textPath></text>'
    return f'<g filter="url(#ds2)">{o}</g>' if not hot else f'<g>{o}</g>'
