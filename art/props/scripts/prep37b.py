import os; s=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'prep37.py')).read(); exec(s[:s.index('# 1. lightning')])
t=load('raw/set1/cut/title.png'); lab=np.load(A+'props/lab.npy'); L=json.load(open(A+'props/letters.json')); ink=np.array((.022,.016,.035))
def word(top):
    keep=[l[0] for l in L if (l[5]<170)==top]; m=np.isin(lab,keep).astype(np.float32); y,x=np.nonzero(m); p=16; m=np.pad(m,p); c=np.pad(t[...,:3],((p,p),(p,p),(0,0))); y0,y1,x0,x1=y.min(),y.max()+2*p,x.min(),x.max()+2*p
    m=grow(m,2); wh=grow(m,11); bk=grow(m,5); rgb=np.ones(c.shape)*1.0; rgb=rgb*(1-bk[...,None])+ink*bk[...,None]; col=np.clip(c*1.15,0,1); rgb=rgb*(1-m[...,None])+col*m[...,None]; a=np.maximum(wh,bk); return rgb[y0:y1,x0:x1],a[y0:y1,x0:x1]
def paste(dst,rgb,a,x0,y0,w,h):
    Y,X=np.mgrid[0:h,0:w].astype(np.float32); u=(X+.5)/w*rgb.shape[1]-.5; v=(Y+.5)/h*rgb.shape[0]-.5; c=samp(rgb,u,v); k=samp(a[...,None],u,v); dst[y0:y0+h,x0:x0+w,:3]=dst[y0:y0+h,x0:x0+w,:3]*(1-k)+c*k
for n,top,xa,xb,hh in(('Spinner_Violet',True,172,852,300),('Spinner_Core',False,303,714,300)):
    o=load(f'../virtual/table/images/{n}.png'); bg=o[130,60,:3].copy(); rgb,a=word(top)
    for half in(0,512):
        o[half+92:half+420,(90 if top else xa):(934 if top else xb),:3]=bg; w=xb-xa; h=min(hh,int(w*rgb.shape[0]/rgb.shape[1]*1.12)); paste(o,rgb,a,xa,half+256-h//2,w,h)
    save(f'props/{n}.png',o)
# cave sides: the unrolled cabinet wall is 260 units tall at the back and 2162 long
for n,p,flip,r0,r1 in(('SideArt_L','p2',False,135,500),('SideArt_R','p1',True,110,490)):
    a=load(f'raw/set3/{p}.png')[...,:3]; a=a[:,::-1] if flip else a; Y,X=np.mgrid[0:512,0:2048].astype(np.float32); b=samp(a,X/2048*2176,r0+Y/512*(r1-r0)); lum=b.max(2,keepdims=True); b=b*1.35+np.clip(lum-.28,0,1)*b*1.1; save(f'props/{n}.jpg',b,True)
for n in('sidewood','sidewood._h'):
    o=load(f'../virtual/table/images/{n}.png'); c=o[...,:3]; l=c.mean(2,keepdims=True); o[...,:3]=np.clip(np.array((79,69,62))/70*(l/l.mean())**1.6*(58/255),0,1); save(f'props/{n}.png',o)
