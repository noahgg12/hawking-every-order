"""Lemma "three points" of g2-paper/paper.typ, with and without the factors kappa. Points are (u, r, direction).  python check_triples.py"""
import numpy as np
rng=np.random.default_rng(11); n=4_000_000
def pt(like=None):
    r=10**rng.uniform(0,6,n); u=rng.choice([-1,1],n)*10**rng.uniform(-1,6,n)
    v=rng.normal(size=(n,3)); v/=np.linalg.norm(v,axis=1)[:,None]
    if like is not None:                       # half of the points close in u and angle to the given one
        k=rng.random(n)<.5; e=10**rng.uniform(-4,0,n)[:,None]
        w=like[2]+e*rng.normal(size=(n,3)); w/=np.linalg.norm(w,axis=1)[:,None]
        u=np.where(k,like[0]+rng.choice([-1,1],n)*10**rng.uniform(-1,6,n),u); v=np.where(k[:,None],w,v)
    return u,r,v
def lam(a,b):
    d=abs(a[0]-b[0]); q=((a[2]-b[2])**2).sum(1); m=np.minimum(a[1],b[1]); M=np.maximum(a[1],b[1])
    return m/(1+d+m*q)*M/(M+d)
y=pt(); x=pt(y); z=pt(y)
ky=np.maximum(1,z[1]/y[1]); kx=np.maximum(1,z[1]/x[1]); L=lam(y,x)
print("with kappa   ",(np.minimum(lam(z,x)/ky,lam(y,z)/kx)/L).max())
print("without kappa",(np.minimum(lam(z,x),lam(y,z))/L).max())
