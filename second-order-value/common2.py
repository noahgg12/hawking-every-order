"""Shared pieces for the second-order luminosity: local square q_U on a grid, thermal factors, first-order check."""
import csv, os
import numpy as np
from scipy.interpolate import CubicSpline, BarycentricInterpolator
PI = np.pi; HERE = os.path.dirname(os.path.abspath(__file__))


class Waves:
    def __init__(s, file):
        z = np.load(file)
        for n in "x k w P U R T r F".split(): setattr(s, n, z[n])
        s.F = np.where(s.x < -20, np.exp(np.minimum(s.x, 0) - 1), s.F)                       # r - 1 is lost to rounding there
        s.n = 1/np.expm1(4*PI*s.k); s.l = np.arange(len(s.P)); s.g = 2*s.l + 1; s.dx = s.x[1] - s.x[0]
        s.L0 = (s.g[:, None]*s.w*s.k*s.n*np.abs(s.T)**2).sum()/(2*PI)
        s.q = square(s)
        # e(x,x) r^2 = sum (2l+1)/(4 pi) * (-1/pi) int n Im[conj(R) psi_in^2]
        s.e = np.einsum("l,k,lxk->x", s.g/(4*PI), s.w*s.n, -np.imag(np.conj(s.R)[:, None]*s.P**2))/PI
        s.P1 = .25*4*PI*(s.F*s.q*s.e).sum()*s.dx                               # d^3x q e = 4 pi F dx q (r^2 e)


def square(s):
    """q_U(r): Hartle-Hawking minus incoming thermal waves for small r, Boulware plus outgoing thermal waves for large r"""
    d = [r for r in csv.DictReader(open(os.path.join(HERE, "..", "tests", "square.csv"))) if r["r"] != "inf"]
    g = lambda n: np.array([float(r[n]) if r[n] not in ("", "nan", "-inf", "inf") else np.nan for r in d]); r0, qh, qb = g("r"), g("hartle_hawking"), g("boulware"); u = 1/s.r
    th = lambda W: np.einsum("l,k,lxk->x", s.g/(4*PI), s.w*s.n/(2*PI*s.k), np.abs(W)**2)/s.r**2
    pg = lambda v: (1 + v + v*v + v**3)/(192*PI**2)
    ok = np.isfinite(qh); a = CubicSpline(np.append(0, 1/r0[ok][::-1]), np.append(0, (qh[ok] - pg(1/r0[ok]))[::-1]))
    near = pg(u) + a(u) - th(s.P)
    ok = np.isfinite(qb) & (r0 > 1.4); b = CubicSpline(np.append(0, 1/r0[ok][::-1]), np.append(0, (qb[ok]*r0[ok]**3)[::-1]))
    far = b(np.minimum(u, .7))*u**3 + th(s.U); t = np.clip((s.r - 2)/2, 0, 1); t = t*t*(3 - 2*t); s.near, s.far = near, far; return near*(1 - t) + far*t
