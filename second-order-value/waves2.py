"""Radial waves of the hole for the second-order luminosity (units 2M = 1, beta = 4 pi). Uses waves() of tests/direct.py.
    python waves2.py OUT.npz XMIN XMAX DX LMAX      stores psi_in, psi_up, R, T on the grid of x for l <= LMAX and on Gauss points in k"""
import os, sys, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tests")); sys.dont_write_bytecode = True
import numpy as np
from concurrent.futures import ProcessPoolExecutor


def kgrid(xmax):
    e = [0, .01, .03, .07, .14, .25, .4, .6, .85, 1.2, 1.7, 2.4, 3.4]; k, w = [], []
    for a, b in zip(e[:-1], e[1:]):
        n = 10 + int((b - a)*(xmax + 25)*min(1.3, 2.6/(1 + b))); t, v = np.polynomial.legendre.leggauss(n); k.append((a + b)/2 + (b - a)/2*t); w.append((b - a)/2*v)
    return np.concatenate(k), np.concatenate(w)


def job(a):
    l, k, x = a; import direct
    with np.errstate(all="ignore"):
        psi, h, R, T = direct.waves(l, k, x, fine=min(.025, .5/(1 + l)))
        up = h*T
    bad = ~(np.isfinite(psi).all(0) & np.isfinite(up).all(0) & np.isfinite(R) & np.isfinite(T))
    if bad.any():                                                # overflow at very low frequencies and high degrees: psi is proportional to k there, T is zero
        j = np.flatnonzero(bad)[-1] + 1; assert k[j] < .012*l, (l, k[j])
        for A in (psi, up): A[:, :j] = A[:, j:j + 1]*(k[:j]/k[j])
        R[:j], T[:j] = R[j], 0
    d = np.flatnonzero(x < -24.6)                                # direct.waves starts at -25; below that the potential is < 1e-10 and the waves are exact exponentials
    if len(d):
        i = d[-1] + 1; b = (up[i] - np.exp(1j*k*x[i]))*np.exp(1j*k*x[i]); psi[d] = psi[i]*np.exp(-1j*np.outer(x[d] - x[i], k)); up[d] = np.exp(1j*np.outer(x[d], k)) + b*np.exp(-1j*np.outer(x[d], k))
    return l, psi, up, R, T, np.abs(np.abs(R)**2 + np.abs(T)**2 - 1).max()


if __name__ == "__main__":
    out, xa, xb, dx, L = sys.argv[1], *map(float, sys.argv[2:5]), int(sys.argv[5]); t0 = time.time()
    x = xa + dx*np.arange(int(round((xb - xa)/dx)) + 1); k, w = kgrid(xb + max(0, -xa - 25) + float(os.environ.get("KEXTRA", 0))); print(len(x), "radii,", len(k), "frequencies")
    P = np.zeros((L + 1, len(x), len(k)), complex); U = P.copy(); R = np.zeros((L + 1, len(k)), complex); T = R.copy(); err = []
    with ProcessPoolExecutor(6) as pool:
        for l, p, u, r, t, e in pool.map(job, [(l, k, x) for l in range(L, -1, -1)]): P[l], U[l], R[l], T[l] = p, u, r, t; err.append(e)
    print("unitarity", max(err), " not finite:", (~np.isfinite(P)).sum(), (~np.isfinite(U)).sum(), " %.0f s" % (time.time() - t0))
    import direct; f = direct.radius(x) - 1; np.savez(out, x=x, k=k, w=w, P=P, U=U, R=R, T=T, r=1 + f, F=f/(1 + f))
