import os; s=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'prep37.py')).read(); exec(s[:s.index('# 1. lightning')]); exec(s[s.index('def path(P):'):s.index('PL=[')])
def cut(f,seeds=()):
    a=load(f); w=a[...,:3].min(2)>.90; bg=np.zeros_like(w); bg[0]=bg[-1]=True; bg[:,0]=bg[:,-1]=True
    for x,y in seeds: bg[y,x]=True
    bg&=w
    while 1:
        n=bg.copy()
        for ax in(0,1):
            for sh in(1,-1):
                for k in(1,2,4): 
                    r=np.roll(bg,sh*k,ax); ok=w.copy()
                    for q in range(1,k): ok&=np.roll(w,sh*q,ax)
                    n|=r&ok
        n[:, :]&=w
        if (n==bg).all(): break
        bg=n
    m=1-bg.astype(np.float32); k=sum(np.roll(np.roll(m,i,0),j,1) for i in(-1,0,1) for j in(-1,0,1))/9; al=np.clip((k-.55)/.4,0,1); a[...,3]=al; return a
I=json.load(open(A+'raw/set1/cut/index.json'))
r=cut('raw/set4/q2.png')
# twist period of the plain rope, so it can repeat without a seam
c=r[230:950,200:310,:3].mean(2); c=c-c.mean(); best=min(range(50,110),key=lambda k:float(((c[k:]-c[:-k])**2).mean())); n=8; v0=240; v1=v0+best*n; print('period',best)
S=2; W=952*S; Y,X=np.mgrid[560*S:980*S,0:W].astype(np.float32); X/=S; Y/=S; out=np.zeros(X.shape+(4,),np.float32); wide=78; sc=544/wide
PP=[[(206,618),(217,650),(225,681),(238,712),(245,742),(258,770),(270,800),(277,832),(291,862),(296,893),(309,922)],[(284,610),(297,641),(303,673),(316,704),(323,735),(336,762),(351,788),(358,818),(372,846),(379,876),(392,900)]]
for P in PP:
    P=path(P); seg=np.r_[0,np.cumsum(np.hypot(*np.diff(P,axis=0).T))]; D0=np.full(X.shape,1e9,np.float32); s_=np.zeros_like(D0); d=np.zeros_like(D0)
    for i in range(len(P)-1):
        p,q=P[i],P[i+1]; e=q-p; L=e@e; h=np.clip(((X-p[0])*e[0]+(Y-p[1])*e[1])/L,0,1); dx=X-p[0]-e[0]*h; dy=Y-p[1]-e[1]*h; D=np.hypot(dx,dy); m=D<D0; D0[m]=D[m]; s_[m]=(seg[i]+np.sqrt(L)*h)[m]; d[m]=(np.sign(dx*e[1]-dy*e[0])*D)[m]
    v=60+s_*sc; v=np.where(v>v1,v0+np.mod(v-v0,v1-v0),v); u=257-d*sc; q=samp(r,u,v); q[...,3]*=(np.abs(d)<wide*.12)&(D0<11); k=q[...,3:]; out=out*(1-k)+np.dstack([q[...,:3]*k,k]) if 0 else np.where(k>out[...,3:],q,out)
save('props/rope43.png',out); print('fuse')
