"""Term at the end of the vertical segment, tau1 = DEPTH beta, on the full grid of the waves:
 end = -(1/6)(1/32 pi^2) int d^3x d^3y (1/F(y)) [ d_tau(G^2) e - G^2 d_tau e ](tau1),  divided by L0.       python part_end.py WAVES.npz NG DEPTH"""
import sys; from common2 import *
s = Waves(sys.argv[1]); NG = int(sys.argv[2]); tau = 4*PI*float(sys.argv[3]); c, wc = np.polynomial.legendre.leggauss(NG); k, w, n = s.k, s.w, s.n; LJ = min(int(os.environ.get("LJ", 30)), len(s.l)); USEW = os.environ.get("USEW") == "1"
Pl = np.array([np.polynomial.legendre.legval(c, np.eye(len(s.l))[l]) for l in s.l])*(s.g/(4*PI))[:, None]; N = len(s.x); M = np.zeros((N, N))
ep, em = np.exp(-k*tau)*(1 + n), np.exp(k*tau)*n
G = np.zeros((len(s.l), N, N), complex if USEW else float); D = G.copy(); e, e1 = np.zeros((LJ, N, N)), np.zeros((LJ, N, N))
for l in s.l:
    f = lambda v: np.real((s.P[l]*v)@np.conj(s.P[l]).T + (s.U[l]*v)@np.conj(s.U[l]).T); G[l] = f(w/(4*PI*k)*(ep + em)); D[l] = f(w/(4*PI)*(em - ep))
    if USEW:                                                                                                          # W = G - J (first index x, second y)
        A, B = ((s.P[l]*(w*n/(4*PI*k)*v))@np.conj(s.P[l]).T for v in (np.exp(-k*tau), np.exp(k*tau))); G[l] -= A + np.conj(B)
        A, B = ((s.P[l]*(w*n/(4*PI)*v))@np.conj(s.P[l]).T for v in (np.exp(-k*tau), np.exp(k*tau))); D[l] -= -A + np.conj(B)
    if l < LJ: g = lambda v: -np.imag((s.P[l]*np.conj(s.R[l])*v)@s.P[l].T)/PI; e[l] = g(w*n*np.cosh(k*tau)); e1[l] = g(w*n*k*np.sinh(k*tau))
for i in range(N):
    a, b, u, v = G[:, i].T@Pl, D[:, i].T@Pl, e[:, i].T@Pl[:LJ], e1[:, i].T@Pl[:LJ]; M[i] = np.real(2*a*b*u - a*a*v)@wc                 # hats: r r' each; d^3x d^3y/F' = 8 pi^2 F r^2 r'^2 dx dx'
M *= s.F[:, None]/(s.r[:, None]*s.r[None])**1*s.dx**2*8*PI**2/s.L0*(-1/6)/(32*PI**2)
# exact tail y < y0 = x[0] - dx/2: there psi_in(y) = T e^{-iky} and G does not depend on y (its value at the horizon); integrate e^{-iky} over y
y0 = s.x[0] - s.dx/2; tail = np.zeros(N); phase = np.exp(-1j*k*y0)/(-1j*k)
for l in range(3):
    g = lambda v: -np.imag((s.P[l]*np.conj(s.R[l])*s.T[l]*phase*v).sum(1))/PI; u, v = g(w*n*np.cosh(k*tau)), g(w*n*k*np.sinh(k*tau))
    a, b = G[:, :, 0].T@Pl, D[:, :, 0].T@Pl; tail += ((s.F/s.r/s.r[0])[:, None]*np.real(2*a*b*u[:, None] - a*a*v[:, None])*Pl[l]*wc).sum(1)*s.dx*8*PI**2/s.L0*(-1/6)/(32*PI**2)
np.savez(sys.argv[1].replace(".npz", "_end%02d%s.npz" % (100*float(sys.argv[3]), "W"*USEW)), M=M, tail=tail)
row = M.sum(1) + tail; h = int(round(1/s.dx)); C = np.cumsum(row); f = lambda v: float("%.5g" % v)
print("end, l <= %d, x in [%g, %g], depth %s: grid %.5e, tail at the horizon %.5e, together %.5e" % (s.l[-1], s.x[0], s.x[-1], sys.argv[3], M.sum(), tail.sum(), C[-1]))
print("   sum over x up to 4,8,...:", [(int(v), f(C[np.argmin(abs(s.x - v))])) for v in np.arange(4, s.x[-1] + .1, 4)], "  y only up to end-4, -8, -12:", [f((M[:, :-4*j*h].sum(1) + tail).sum()) for j in (1, 2, 3)], "  x from start +1..+4:", [f(row[j*h:].sum()) for j in (1, 2, 3, 4)])
