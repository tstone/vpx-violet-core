import bpy,numpy as np,json,os
A=os.path.dirname(os.path.abspath(__file__))
def load(n): im=bpy.data.images.load(f'{A}/{n}.png'); im.colorspace_settings.name='Non-Color'; w,h=im.size; a=np.array(im.pixels[:],np.float32).reshape(h,w,4)[::-1,:,:3]; return a
def save(n,a):
    h,w=a.shape[:2]; im=bpy.data.images.new(n,w,h,alpha=True); im.colorspace_settings.name='Non-Color'; im.alpha_mode='STRAIGHT'; im.pixels.foreach_set(np.clip(a,0,1)[::-1].astype(np.float32).ravel()); im.filepath_raw=f'{A}/cut/{n}.png'; im.file_format='PNG'; im.save(); bpy.data.images.remove(im)
def cc(m):     # connected areas, by runs
    par=[]; 
    def f(x):
        while par[x]!=x: par[x]=par[par[x]]; x=par[x]
        return x
    L=np.full(m.shape,-1,int); prev=[]
    for y,row in enumerate(m):
        d=np.diff(np.r_[0,row.astype(int),0]); cur=[]
        for a,b in zip(np.where(d==1)[0],np.where(d==-1)[0]):
            i=len(par); par.append(i); cur.append((a,b,i)); L[y,a:b]=i
            for c,e,j in prev:
                if c<b and e>a: par[f(j)]=f(i)
        prev=cur
    r=np.array([f(i) for i in range(len(par))]+[-1]); return r[L]
def box(a,n=1):
    for _ in range(n):
        for ax in(0,1): a=(np.roll(a,1,ax)+a*2+np.roll(a,-1,ax))/4
    return a
def cut(n,minarea=900,holes=False):
    a=load(n); bg=(a.min(2)>.86)&(a.max(2)-a.min(2)<.07); L=cc(bg); edge=set(np.r_[L[0],L[-1],L[:,0],L[:,-1]])-{-1}; B=np.isin(L,list(edge))
    if holes:
        ids,c=np.unique(L[L>=0],return_counts=True)
        for i,k in zip(ids,c):
            if k>160: B|=L==i
    F=~B; G=cc(F); ids,c=np.unique(G[G>=0],return_counts=True); out=[]
    for i,k in zip(ids,c):
        if k<minarea: continue
        M=(G==i); y,x=np.where(M); y0,y1,x0,x1=max(y.min()-4,0),y.max()+5,max(x.min()-4,0),x.max()+5; m=M[y0:y1,x0:x1].astype(np.float32); al=np.clip((box(m,2)-.62)/.36,0,1); rgb=a[y0:y1,x0:x1].copy()
        rim=(box(m,3)<.97)&(rgb.min(2)>.45); rgb[rim]=np.array((.12,.09,.13)); out.append((int(y0),int(x0),np.dstack((rgb,al))))
    out.sort(key=lambda q:(q[0]//150,q[1])); return [q[2] for q in out]
def hsv(a):
    mx,mn=a.max(2),a.min(2); d=mx-mn+1e-6; r,g,b=a[...,0],a[...,1],a[...,2]; h=np.where(mx==r,((g-b)/d)%6,np.where(mx==g,(b-r)/d+2,(r-g)/d+4))/6; return h,d/(mx+1e-6),mx
def back(h,s,v): h=(h%1)*6; k=lambda n:(n+h)%6; f=lambda n:v-v*s*np.clip(np.minimum(k(n),4-k(n)),0,1); return np.dstack((f(5),f(3),f(1)))
I={}
for n in('crystal1','crystal2','crystal3'):
    c=max(cut(n),key=lambda q:q.size); h,s,v=hsv(c[...,:3])
    for nm,t,sp,sg in(('violet',.765,.6,1.25),('teal',.515,.35,1.3),('cobalt',.61,.4,1.35)): save(f'{n}_{nm}',np.dstack((back(t+(np.where(h<.4,h+1,h)-.74)*sp,np.clip(s*sg+.05,0,1),np.clip(v*1.08,0,1)),c[...,3]))); I[f'{n}_{nm}']=[c.shape[1],c.shape[0]]
for n in('rocks0','rocks1','rocks2','rocks3'):
    for i,c in enumerate(cut(n)): save(f'{n}_{i}',c); I[f'{n}_{i}']=[c.shape[1],c.shape[0]]
for n in('props0','props1','props2','props3'):
    for i,c in enumerate(cut(n,1500,True)): save(f'{n}_{i}',c); I[f'{n}_{i}']=[c.shape[1],c.shape[0]]
json.dump(I,open(f'{A}/cut/index.json','w')); print('CUT',len(I))
# contact sheet on magenta-grey
W,H=2400,2000; S=np.zeros((H,W,3),np.float32)+np.array((.35,.6,.35),np.float32); x=y=0; rowh=0; pos={}
for n,(w,h) in I.items():
    im=bpy.data.images.load(f'{A}/cut/{n}.png'); im.colorspace_settings.name='Non-Color'; a=np.array(im.pixels[:],np.float32).reshape(h,w,4)[::-1][::3,::3]; hh,ww=a.shape[:2]
    if x+ww>W: x=0; y+=rowh+4; rowh=0
    if y+hh>H: break
    S[y:y+hh,x:x+ww]=S[y:y+hh,x:x+ww]*(1-a[...,3:])+a[...,:3]*a[...,3:]; pos[n]=(x,y); x+=ww+4; rowh=max(rowh,hh)
save('_sheet',np.dstack((S[:y+rowh],np.ones((y+rowh,W),np.float32)))); print({k:(v,I[k]) for k,v in pos.items() if k[0]=='p'})
