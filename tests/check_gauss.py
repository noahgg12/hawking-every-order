"""Tests for the flat chain with the cutoff g_Y = exp(-r^2/Y^2) at every point (units Y = 1).
Parts: factor euclid cone limits sphere row. Usage: python check_gauss.py [parts]"""
import sys
import time
from concurrent.futures import ProcessPoolExecutor

import numpy as np

PI = np.pi
GRAPHS = {                                          # 0 = x, 1 = y; each inner point has four line ends, tadpoles are left out
    "sunset": [(0, 2), (2, 3), (2, 3), (2, 3), (3, 1)],
    "three points": [(0, 2), (2, 3), (2, 3), (3, 4), (3, 4), (2, 4), (4, 1)],
    "sunset in a sunset": [(0, 2), (2, 3), (2, 3), (2, 4), (4, 5), (4, 5), (4, 5), (5, 3), (3, 1)],
    "two sunsets": [(0, 2), (2, 3), (2, 3), (2, 3), (3, 4), (4, 5), (4, 5), (4, 5), (5, 1)],
}


def laplace(ed, g, n):
    L = np.zeros((len(g), n + 2, n + 2), g.dtype)
    for e, (a, b) in enumerate(ed):
        L[:, a, a] += g[:, e]
        L[:, b, b] += g[:, e]
        L[:, a, b] -= g[:, e]
        L[:, b, a] -= g[:, e]
    return L


def factor(pool):
    """Psi = det(1 + 1/K)^(-3/2) exp(-kappa): the factor by which the cutoff changes the integrand of the parametric form.
    Claim: |Psi| <= 1 for all rotations up to +-90 degrees, and logarithmic derivatives are bounded"""
    rng, M = np.random.default_rng(3), 60000
    for name, ed in GRAPHS.items():
        n = max(map(max, ed)) - 1
        al = 10 ** (rng.uniform(-3, 3, (M, 1)) + rng.uniform(-3, 3, (M, len(ed))))
        th = rng.choice([-1, 1], M) * PI / 2 * np.where(rng.random(M) < 0.5, 1, rng.random(M))
        x, y = rng.normal(size=(2, M, 3)) * 0.7
        L = laplace(ed, 1 / al, n)[:, 2:, 2:]
        d = 1 / np.sqrt(np.einsum("mii->mi", L))
        ok = np.linalg.eigvalsh(L * d[:, :, None] * d[:, None, :])[:, 0] > 1e-7
        al, th, x, y = al[ok], th[ok], x[ok], y[ok]

        def psi(la):
            """log Psi as a function of the logarithms of the parameters, by the formula of the paper"""
            K = laplace(ed, np.exp(-la) / 4, n)
            b, K = -K[:, 2:, 1], K[:, 2:, 2:]
            c = np.linalg.solve(K, b[:, :, None])[:, :, 0]
            m = x[:, None] + c[:, :, None] * (y - x)[:, None]
            f = np.exp(1j * th)[:, None, None] * np.eye(n)
            kap = (m * np.linalg.solve(K + f, K @ m)).sum((1, 2))
            lam = np.linalg.eigvalsh(K)
            return -1.5 * np.log(1 + np.exp(1j * th)[:, None] / lam).sum(1) - kap, c

        def direct():
            """the same from the Gaussian integral over the positions, on real parameters"""
            K = laplace(ed, 1 / al / 4, n)
            B, K = -K[:, 2:, :2], K[:, 2:, 2:]
            q = []
            for s in (0, 1):
                A = K + s * np.eye(n)
                J = B[:, :, :1] * x[:, None] + B[:, :, 1:] * y[:, None]
                g = B.sum(1)
                q.append((g[:, 0] * (x * x).sum(1) + g[:, 1] * (y * y).sum(1) - (J * np.linalg.solve(A, J)).sum((1, 2)), np.linalg.slogdet(A)[1]))
            return -1.5 * (q[1][1] - q[0][1]) - (q[1][0] - q[0][0])

        la, big = np.log(al), 1 + (x * x + y * y).sum(1)
        P, c = psi(la)
        keep, th = th, np.zeros(len(al))
        small = (abs(la) < 5).all(1)
        err = abs(psi(la)[0].real - direct())[small].max()
        th = keep
        d1 = d2 = 0
        for e in range(len(ed)):
            h = np.zeros(len(ed))
            h[e] = 1e-3
            a, b = psi(la + h)[0], psi(la - h)[0]
            d1, d2 = max(d1, (abs(a - b) / 2e-3 / big).max()), max(d2, (abs(a + b - 2 * P) / 1e-6 / big).max())
        print("   %-19s %d samples: formula against the integral %.0e; positions between %.0e and 1 + %.0e; largest |Psi| %.6f; derivatives of log Psi <= %.2f, %.2f (1 + x^2 + y^2)"
              % (name, len(al), err, c.min(), c.max() - 1, np.exp(P.real.max()), d1, d2))
        assert err < 1e-6 and c.min() > -1e-6 and c.max() < 1 + 1e-6 and P.real.max() < 1e-9 and d1 < 3 and d2 < 5


def heat(a1, a, a2, tau, Y):
    """integral of K_a1(x-z) g(z) K_a(z-z') g(z') K_a2(z'-y), x at the origin of space, |y| = Y, time difference tau; g = exp(-z^2)"""
    A = a1 + a + a2
    p, q, r = 1 / (4 * a1), 1 / (4 * a), 1 / (4 * a2)
    det = (p + q + 1) * (q + r + 1) - q * q                    # matrix [[p+q+1, -q], [-q, q+r+1]], source (0, r y)
    pre = (4 * PI) ** -4.5 * a1**-1.5 * a**-1.5 * a2**-1.5 * PI**3 * det**-1.5 / np.sqrt(4 * PI * A)
    return pre * np.exp(-tau * tau / 4 / A - Y * Y * (r - r * r * (p + q + 1) / det))


def contact(a1, a2, tau, Y, order):
    """value and derivative of heat at a = 0; the derivative is -integral (grad(K_a1 g)) . grad(g K_a2) in four dimensions"""
    A = a1 + a2
    p, r = 1 / (4 * a1), 1 / (4 * a2)
    S = p + r + 2
    v = (4 * PI) ** -3 * a1**-1.5 * a2**-1.5 * (PI / S) ** 1.5 / np.sqrt(4 * PI * A) * np.exp(-tau * tau / 4 / A - Y * Y * (r - r * r / S))
    if order == 0:
        return v
    # second derivatives in space on g K_a2 (z' - y): Laplacian of exp(-(r+1) z^2 + 2 r z.y)
    m = r * Y / S                                              # mean of z along y
    b = r + 1
    lap = 4 * b * b * (1.5 / S + m * m) - 8 * b * r * Y * m + 4 * r * r * Y * Y - 6 * b
    return v * (tau * tau / 4 / A**2 - 1 / (2 * A) + lap)


def _slice(args):
    """sum over a2 and a for some values of a1"""
    tau, Y, th, u, rows = args
    h, ph = u[1] - u[0], np.exp(1j * th)
    a = np.exp(u) * ph
    a1, a2 = a[rows][:, None], a[None, :]
    F0, F1 = contact(a1, a2, tau, Y, 0), contact(a1, a2, tau, Y, 1)
    s = 0
    for x in a:
        far = abs(x) > 1e-5 * np.minimum(np.minimum(abs(a1), abs(a2)), 1)            # below, the difference is of relative size 1e-5
        s = s + np.where(far, heat(a1, x, a2, tau, Y) - F0 - x * F1 * (1 + x) ** -4, 0) / x * h
    return ((s + CONST * F1) * a1 * a2).sum() * h * h                                 # F1 stands for -p^2


def parametric(pool, tau, Y, th, h=0.1, low=-20):
    """chain G g Sigma g G with Sigma = p^2 log p^2, all parameters rotated by the angle th"""
    u = np.arange(low, 22, h)
    return sum(pool.map(_slice, [(tau, Y, th, u, slice(i, i + 12)) for i in range(0, len(u), 12)]))


# int_0^inf da a^-2 [exp(-a p^2) - 1 + a p^2 (1+a)^-4] = p^2 (log p^2 + CONST)
_v = np.linspace(-14, 40, 540001)
CONST = ((np.exp(-np.exp(_v)) - 1 + np.exp(_v) * (1 + np.exp(_v)) ** -4.0) / np.exp(_v)).sum() * (_v[1] - _v[0]) - 3.5 * np.exp(-14)


def spectral(tau, Y):
    """the same chain from the frequency and the radial momentum, contours of the frequency rotated"""
    phi = np.angle(tau)
    k, wk = np.polynomial.legendre.leggauss(1200)
    k, wk = 30 * (k + 1), 30 * wk
    r, wr = np.polynomial.legendre.leggauss(500)
    r, wr = 3.5 * (r + 1), 3.5 * wr
    j = np.sinc(np.outer(k, r) / PI)
    g = np.exp(-r * r)
    e = np.r_[0, np.geomspace(1e-4, 60 / abs(tau), 60)]
    p, w = np.polynomial.legendre.leggauss(8)
    o = ((e[1:] + e[:-1])[:, None] / 2 + np.diff(e)[:, None] / 2 * p).ravel()
    do = (np.diff(e)[:, None] / 2 * w).ravel()
    tot = 0
    for sign, chi in ((1, (PI / 2 - phi) * 0.8 if phi else 0.6), (-1, -(PI / 2 + phi) * 0.8 if phi < 0.5 else -0.45 * PI)):
        for x, dx in zip(o, do):
            om = x * np.exp(1j * chi)
            A = j @ (wr * r * np.exp(-om * r) * g)
            l, m = np.minimum(r, Y), np.maximum(r, Y)
            B = j @ (wr * r * g * np.sinh(om * l) * np.exp(-om * m) / (om * Y))
            q = k * k + om * om
            tot += dx * np.exp(1j * chi) * np.exp(1j * sign * om * tau) / (2 * PI) * (wk * k * k * A * q * np.log(q) * B).sum() / (2 * PI**2)
    return tot


def _spectral(a):
    return spectral(*a)


def euclid(pool):
    """the parametric form of the chain of order lambda^2 against an independent calculation, at real and complex time differences"""
    cases = ((0.7, 0.6, (0, 0.8)), (0.8 * np.exp(0.7j), 0.6, (0.3, 1.2)), (1.1 * np.exp(1.0j), 0.9, (0.5, 1.4)))
    refs = list(pool.map(_spectral, [c[:2] for c in cases]))
    for (tau, Y, ths), ref in zip(cases, refs):
        v = [parametric(pool, tau, Y, th) for th in ths]
        print("   tau = %.2f%+.2fi, |y| = %.1f: from the frequencies %.6f%+.6fi, relative difference of the parametric form %s"
              % (np.real(tau), np.imag(tau), Y, ref.real, ref.imag, " ".join("%.0e (angle %.1f)" % (abs(a / ref - 1), th) for a, th in zip(v, ths))), flush=True)
        assert max(abs(a / ref - 1) for a in v) < 1e-3


def cone(pool):
    """close to the light cone on both sides: s D / (1 + |log s|^2) stays bounded; distance in space 0.9, s = |s| exp(i phi)"""
    for phi in (0.0, 0.85 * PI):
        out = []
        for m in (1e-1, 1e-2, 1e-3, 1e-4, 1e-5):
            z = m * np.exp(1j * phi)
            v = parametric(pool, np.sqrt(z - 0.81 + 0j), 0.9, phi / 2, 0.14, np.log(m) - 7)
            out.append(abs(z * v) * 4 * PI**2 / (1 + np.log(m) ** 2))
        print("   phase of s %.2f: |s D| / (1 + log^2 |s|) for |s| = 1e-1 to 1e-5: %s" % (phi, " ".join("%.3f" % a for a in out)), flush=True)
        assert max(out) < 5


def limits(pool):
    """first order with the cutoff exp(-r^2/Y^2): the state of the hole has a limit, equilibrium has none (l = 0, r = 3)"""
    import check_radii as cr

    Ys = [10, 20, 40, 80, 160, 320]
    x, r, q = cr.points(-14.0, 1310.0, 0.6)
    e = np.r_[np.geomspace(2e-6, 0.02, 40), np.arange(0.03, 1.21, 0.01)]
    p, w = np.polynomial.legendre.leggauss(3)
    k = ((e[1:] + e[:-1])[:, None] / 2 + np.diff(e)[:, None] / 2 * p).ravel()
    dk = (np.diff(e)[:, None] / 2 * w).ravel()
    nu, F = 1 / np.expm1(cr.B * k), 1 - 1 / r
    res = list(pool.map(cr._green, [(kk, x, r) for kk in k], chunksize=8))
    u = []
    for Y in Ys:
        W, s = q * F * (np.exp(-((r / Y) ** 2)) - np.exp(-((r / Ys[0]) ** 2))) / r**2, 0
        for (G, fin, fup, i), kk, d, n in zip(res, k, dk, nu):
            a, b = (W * G) @ fup, (W * G) @ fin
            s += d / (4 * PI * kk) * 2 * ((1 + 2 * n) * a * fup[i].conj() + b * fin[i].conj()).real
        u.append(s)
    h = []
    for Y in Ys:
        M = np.exp(-((r / Y) ** 2))
        h.append(-2 / cr.B * (cr.matsubara(0, x, r, q, M) / 2 + sum(cr.matsubara(n, x, r, q, M) for n in range(1, 5))))
    d = np.diff(u)
    print("   hole, potential 1/r^2, Y = 10...320, change relative to Y = 10: " + " ".join("%.5f" % a for a in u))
    print("   successive differences decrease by the factors " + " ".join("%.2f" % (d[j] / d[j + 1]) for j in range(len(d) - 1)))
    print("   equilibrium, constant potential (thermal mass): " + " ".join("%.1f" % a for a in h))
    assert all(d[j] / d[j + 1] > 1.4 for j in range(1, len(d) - 1)) and h[-1] / h[-2] > 1.9


def sphere(pool):
    """line of the equilibrium state from a detector at r = 3 (smeared over the time 1, l = 0), g after the static slice t = 0, seen on
    that slice at the depth x = -xi, so near the sphere r = 1. With U = -exp(-u/2), V = exp(v/2): it does not decrease for xi > g,
    U d/dU of it decreases on both sides of xi = g, and V d/dV of it is of the size exp(-(g + xi)/2) + (r - 1)"""
    import check_radii as cr
    import check_thermal as ct

    e = np.r_[np.geomspace(1e-5, 0.02, 14), np.arange(0.04, 5.01, 0.02)]
    p, w = np.polynomial.legendre.leggauss(4)
    k = ((e[1:] + e[:-1])[:, None] / 2 + np.diff(e)[:, None] / 2 * p).ravel()
    dk = (np.diff(e)[:, None] / 2 * w).ravel()
    x = np.array([-12.0, -11.5, -8.0, -7.99, -6.0, -5.99, -4.0, -3.99, cr.X0])
    r = np.array([ct.rad(v) for v in x])
    res = list(pool.map(ct.modes, [(kk, 0, x, r) for kk in k], chunksize=4))
    fin, fup = np.array([a[0] for a in res]), np.array([a[1] for a in res])
    E = np.exp(1j * k[:, None] * x[:2])
    s = np.linalg.solve(np.stack([E, E.conj()], 2), fup[:, :2, None])[:, :, 0]
    R, T, up, inn = s[:, 1] / s[:, 0], fin[:, 0] * E[:, 0], fup / s[:, :1], fin
    n, c = 1 / np.expm1(cr.B * k), dk * np.exp(-k * k / 2) / (4 * PI * k)
    U, I = up[:, -1], inn[:, -1]
    a = {}
    for g in (10, 20, 40):
        for xi in (12, 16, 20, 30, 40, 60):
            f = np.exp(-1j * k * g)
            A, Bv = U * np.exp(1j * k * xi), (U * R.conj() + I * T.conj()) * np.exp(-1j * k * xi)      # functions of u and of v
            line = lambda q: (c * ((1 + n) * f * q + n * (f * q).conj())).sum().real
            a[g, xi] = line(A + Bv), abs(line(1j * k * A)) * 2, abs(line(1j * k * Bv)) * 2
        print("   g = %d, xi = 12, 16, 20, 30, 40, 60: line %s;  U d/dU %s;  V d/dV at most %.0e" % (g, *(" ".join("%.2g" % a[g, xi][j] for xi in (12, 16, 20, 30, 40, 60)) for j in (0, 1)),
            max(a[g, xi][2] for xi in (12, 16, 20, 30, 40, 60))))
    v = []
    for j in (2, 4, 6):                                                    # (d/dt + d/dx) at depth 8, 6, 4 with the exact waves
        q = U[:, None] * up[:, j : j + 2].conj() + I[:, None] * inn[:, j : j + 2].conj()
        f = np.exp(-1j * k * 14)
        L = lambda z: (c * ((1 + n) * f * z + n * (f * z).conj())).sum().real
        v.append(abs(L(1j * k * q.mean(1)) + (L(q[:, 1]) - L(q[:, 0])) / 0.01) / (r[j] - 1))
    print("   V d/dV divided by r - 1 at the depths 8, 6, 4 for g = 14: " + " ".join("%.2g" % z for z in v))
    assert abs(a[10, 60][0] - a[20, 60][0]) < 1e-4 < a[10, 60][0] and max(a[g, xi][1] for g in (10, 20) for xi in (60,)) < 1e-6


def _row(a):
    """int du dQ over the directions w at the radius R of Lam(y,w) Lam(w,z) min(1/(1+a), 1/(1+b)), divided by Lam(y,z); a, b = |du| + m Q"""
    ry, rz, R, du, Q, seed = a
    rng, n = np.random.default_rng(seed), 60000
    ey, ez = np.array([0, 0, 1.0]), np.array([np.sqrt(max(0, 1 - (1 - Q / 2) ** 2)), 0, 1 - Q / 2])
    my, mz = min(ry, R), min(rz, R)

    def direction(e, m, k):                       # density ~ 1/(1/m + q)^2 or 1/(1/m + q) in q = 2(1 - cos), 0 < q < 4
        q = np.where(rng.random(k) < 0.5, (1 + 4 * m) ** rng.random(k) / m - 1 / m, 4 * rng.random(k))
        ph, c = 2 * PI * rng.random(k), 1 - q / 2
        t = np.array([1.0, 0, 0]) if abs(e[2]) > 0.5 else np.array([0, 0, 1.0])
        p = np.cross(e, t)
        p /= np.linalg.norm(p)
        o = np.cross(e, p)
        sn = np.sqrt(np.clip(1 - c * c, 0, 1))
        return c[:, None] * e + sn[:, None] * (np.cos(ph)[:, None] * p + np.sin(ph)[:, None] * o)

    dens = lambda q, m: 0.5 / (1 / m + q) / np.log(1 + 4 * m) + 0.125   # with respect to dq dphi/2pi
    k = n // 2
    w = np.r_[direction(ey, my, k), direction(ez, mz, k)]
    qy, qz = 2 * (1 - w @ ey), 2 * (1 - w @ ez)
    U = 100 * (R + rz + abs(du))
    sg, x = rng.choice([-1, 1], n), (1 + U) ** rng.random(n) - 1
    u = np.where(rng.random(n) < 0.5, 0, du) + sg * x                    # u of w, y at 0, z at du
    du_ = lambda v: 1 / (2 * np.log(1 + U) * (1 + abs(v)))
    p = (dens(qy, my) + dens(qz, mz)) / 2 * (du_(u) + du_(u - du)) / 2
    A, C = abs(u) + my * qy, abs(u - du) + mz * qz
    lam = lambda m, M, d, h: m / (1 + h) * M / (M + d)
    v = lam(my, max(ry, R), abs(u), A) * lam(mz, max(rz, R), abs(u - du), C) * np.minimum(1 / (1 + A), 1 / (1 + C)) / p
    return v.mean() / lam(min(ry, rz), max(ry, rz), abs(du), abs(du) + min(ry, rz) * Q)


def row(pool):
    """ends far outside of the cutoff: the integral over the sphere r = R that expresses D_+^Y(y,z) by its values at r = R, for r_z > R"""
    rng = np.random.default_rng(1)
    for n in range(2, 7):
        R, jobs = 10.0**n, []
        for j in range(160):
            ry, rz = 10 ** rng.uniform(0, n + 2 * (j % 4 == 0)), R * 10 ** rng.uniform(0, 3)
            jobs.append((ry, rz, R, rng.choice([-1, 1]) * 10 ** rng.uniform(-1, n + 3), min(4, 10 ** rng.uniform(-n - 3, 0.6)), 100 * n + j))
        v = max(pool.map(_row, jobs, chunksize=8))
        print("   R = 1e%d: largest ratio to Lambda(y,z) %.0f, divided by log^3 R: %.2f" % (n, v, v / np.log(R) ** 3))
        assert v / np.log(R) ** 3 < 10


PARTS = ["factor", "euclid", "cone", "limits", "sphere", "row"]
if __name__ == "__main__":
    with ProcessPoolExecutor(4) as pool:
        for n in sys.argv[1:] or PARTS:
            t = time.time()
            print(n)
            globals()[n](pool)
            print(f"   passed, {time.time() - t:.0f} s")
