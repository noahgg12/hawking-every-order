"""Radial waves of a massless field outside a Schwarzschild black hole (units 2M=1), for the test of step 5 (chain.py).

h(x) = e^{ikx} chi(r) is the solution that is purely outgoing far away, x = r + log(r-1). With h = A e^{ikx} + B e^{-ikx} at the horizon,
  T = 1/A,  R = -conj(B)/A,   psi_up = T h,   psi_in = conj(h) + R h.
chi solves  chi'' + 2ik chi' = V chi  (derivatives in x),  V = (1-1/r)(l(l+1)/r^2 + 1/r^3).
"""
import sys, time
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from scipy.integrate import solve_ivp


def series(k, l, r, terms=40):
    """chi and d chi/dr far away, asymptotic series in 1/r, cut off at its smallest term"""
    L = l*(l + 1); c = [1. + 0j]; prev = 0j; r = np.asarray(r, float)
    for m in range(terms):
        new = ((m*(m + 1) - L)*c[-1] - m*m*prev)/(2j*k*(m + 1)); prev = c[-1]; c.append(new)
    chi = np.zeros(r.shape, complex); d = np.zeros(r.shape, complex); last = np.full(r.shape, np.inf); on = np.ones(r.shape, bool)
    for n, a in enumerate(c):
        t = a*r**(-n); size = np.abs(t); on &= (size <= last) | (size == 0) | (n < l + 2); last = np.where(size > 0, size, last)
        chi += np.where(on, t, 0); d += np.where(on, -n*t/r, 0)
    return chi, d


def solve(args):
    """R, T and chi at the radii rs, for one k > 0 and one l"""
    k, l, rs = args; r0 = max((60 + 4*l*l)/k, 60. + 10*l)
    out = np.zeros(len(rs), complex); far = rs >= r0
    if far.any(): out[far] = series(k, l, rs[far])[0]
    c, d = series(k, l, r0); x0 = r0 + np.log(r0 - 1); L = l*(l + 1)

    def rhs(x, y):
        f = y[2].real; q = f/(1 + f); r = 1 + f                       # y[2] = r-1
        return [y[1], q*(L/r**2 + 1/r**3)*y[0] - 2j*k*y[1], q]
    near = np.where(~far)[0][::-1]; xs = rs[near] + np.log(rs[near] - 1); xh = -22.
    s = solve_ivp(rhs, (x0, xh), [complex(c), complex(d*(1 - 1/r0)), r0 - 1 + 0j], method="DOP853", rtol=1e-11, atol=1e-13, t_eval=np.append(xs, xh))
    out[near] = s.y[0][:-1]; X, D = s.y[0][-1], s.y[1][-1]
    A = X + D/(2j*k); B = -D/(2j*k)*np.exp(2j*k*xh)
    return -np.conj(B)/A, 1/A, out


def table(l, ks, rs, workers=4):
    rs, back = np.unique(np.asarray(rs, float), return_inverse=True)
    jobs = [(k, l, rs) for k in ks]
    if workers == 1: res = [solve(j) for j in jobs]
    else:
        with ProcessPoolExecutor(workers) as p: res = list(p.map(solve, jobs, chunksize=8))
    return np.array([a[0] for a in res]), np.array([a[1] for a in res]), np.array([a[2] for a in res])[:, back]


if __name__ == "__main__":
    t = time.time(); ks = np.geomspace(1e-5, 8, 60); rs = np.array([3., 30., 1e3, 1e5])
    for l in (0, 1, 2):
        R, T, c = table(l, ks, rs)
        print("l=%d: largest | |R|^2+|T|^2-1 | = %.1e;  |T|/k^(l+1) for small k: %s;  |R| at k=1,2,4,8: %s" % (l, abs(abs(R)**2 + abs(T)**2 - 1).max(),
              np.round(abs(T[:3])/ks[:3]**(l + 1), 4), ["%.1e" % abs(R[np.argmin(abs(ks - q))]) for q in (1, 2, 4, 8)]), "[%.0f s]" % (time.time() - t), flush=True)
