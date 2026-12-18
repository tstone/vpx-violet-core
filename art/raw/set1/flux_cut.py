# painted ring and swirls -> table pictures, 220 x 220 table units at 6 px per unit, centred on the magnet
import bpy,numpy as np,os
A=os.path.dirname(os.path.abspath(__file__))
def load(n): im=bpy.data.images.load(f'{A}/{n}.png'); im.colorspace_settings.name='Non-Color'; w,h=im.size; return np.array(im.pixels[:]).reshape(h,w,4)[::-1][...,:3].astype(np.float64)
def save(n,c): o=bpy.data.images.new(n,c.shape[1],c.shape[0],alpha=True); o.colorspace_settings.name='Non-Color'; o.alpha_mode='STRAIGHT'; o.pixels.foreach_set(c[::-1].astype(np.float32).ravel()); o.filepath_raw=f'{A}/cut/{n}.png'; o.file_format='PNG'; o.save()
def samp(a,x,y):
    h,w=a.shape[:2]; x=np.clip(x,0,w-1.001); y=np.clip(y,0,h-1.001); i=x.astype(int); j=y.astype(int); u=(x-i)[...,None]; v=(y-j)[...,None]; return (a[j,i]*(1-u)+a[j,i+1]*u)*(1-v)+(a[j+1,i]*(1-u)+a[j+1,i+1]*u)*v
def blur(a,n):
    for _ in range(n): a=(a+np.roll(a,1,0)+np.roll(a,-1,0)+np.roll(a,1,1)+np.roll(a,-1,1))/5
    return a
N=1320; g=(np.arange(N)+.5)/6-110; X,Y=np.meshgrid(g,g); r=np.hypot(X,Y); t=np.arctan2(Y,X)
def centre(a): m=a.min(-1)<.8; ys,xs=np.where(m); return (np.percentile(xs,.5)+np.percentile(xs,99.5))/2,(np.percentile(ys,.5)+np.percentile(ys,99.5))/2,m
a=load('rimA'); w0=a.shape[1]; cx,cy,m=centre(a); yy,xx=np.mgrid[0:a.shape[0],0:w0]; R=np.hypot(xx-cx,yy-cy); inner=np.percentile(R[m],.3); outer=np.percentile(R[m],99.5); print('rim centre',cx,cy,'hole',inner,'outer',outer)
al=np.clip((.93-a.min(-1))/.18,0,1); L=a.mean(-1)
s=inner+(r-57)/(99-57)*(outer-inner); s=np.where(s<0,0,s); c=samp(np.dstack([a,al]),cx+s*np.cos(t),cy+s*np.sin(t)); s1=c[...,3:]
c[...,:3]=np.where(s1>.02,(c[...,:3]-(1-s1))/np.maximum(s1,.02),0).clip(0,1); c[...,3]*=(r>55); save('flux_rim',c)
for n in 'AB':
    a=load('sw'+n); cx,cy,m=centre(a); print('swirl',n,cx,cy,a.shape)
    k=a.shape[0]/1024*430/49; c=samp(a,cx+X*k,cy+Y*k); save('flux_sw'+n,np.dstack([c,(r<49.5)*1.]))
