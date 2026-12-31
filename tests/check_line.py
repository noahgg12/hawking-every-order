"""The step that was missing in input (I1): explicit lines of flat space for pairs that are not flat (|du| > c m).
Claim: let no causal curve lead from the cell alpha (y') to the cell beta (y). Then with s = r r' Q - du (du + 2 dr), s_0 = (M+|du|)(1+|du|+m Q):
  for du = u-u' < 0:  where |s| <= c' s_0, the scaled gradient in y (d_u, r d_r at fixed u, r^(-1/2) d_Omega) is at least c' s_0;
  for du > 0:         s >= c'' s_0.
Also: all scaled derivatives of s are at most C s_0, and at s = 0 the gradient has the sign of positive energy (both null components >= 0)."""
import numpy as np
rng = np.random.default_rng(5); n = 4_000_000


def cloud(n):
    r, q = (10**rng.uniform(1, 7, n) for _ in range(2)); m, M = np.minimum(r, q), np.maximum(r, q)
    a = .2*m + 10**rng.uniform(0, 8, n); du = a*np.where(rng.random(n) < .5, 1, -1); dr = r - q
    Q = 10**rng.uniform(-9, np.log10(4), n); near = rng.random(n) < .6                              # most points close to the light cone
    Qc = du*(du + 2*dr)/(r*q); ok = near & (Qc > 0) & (Qc < 4); Q[ok] = np.clip(Qc[ok]*(1 + rng.normal(0, 1, ok.sum())*10**rng.uniform(-6, 0, ok.sum())), 0, 4)
    return r, q, m, M, du, dr, Q


r, q, m, M, du, dr, Q = cloud(n); s = r*q*Q - du*(du + 2*dr); s0 = (M + abs(du))*(1 + abs(du) + m*Q)
su, sr, so = -2*(du + dr), r*q*Q - 2*r*du, np.sqrt(r)*q*np.sqrt(np.maximum(Q*(1 - Q/4), 0))*2           # d_u, r d_r, r^(-1/2) d_theta (Q = 2-2cos)
G = np.abs(su) + np.abs(sr) + so
print("largest scaled derivative / s_0: %.2f" % (G/s0).max())
e = du < 0
for c in (.1, .03, .01): i = e & (abs(s) < c*s0); print("du<0, |s|<%.2f s_0: %7d points, smallest gradient / s_0 = %.3f; smallest d_u s and r d_r s, relative to s_0: %.1e, %.3f" % (c, i.sum(), (G/s0)[i].min(), (su/s0)[i].min(), (sr/s0)[i].min()))
# du > 0: keep pairs for which no point of the doubled cell of y' can reach the doubled cell of y (corners and random points of both cells)
i = np.where(~e & (s > 0) & (s < .3*s0))[0]; ok = np.ones(len(i), bool)
for t in range(400):
    f = lambda k: rng.choice([-1, 1], k)*rng.uniform(.5, 1, k)**(1 if t % 2 else .01); k = len(i)
    r1, q1, d1 = r[i]*(1 + .5*f(k)), q[i]*(1 + .5*f(k)), du[i] + 2*f(k) + 2*f(k); th = np.maximum(np.sqrt(Q[i]) - 2*rng.random(k)*(r[i]**-.5 + q[i]**-.5), 0)
    ok &= ~((r1*q1*th**2 - d1*(d1 + 2*(r1 - q1)) <= 0) & (d1 > 0) & (d1 + 2*(r1 - q1) > 0))
j = i[ok]; print("du>0, not causally related with margin: %d of %d points with 0 < s < 0.3 s_0; smallest s / s_0 = %.3f" % (len(j), len(i), (s/s0)[j].min() if len(j) else np.nan))
