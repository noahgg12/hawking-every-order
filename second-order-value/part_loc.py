"""Vertical part of the contour, t = -i tau, 0 < tau < tau1 = DEPTH*beta: short distances of the sunset (S) and of the bubble (B).   Units 2M = 1.
 S_loc = -(1/6) int d^3x d^3y int_0^tau1 dtau Re[W^3 e],     B_loc = -(1/4) int d^3x d^3y e(x) q(y) int_0^tau1 dtau Re W^2,     W = G - J.
 G = Hartle-Hawking (Euclidean mode sums), J = thermal incoming waves, e(x,y;-i tau) solves the wave equation.
 Exact identity:  G^3 = box(G^2)/(32 pi^2) + R3,  R3 = G^3 - |dG|^2/(16 pi^2).  box is moved to e and gives only the end of the segment (term "end").
 R3 e and the rest are at most like 3 q e/(16 pi^4 s^2): a logarithm. Sum over the grid of x' without x'=x, plus the regular part there, is a cut at a known distance;
 it is converted to the MS-bar coupling at the scale mu = 1 (2M mu = 1).
   python part_loc.py WAVES.npz XA XB LMAX NMAX STEP DEPTH EVERY"""
import sys, time; from common2 import *
from concurrent.futures import ProcessPoolExecutor
sys.path.insert(0, os.path.join(HERE, "..", "tests")); import direct
s = Waves(sys.argv[1]); xa, xb = map(float, sys.argv[2:4]); LM, NM = map(int, sys.argv[4:6]); step, dep = map(float, sys.argv[6:8]); every = int(sys.argv[8]); LJ = min(int(os.environ.get("LJ", 30)), len(s.l)); USEW = os.environ.get("USEW") == "1"
DPSI = CubicSpline(s.x, s.P[:LJ], axis=1)(s.x, 1) if USEW else None
sel = np.flatnonzero((s.x > xa - 1e-9) & (s.x < xb + 1e-9))[::every]; X = s.x[sel]; r, F = s.r[sel], s.F[sel]; h = X[1] - X[0]; q, e0 = s.q[sel], s.e[sel]; tau1 = 4*PI*dep
gl, wl = np.polynomial.legendre.leggauss(8); pan = lambda E: (np.concatenate([(a + b)/2 + (b - a)/2*gl for a, b in zip(E[:-1], E[1:])]), np.concatenate([(b - a)/2*wl for a, b in zip(E[:-1], E[1:])]))
v, wv = pan([0, .008, .02, .05, .12, .28, .6, 1]); cg = 1 - 2*v*v; wg = 4*v*wv; sg = np.sqrt(1 - cg**2)
ta, wt = pan([a for a in (0, .15, .4, .9, 1.8, 3.4) if a < tau1 - .3] + [tau1])


def legendre(L):
    P = np.zeros((L + 1, len(cg))); P[0] = 1; P[1] = cg
    for l in range(1, L): P[l + 1] = ((2*l + 1)*cg*P[l] - l*P[l - 1])/(l + 1)
    D = np.zeros_like(P); l = np.arange(1, L + 1)[:, None]; D[1:] = -l*(P[:-1] - cg*P[1:])/sg                                          # d/d gamma
    f = (2*np.arange(L + 1) + 1)[:, None]/(4*PI); return P*f, D*f


def radial():
    """logarithmic derivatives and logarithms of the two solutions of -g'' + (V_l + n^2/4) g = 0 at the points X, for all n and l"""
    l = np.arange(LM + 1.)[None]; nu2 = (np.arange(NM + 1.)[:, None]/2)**2
    def pot(x): R = direct.radius(np.array([x]))[0] if x < 1e3 else x - np.log(x - np.log(x)); f = 1 - 1/R; f = np.exp(x - 1) if x < -20 else f; return f*(l*(l + 1)/R**2 + 1/R**3) + nu2
    def run(x, y, pts, sgn):
        out, lg, tot = [], [], np.zeros_like(y)
        for p in pts:
            while abs(p - x) > 1e-9:
                d = min(abs(p - x), step*max(1, abs(x)/20 if x > 20 else 1)); w = np.sqrt(pot(x + sgn*d/2)); E = np.exp(-2*w*d); a = (1 + E)/2; b = (1 - E)/2; tot = tot + w*d + np.log(a + y/w*b); y = w*(y*a + w*b)/(w*a + y*b); x += sgn*d
            out.append(y); lg.append(tot)
        return np.array(out), np.array(lg)
    x0 = min(-24., X[0] - 3.); y1, p1 = run(x0, np.sqrt(pot(x0)), X, 1); y2, p2 = run(4e3, np.sqrt(pot(4e3)), X[::-1], -1); return y1, p1, y2[::-1], p2[::-1]


def init(a): global Y1, L1, Y2, L2, PL, DL, PJ; Y1, L1, Y2, L2 = a; PL, DL = legendre(LM); PJ = legendre(LJ)[0][:LJ]


def row(i):
    N = len(X); up = np.arange(N) >= i
    g = np.where(up[:, None, None], np.exp(np.minimum(L2 - L2[i], 0)), np.exp(np.minimum(L1 - L1[i], 0)))/(Y1[i] + Y2[i]); dg = g*np.where(up[:, None, None], -Y2, Y1)
    n = np.arange(NM + 1); wn = np.where(n == 0, 1, 2)/(4*PI); co, si = np.cos(np.outer(ta, n)/2)*wn, -np.sin(np.outer(ta, n)/2)*wn*n/2
    f = lambda A, B, c: np.einsum("tn,xng->xtg", c, A@B, optimize=True)
    G, Gx, Gg, Gt = f(g, PL, co), f(dg, PL, co), f(g, DL, co), f(g, PL, si)                                          # r r' G and derivatives with respect to y
    k, w = s.k, s.w; ch, sh = np.cosh(np.outer(ta, k)), np.exp(np.outer(ta, k)); J = np.zeros((N, len(ta), LJ), complex); e = np.zeros((N, len(ta), LJ)); e1 = np.zeros((N, LJ))
    for l in range(LJ):
        p = s.P[l][sel]; a = np.conj(p)*p[i]*(w*s.n/(4*PI*k)); J[:, :, l] = a@(1/sh).T + np.conj(a)@sh.T
        a = -np.imag(np.conj(s.R[l])*p*p[i])*(w*s.n)/PI; e[:, :, l] = a@ch.T; e1[:, l] = (a*k)@np.sinh(tau1*k)
    J_l = J; J, e, e1 = J@PJ, e@PJ, e1@PJ; R = r[:, None, None]; Fy = F[:, None, None]; r0 = r[i]
    d2 = (Gt**2 + (Gx - Gg*0 - G*Fy/R)**2)/Fy/(R*r0)**2 + Gg**2/(R*R*(R*r0)**2)                                        # |dG|^2; d/dx' of G^/(r r')
    if USEW:                                                                                                          # the identity for W = G - J instead of G
        Jx, Jt, Jg = np.zeros((N, len(ta), LJ), complex), np.zeros((N, len(ta), LJ), complex), J_l
        for l in range(LJ):
            p, dp = s.P[l][sel], DPSI[l][sel]; c0 = w*s.n/(4*PI*k); a = np.conj(dp)*p[i]*c0; Jx[:, :, l] = a@(1/sh).T + np.conj(a)@sh.T
            a = np.conj(p)*p[i]*c0*k; Jt[:, :, l] = -a@(1/sh).T + np.conj(a)@sh.T
        Gx, Gt, Gg, G0 = Gx - Jx@PJ, Gt - Jt@PJ, Gg - Jg@DL[:LJ], G - J
        d2 = (Gt**2 + (Gx - G0*Fy/R)**2)/Fy/(R*r0)**2 + Gg**2/(R*R*(R*r0)**2)
    W = (G - J)/(R*r0); H = W if USEW else G/(R*r0); E = e/(R*r0); m = (r0*R)**2*F[i]*Fy                                              # d^3x d^3y = 8 pi^2 r^2 F dx r'^2 F' dx' d cos
    S = np.real((H**3 - d2/(16*PI**2))*E + (W**3 - H**3)*E)*m; Q = lambda A: (A@wg)@wt
    # end of the segment: (1/32 pi^2) int (1/F') [d_tau(G^2) e - G^2 d_tau e] at tau1; values at tau1 by mode sums
    c1, s1 = np.cos(tau1*n/2)*wn, -np.sin(tau1*n/2)*wn*n/2; G1 = np.einsum("n,xng->xg", c1, g@PL)/(r[:, None]*r0); D1 = np.einsum("n,xng->xg", s1, g@PL)/(r[:, None]*r0)
    Ee = np.einsum("xl,lg->xg", np.array([(-np.imag(np.conj(s.R[l])*s.P[l][sel]*s.P[l][sel[i]])*(w*s.n)/PI)@np.cosh(tau1*k) for l in range(LJ)]).T, PJ)/(r[:, None]*r0)
    end = (((2*G1*D1*Ee - G1**2*e1/(r[:, None]*r0))*(r0*r[:, None])**2*F[i])@wg)/(32*PI**2)
    return Q(S), Q(np.real(W**2)*m), end, Q(np.real(W**3)*E*m)


if __name__ == "__main__":
    t0 = time.time(); a = radial(); t1 = time.time(); N = len(X)
    with ProcessPoolExecutor(4, initializer=init, initargs=(a,)) as pool: S, B, En, Raw = np.array(list(pool.map(row, range(N)))).transpose(1, 0, 2)
    c = 8*PI**2/s.L0; i = np.arange(N); S, B, En, Raw = -c/6*S, -c/4*B, -c/6*En, -c/6*Raw; eq = 4*PI*F*r**2*q*e0/r**2/s.L0                       # d^3x e q / dx (e0 = r^2 e)
    B = B*(e0/r**2)[:, None]*q[None]
    def line(K, coeff):
        """sum over x' for every x: K = a/|d| + b + c|d| + ...; the point x'=x gets b from the neighbours; then conversion to MS-bar at mu = 1"""
        res = np.full(N, np.nan); aa = res.copy()
        for j in range(3, N - 3):
            y = [(K[j, j + m] + K[j, j - m])/2 for m in (1, 2, 3)]; M = np.array([[1/(m*h), 1, m*h] for m in (1, 2, 3)]); a_, b_, _ = np.linalg.solve(M, y); aa[j] = a_
            res[j] = h*(K[j].sum() - K[j, j] + b_) + coeff[j]*2*(np.log(np.sqrt(F[j])*h) + 1)
        return res, aa
    # expected a:  -(1/6) 3 q e pi^2/2/(16 pi^4) and -(1/4) q e pi^2/2/(16 pi^4) per dx, both sides together 2a/|d|
    cs, cb = -eq/6*3/(32*PI**2), -eq/4/(32*PI**2); (s1, a1), (b1, a2) = line(S, cs), line(B, cb); ok = np.isfinite(s1); show = [np.argmin(abs(X - z)) for z in (-3, -2, -1, 0, 1, 2, 4, 6)]
    print("x in [%.1f, %.1f], step %.2f, l <= %d, n <= %d, segment to %.2f beta;  %.0f + %.0f s" % (X[0], X[-1], h, LM, NM, dep, t1 - t0, time.time() - t1))
    print("  coefficient of 1/|d| over expected, S:", (a1/cs)[show].round(3), " B:", (a2/cb)[show].round(3))
    print("  S_loc %.5e   B_loc %.5e   end %.5e   (sum over x of the log coefficient 2 int c = %.5e, expected 3 a1/(16 pi^2) = %.5e)" % (h*np.nansum(s1), h*np.nansum(b1), h*h*En.sum(), 2*h*(cs + cb).sum(), -3*s.P1/s.L0/(16*PI**2)*-1))
    print("  S_loc by x:", np.array([h*np.nansum(np.where((X >= z) & (X < z + 2), s1, 0)) for z in np.arange(X[0], X[-1], 2)]).round(9))
    np.savez(sys.argv[1].replace(".npz", "_loc%02d_%d%s.npz" % (100*dep, every, "W"*USEW)), X=X, S=S, B=B, En=En, Raw=Raw, s1=s1, b1=b1)
