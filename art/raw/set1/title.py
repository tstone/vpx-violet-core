import bpy,numpy as np,json,os
A=os.path.dirname(os.path.abspath(__file__)); im=bpy.data.images.load(A+'/../set2/n6.png'); im.colorspace_settings.name='Non-Color'; w,h=im.size; a=np.array(im.pixels[:]).reshape(h,w,4)[::-1]; rgb=a[...,:3]
bg=np.median(rgb[:40].reshape(-1,3),0); d=np.abs(rgb-bg).max(-1); print('size',w,h,'bg',bg*255)
m=d>.075
def grow(x,n):
    for _ in range(n): y=x.copy(); y[1:]|=x[:-1]; y[:-1]|=x[1:]; y[:,1:]|=x[:,:-1]; y[:,:-1]|=x[:,1:]; x=y
    return x
m=~grow(~grow(m,4),4)                    # close thin gaps in the dark rim
out=np.zeros_like(m); out[0]=out[-1]=True; out[:,0]=out[:,-1]=True; out&=~m
while True:
    n=grow(out,1)&~m
    if n.sum()==out.sum(): break
    out=n
m=~out; seen=np.zeros_like(m); seed=np.zeros_like(m); cy,cx=h//2,w//2; ys,xs=np.where(d>.4); keep=np.zeros_like(m); keep[ys,xs]=True
while True:
    n=grow(keep,3)&m
    if n.sum()==keep.sum(): break
    keep=n
al=keep.astype(float)
for _ in range(2): al=(al+np.roll(al,1,0)+np.roll(al,-1,0)+np.roll(al,1,1)+np.roll(al,-1,1))/5
ys,xs=np.where(al>.02); y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1; c=np.dstack([rgb,al])[y0:y1,x0:x1]; H,W=c.shape[:2]
def save(n,c): o=bpy.data.images.new(n,c.shape[1],c.shape[0],alpha=True); o.colorspace_settings.name='Non-Color'; o.alpha_mode='STRAIGHT'; o.pixels.foreach_set(c[::-1].astype(np.float32).ravel()); o.filepath_raw=f'{A}/cut/{n}.png'; o.file_format='PNG'; o.save()
save('title',c); I=json.load(open(A+'/cut/index.json')); I['title']=[W,H]; json.dump(I,open(A+'/cut/index.json','w')); print('cut',W,H)
t=np.ones((H,W,4)); t[...,:3]=c[...,:3]*c[...,3:]+np.array((.35,.6,.35))*(1-c[...,3:]); save('_title_check',t)
