import bpy,numpy as np,json,os,sys
A=os.path.dirname(os.path.abspath(__file__))+'/../../'  # the art folder
def load(f):
    im=bpy.data.images.load(A+f); im.colorspace_settings.name='Non-Color'; w,h=im.size; return np.array(im.pixels[:],np.float32).reshape(h,w,4)[::-1].copy()
def save(f,a,jpg=False):
    h,w=a.shape[:2]
    if a.shape[2]==3: a=np.dstack([a,np.ones((h,w),np.float32)])
    im=bpy.data.images.new('o',w,h,alpha=not jpg); im.colorspace_settings.name='Non-Color'; im.pixels.foreach_set(np.clip(a,0,1)[::-1].astype(np.float32).ravel()); im.filepath_raw=A+f; im.file_format='JPEG' if jpg else 'PNG'; im.save(quality=93) if jpg else im.save()
def samp(a,x,y):
    h,w=a.shape[:2]; x=np.clip(x,0,w-1.001); y=np.clip(y,0,h-1.001); i=x.astype(int); j=y.astype(int); u=(x-i)[...,None]; v=(y-j)[...,None]; return (a[j,i]*(1-u)+a[j,i+1]*u)*(1-v)+(a[j+1,i]*(1-u)+a[j+1,i+1]*u)*v
def grow(m,r):      # round dilation with a soft edge
    o=np.zeros_like(m); k=int(r+1)
    for dy in range(-k,k+1):
        for dx in range(-k,k+1):
            w=np.clip(r+.5-np.hypot(dx,dy),0,1)
            if w>0: o=np.maximum(o,np.roll(np.roll(m,dy,0),dx,1)*w)
    return o
# 1. lightning bent along each outlane
S=2; W,H=952*S,2162*S; Y,X=np.mgrid[1380*S:1960*S,0:W].astype(np.float32); X=X/S; Y=Y/S; tot=np.zeros(X.shape+(3,),np.float32)
def path(P):
    P=np.array(P,float)
    for _ in range(4): P=np.vstack([P[:1]]+[np.array([.75*a+.25*b,.25*a+.75*b]) for a,b in zip(P,P[1:])]+[P[-1:]])
    return P
PL=[(51,1385),(51,1640),(60,1712),(140,1757),(250,1832),(398,1930)]
for n,P,wide in(('p4',PL,185),('p5',[(874-x,y) for x,y in PL],185)):
    a=load(f'raw/set3/{n}.png')[...,:3]; P=path(P); seg=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]; best=np.full(X.shape,1e9,np.float32); s=np.zeros_like(best); d=np.zeros_like(best)
    for i in range(len(P)-1):
        p,q=P[i],P[i+1]; e=q-p; L=e@e; h=np.clip(((X-p[0])*e[0]+(Y-p[1])*e[1])/L,0,1); dx=X-p[0]-e[0]*h; dy=Y-p[1]-e[1]*h; D=np.hypot(dx,dy); m=D<best; best[m]=D[m]; s[m]=(seg[i]+np.sqrt(L)*h)[m]; d[m]=(np.sign(dx*e[1]-dy*e[0])*D)[m]
    u=(d/wide+.5)*544; v=(.06+.93*s/seg[-1])*2176; c=samp(a,u,v); f=np.clip((.5-np.abs(d)/wide)/.12,0,1)*np.clip(s/70,0,1)*np.clip((seg[-1]-s)/30,0,1); tot=np.maximum(tot,c*f[...,None])
save('props/outbolts.png',np.clip((tot-.035)*1.12,0,1)); print('bolts')
# 2. title with a round black, white, black outline
t=load('raw/set1/cut/title.png'); pad=34; t=np.pad(t,((pad,pad),(pad,pad),(0,0))); al=t[...,3]; al=np.where(al>.5,al,0)
bl=grow(al,24); wh=grow(al,14); bk=grow(al,5); o=np.zeros_like(t); ink=np.array((.022,.016,.035)); rgb=np.zeros(t.shape[:2]+(3,))+ink
for m,c in((wh,np.ones(3)),(bk,ink)): rgb=rgb*(1-m[...,None])+c*m[...,None]
rgb=rgb*(1-al[...,None])+t[...,:3]*al[...,None]; o[...,:3]=rgb; o[...,3]=bl; save('raw/set1/cut/title37.png',o); I=json.load(open(A+'raw/set1/cut/index.json')); I['title37']=[o.shape[1],o.shape[0]]; json.dump(I,open(A+'raw/set1/cut/index.json','w')); print('title',o.shape)
# 3. the title's letters, one by one
t=load('raw/set1/cut/title.png'); V=t[...,:3].max(2); M=(V>.42)&(t[...,3]>.5); lab=np.where(M,np.arange(M.size).reshape(M.shape)+1,0)
for _ in range(4000):
    n=lab.copy()
    for ax,sh in((0,1),(0,-1),(1,1),(1,-1)): n=np.maximum(n,np.roll(lab,sh,ax))
    n=np.where(M,n,0)
    if (n==lab).all(): break
    lab=n
L=[]
for k in np.unique(lab)[1:]:
    y,x=np.nonzero(lab==k)
    if len(y)>500: L.append((k,x.min(),x.max(),y.min(),y.max(),y.mean(),len(y)))
print('letters',[l[1:] for l in L]); np.save(A+'props/lab.npy',lab); json.dump([[int(v) for v in l] for l in L],open(A+'props/letters.json','w'))
