"""Worst-case tests with exponents. Every length is N^a and every angle N^-q. Then a bound "up to logarithms" is a
statement about exponents, and all corners can be checked, not only random points.

    python check_corners.py [part]      parts: composition, graphs, graphs4-1 ... graphs4-8, self-1, self-2, self-3, covectors
The parts are independent. Each takes less than about a minute. An exponent of 0 means: bounded up to logarithms.
"""
import itertools, random, sys, numpy as np
from scipy.optimize import linprog

def trees(L):                       # rooted binary merge trees on the leaves L
    if len(L)==1: yield L[0]; return
    f,rest=L[0],L[1:]
    for k in range(len(rest)):
        for c in itertools.combinations(rest,k):
            l=[f]+list(c); r=[x for x in rest if x not in c]
            for a in trees(l):
                for b in trees(r): yield (a,b)
def nodes(t,base):                  # numbering of inner nodes, lowest common ancestor, parent relations
    lca={};par=[];cnt=[base]
    def go(t):
        if not isinstance(t,tuple): return [t],None
        la,na=go(t[0]);lb,nb=go(t[1]);i=cnt[0];cnt[0]+=1
        for x in la:
            for y in lb: lca[x,y]=lca[y,x]=i
        for c in (na,nb):
            if c is not None: par.append((c,i))
        return la+lb,i
    go(t);return lca,par,cnt[0]
def worst(n,lines,legs,far=None,best=None,sample=None):
    """points 1..n, detectors at 0. far: demand that a point has N(z)>=1 (tail exponent)."""
    res=(-99,None)
    U=list(trees(list(range(n+1)))); A=list(trees(list(range(1,n+1)))) if n>1 else [None]
    P=[(u,a) for u in U for a in A]
    if sample and len(P)>sample: P=random.sample(P,sample)
    for u,a in P:
        lu,pu,c1=nodes(u,n+1)
        if n>1: la,pa,c2=nodes(a,c1)
        else: la,pa,c2={},[],c1
        E=[(i,j) for i,j in lines]+[(0,j) for j in legs]; nv=c2+len(E)
        Aub=[];b=[]
        def le(co,rhs=0):
            r=np.zeros(nv)
            for i,x in co: r[i]+=x
            Aub.append(r);b.append(rhs)
        for e,(i,j) in enumerate(E):
            t=c2+e; 
            if i==j: le([(t,1),(i,-1)]); continue       # loop: r
            d=lu[i,j]
            if i==0: le([(t,1),(d,1)]); le([(t,1),(j,-1),(d,2)]); le([(t,1),(j,-1),(d,1)])
            else:
                le([(t,1),(i,-1),(d,1)]);le([(t,1),(j,-1),(d,1)]);le([(t,1),(la[i,j],-1)]);le([(t,1),(i,-1),(j,-1),(d,2)])
        for c,p in pu: le([(c,1),(p,-1)])
        for c,p in pa: le([(c,-1),(p,1)])               # smaller angle = larger q
        cost=np.zeros(nv)
        for z in range(1,n+1): cost[z]+=1               # dmu: 1/r
        for h in range(n+1,c1): cost[h]-=1
        for h in range(c1,c2): cost[h]+=1
        for e in range(len(E)): cost[c2+e]-=1
        lo=[0]*c2+[None]*len(E); hi=[1]*(n+1)+[1]*(c1-n-1)+[2]*(c2-c1)+[None]*len(E); hi[0]=0
        opts=[None] if far is None else [('r',z) for z in range(1,n+1)]+[('u',z) for z in range(1,n+1)]
        for o in opts:
            l2=list(lo)
            if o: l2[o[1] if o[0]=='r' else lu[0,o[1]]]=1
            s=linprog(cost,A_ub=np.array(Aub),b_ub=b,bounds=list(zip(l2,hi)),method='highs')
            if s.status==0 and -s.fun>res[0]+1e-9: res=(-s.fun,(u,a,o,np.round(s.x[:c2],3).tolist()))
    return res
def graphs(n,k):                    # connected 4-valent graphs without two-line sets, k legs
    pairs=[(i,j) for i in range(1,n+1) for j in range(i,n+1)]
    seen=set();out=[]
    def rec(p,deg,ls):
        if p==len(pairs):
            legs=[z for z in range(1,n+1) for _ in range(4-deg[z])]
            if len(legs)!=k: return
            for r in range(1,n+1):
                for B in itertools.combinations(range(1,n+1),r):
                    if 4*r-2*sum(i in B and j in B for i,j in ls)<4 : return
            key=min(tuple(sorted(tuple(sorted((q[i-1],q[j-1]))) for i,j in ls)) for q in itertools.permutations(range(1,n+1)))
            if key in seen: return
            seen.add(key);out.append((list(ls),legs));return
        i,j=pairs[p]
        for m in range(0,5):
            d=dict(deg); d[i]+=m; d[j]+=m
            if d[i]>4 or d[j]>4: break
            rec(p+1,d,ls+[(i,j)]*m)
    rec(0,{z:0 for z in range(1,n+1)},[])
    return out
def selfenergy(n,lines,z,z2,soft=None,near=False,sample=None):
    Y,X=n+1,n+2; pts=list(range(1,n+3)); best=-99
    T=list(trees(pts)); P=list(itertools.product(T,T))
    if sample and len(P)>sample: P=random.sample(P,sample)
    for u,a in P:
        lu,pu,c1=nodes(u,n+3); la,pa,c2=nodes(a,c1)
        E=[(Y,z)]+list(lines)+[(z2,X)]; nv=c2+len(E); A=[];b=[]
        def le(co):
            r=np.zeros(nv)
            for i,x in co: r[i]+=x
            A.append(r);b.append(0)
        def lam(t,i,j):
            d=lu[i,j]; le([(t,1),(i,-1),(d,1)]);le([(t,1),(j,-1),(d,1)]);le([(t,1),(la[i,j],-1)]);le([(t,1),(i,-1),(j,-1),(d,2)])
        for e,(i,j) in enumerate(E):
            t=c2+e
            if i==j: le([(t,1),(i,-1)])
            else: lam(t,i,j)
            if soft is not None and e==soft+1: le([(t,1)])
        for c,p in pu: le([(c,1),(p,-1)])
        for c,p in pa: le([(c,-1),(p,1)])
        if near: le([(z,1),(Y,-1)]); le([(lu[Y,z],1)]); le([(Y,1),(la[Y,z],-1)])
        cost=np.zeros(nv); cost[c2:]=-1
        for w in range(1,n+1): cost[w]+=1
        # volumes: all merge heights minus the one distance between y and x
        for h in range(n+3,c1): cost[h]-=1
        for h in range(c1,c2): cost[h]+=1
        d,q=lu[Y,X],la[Y,X]; cost[d]+=1; cost[q]-=1
        lo=[0]*c2+[None]*len(E); hi=[1]*(c1)+[2]*(c2-c1)+[None]*len(E)
        for tg in ([] if near else [[]])+[[(d,1),(X,-1)],[(d,1),(Y,-1)],[(q,-1)],[(d,2),(X,-1),(Y,-1)]]:
            co=cost.copy()
            for i,x in tg: co[i]-=x
            s=linprog(co,A_ub=np.array(A),b_ub=b,bounds=list(zip(lo,hi)),method='highs')
            if s.status==0: best=max(best,-s.fun)
    return best
def solve(pos,I,eta_at,y,x,xi,eta,maximize=None,freeJ=False):
    """covector at w: -c_w (w in I), +c_w (w in J), plus xi at y, eta at x; returns status, value"""
    n=len(pos); L=[]
    for a in range(n):
        for b in range(a+1,n):
            le=lambda p,q:pos[p][0]<=pos[q][0] and pos[p][1]<=pos[q][1]
            if (a in I)!=(b in I): L.append((a,b,0) if a in I else (b,a,0))
            elif pos[a]==pos[b]: L.append((a,b,None))
            elif le(a,b): L.append((a,b,0) if a in I else (b,a,0))      # antitime order: earlier left; time order: later left
            elif le(b,a): L.append((b,a,0) if a in I else (a,b,0))
    nk=len(L); N=2*(nk+n+2); A=np.zeros((2*n,N)); cv=lambda w,c:2*(nk+w)+c; X=lambda c:2*(nk+n)+c; Y=lambda c:2*(nk+n+1)+c
    for c in (0,1):
        for i,(a,b,_) in enumerate(L): A[2*a+c,2*i+c]+=1; A[2*b+c,2*i+c]-=1
        for w in range(n): A[2*w+c,cv(w,c)]+=1 if w in I else -1
        A[2*y+c,X(c)]-=1
        if x is not None: A[2*x+c,Y(c)]-=1
    bd=[(l,None) for (_,_,l) in L for c in (0,1)]
    bd+=[((None if (freeJ and w not in I) else 0),1 if maximize else None) for w in range(n) for c in (0,1)]
    if maximize and freeJ: bd=bd[:2*nk]+[((-1 if w not in I else 0),1) for w in range(n) for c in (0,1)]
    bd+=list(xi)+list(eta); co=np.zeros(N)
    if maximize: 
        for w in range(n):
            for c in (0,1): co[cv(w,c)]=-random.random() if freeJ else -1   # random weights: pairs (k,-k) must not cancel
    s=linprog(co,A_eq=A,b_eq=np.zeros(2*n),bounds=bd,method='highs'); return s.status==0,(-s.fun if s.status==0 else None)

def composition():
    st,top=0.5,2.0
    g=np.arange(0,top+st/2,st); qg=np.arange(0,2*top+st/2,st)   # u differences: exponent 0 means <=1
    def L(a,b,d,q):  # exponent of Lambda
        m=np.minimum(a,b); M=np.maximum(a,b)
        return m-np.maximum(d,m-q)+M-np.maximum(M,d)     # 1+|du| has exponent d>=0
    s=lambda x:np.minimum(0,x)
    # z grid
    worst={k:(-9,None) for k in ['tri','a','b','c','a far','b far','c far']}
    Rz=g[:,None,None]
    for a,b in itertools.product(g,g):
      for d in g:
        # pairs (e,f)=(dyz,dzx) with volume exponent
        E=[(e,d,e) for e in g if e<d]+[(d,f,f) for f in g if f<=d]+[(e,e,e) for e in g if e>=d]
        e=np.array([x[0] for x in E]);f=np.array([x[1] for x in E]);vu=np.array([x[2] for x in E])
        for q in qg:
          A=[(p,q,p) for p in qg if p>q]+[(q,p,p) for p in qg if p>=q]+[(p,p,p) for p in qg if p<=q]
          p=np.array([x[0] for x in A]);w=np.array([x[1] for x in A]);vq=np.array([x[2] for x in A])
          l1=L(a,Rz,e[None,:,None],p[None,None,:]); l2=L(Rz,b,f[None,:,None],w[None,None,:])
          vol=-Rz+vu[None,:,None]-vq[None,None,:]
          l0=L(a,b,d,q)
          ky=np.maximum(0,Rz-a);kx=np.maximum(0,Rz-b)
          t=(np.minimum(l2-ky,l1-kx)-l0).max()
          far=np.maximum(Rz,e[None,:,None])-max(a,b,d)
          for k,v,tg in (('tri',None,None),('a',2*l1+l2+vol,l0),('b',2*l1+s(l2)+vol,s(l0)),('c',l1+l2+vol,s(l0))):
            if k=='tri': val=t
            else:
              val=(v-tg).max(); vf=(v-tg+np.maximum(0,far)).max()
              if vf>worst[k+' far'][0]+1e-9: worst[k+' far']=(vf,(a,b,d,q))
            if val>worst[k][0]+1e-9: worst[k]=(val,(a,b,d,q))
    for k,v in worst.items(): print(k,'worst exponent %.3f'%v[0],'at (r_y,r_x,du,Q)=',tuple(float(x) for x in v[1]))

def control():
    a=worst(3,[(1,1),(2,2),(1,3),(1,2),(2,3)],[3,3])[0]
    print('  control, closed loop with two insertions (must be 1): %.3f'%a)

def graphs_small():
    control()
    for n,k in ((1,4),(2,4),(2,6),(3,4),(3,6)):
        G=graphs(n,k); w=max(worst(n,l,g)[0] for l,g in G); t=max(worst(n,l,g,far=1)[0] for l,g in G)
        print(f'  {n} points, {k} detectors, {len(G)} graphs: worst exponent {w:.3f}, with one point at the distance N {t:.3f}')

def graphs_four(share,of=8):
    global trees
    T=trees; G=graphs(4,4); w=-99; c=0
    for i,u in enumerate(list(T(list(range(5))))):
        if i%of!=share-1: continue
        trees=lambda L,u=u:[u] if 0 in L else T(L)
        for l,g in G: w=max(w,worst(4,l,g)[0]); c+=1
    trees=T; print(f'  4 points, 4 detectors, share {share} of {of}: worst exponent {w:.3f} ({c} cases, 15 linear programs each)')

def self_part(k):
    random.seed(1)
    name,n,l,z,z2,sm=[('point with loop',1,[(1,1)],1,1,400),('sunset',2,[(1,2)]*3,1,2,60),('three points',3,[(1,2),(1,2),(1,3),(2,3),(2,3)],1,3,25)][k-1]
    print(f'  {name}: one soft line %.3f, z near y %.3f, control without a soft line (must be > 0) %.3f'%(
        max(selfenergy(n,l,z,z2,soft=f,sample=sm) for f in range(len(l))),selfenergy(n,l,z,z2,near=True,sample=sm),selfenergy(n,l,z,z2,sample=sm)))

def covectors():
    random.seed(1); O=[(0,0)]*2; bad={k:0 for k in ('old','i','ii','iii','iii, control','rest')}; T=1500
    for t in range(T):
        n=random.randint(3,6); pos=[(random.randint(0,2),random.randint(0,2)) for _ in range(n)]
        I=set(random.sample(range(n),random.randint(1,n-1))); J=[w for w in range(n) if w not in I]; y=random.choice(sorted(I)); x=random.choice(J)
        e=10.; box=lambda b:[(-b,b)]*2
        ok,v=solve(pos,I,None,y,None,O,O,maximize=True,freeJ=True); bad['old']+=v>1e-7
        if v>1e-7 and bad['old']==1: ex=(pos,sorted(I),J,y)          # xi=0 allowed, J arbitrary
        ok,v=solve(pos,I,None,y,x,O,O,maximize=True); bad['rest']+=v>1e-7
        for c in (0,1):
            s=box(e); s[c]=(-1,-1); bad['i']+=solve(pos,I,None,y,x,s,box(e*e))[0]
            s=box(e); s[c]=(1,1); bad['ii']+=solve(pos,I,None,y,x,box(e*e),s)[0]
            if len(I)>1:
                z=random.choice([w for w in I if w!=y]); s=box(e); s[c]=(-1,-1); bad['iii']+=solve(pos,I,None,y,z,box(0.1),s)[0]; bad['iii, control']+=solve(pos,I,None,y,z,box(e),s)[0]
    print(T,'random clusters. Configurations with a forbidden covector:',bad)
    if bad['old']: print('  smallest type of counterexample to the old statement: points',ex[0],'left',ex[1],'right',ex[2],'marked',ex[3])

PARTS={'composition':composition,'graphs':graphs_small,**{f'graphs4-{i}':(lambda i=i:graphs_four(i)) for i in range(1,9)},
       **{f'self-{i}':(lambda i=i:self_part(i)) for i in (1,2,3)},'covectors':covectors}
if __name__=='__main__':
    for p in (sys.argv[1:] or PARTS):
        print(p); PARTS[p]()
