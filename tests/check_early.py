"""Explicit flat lines r r' log^i(s)/s when the times of early points are rotated (used for the operators F, H and for chains of flat space).
Flat time tau = u + r; the point z of an early group has age m, |t| + r ~ m, t <= -c m, and tau_z -> tau_z -+ i eps with eps = lam*eta*|t|.
Claims, for y' late (t' >= -c0 r'/2):  (1) s never meets (-oo, 0], so log s is analytic along the rotation;
(2) |s| >= c lam (m+|sig'|)(m+|sig'|+r'),  so |r r'/s| <= C/lam * Lam_m(y') with Lam_m = m r'/((m+|sig'|)(m+|sig'|+r'));
(3) for two points of different early groups with r, r' >= R0, D = l+l'+|t-t'|:  |s| >= c lam D^2."""
import numpy as np
rng = np.random.default_rng(3); n = 2_000_000; c0, eta, R0 = .2, .1, 20.
x = lambda r: r + np.log(r - 1)


def point(r):
    v = rng.normal(size=(n, 3)); return r[:, None]*v/np.linalg.norm(v, axis=1)[:, None]


for m in (300., 1e4, 1e6):
    t = -m*rng.uniform(.3, 1, n); r = 1.5 + m*rng.random(n)*np.minimum(1, 10**rng.uniform(-6, 0, n)); r = np.minimum(r, -t/c0)
    rp = 1.5 + m*10**rng.uniform(-5, 4, n); sig = np.where(rng.random(n) < .5, 1, -1)*m*10**rng.uniform(-4, 4, n); tp = np.maximum(sig + x(rp), -c0*rp/2); sig = tp - x(rp)
    k = rng.random(n) < .4; tp[k] = (t + np.log((rp - 1)/(r - 1)) + np.abs(rp - r))[k] + m*rng.normal(size=k.sum())*10**rng.uniform(-6, 0, k.sum()); tp = np.maximum(tp, -c0*rp/2); sig = tp - x(rp)
    a, b = point(r), point(rp); d = np.linalg.norm(a - b, axis=1); dt = (tp - np.log(rp - 1)) - (t - np.log(r - 1))
    out = []
    for lam in (1., .1, .01):
        z = dt - 1j*lam*eta*np.abs(t); s = d*d - z*z; ang = np.pi - np.abs(np.angle(s)); Lm = m*rp/((m + np.abs(sig))*(m + np.abs(sig) + rp))
        out.append((np.max(np.abs(r*rp/s)/Lm)*lam, np.min(np.abs(s)/((m + np.abs(sig))*(m + np.abs(sig) + rp)))/lam, ang.min()/lam))
    r = np.minimum(R0 + m*rng.random(n)*np.minimum(1, 10**rng.uniform(-6, 0, n)), -t/c0); a = point(r); t2 = -m*rng.uniform(.3, 1, n); r2 = np.minimum(R0 + m*rng.random(n)*np.minimum(1, 10**rng.uniform(-6, 0, n)), -t2/c0); e = point(r2); d2 = np.linalg.norm(a - e, axis=1)
    l = np.hypot(1 + r, 1 + r2); far = np.hypot(t - t2, d2) > .1*l; D = 2 + r + r2 + np.abs(t - t2); dt2 = (t2 - np.log(r2 - 1)) - (t - np.log(r - 1))
    inner = [np.min((np.abs(d2**2 - (dt2 - 1j*lam*eta*(t2 - t))**2)/D**2)[far])/lam for lam in (1., .1, .01)]
    print("m = %.0e, lam = 1, .1, .01:" % m, " max |r r'/s| lam / Lam_m:", np.round([o[0] for o in out], 1), "  min |s|/(...)/lam:", np.round([o[1] for o in out], 3), "  distance of arg s from pi, / lam: %s" % " ".join("%.1e" % o[2] for o in out), "  two groups, min |s|/D^2/lam:", " ".join("%.1e" % v for v in inner))
