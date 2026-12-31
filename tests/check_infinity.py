"""Tests for the paper on detectors near null infinity. Parts are independent: python check_infinity.py [part ...]"""
import math
import sys
import time

import numpy as np

import check_chains as cc

rng = np.random.default_rng(5)


def part_legs():
    """The exact chain, seen from points with theta = 1, is an operator without these points times the full flat line G."""
    inv, worst = np.linalg.inv, np.zeros(3)
    for _ in range(200):
        n, far = 9, 3
        sym = lambda a: (lambda m: a * (m + m.T))(rng.normal(size=(n, n)))
        P, B, S, Delta = 6 * np.eye(n) + sym(0.4), sym(0.2), sym(0.2), sym(0.2)          # P_M, P - P_M, flat self-energy, correction
        th = np.diag(np.r_[rng.uniform(0, 1, n - far), np.ones(far)])                    # the last points are detectors
        one, A, Am, G = np.eye(n), inv(P + B), inv(P), inv(P - S)
        F, Ft = P @ th - th @ P - th @ B, th @ P - P @ th - B @ th
        H, Dp = (th @ th - one) @ P + F @ th + F @ A @ Ft, G - Am
        N = inv(one - Dp @ H) @ Dp                                                       # D+ + D+ H D+ + ...
        L = (th + A @ Ft) @ (one + N @ H)
        Dt, D = inv(P + B - th @ S @ th), inv(P + B - th @ S @ th - Delta)
        K = H + H @ N @ H + L.T @ (Delta + Delta @ D @ Delta) @ L
        x = slice(n - far, n)
        worst = np.maximum(worst, [abs(H - H.T).max(), abs((Dt - L @ G)[:, x]).max(), abs((D - G - G @ K @ G)[x, x]).max()])
    print("  H is symmetric: %.1e;  one end: %.1e;  both ends: %.1e" % tuple(worst))


def flat_leg(u, r, X, i, far=False, kappa=0.3, L=None):
    """d/du_x of the flat line r r_x s^-1 log^i s, averaged over the direction of x with f = 1 + cos + cos^2, x = (u_x = 0, r_x = X).
    The point y is moved by i in u and by i kappa r in r, into the domain of analyticity. This is the average over a cell."""
    u, r = u + 1j, r * (1 + 1j * kappa)
    t = np.concatenate([[0], np.geomspace(1e-14, 4, 6001)])                              # Q = 2 (1 - cos)
    q, w = np.polynomial.legendre.leggauss(6)
    a, h = t[:-1, None], np.diff(t)[:, None]
    Q, W = a + h * (q + 1) / 2, h * w / 2
    c, du = 1 - Q / 2, -u
    f = 1 + c + c * c
    if far:                                                                              # r_x -> infinity, log s = L + log sigma
        sig = r * Q / 2 - du
        l = L + logc(sig)
        return np.sum(W * f * r / 2 * (l**i - (i * l ** (i - 1) if i else 0)) / sig**2)
    s = r * X * Q - du * (du + 2 * (X - r))
    l = logc(s)
    return np.sum(W * f * r * X * (l**i - (i * l ** (i - 1) if i else 0)) * 2 * (du + X - r) / s**2)


def logc(z):
    """The logarithm that is real for spacelike pairs and continuous for y in the forward tube (Im z < 0 for later y)."""
    return np.log(np.abs(z)) + 1j * np.angle(z)


def part_leg():
    """|leg| / D, and |leg - limit| X / (N_0 D), up to powers of the logarithm."""
    D = lambda u, r: r / ((1 + abs(u)) * (r + abs(u)))
    for i in range(4):
        a, b = [], []
        for X in (1e2, 1e4, 1e6):
            m = v = 0
            for _ in range(150):
                u, r = rng.choice([-1, 1]) * 10 ** rng.uniform(0, 8), 10 ** rng.uniform(0, 8)
                if u > 0 and u > 10:                                                     # later than the detector: spacelike or left out
                    u = -u
                lg = math.log(X * (r + abs(u)) + 10)
                m = max(m, abs(flat_leg(u, r, X, i)) / D(u, r) / lg ** (i + 1))
                u, r = -(10 ** rng.uniform(0, math.log10(X) - 1)), 10 ** rng.uniform(0, math.log10(X) - 1)
                N0, lg = max(r, 1 + abs(u)), math.log(X * (r + abs(u)) + 10)
                v = max(v, abs(flat_leg(u, r, X, i) - flat_leg(u, r, X, i, True, L=math.log(2 * X))) * X / N0 / D(u, r) / lg ** (i + 1))
            a.append(m)
            b.append(v)
        print(f"  log^{i}: bound for X = 1e2, 1e4, 1e6: " + " ".join(f"{t:.2f}" for t in a) + ";  distance from the limit: " + " ".join(f"{t:.2f}" for t in b))


def part_ends():
    """A chain that ends at a detector: int Lambda(y,z) D(z) dmu(z) / D(y), and the same with N(z) >= H N(y), times H.
    D is Lambda for a point x with u = 0 and r = 1. The kernel int Lambda(y,z)^2 D(z) dmu(z) is treated in the same way."""
    cc.rng = rng
    x, n = (0.0, 1.0, np.array([[1.0], [0], [0]])), np.array([[0.0], [0], [1]])
    D = lambda z: z[1] / ((1 + abs(z[0])) * (z[1] + abs(z[0])))
    for name, a, H in (("Lambda D", 1, 0), ("Lambda^2 D", 2, 0), ("Lambda D far", 1, 10), ("Lambda D far", 1, 100), ("Lambda D far", 1, 1000)):
        out = []
        for lg in (2, 4, 6) if not H else (1, 2, 3):
            worst = 0
            for _ in range(100):
                y, tot, N = (-(10 ** rng.uniform(-0.5, lg + 1)), 10 ** rng.uniform(0, lg), n), 0, 60000
                for c in (y, x):
                    z = cc.around(c, N)
                    ok = np.maximum(z[1], 1 + abs(z[0])) >= H * max(y[1], 1 + abs(y[0]))
                    tot += np.mean(ok * cc.lam(y, z) ** a * D(z) * 2 / (1 / cc.weight(y, z) + 1 / cc.weight(x, z))) / 2
                worst = max(worst, tot * max(H, 1) / D(y))
            out.append(worst)
        print(f"  {name}" + (f", N(z) >= {H} N(y), times {H}" if H else "") + ": largest ratio for radii up to " + ("1e2, 1e4, 1e6: " if not H else "1e1, 1e2, 1e3: ") + " ".join(f"{t:.3g}" for t in out))


def part_transform():
    """int_0^oo e^(-k sigma) log^i(1/k) dk = sigma^-1 sum_j binom(i,j) (-1)^j Gamma^(j)(1) log^(i-j) sigma, so logarithms of s become logarithms of X/k."""
    from math import comb, pi
    g, z3 = 0.5772156649015329, 1.2020569031595943
    G = [1, -g, g * g + pi**2 / 6, -(g**3) - g * pi**2 / 2 - 2 * z3]                      # derivatives of Gamma at 1
    t = np.linspace(-60, 8, 400001)
    worst = 0
    for i in range(4):
        for sig in (0.3, 1 + 2j, 5 - 4j, 40j + 0.5):
            k = np.exp(t) / abs(sig)
            num = np.sum(np.exp(-k * sig) * (-np.log(k)) ** i * k) * (t[1] - t[0])
            exact = sum(comb(i, j) * (-1) ** j * G[j] * np.log(sig) ** (i - j) for j in range(i + 1)) / sig
            worst = max(worst, abs(num - exact) * abs(sig))
    print(f"  largest error for i = 0 to 3: {worst:.1e}")


def part_factor():
    """The factor Z: the flat leg at r_x = X, averaged with f = exp(-u^2/2), against the free leg at infinity with Z(log 2X - log d/du) applied to f."""
    from math import comb, pi
    g, z3 = 0.5772156649015329, 1.2020569031595943
    G = [1, -g, g * g + pi**2 / 6, -(g**3) - g * pi**2 / 2 - 2 * z3]
    x, w = np.polynomial.hermite_e.hermegauss(120)
    worst = {}
    for X in (1e3, 1e5, 1e7):
        L, m = math.log(2 * X), np.zeros(4)
        for _ in range(60):
            uz, r = -(10 ** rng.uniform(-1, 1)), 10 ** rng.uniform(-1, 1.5)
            for i in range(4):
                # left side: exact angular integral of r X s^-1 log^i s, then the shift u -> u - i of the Gaussian average, x stands to the left
                u = x - 1j
                fu = np.exp(1j * x + 0.5) * w                                            # f(u) du on the shifted path, with weight w
                d = u - uz
                lo, hi = -d * (d + 2 * (X - r)), 4 * r * X - d * (d + 2 * (X - r))
                val = (logc(hi) ** (i + 1) - logc(lo) ** (i + 1)) / (i + 1)
                left = np.sum(fu * (x - 1j) * val)                                       # d/du moved to f
                # right side: k-integral; log^i s belongs to z_i(l) with int e^(-k s) z_i(l - log k) dk = (l + log s)^i / s
                z = [None] * 4
                poly = [np.zeros(4) for _ in range(4)]
                for n in range(4):                                                       # solve the triangular system
                    poly[n][n] = 1
                    for j in range(1, n + 1):
                        poly[n] = poly[n] - comb(n, j) * (-1) ** j * G[j] * poly[n - j]
                t = np.linspace(-45, 3.2, 40001)
                k = np.exp(t)
                l = L + 1j * pi / 2 - t
                Z = sum(poly[i][n] * l**n for n in range(4))
                ang = (np.exp(1j * k * 2 * r) - 1) / (1j * k)                            # int_0^4 dQ (r/2) exp(i k r Q/2)
                right = np.sum(Z / 1j * np.exp(1j * k * uz) * ang * (-1j * k) * math.sqrt(2 * pi) * np.exp(-k * k / 2) * k) * (t[1] - t[0])
                m[i] = max(m[i], abs(left - right) / abs(right))
        worst[X] = m
    for X, m in worst.items():
        print(f"  X = {X:.0e}: largest relative difference for log^0 to log^3: " + " ".join(f"{v:.1e}" for v in m))


if __name__ == "__main__":
    parts = {k[5:]: v for k, v in list(globals().items()) if k.startswith("part_")}
    for p in sys.argv[1:] or parts:
        t0, rng = time.time(), np.random.default_rng(5)
        print(p)
        parts[p]()
        print(f"  ({time.time() - t0:.0f} s)")
