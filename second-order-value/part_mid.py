"""Sunset graph on the shifted line t - i beta/2, and the same line for the bubble (part B).    Units 2M = 1, results divided by L0 lambda^2.
 S_mid = (1/3) Re int d^3x d^3y int_{-oo}^0 dt [W^3 C](x,y; t - i beta/2),   W = Unruh, C(x,y) = <phi(x) [H_b, phi(y)]>, H_b = energy that reaches infinity.
 Two things may be subtracted for each pair x,y without changing the sum over both orders of the pair:
   h(x,y) W^3 C_tot  (C_tot = i d/dt W: total derivative)      and     g(x,y) W_B^3 C_B  (vacuum outside the hole: only positive frequencies)
 They remove collinear splitting far away.   B_mid = (1/4) int d^3x d^3y e(x) q(y) Im int_0^oo dt W(x,y; t - i beta/2)^2.
   python part_mid.py WAVES.npz TMAX NG DEPTH      DEPTH: shift of the contour as a fraction of beta (default 1/2)"""
import sys, time; from common2 import *
from concurrent.futures import ProcessPoolExecutor
s = Waves(sys.argv[1]); TM = float(sys.argv[2]); NG = int(sys.argv[3]); dep = float(sys.argv[4]) if len(sys.argv) > 4 else .5; LJ = len(s.l); PAN = 6.
m = int(np.ceil(TM/PAN)); gt, wt = np.polynomial.legendre.leggauss(9); tt = np.concatenate([PAN*(j + (gt + 1)/2) for j in range(m)]); wt = np.tile(wt*PAN/2, m)
c, wc = np.polynomial.legendre.leggauss(NG); Pl = np.array([np.polynomial.legendre.legval(c, np.eye(len(s.l))[l]) for l in s.l])*(s.g/(4*PI))[:, None]
k, w, n = s.k, s.w, s.n; tau = 4*PI*dep; ep = np.exp(-tau*k); em = np.exp((tau - 4*PI)*k)/(-np.expm1(-4*PI*k)); ep1 = ep*(1 + n)     # e^{-ikz}(1+n), e^{ikz} n at z = t - i tau
ek = np.exp(1j*np.outer(k, tt)); ec = np.conj(ek)                                                                              # t = -tt
st = lambda v: np.clip(v, 0, 1)**2*(3 - 2*np.clip(v, 0, 1))
H1 = st((s.x - 0)/6)                                                                                                            # 0 near the hole, 1 far away


def row(i):
    nx, nt, nl = len(s.x), len(tt), len(s.l); W, C, D, V, CV, DV = (np.zeros((nx, nt, nl), complex) for _ in range(6)); q4 = w/(4*PI)
    for l in s.l:
        p, u = s.P[l], s.U[l]; rho = np.real(p*np.conj(p[i]) + u*np.conj(u[i])); a = rho*(q4/k)
        W[:, :, l] = (a*ep1)@ek + (a*em)@ec; V[:, :, l] = (a*ep)@ek; a = rho*q4; D[:, :, l] = (a*ep1)@ek - (a*em)@ec; DV[:, :, l] = (a*ep)@ek
        a = p*np.conj(p[i])*q4; C[:, :, l] = (a*ep1)@ek - (np.conj(a)*em)@ec; CV[:, :, l] = (a*ep)@ek
        if l < LJ:                                                                                                              # take away the thermal incoming waves
            a = np.conj(p)*p[i]*q4*n; b = a/k; z1, z2 = ep, 1/ep; W[:, :, l] -= (b*z1)@ek + (np.conj(b)*z2)@ec; D[:, :, l] -= (a*z1)@ek - (np.conj(a)*z2)@ec
            a = p*np.conj(s.R[l])*p[i]*q4*n; C[:, :, l] -= (a*z1)@ek - (np.conj(a)*z2)@ec
    W, C, D, V, CV, DV = (A@Pl for A in (W, C, D, V, CV, DV)); h = (H1*H1[i])[:, None, None]; f = lambda A: ((A@wc)@wt).real
    # last entry: -Im W(x,y;-t)^2 = Im W(y,x;t)^2, so the later point is y here
    return f(W**3*C), f(W**3*C - h*V**3*CV), f(W**3*(C - h*D) - h*V**3*(CV - h*DV)), -(((W**2)@wc)@wt).imag


if __name__ == "__main__":
    t0 = time.time(); S = np.zeros((4, len(s.x), len(s.x)))
    with ProcessPoolExecutor(4) as pool:
        for i, a in enumerate(pool.map(row, range(len(s.x)))): S[:, i] = a
    v = s.F/s.r**2*s.dx; M = S[:3]*v[:, None]*v[None]*8*PI**2/3/s.L0; h = int(round(1/s.dx)); N = len(s.x); cut = lambda A, a, b: float("%.5g" % A[a:N - b, a:N - b].sum())
    print("%d radii %.0f..%.0f, %d times to %.0f, %d angles, l <= %d, shift %.2f beta, %.0f s" % (N, s.x[0], s.x[-1], len(tt), tt[-1], NG, s.l[-1], dep, time.time() - t0))
    for j, t in enumerate(("plain", "without vacuum", "without vacuum and total derivative")): print("  S_mid %-38s horizon side cut by 0..4:" % t, [cut(M[j], a*h, 0) for a in range(5)], " far side cut by 0,4,..20:", [cut(M[j], 0, 4*a*h) for a in range(6)])
    b = .25*8*PI**2*((s.e*s.F/s.r**2*s.dx)[:, None]*S[3].T*(s.q*s.F*s.dx)[None])/s.L0; print("  B_mid = %.5e   far side cut" % b.sum(), [cut(b, 0, 4*a*h) for a in range(6)], " horizon side", [cut(b, a*h, 0) for a in range(5)])
    np.savez(sys.argv[1].replace(".npz", "_mid%02d.npz" % (100*dep)), M=M, B=b)
