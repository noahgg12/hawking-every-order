"""Tests for the thermal character of the late state (thermal.typ). 2M = 1, beta = 4 pi. Parts: fock graph flat hole-6 hole-12
Uses modes.py of the first-order paper."""
import itertools
import sys
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from scipy.integrate import solve_ivp
from scipy.linalg import expm
from scipy.optimize import brentq
from scipy.special import eval_legendre, spherical_jn

from modes import horizon_series, infinity_series  # noqa: E402

PI = np.pi
B = 4 * PI


def fock():
    """exact, non-perturbative model with a few resonant modes: detailed balance sector by sector"""
    rng=np.random.default_rng(3)
    om=[1,1,2,2,3,3]            # modes (a_j,c_j), j=1,2,3 ; a: from the past horizon, c: from past infinity
    def basis(E): return [s for s in itertools.product(*[range(E//w+1) for w in om]) if sum(n*w for n,w in zip(s,om))==E]
    def ladder(E,terms):        # sum coef * prod adag[i] * prod a[j]
        B=basis(E); ix={s:i for i,s in enumerate(B)}; M=np.zeros((len(B),)*2)
        for s,i in ix.items():
            for c,up,dn in terms:
                t=list(s); f=c
                for j in dn:
                    f*=np.sqrt(t[j]) if t[j]>0 else 0; t[j]-=1
                    if f==0: break
                if f==0: continue
                for j in up: t[j]+=1; f*=np.sqrt(t[j])
                M[ix[tuple(t)],i]+=f
        return M
    def herm(terms): return terms+[(c,dn,up) for c,up,dn in terms]
    ch=lambda j:(2*j-2,2*j-1)
    free=[(rng.normal(),(p,),(q,)) for j in(1,2,3) for p in ch(j) for q in ch(j) if p<=q]      # real symmetric one-particle mixing: grey-body factors
    quart=[(rng.normal()*.35,(p,q,r),(s,)) for p in ch(1) for q in ch(1) for r in ch(1) for s in ch(3)]+[(rng.normal()*.35,(p,q),(r,s)) for p in ch(1) for q in ch(3) for r in ch(2) for s in ch(2)]
    phase=[(rng.normal()*.35,u,d) for _,u,d in quart]
    def S(E,breakT=False):
        h=ladder(E,herm(free)); v=ladder(E,herm(quart)); 
        if breakT:                                   # imaginary antisymmetric part: violates time reversal
            t=ladder(E,phase); v=v+1j*(t-t.T)            # independent random phases, cannot be absorbed into the modes
        u=expm(-.5j*h); return u@expm(-1j*v)@u
    beta=.7; w=np.exp(-beta*np.array([1,2,3]))
    def G(E,za,zc): return np.diag([np.prod([za[j]**s[2*j]*zc[j]**s[2*j+1] for j in range(3)]) for s in basis(E)]).astype(float)
    def Zs(E,zm,zp,s): return np.trace(G(E,w,zm)@s.conj().T@G(E,np.ones(3),zp)@s).real
    zm,zp=rng.random(3)*w,rng.random(3)
    print('E dim   Z[z-,z+]        Z[w z+, z-/w]    rel.diff | time reversal broken: rel.diff | wrong temperature (1.05 beta): rel.diff | emission only: Z[0,z], Z[wz,0]')
    for E in range(1,9):
        s=S(E); b=S(E,True); f=lambda s,p,q:Zs(E,p,q,s)
        A,B=f(s,zm,zp),f(s,w*zp,zm/w); A2,B2=f(b,zm,zp),f(b,w*zp,zm/w); z0=np.zeros(3); w3=w**1.05; B3=f(s,w3*zp,zm/w3)
        print(E,len(s),'%.10e %.10e %.1e | %.1e | %.1e | %.6e %.6e'%(A,B,abs(A/B-1),abs(A2/B2-1),abs(A/B3-1),f(s,z0,zp),f(s,w*zp,z0)))
        assert abs(A/B-1)<1e-12 and (E<4 or min(abs(A2/B2-1),abs(A/B3-1))>1e-4)


def rad(x):
    if x<-30: return 1+np.exp(x-1)
    return brentq(lambda z: 1+z+np.log(z)-x,1e-16,max(5,2*abs(x)+5),xtol=1e-15,rtol=1e-14)+1
def modes(args):                       # psi_in (up to phase), psi_up (up to phase) at the points x, one (k,l)
    k,l,x,r=args; L=l*(l+1)
    def rhs(s,y):                      # variable s = x ; y=(psi,psi',r)
        F=1-1/y[2].real; return [y[1],(F*(L/y[2]**2+1/y[2]**3)-k*k)*y[0],F]
    z=0.02; xh=1+z+np.log(z); h,dh=horizon_series(k,l,z)
    e=np.exp(-1j*k*xh); y0=[e*h,e*(-1j*k*h+dh*z/(1+z)),1+z+0j]
    far=max(60.,x[-1]+5,3*(L+1)/k,8/k)
    while True:
        g,dg,err=infinity_series(k,l,far)
        if err<1e-7: break
        far*=1.5
    xf=far+np.log(far-1); o=dict(method='DOP853',rtol=1e-8,atol=1e-30)
    xm=x[-1]; out=x>=xh; f=np.empty(len(x),complex)
    s=solve_ivp(rhs,(xh,xm+1e-9),y0,t_eval=np.r_[x[out],xm+1e-9],**o); f[out]=s.y[0][:-1]; fm,dfm=s.y[0][-1],s.y[1][-1]
    for i in np.where(~out)[0]: f[i]=np.exp(-1j*k*x[i])*horizon_series(k,l,r[i]-1)[0]
    e=np.exp(1j*k*xf); s=solve_ivp(rhs,(xf,x[0]),[e*g,e*(1j*k*g+dg*(1-1/far)),far+0j],t_eval=np.r_[xm+1e-9,x[::-1]],**o)
    gm,dgm=s.y[0][0],s.y[1][0]; up=s.y[0][1:][::-1]
    W=f*0; w=fm*dgm-dfm*gm; T=2j*k/w                       # W[f,g]=2ik/T
    return T*f,T*up,abs(T)**2
def grid(R,dx=0.45,xmin=-7.):
    X=R+np.log(R-1); n=int(np.ceil((X-xmin)/(4*dx))); e=np.linspace(xmin,X,n+1); p,w=np.polynomial.legendre.leggauss(4)
    x=((e[1:]+e[:-1])[:,None]/2+np.diff(e)[:,None]/2*p).ravel(); q=(np.diff(e)[:,None]/2*w).ravel()
    return x,np.array([rad(v) for v in x]),q
def cut(r,R):                          # 1 for r<R/2, 0 for r>R, smooth in log r
    s=np.clip(np.log(r/(R/2))/np.log(2),0,1); return np.cos(PI*s/2)**2
def lines(fin,fup,k,state):            # coefficient of e^{-ikt} (k of both signs) in W(y,y'), without the angular factor
    wb=np.exp(-B*k); n=wb/(1-wb); c=1/(4*PI*k)
    I=lambda f:np.einsum('ki,kj->kij',f,f.conj())
    U,V=I(fup),I(fin); nin=n if state=='HH' else 0*n; nup=0*n if state=='B' else n; s=c[:,None,None]
    return s*((1+nup)[:,None,None]*U+(1+nin)[:,None,None]*V), s*(nup[:,None,None]*U+nin[:,None,None]*V).conj()
def sigma(P,M,Z,ng,lext,dk):           # Sigma^>(k), Sigma^<(k) for all grid k, projected on lext;  P,M: (l,k,x,x')
    nl,nk,nx,_=P.shape; nt=1
    while nt<4*nk+2: nt*=2             # frequencies up to 3nk ; only |k|<=nk needed
    g,wg=np.polynomial.legendre.leggauss(ng); S={}
    A=np.zeros((nl,nt,nx,nx),complex); A[:,1:nk+1]=P; A[:,-1:-nk-1:-1]=M; A[:,0]=Z
    At=np.fft.fft(A,axis=1)*dk; tot={l:np.zeros((nt,nx,nx),complex) for l in lext}
    for a,b in zip(g,wg):
        leg=np.array([(2*l+1)/(4*PI)*eval_legendre(l,a) for l in range(nl)]); W3=np.tensordot(leg,At,(0,0))**3
        for l in lext: tot[l]+=2*PI*b*eval_legendre(l,a)*W3
    for l in lext:
        s=np.fft.ifft(tot[l],axis=0)/dk*1.0                 # density in frequency: W^3 = int dK e^{-iKt} s(K)
        S[l]=(s[1:nk+1],s[-1:-nk-1:-1].conj())
    return S
def run(R,L,kmax,dk,ng,pool,flat=False,lext=(0,1)):
    k=np.arange(1,round(kmax/dk)+1)*dk
    if flat:
        n=int(np.ceil(R/1.8)); e=np.linspace(0,R,n+1); p,w=np.polynomial.legendre.leggauss(4)
        r=((e[1:]+e[:-1])[:,None]/2+np.diff(e)[:,None]/2*p).ravel(); q=(np.diff(e)[:,None]/2*w).ravel(); wt=q*cut(r,R)/r**2
        fin=np.array([2*np.outer(k,r)*spherical_jn(l,np.outer(k,r)) for l in range(L)]).astype(complex); fup=0*fin; G=np.zeros((L,len(k)))
    else:
        x,r,q=grid(R); wt=q*(1-1/r)/r**2*cut(r,R)
        res=list(pool.map(modes,[(kk,l,x,r) for l in range(L) for kk in k],chunksize=8))
        fin=np.array([a[0] for a in res]).reshape(L,len(k),-1); fup=np.array([a[1] for a in res]).reshape(L,len(k),-1); G=np.array([a[2] for a in res]).reshape(L,-1)
    out={}
    for st in (['B'] if flat else ['U','HH']):
        PM=[lines(fin[l],fup[l],k,st) for l in range(L)]; P=np.array([a[0] for a in PM]); M=np.array([a[1] for a in PM])
        if flat: M=0*M
        Z=(P[:,0]+M[:,0])/2; Z[1:]*=0 if flat else 1
        S=sigma(P,M,Z,ng,lext,dk)
        for l in lext:
            ext=fin[l]; v=ext*wt; c=2*PI/6/(4*PI*k)       # rates per unit lambda^2
            q1=lambda s:c*np.einsum('ki,kij,kj->k',v.conj(),s,v).real          # absorption out of the mode
            out[st,l]=(q1(S[l][0]),q1(S[l][1]))
    return k,G,out


def graph(pool):
    """the graph with four lines between the two branches, spherical waves on Schwarzschild: X[z-,z+] = X[w z+, z-/w]"""
    dk,J=.05,28; k=np.arange(1,J+1)*dk; x,r,q=grid(6.); wt=q*(1-1/r)/r**2*cut(r,6.); w=np.exp(-B*k)
    res=list(pool.map(modes,[(kk,0,x,r) for kk in k]))
    # fix the phases: psi_in = e^{-ikx}+R e^{ikx}, psi_up = T e^{ikx} at infinity; then conj(psi_in,psi_up) are the waves of the out basis
    fin=np.array([a[0] for a in res]); fup=np.array([a[1] for a in res])
    U=[]                                                    # (up,in)^bar = (up,in) U^-1 ; determined by least squares on the grid
    psi=np.stack([fup,fin],1)                               # (k,channel,x)
    for j in range(J): U.append(np.linalg.inv(np.linalg.lstsq(psi[j].T,psi[j].conj().T,rcond=None)[0]))
    U=np.array(U); print('   scattering matrix: unitary up to %.1e, symmetric up to %.1e'%(max(abs(u@u.conj().T-np.eye(2)).max() for u in U),max(abs(u-u.T).max() for u in U)))
    def X(n,m):
        nt=256; A=np.zeros((nt,len(x),len(x)),complex)
        for j in range(J):
            N,M=np.diag(n[j]),U[j].conj().T@np.diag(m[j])@U[j]; I=np.eye(2); K=np.linalg.inv(I-M@N); c=1/(4*PI*k[j])
            A[j+1]=c*psi[j].T@(K@M)@psi[j].conj(); A[-j-1]=c*(psi[j].T@(N@K)@psi[j].conj()).T
        return np.einsum('i,tij,j->',wt,np.fft.fft(A,axis=0)**4,wt).real/nt
    zp=.3+.6*np.exp(-k)*np.cos(3*k)**2; one=np.ones(J); st=lambda a,b:np.stack([a,b],1)
    for name,zm in (('emission into the vacuum',0*k),('with quanta sent in',w*(.2+.5*np.sin(5*k)**2))):
        a,b=X(st(w,zm),st(one,zp)),X(st(w,w*zp),st(one,zm/w)); w2=w**1.05; c=X(st(w,w2*zp),st(one,zm/w2))
        print('   %s: %.10e %.10e, relative difference %.1e; at a wrong temperature (5 percent) %.1e'%(name,a,b,abs(a/b-1),abs(a/c-1)))
        assert abs(a/b-1)<1e-6<abs(a/c-1)


def flat(pool):
    """normalization: loss of a mode in flat space, frequency sums against direct integration"""
    g=1/(3072*PI**4); k0=.8
    for R,L in ((8,14),(16,22)):
        v=[run(R,L,k0,dk,40,None,flat=True,lext=(0,))[2]['B',0][0][-1]/g for dk in (.05,.025)]
        e=np.linspace(0,R,R+1); p,w=np.polynomial.legendre.leggauss(4); r=((e[1:]+e[:-1])[:,None]/2+p/2).ravel(); wt=np.tile(w/2,R)*cut(r,R)/r**2
        u,wu=np.polynomial.legendre.leggauss(40); leg=np.array([(2*l+1)/(4*PI)*eval_legendre(l,u) for l in range(L)]); t,wk=np.polynomial.legendre.leggauss(12)
        jl=lambda q:np.array([2*q*r*spherical_jn(l,q*r) for l in range(L)]); line=lambda q:(lambda j:np.einsum('la,li,lj->aij',leg,j,j,optimize=True)/(4*PI*q))(jl(q)); ext=jl(k0)[0]*wt; s=0
        for a,wa in zip(t,wk):
            q1=k0*(a+1)/2; l1=line(q1)
            for b,wb in zip(t,wk):
                q2=(k0-q1)*(b+1)/2; s+=wa*wb*k0*(k0-q1)/4*(ext@np.einsum('a,aij,aij,aij->ij',2*PI*wu,l1,line(q2),line(k0-q1-q2),optimize=True)@ext)
        d=s*2*PI/6/(4*PI*k0)/g; f=(4*v[1]-v[0])/3; print('   radius %d: loss / (gamma lambda^2) = %.4f (sums, extrapolated), %.4f (direct)'%(R,f,d)); assert abs(f/d-1)<5e-3


def hole(pool,R,L=16,ng=30,pick=(.1,.2,.3,.4,.6)):
    """[N - nu(1-|r|^2)] / (gamma lambda^2 nu Gamma) for a hole with the interaction at radii below R"""
    g=1/(3072*PI**4); v={}
    for dk in (.05,.025):
        k,G,o=run(R,L,1.2,dk,ng,pool); w=np.exp(-B*k); i=[round(p/dk)-1 for p in pick]
        v[dk]={(s,l):((o[s,l][1]-w*o[s,l][0])/w/g/G[l])[i] for s in ('U','HH') for l in (0,1)}
    for l in (0,1):
        f=(4*v[.025]['U',l]-v[.05]['U',l])/3; h=abs(v[.025]['HH',l]).max(); print('   R = %d, degree %d, k = %s: %s; in equilibrium %.0e'%(R,l,' '.join(map(str,pick)),' '.join('%.2f'%a for a in f),h)); assert h<1e-5 and (f<0).all()


if __name__ == "__main__":
    names = sys.argv[1:] or ["fock", "graph", "flat", "hole-6", "hole-12"]
    with ProcessPoolExecutor(6) as pool:
        for n in names:
            t = time.time(); print(n)
            fock() if n == "fock" else graph(pool) if n == "graph" else flat(pool) if n == "flat" else hole(pool, int(n.split("-")[1]))
            print(f"   passed, {time.time() - t:.0f} s")
