"""Tests for the thermal character with the interaction at all radii (thermal.typ, last part). 2M = 1, beta = 4 pi.
Parts: lemma equilibrium horizon far chain-smooth chain-constant chain-sharp cone network cutoff. Uses check_thermal.py."""
import sys
import time
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from scipy.fft import dst
from scipy.integrate import solve_ivp
from scipy.interpolate import CubicSpline

import check_thermal as ct

PI, B = np.pi, ct.B
R0 = 3.0
X0 = R0 + np.log(R0 - 1)


def step(s):
    """1 for s < 0, 0 for s > 1, smooth"""
    s = np.clip(s, 1e-9, 1 - 1e-9)
    a, b = np.exp(-1 / s), np.exp(-1 / (1 - s))
    return b / (a + b)


def lemma(pool):
    """a thermal mode, conditioned on being empty: <0|A|0> = omega(exp(-nu dbar d) A);
    and in the finite model of check_thermal: emission by an empty environment = time reversed equilibrium with nothing coming out"""
    n, w = 160, 0.45
    nu = w / (1 - w)
    a = np.diag(np.sqrt(np.arange(1, n)), 1)
    ad, rho = a.T, np.diag(w ** np.arange(n)) * (1 - w)
    rng = np.random.default_rng(5)
    for word in ("cC", "ccCC", "cCcC", "CcCccC", "ccCcCC"):
        A = np.eye(n)
        for q in word:
            A = A @ (a if q == "c" else ad)
        A = A + rng.normal() * (a + ad) @ (a + ad)
        for f, name in ((1, ""), (1.05, " (5 percent wrong)")):
            t, s, fac = A, 0, 1.0
            for j in range(8):
                s += fac * np.trace(rho[: n - 40, : n - 40] @ t[: n - 40, : n - 40])
                d = t @ ad - ad @ t
                t, fac = a @ d - d @ a, -fac * nu * f / (j + 1)
            err = abs(s - A[0, 0]) / max(1, abs(A[0, 0]))
            if f == 1:
                good = err
        print("   %-7s exact %.6f, error %.1e; with a wrong temperature %.1e" % (word, A[0, 0], good, err))
        assert good < 1e-9 < 1e-3 < err


def green(k, x, r):
    """retarded function of the radial equation, l = 0, from X0 to the points x (complex k allowed only through ct.modes: real k)"""
    fin, fup, _ = ct.modes((k, 0, x, r))
    i = np.searchsorted(x, X0)
    a, b = fin[i], fup[i]                          # x[i] = X0
    T = (fin[0] * np.exp(1j * k * x[0]))           # psi_in = T exp(-ikx) at the horizon
    return np.where(x < X0, fin * b, a * fup) / (2j * k * T), fin, fup, i


def points(xmin, xmax, h):
    """Gauss points, with X0 added as a point of weight zero"""
    p, w = np.polynomial.legendre.leggauss(4)
    e1 = np.linspace(xmin, X0, int((X0 - xmin) / h) + 2)
    e2 = X0 + np.r_[np.arange(0, 4, h), np.geomspace(4, xmax - X0, int(12 * np.log((xmax - X0) / 4)) + 2)]
    e = np.r_[e1, e2[1:]]
    x = ((e[1:] + e[:-1])[:, None] / 2 + np.diff(e)[:, None] / 2 * p).ravel()
    q = (np.diff(e)[:, None] / 2 * w).ravel()
    j = np.searchsorted(x, X0)
    x, q = np.insert(x, j, X0), np.insert(q, j, 0)
    return x, np.array([ct.rad(v) for v in x]), q


def matsubara(n, x, r, q, M):
    """X(i n/2) = int dx F M G^2 with the Euclidean functions, regular at the horizon"""
    if n:                                          # beyond x = 60 the integrand is below exp(-50)
        c = x < 60
        x, r, q, M = x[c], r[c], q[c], M[c]
    F = 1 - 1 / r
    if n == 0:
        fin, fup, W = r, -r * np.log1p(-1 / r), -1.0
    else:
        o = n / 2

        def rhs(s, y):
            f = 1 - 1 / y[2]
            return [y[1], (f / y[2] ** 3 + o * o) * y[0], f]

        s = solve_ivp(rhs, (x[0], x[-1]), [np.exp(o * (x[0] - X0)), o * np.exp(o * (x[0] - X0)), r[0]], t_eval=x, method="DOP853", rtol=1e-10, atol=1e-300)
        fin, dfin = s.y[0], s.y[1]
        xe = x[-1] + 30 / o
        s = solve_ivp(rhs, (xe, x[0]), [np.exp(-o * (xe - X0)), -o * np.exp(-o * (xe - X0)), ct.rad(xe)], t_eval=x[::-1], method="DOP853", rtol=1e-10, atol=1e-300)
        fup, dfup = s.y[0][::-1], s.y[1][::-1]
        i = np.searchsorted(x, X0)
        W = fin[i] * dfup[i] - dfin[i] * fup[i]
    i = np.searchsorted(x, X0)
    G = np.where(x < X0, fin * fup[i], fin[i] * fup) / W
    return (q * F * M) @ G**2


def _green(a):
    return green(*a)


def equilibrium(pool):
    """first order in a static potential that does not vanish at the horizon: real time, retarded = Euclidean, regular at the horizon"""
    x, r, q = points(-26.0, 30.0, 0.35)
    M = np.exp(-((r - 1) ** 2) / 8)
    e = np.r_[np.geomspace(1e-4, 0.05, 12), np.arange(0.1, 9.01, 0.05)]
    p, w = np.polynomial.legendre.leggauss(4)
    k = ((e[1:] + e[:-1])[:, None] / 2 + np.diff(e)[:, None] / 2 * p).ravel()
    dk = (np.diff(e)[:, None] / 2 * w).ravel()
    X = np.array([(q * (1 - 1 / r) * M) @ g[0] ** 2 for g in pool.map(_green, [(kk, x, r) for kk in k], chunksize=8)])
    v = [-1 / PI * (dk / np.tanh(b * k / 2)) @ X.imag for b in (B, 1.05 * B)]
    v = [a - 1 / PI * X.imag[0] / k[0] * (2 / b) * e[0] for a, b in zip(v, (B, 1.05 * B))]          # k < 1e-4
    N = 24
    m = np.array([matsubara(n, x, r, q, M) for n in range(N + 1)])
    c = m[-1] * (N / 2) ** 3                                                                        # X(i omega) ~ c omega^-3
    E = -2 / B * (m[0] / 2 + m[1:].sum() + 8 * c * (1 / (2 * (N + 0.5) ** 2)))
    print("   change of <phi^2> (l = 0) at r = 3: real time %.7f, Euclidean %.7f, relative difference %.1e; with a wrong temperature %.1e" % (v[0], E, abs(v[0] / E - 1), abs(v[1] / E - 1)))
    assert abs(v[0] / E - 1) < 2e-4 < 5e-3 < abs(v[1] / E - 1)


def horizon(pool):
    """a potential of unit strength at the depth x = -a: its influence on the Unruh state at r = 3 does not decrease"""
    k = np.r_[np.geomspace(1e-4, 0.02, 50, endpoint=False), np.arange(0.02, 2.5, 0.01)]
    x = np.array([-12.0, -11.5, X0])
    r = np.array([ct.rad(v) for v in x])
    res = list(pool.map(ct.modes, [(kk, 0, x, r) for kk in k], chunksize=4))
    fin, fup = np.array([a[0] for a in res]), np.array([a[1] for a in res])
    E = np.exp(1j * k[:, None] * x[:2])
    s = np.linalg.solve(np.stack([E, E.conj()], 2), fup[:, :2, None])[:, :, 0]            # psi_up = alpha (e^{ikx} + R' e^{-ikx})
    Rp, up, inn, T = s[:, 1] / s[:, 0], fup[:, 2] / s[:, 0], fin[:, 2], fin[:, 0] * E[:, 0]
    assert abs(abs(Rp) ** 2 + abs(T) ** 2 - 1).max() < 1e-4
    nu = 1 / np.expm1(B * k)
    g = ((1 + 2 * nu) * abs(up) ** 2 * Rp + T * up * inn.conj()) / (4 * PI * k * k)
    kk = np.linspace(1e-4, 2.49, 2000001)
    g = np.interp(kk, k, g.real) + 1j * np.interp(kk, k, g.imag)
    lim = -abs(up[0] / k[0]) ** 2 / (4 * B)
    v = [np.trapezoid((g * np.exp(2j * kk * a)).imag, kk) for a in (5, 10, 20, 40, 80, 160)]
    print("   depth 5 to 160: " + " ".join("%.4f" % a for a in v) + "; expected limit %.4f" % lim)
    assert all(abs(a / lim - 1) < 0.06 for a in v)


def far(pool):
    """cutoff at the radius Y, first order: the state of the hole has a limit, equilibrium has none"""
    Ys = [10, 20, 40, 80, 160, 320, 640]
    x, r, q = points(-14.0, 1310.0, 0.6)
    e = np.r_[np.geomspace(2e-6, 0.02, 40), np.arange(0.03, 1.21, 0.01)]
    p, w = np.polynomial.legendre.leggauss(3)
    k = ((e[1:] + e[:-1])[:, None] / 2 + np.diff(e)[:, None] / 2 * p).ravel()
    dk = (np.diff(e)[:, None] / 2 * w).ravel()
    res = list(pool.map(_green, [(kk, x, r) for kk in k], chunksize=8))
    nu = 1 / np.expm1(B * k)
    u = []
    for Y in Ys:
        M = step(r / Y - 1) - step(r / Ys[0] - 1)
        W = q * (1 - 1 / r) * M
        s = 0
        for (G, fin, fup, i), kk, d, n in zip(res, k, dk, nu):
            a, b = (W / r**2 * G) @ fup, (W / r**2 * G) @ fin
            s += d / (4 * PI * kk) * 2 * ((1 + 2 * n) * a * fup[i].conj() + b * fin[i].conj()).real
        u.append(s)
    h = []
    for Y in Ys:
        M = step(r / Y - 1)
        h.append(-2 / B * (matsubara(0, x, r, q, M) / 2 + sum(matsubara(n, x, r, q, M) for n in range(1, 5))))
    print("   hole, potential 1/r^2 up to Y = 10...640, change relative to Y = 10: " + " ".join("%.5f" % a for a in u))
    d = -np.diff(u)
    print("   ratios of successive differences: " + " ".join("%.2f" % (d[j + 1] / d[j]) for j in range(len(d) - 1)))
    print("   equilibrium, constant potential (thermal mass): " + " ".join("%.1f" % a for a in h))
    assert all(0 < d[j + 1] / d[j] < 0.75 for j in range(1, len(d) - 1)) and h[-1] / h[-2] > 1.9


def chain(name):
    """flat space, order lambda^2, l = 0: the chain A h Sigma h A for a coupling h(r) that ends between r = 1 and 2 (units of Y).
    Sources of width s = 1/Y: the maximum may only grow like a power of log Y"""
    Lb, N, eta, r1, T = 16.0, 2**14, 0.6, 0.4, (0.5, 0.9, 1.3)
    h = Lb / N
    r, p = h * np.arange(1, N), PI * np.arange(1, N) / Lb
    g = {"constant": np.ones_like(r), "smooth": step(r - 1), "sharp": (r < 1.5) * 1.0}[name]
    S = lambda f: dst(f, type=1, norm="ortho")
    D = lambda x: S(x.real) + 1j * S(x.imag)
    out = []
    for s in (0.04, 0.02, 0.01):
        om = np.arange(-6 / s, 6 / s, 0.35) + 1j * eta
        o, src = {t: 0 for t in T}, S(np.exp(-((r - r1) ** 2) / 2 / s**2) / np.sqrt(2 * PI) / s)
        for i in range(0, len(om), 64):
            w = om[i : i + 64, None]
            k2 = p[None] ** 2 - w**2
            x = D(D(g * D(k2 * np.log(k2) * D(g * D(src / k2)))) / k2)
            for t in T:
                o[t] = o[t] + (np.exp(-1j * w * t) * x).real.sum(0) * 0.35 / 2 / PI
        out.append([abs(o[t][r > 0.1]).max() for t in T])
        print("   %s, Y = %d: largest value at t = 0.5, 0.9, 1.3: %s" % (name, round(1 / s), " ".join("%.3f" % a for a in out[-1])), flush=True)
    m = max(out[-1])
    assert m > 100 if name == "sharp" else m < 4


def _cone(a):
    """part of the frequency integral for the chain of order lambda^2 in a box of the size 4, source at r = 0.4"""
    smooth, s, lo, hi = a
    Lb, N, eta, r1 = 4.0, 2**14, 0.6, 0.4
    r, p = Lb / N * np.arange(1, N), PI * np.arange(1, N) / Lb
    S = lambda f: dst(f, type=1, norm="ortho")
    D = lambda x: S(x.real) + 1j * S(x.imag)
    g, src = step(r - 1) if smooth else np.ones_like(r), S(np.exp(-((r - r1) ** 2) / 2 / s**2) / np.sqrt(2 * PI) / s)
    om, o = -6 / s + 0.35 * np.arange(lo, hi) + 1j * eta, {t: 0 for t in CONE}
    for i in range(0, len(om), 64):
        w = om[i : i + 64, None]
        k2 = p[None] ** 2 - w**2
        x = D(D(g * D(k2 * np.log(k2) * D(g * D(src / k2)))) / k2)
        for t in CONE:
            o[t] = o[t] + (np.exp(-1j * w * t) * x).real.sum(0) * 0.35 / 2 / PI
    return o


def network(pool):
    """exponent of the parametric form (Y = 1), E = -s/(4A) + i sum q_j c_j xi - Q, for parameters i rho_e exp(i theta_e):
    damping by small rotations, eq. (net) and (damp) of the paper. Renormalized sets are scaled by sigma^2, nested ones twice;
    allowed only if all lines of the set have rho_e < 1"""
    rng, M = np.random.default_rng(11), 300000
    graphs = {
        "three points": [(0, 2), (2, 3), (2, 3), (3, 4), (3, 4), (2, 4), (4, 1)],  # 0 = x, 1 = y
        "sunset in a sunset": [(0, 2), (2, 3), (2, 3), (2, 4), (4, 5), (4, 5), (4, 5), (5, 3), (3, 1)],
        "four points": [(0, 2), (2, 3), (2, 4), (2, 5), (3, 4), (3, 4), (4, 5), (3, 5), (5, 1)],
    }

    sets = {"three points": [(1, 2), (1, 2, 3, 4, 5)], "sunset in a sunset": [(4, 5, 6), (1, 2, 3, 4, 5, 6, 7)], "four points": [(4, 5), (1, 2, 3, 4, 5, 6, 7)]}

    def laplace(ed, al, n):
        L = np.zeros((len(al), n + 2, n + 2), al.dtype)
        for e, (a, b) in enumerate(ed):
            g = 1 / al[:, e]
            L[:, a, a] += g
            L[:, b, b] += g
            L[:, a, b] -= g
            L[:, b, a] -= g
        return L

    def solvable(ed, rho, n):
        """leave out what cannot be solved accurately"""
        L = laplace(ed, rho, n)[:, 2:, 2:]
        d = 1 / np.sqrt(np.einsum("mii->mi", L))
        return np.linalg.eigvalsh(L * d[:, :, None] * d[:, None, :])[:, 0] > 1e-9

    def solve(ed, al, q):
        n = q.shape[1]
        L = laplace(ed, al, n)
        V, W = np.zeros((2, len(al), n + 2), complex)
        V[:, 1] = 1
        V[:, 2:] = np.linalg.solve(L[:, 2:, 2:], -L[:, 2:, 1:2])[:, :, 0]
        W[:, 2:] = np.linalg.solve(L[:, 2:, 2:], q[:, :, None] + 0j)[:, :, 0]
        i, j = (np.stack([(v[:, a] - v[:, b]) / al[:, e] for e, (a, b) in enumerate(ed)], 1) for v in (V, W))
        return V[:, 2:], (i * i * al).sum(1), (q * W[:, 2:]).sum(1), i, j  # c, 1/A, Q, currents

    for name, ed in graphs.items():
        n = max(map(max, ed)) - 1
        rho = 10 ** (rng.uniform(-4, 4, (M, 1)) * (rng.random((M, 1)) < 0.5) + rng.uniform(-4, 4, (M, len(ed))))
        q = rng.normal(size=(M, n)) * 10 ** rng.uniform(-2, 3, (M, 1))
        s, xi = rng.uniform(-1, 1, M) * 10 ** (-rng.uniform(0, 6, M) * (rng.random(M) < 0.5)), rng.uniform(-1, 1, M)
        half = np.ix_(rng.random(M) < 0.5, sets[name][1])                  # in half of the cases the outer set is short, so that it is scaled
        rho[half] = np.minimum(rho[half], 1 / rho[half])
        outer = np.ix_(rng.random(M) < 0.3, [e for e in range(len(ed)) if e not in sets[name][1]])
        rho[outer] = 10 ** rng.uniform(-7, -4, rho[outer].shape)           # and in 30% the lines to x and y are very short
        ok = solvable(ed, rho, n)
        rho, q, s, xi = rho[ok], q[ok], s[ok], xi[ok]
        c, g, Q, i0, j0 = solve(ed, rho + 0j, q)
        assert ok.mean() > 0.98 and -1e-5 < c.real.min() and c.real.max() < 1 + 1e-5 and (Q.real >= 0).all()
        # identity for the derivative, on moderate parameters
        r1, q1 = 10 ** rng.uniform(-1, 1, (200, len(ed))) + 0j, rng.normal(size=(200, n))
        E = lambda al: (lambda v: -s[:200] / 4 * v[1] + 1j * (q1 * v[0]).sum(1) * xi[:200] - v[2])(solve(ed, al, q1))
        _, _, _, i1, j1 = solve(ed, r1, q1)
        err = []
        for e in range(len(ed)):
            h = np.zeros(len(ed))
            h[e] = 1e-5
            ex = [-j1[:, e] ** 2 + sg * 1j * i1[:, e] * j1[:, e] * xi[:200] + s[:200] / 4 * i1[:, e] ** 2 for sg in (1, -1)]
            num = (E(r1 * (1 + h)) - E(r1 * (1 - h))) / (2e-5 * r1[:, e])
            err.append(min(abs(num - x).max() for x in ex))
        eps, sg = 0.2 / (1 + np.linalg.norm(q, axis=1)) ** 2, np.sign(s)[:, None]
        long, short, count = rho >= 2, rho < 1, []

        def largest(scale, large, small):
            """scale: use the sets with all rho_e < 1; large, small = +-1 or 0: direction of the rotation"""
            f = np.ones(rho.shape)
            for lines, sig2 in zip(sets[name], sigma2):
                f[:, lines] *= np.where(scale & short[:, lines].all(1), sig2, 1)[:, None]
            use = solvable(ed, rho * f, n) & ((f < 1).any(1) | (not scale))   # with scaling: only the cases in which a set is scaled
            r1, r0, q0, s0, sg0, e0 = rho[use], (rho * f)[use], q[use], s[use], sg[use], eps[use]
            up = np.clip(np.log2(r1), 0, 1)                                 # the angle changes continuously for 1 < rho < 2
            th = (-large * up - small * sg0 * (1 - up)) * e0[:, None]
            _, _, _, i0, j0 = solve(ed, 1j * r0, q0)
            D = e0 / 4 * ((long[use] * r0 * abs(j0) ** 2).sum(1) + abs(s0) / 4 * (short[use] * r0 * abs(i0) ** 2).sum(1))
            c, g, Q, _, _ = solve(ed, 1j * r0 * np.exp(1j * th), q0)
            count.append(use.mean())
            return ((-s0 / 4 * g + 1j * (q0 * c).sum(1) * xi[use] - Q).real + D).max()

        sigma2 = 10 ** rng.uniform(-3, 0, (2, len(rho)))
        res = [largest(*x) for x in ((False, 1, 1), (True, 1, 1), (False, 0, 1), (False, 1, -1))]
        # control: a set with long lines (rho = 3, angle of the long ones) is scaled although this is not allowed; s = -1, q = 0
        ctrl = []
        for sig2 in (1e-2, 1e-4, 1e-6):
            al = np.full((1, len(ed)), 1e-9 * 1j * np.exp(0.05j))
            al[:, sets[name][1]] = 3 * sig2 * 1j * np.exp(-0.05j)
            ctrl.append((solve(ed, al, np.zeros((1, n)))[1] / 4).real[0])
        print("   %s, %d samples: derivative up to %.0e; Re E + damping <= %.2f; %d cases with scaled sets: <= %.2f" % (name, ok.sum(), max(err), res[0], count[1] * ok.sum(), res[1]))
        print("      controls: large ones not rotated %.0e; small ones the wrong way %.0e; a long set scaled by 1e-2, 1e-4, 1e-6: %.1e %.1e %.1e" % (*res[2:], *ctrl))
        assert max(err) < 1e-5 and max(res[:2]) < 2 and min(res[2:]) > 1e5 and count[1] > 0.4
        assert ctrl[1] > 90 * ctrl[0] > 0 and ctrl[2] > 90 * ctrl[1]


def cutoff(pool):
    """int dtau/tau [exp(-a tau) - chi(tau)] on tau = i rho exp(i th) for three cutoffs chi (mu = 1), and the size of chi on the short lines"""
    from scipy.special import digamma

    eps, Y = 0.05, 30
    x = np.linspace(-40, 14, 1000001)
    chi = {"rational": lambda t: (1 + t) ** -4.0, "exponential": lambda t: np.exp(-t), "sharp": lambda t: (abs(t) < 1) * 1.0}
    value, size = {k: [] for k in chi}, {k: [] for k in chi}
    for name, f in chi.items():
        for a in (0.3, 2.0):
            exact = -np.log(a) + {"rational": digamma(4), "exponential": 0, "sharp": -np.euler_gamma}[name]
            tau = 1j * np.exp(x - 1j * eps)
            value[name].append(((np.exp(-a * tau) - f(tau)) * (x[1] - x[0])).sum() - exact)
        for th in (-eps, eps):                                              # s > 0, and s < 0 for rho_e < Y^2
            size[name].append(abs(f(1j * np.logspace(-4, 2 * np.log10(Y), 4001) * np.exp(1j * th))).max())
        v = max(value[name], key=abs)
        print("   %-12s difference to real tau %.6f%+.6fi; largest value for s > 0: %.3g, for s < 0: %.3g" % (name, v.real, v.imag, *size[name]))
    assert abs(np.array(value["rational"])).max() < 1e-4 and max(size["rational"]) < 1.1
    assert abs(np.array(value["sharp"]).imag).min() > 1 and size["exponential"][1] > 1e10


CONE = (0.9, 1.1, 1.2, 1.3)


def cone(pool):
    """coefficient of the logarithm at the light cone: with the cutoff it is (h(x)^2+h(y)^2)/2 times the one without"""
    widths, r1 = (0.01, 0.005, 0.0025, 0.00125), 0.4
    r, v = 4.0 / 2**14 * np.arange(1, 2**14), {}
    for s in widths:
        n = int(np.ceil(12 / s / 0.35))
        for sm in (True, False):
            res = list(pool.map(_cone, [(sm, s, i, min(n, i + 256)) for i in range(0, n, 256)]))
            for t in CONE:
                v[sm, s, t] = float(CubicSpline(r, sum(a[t] for a in res))(r1 + t))
    w = np.array(widths)
    for t in CONE:
        A, C = (np.array([v[sm, s, t] for s in widths]) for sm in (True, False))
        h = float(step(np.array(t + r1 - 1)))
        ray = (step(np.linspace(r1, r1 + t, 2001) - 1) ** 2).mean()
        c = np.linalg.solve(np.stack([C, np.ones(4), w * np.log(w), w], 1), A)[0]
        print("   r = 0.4 to %.1f: fitted %.4f, claimed (1+h^2)/2 = %.4f; not h = %.4f, not the mean of h^2 on the ray %.4f" % (r1 + t, c, (1 + h * h) / 2, h, ray))
        assert abs(c - (1 + h * h) / 2) < 0.006 < abs(c - ray)


PARTS = ["lemma", "equilibrium", "horizon", "far", "chain-smooth", "chain-constant", "chain-sharp", "cone", "network", "cutoff"]
if __name__ == "__main__":
    with ProcessPoolExecutor(6 if "cone" in sys.argv[1:] else 4) as pool:
        for n in sys.argv[1:] or PARTS:
            t = time.time()
            print(n)
            chain(n.split("-")[1]) if n.startswith("chain") else globals()[n](pool)
            print(f"   passed, {time.time() - t:.0f} s")
