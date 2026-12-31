"""Test of Proposition 8 of the finite-distance paper and of the logarithm of the distance on a real black hole.

Schwarzschild with 2M=1, spherical waves, retarded functions. The self-energy is Sigma = P_M K P_M, where K is the flat
dressed line with one power of the logarithm. A theta Sigma theta A j is computed directly, by applying the operators to
a pulse j near the hole and solving the wave equation, and then compared with the formula of the paper.

    python check_blackhole.py [step in log r] [step in u]      default 0.05 0.1, about a minute
"""
import numpy as np, sys
from scipy.ndimage import map_coordinates
from scipy.interpolate import CubicSpline
hx,du=map(float,sys.argv[1:3]) if len(sys.argv)>2 else (0.05,0.1); U=7.0; XM=np.log(3e4)
x=np.arange(0,XM,hx); r=np.exp(x); Nx=len(x); u=np.arange(0,U+du/2,du); Nu=len(u)
def fdm(n,h):                                       # sixth-order derivative matrix, one-sided at the ends
    M=np.zeros((n,n))
    for i in range(n):
        s=min(max(i-3,0),n-7); k=np.arange(s,s+7)-i
        V=np.vander(k.astype(float),7,increasing=True).T; b=np.zeros(7); b[1]=1
        M[i,s:s+7]=np.linalg.solve(V,b)/h
    return M
Dx=fdm(Nx,hx); Du=fdm(Nu,du)
S=np.zeros((Nx,Nx)); 
from scipy.interpolate import make_interp_spline
I=np.eye(Nx); cs=CubicSpline(x,I,axis=0).antiderivative(); S=cs(x)-cs(x[0])    # integral from the past horizon r=1
bump=lambda s:np.where(np.abs(s)<1,np.exp(1-1/np.maximum(1-s*s,1e-12)),0.)
step=lambda s:(lambda a,b:a/(a+b))(np.where(s>0,np.exp(-1/np.maximum(s,1e-9)),0),np.where(s<1,np.exp(-1/np.maximum(1-s,1e-9)),0))
th=step((x-np.log(1.5))/(np.log(6)-np.log(1.5)))
def A(J,flat=False):                                # retarded solution of P phi = J (J on grid u, x)
    b=0. if flat else 1.
    R=lambda chi,Jt:(lambda phi:-(Jt-(1-b/r)*(Dx@chi)+chi*(1-2*b/r)+b*phi/r)/(2*r))(S@chi)
    Js=CubicSpline(u,J,axis=0); chi=np.zeros(Nx); out=[S@chi]; m=int(np.ceil(du/0.02))
    for n in range(Nu-1):
        for q in range(m):
            t=u[n]+q*du/m; k=du/m
            a=R(chi,Js(t));c=R(chi+k/2*a,Js(t+k/2));d=R(chi+k/2*c,Js(t+k/2));e=R(chi+k*d,Js(t+k)); chi=chi+k/6*(a+2*c+2*d+e)
        out.append(S@chi)
    return np.array(out)
D=lambda f:f@Dx.T
PM=lambda f:D(D(f))-D(f)-2*r*(Du@D(f))
P=lambda f:PM(f)-(D(D(f))-2*D(f)+f)/r
tg,wg=np.polynomial.legendre.leggauss(48); tg=(tg+1)/2; wg=wg/2
tt,ww=np.polynomial.legendre.leggauss(14); tt=(tt+1)/2; ww=ww/2
def K(g,log=True):
    # w = g/r'; int w log(V-2r') dx' = log V * M_0 - sum_k M_k (2/V)^k / k  below top-1.5, graded nodes above
    out=np.zeros_like(g); gu=make_interp_spline(u,g,k=5); xm=0.; kk=np.arange(1,13)
    pw=np.exp(np.outer(x,np.arange(13)))
    for n in range(1,Nu):
        for t,w in zip(tg,wg):
            de=u[n]*t**3; wu=w*3*t*t*u[n]; gs=gu(u[n]-de); rho=gs/r
            Mk=CubicSpline(x,rho[:,None]*pw,axis=0).antiderivative(); gi=CubicSpline(x,rho)
            def parts(V):
                top=np.minimum(np.log(np.maximum(V,1e-9)/2),x[-1]); ok=top>xm
                lo=np.where(top<x[-1]-1e-12,np.maximum(top-1.5,xm),x[-1]); lo=np.where(ok,lo,xm); L=np.where(ok,top-lo,0)
                m=Mk(lo)-Mk(xm); far=np.log(np.maximum(V,1e-9))*m[:,0]-(m[:,1:]*np.exp(-np.outer(np.log(np.maximum(V,1e-9)/2),kk))/kk).sum(1)
                xp=lo[:,None]+L[:,None]*(1-tt**3); f=gi(xp)*3*tt**2*ww*L[:,None]
                return (Mk(np.where(ok,top,xm))-Mk(xm))[:,0], np.where(ok,far,0)+(f*np.log(np.maximum(V[:,None]-2*np.exp(xp),1e-300))).sum(1)
            a0,aL=parts(de+2*r); b0,bL=parts(np.array([de]))
            out[n]+=wu*((np.log(de)*a0+aL-bL-np.log(de+2*r)*b0) if log else (a0-b0))
    return -out/2
j=bump((u[:,None]-1.7)/1.6)*bump((x-np.log(9))/0.8)
phi0=A(j); 
err=np.abs(P(phi0)-j)[3:-3,3:-3].max()
print('solver: residual of the wave equation %.1e'%err)
fl=A(j,flat=True); print('flat solver against the explicit flat kernel: %.1e'%(np.abs(K(j,False)-fl)[:,:-5].max()/np.abs(fl).max()))
g=PM(th*phi0); h=K(g); s=PM(h); phi1=A(th*s)          # direct
Fs=lambda f:th*PM(f)-PM(th*f)-(lambda y:-(D(D(y))-2*D(y)+y)/r)(th*f)   # F* f = [theta,P_M]f - B theta f
F=lambda f:PM(th*f)-th*PM(f)-th*(-(D(D(f))-2*D(f)+f)/r)
h2=K(th*j+F(phi0)); idn=th*h2+A(Fs(h2))
Xs=[30,100,300,1000,3000,10000]; ii=[int(np.argmin(np.abs(r-X))) for X in Xs]; sc=np.abs(phi0[:,ii[-1]]).max()
print('identity (Prop. 8) against direct result, relative to the line: '+' '.join('%.1e'%(np.abs(idn-phi1)[:,i].max()/sc) for i in ii))
# claim: phi1(u,X) = log(2X) phi0_inf + psi(u) + O(log X / X)
f=bump((u-4)/2.5); W=lambda q:(q*f).sum()*du
v=[W(phi1[:,i]) for i in ii]; a=W(phi0[:,ii[-1]])
print('growth per unit of log X, divided by the free amplitude (claim: tends to 1): '+' '.join('%.4f'%((v[k+1]-v[k])/(np.log(r[ii[k+1]]/r[ii[k]])*a)) for k in range(5)))
rest=[(v[k]-np.log(2*r[ii[k]])*a)/a for k in range(6)]
print('rest after subtracting log(2X) (claim: converges like log X / X): '+' '.join('%.4f'%q for q in rest))
