import numpy as np, math, json, os
K=np.array([(212,1165),(184,1043),(158,945),(132,855),(103,748),(80,655),(66,562),(74,505),(112,472),(172,476),(240,507),(325,550),(405,602),(490,678),(572,759),(650,822),(722,862)],float)
def spline(K,n=24):
    P=np.vstack([2*K[0]-K[1],K,2*K[-1]-K[-2]]); o=[]
    for i in range(1,len(P)-2):
        a,b,c,d=P[i-1:i+3]
        for t in np.linspace(0,1,n,endpoint=False): o.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return np.array(o+[K[-1]])
R_=spline(K); 
for _ in range(60): R_[1:-1]=.25*R_[:-2]+.5*R_[1:-1]+.25*R_[2:]
def on(x,y,back):
    i=int(np.argmin(np.hypot(*(R_-(x,y)).T))); t=R_[min(i+4,len(R_)-1)]-R_[max(i-4,0)]; t=-t if back else t
    return [round(float(R_[i][0]),1),round(float(R_[i][1]),1),round(math.degrees(math.atan2(t[0],-t[1])),1)]
if __name__=='__main__':
    b=os.path.dirname(os.path.abspath(__file__))+'/data/'; s=json.load(open(b+'shots23.json')); s.pop('ShotTubeTarget')
    for n,x,y,k in(('ShotLeftOrbit',184,1043,0),('ShotUpperLoop',322,548,1),('ShotUpperLoop2',406,603,1),('ShotReverseRamp',640,815,0)): s[n]=['Large','Teal',*on(x,y,k)]; print(n,s[n])
    json.dump(s,open(b+'shots28.json','w'))
