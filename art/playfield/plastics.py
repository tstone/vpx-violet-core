"""The picture on the plastics, and the one that lights up over it. The shapes come from data/plastics.json; art/props/scripts/side_bands.py
makes them for the two above the outlanes.

    uv run --with numpy --with pillow art/playfield/plastics.py      makes Plastics and Plastics_Glow in virtual/table/images again. Needs Edge or Chrome
"""
import sys,os; src=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'comp.py')).read(); exec(src[:src.index('# --- cave floor')].replace('__file__','__file__'))
Q=json.load(open(A+'/data/plastics.json')); rr=random.Random(6)
def poly(p): return ' '.join('%.1f,%.1f'%tuple(q) for q in p)
def inside(x,y,p):
    c=False
    for (x1,y1),(x2,y2) in zip(p,p[1:]+p[:1]):
        if (y1>y)!=(y2>y) and x<(x2-x1)*(y-y1)/(y2-y1)+x1: c=not c
    return c
def piece(k,glow):
    rr.seed(ord(k))
    d=Q[k]; p=d['pts']; xs=[q[0] for q in p]; ys=[q[1] for q in p]; col={'L':'cobalt','R':'teal'}[d['side']]; o=''
    R_=[]
    for y in np.arange(min(ys)-4,max(ys)+6,11):
        for x in np.arange(min(xs)-4,max(xs)+6,12): R_.append((x+rr.uniform(-4,4),y+rr.uniform(-4,4),rr.uniform(19,32)))
    rr.shuffle(R_); o+=''.join(img(rr.choice(big),x,y,w,rr.uniform(-40,40),rr.random()<.5) for x,y,w in R_)
    cs={'A':[(70,1300,62,-12),(50,1226,30,30),(92,1262,26,-30)],'B':[(800,1318,58,10),(822,1262,34,-20),(778,1276,26,20)],'D':[(824,772,46,15),(806,812,28,-25)],'C':[]}[k]
    if k=='C': a=math.degrees(math.atan2(1172-992,66-96)); o=G('ds2',img('props0_9',82,1083,30,a-90,False,196,'style="filter:brightness(1.05) saturate(1.35)"')); cs=[(93,1030,20,20),(76,1126,20,-20)]
    o+=G('ds2',''.join(img('crystal3_'+col if w>40 else 'crystal2_'+col,x,y,w,r) for x,y,w,r in cs))
    o=f'<clipPath id="k{k}{glow}"><polygon points="{poly(p)}"/></clipPath><g clip-path="url(#k{k}{glow})"><g style="filter:brightness({1.5 if glow else 1.2})">{o}</g><polygon points="{poly(p)}" fill="none" stroke="#07050a" stroke-width="9" stroke-linejoin="round"/><polygon points="{poly(p)}" fill="none" stroke="#fff" stroke-width="5.4" stroke-linejoin="round"/><polygon points="{poly(p)}" fill="none" stroke="{"#2f6bff" if col=="cobalt" else "#19cdbb"}" stroke-width="2.2" stroke-linejoin="round"/></g>'
    if glow:
        m=''.join(f'<circle cx="{x}" cy="{y}" r="92" fill="url(#hot)"/>' for x,y in d['bulbs']); o=f'<mask id="m{k}" maskUnits="userSpaceOnUse" x="0" y="600" width="952" height="900"><rect x="0" y="600" width="952" height="900" fill="#1a1a1a"/>{m}</mask><g mask="url(#m{k})">{o}</g>'
    return o
D='<defs><radialGradient id="hot"><stop offset="0" stop-color="#fff"/><stop offset=".35" stop-color="#b4b4b4"/><stop offset="1" stop-color="#fff" stop-opacity="0"/></radialGradient>'+'<filter id="ds2" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="1.5" dy="2" stdDeviation="1.6" flood-color="#08040e" flood-opacity=".7"/></filter></defs>'
import subprocess,time; from pathlib import Path
sys.path.insert(0,str(Path(A).resolve().parents[1]/'virtual'/'scripts')); import vc
for nm,g in(('PA',0),('PB',1)):
    body=f'<svg x="0" y="0" width="525" height="2100" viewBox="25 980 105 420">{D}{piece("A",g)}{piece("C",g)}</svg><svg x="560" y="0" width="330" height="2130" viewBox="740 695 110 710">{D}{piece("B",g)}{piece("D",g)}</svg>'+('' if g else '<rect x="910" y="0" width="42" height="60" fill="#dfe9f2"/>')
    page=Path(A)/f'{nm}.html'; page.write_text(f'<body style="margin:0;background:#000"><svg xmlns="http://www.w3.org/2000/svg" width="952" height="2162" viewBox="0 0 952 2162" style="display:block">{body}</svg>')
    png=Path(A)/'out'/f'{nm}.png'; png.parent.mkdir(exist_ok=True); png.unlink(missing_ok=True)
    subprocess.run([vc.find_browser(),'--headless=new','--disable-gpu','--allow-file-access-from-files','--no-first-run',f'--user-data-dir={vc.WORK/"browser"}','--force-device-scale-factor=2',
                    '--window-size=952,2162','--hide-scrollbars','--virtual-time-budget=15000',f'--screenshot={png}',page.as_uri()],timeout=90,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    for _ in range(40):
        if png.exists(): break
        time.sleep(.5)
    page.unlink(); Image.open(png).convert('RGB').save(vc.TABLE/'images'/('Plastics_Glow.png' if g else 'Plastics.png')); print('made',nm)
