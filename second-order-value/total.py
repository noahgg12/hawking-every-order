"""Second-order luminosity:  L/L0 = 1 - a1 lam + a2 lam^2,  lam = MS-bar coupling at 2M mu = 1.   Adds the parts from the files written by the other scripts (see README).
   python total.py DIR"""
import sys, os; from common2 import *
D = sys.argv[1]; ld = lambda n: np.load(os.path.join(D, n)); s = Waves(os.path.join(D, "m7.npz")); u = 1/s.r
d = [r for r in csv.DictReader(open(os.path.join(HERE, "..", "tests", "square.csv"))) if r["r"] != "inf"]; r0 = np.array([float(r["r"]) for r in d]); qh = np.array([float(r["hartle_hawking"]) for r in d]); pg = lambda v: (1 + v + v*v + v**3)/(192*PI**2)
qH = pg(u) + CubicSpline(np.append(0, 1/r0[::-1]), np.append(0, (qh - pg(1/r0))[::-1]))(u)
a1 = -s.P1/s.L0; b0 = 3*a1/(16*PI**2); delta = -(4*PI*s.F*qH*s.e).sum()*s.dx/s.L0/(12*16*PI**2)
A = float(sys.argv[2]) if len(sys.argv) > 2 else 1.2015e-6
def loc(dep, key, f1, f2, fa, fb):
    """fine grid with Richardson extrapolation, plus rows and columns outside of it from two larger grids"""
    I = lambda f: (lambda z: (z["X"][1] - z["X"][0])*np.nansum(z[key]))(ld(f % dep)); base = I("m3_loc%02d_1.npz") if 0 else None
    fine, mid = I(f1), I(f2); z = ld(f2 % dep); return fine + (fine - mid)/3, fine - mid, I(fa) - mid, I(fb) - mid
out = {}
for dep in (50, 35):
    m, e = ld("m7_mid%02d.npz" % dep), ld("m7_end%02d.npz" % dep); far = np.flatnonzero(s.x <= 36)[-1] + 1
    S1, dS, fS, nS = loc(dep, "s1", "m6_loc%02d_1.npz", "m6_loc%02d_2.npz", "m3b_loc%02d_1.npz", "m3c_loc%02d_1.npz"); B1, dB, fB, nB = loc(dep, "b1", "m6_loc%02d_1.npz", "m6_loc%02d_2.npz", "m3b_loc%02d_1.npz", "m3c_loc%02d_1.npz")
    Sm = m["M"][0][:far, :far].sum(); Bm = m["B"].sum(); En = e["M"].sum() + e["tail"].sum(); S = Sm + S1 + fS + nS + En + delta; B = Bm + B1 + fB + nB; out[dep] = (S, B)
    print("contour %.2f beta (all numbers times 1e-6)" % (dep/100)); f = lambda *v: "  ".join("%8.3f" % (1e6*x) for x in v)
    print("  sunset: line %s | short distances, fine grid %s (last refinement %s), far %s, near horizon %s | end %s | contact term %s | S = %s" % tuple(map(f, (Sm, S1, dS, fS, nS, En, delta, S))))
    print("  bubble: line %s | short distances, fine grid %s (last refinement %s), far %s, near horizon %s | B = %s" % tuple(map(f, (Bm, B1, dB, fB, nB, B))))
S = np.mean([out[k][0] for k in out]); B = np.mean([out[k][1] for k in out]); a2 = A + B + S
print("a1 = %.6e   3 a1/(16 pi^2) = %.4e" % (a1, b0)); print("A = %.3e  B = %.3e  S = %.3e   a2(2M mu = 1) = %.3e;  contours differ by %.1e" % (A, B, S, a2, out[50][0] + out[50][1] - out[35][0] - out[35][1]))
m = np.exp(-a2/b0); print("scale at which the second order vanishes: 2M mu = %.4f, mu = %.3f T_H" % (m, m*4*PI)); print("a2 at mu = T_H: %.3e,  at 2 pi T_H: %.3e" % (a2 - b0*np.log(4*PI), a2 - b0*np.log(2)))
for N in (1, 4): c = (N + 2)/3; print("N = %d fields, each: a1 %.4e  a2 %.4e  log coefficient %.4e (= a1(N) (N+8)/9 * 3/(16 pi^2): %.4e)" % (N, a1*c, c*c*(A + B) + c*S, b0*(c*c/3 + 2*c/3), a1*c*(N + 8)/9*3/(16*PI**2)))
