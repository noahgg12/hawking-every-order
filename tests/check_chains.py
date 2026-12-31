"""Tests for the paper on vacuum parts. Run: python check_chains.py [algebra triples kernels-a kernels-b kernels-c cut near far rows trees metric flat]"""
import itertools
import sys
import time

import numpy as np

from check import SETS, graphs

rng = np.random.default_rng(3)


# points are (u, r, direction); Lambda = m/(1+|du|+mQ) * M/(M+|du|) with the smaller radius m and the larger one M
def lam(a, b):
    m, M, g = np.minimum(a[1], b[1]), np.maximum(a[1], b[1]), abs(a[0] - b[0])
    return m / (1 + g + m * np.maximum(0, ((a[2] - b[2]) ** 2).sum(0))) * M / (M + g)


LR, LO, HI = np.log(1e7), np.log(1e-2), np.log(1e9)


def weight(y, z):
    """dmu divided by the density of around(y)."""
    g, Q = abs(z[0] - y[0]), ((z[2] - y[2]) ** 2).sum(0)
    b = (1 + g) / np.minimum(z[1], y[1])
    ok = (g > np.exp(LO)) & (g < np.exp(HI))
    return np.where(ok, LR / z[1] * 2 * g * (HI - LO) * np.pi * (Q + b) * np.log1p(4 / b), np.inf)


def around(y, N):
    r, g = np.exp(rng.random(N) * LR), np.exp(LO + rng.random(N) * (HI - LO))
    b = (1 + g) / np.minimum(r, y[1])
    Q = b * np.expm1(rng.random(N) * np.log1p(4 / b))
    p, n = rng.random(N) * 2 * np.pi, y[2][:, 0]
    h = np.eye(3)[np.argmin(abs(n))]
    e = np.cross(n, h)
    e /= np.linalg.norm(e)
    f, t = np.cross(n, e), np.sqrt(np.maximum(0, Q * (1 - Q / 4)))
    return y[0] + g * rng.choice([-1, 1], N), r, (1 - Q / 2) * n[:, None] + t * (np.cos(p) * e[:, None] + np.sin(p) * f[:, None])


def compose(y, x, f, far, N=60000):
    """Integral of f(Lambda(y,z), Lambda(z,x)) dmu(z) over all radii up to 1e7, with the weight max(1, max(r_z, |u_y-u_z|)/N0)^far."""
    tot, n0 = 0, max(y[1], x[1], 1 + abs(y[0] - x[0]))
    for c in (y, x):
        z = around(c, N)
        tot += np.mean(f(lam(y, z), lam(z, x)) * np.maximum(1, np.maximum(z[1], abs(z[0] - y[0])) / n0) ** far * 2 / (1 / weight(y, z) + 1 / weight(x, z))) / 2
    return tot


def ends(lg):
    a, b = 10 ** (rng.random(2) * lg)
    du, th = 10 ** (rng.random() * (lg + 2) - 0.5) * rng.choice([-1, 1]), 3 * 10 ** (-rng.random() * lg / 2)
    return (0.0, a, np.array([[0.0], [0], [1]])), (du, b, np.array([[np.sin(th)], [0], [np.cos(th)]]))


def part_kernels(only=None):
    tests = (("L^2 * L against L", lambda a, b: a * a * b, lambda l: l), ("L * L against min(1,L)", lambda a, b: a * b, lambda l: min(1, l)),
             ("L^2 * min(1,L) against min(1,L)", lambda a, b: a * a * np.minimum(1, b), lambda l: min(1, l)))
    for (name, f, g), far in itertools.product(tests if only is None else tests[only:only + 1], (0, 1)):
        out = []
        for lg in (2, 3, 4, 5, 6):
            pairs = [ends(lg) for _ in range(150)]
            out.append(max(compose(y, x, f, far) / g(lam(y, x)[0]) for y, x in pairs))
        print(f"  {name}{', with the far weight' if far else ''}: largest ratio of 150 pairs, radii up to 1e2..1e6:", " ".join(f"{x:.3g}" for x in out),
              "; divided by the cube of the logarithm:", " ".join(f"{x / np.log(10**k) ** 3:.2f}" for x, k in zip(out, (2, 3, 4, 5, 6))))


def part_triples():
    """min(Lambda(z,x)/max(1,r_z/r_y), Lambda(y,z)/max(1,r_z/r_x)) <= C Lambda(y,x)."""
    def near(a, N):
        n = np.cross(a[2].T, rng.normal(size=(N, 3))).T
        n /= np.linalg.norm(n, axis=0)
        th = np.pi * 10 ** (-4 * rng.random(N))
        return a[0] + rng.choice([-1, 1], N) * 10 ** (8 * rng.random(N) - 1), 10 ** (6 * rng.random(N)), np.cos(th) * a[2] + np.sin(th) * n

    worst, N = 0, 1000000
    for _ in range(5):
        y = (np.zeros(N), 10 ** (6 * rng.random(N)), np.array([[0.0], [0], [1]]) * np.ones(N))
        z = near(y, N)
        x = near(z, N)
        worst = max(worst, (np.minimum(lam(z, x) / np.maximum(1, z[1] / y[1]), lam(y, z) / np.maximum(1, z[1] / x[1])) / lam(y, x)).max())
    print(f"  largest ratio for 5 million triples, radii up to 1e6: {worst:.2f}")


def part_algebra():
    """Expansion of the exact chain around the flat one, as an identity of formal power series, for random matrices."""
    n, order, worst = 7, 5, 0
    for _ in range(20):
        P0, B, V = (rng.normal(size=(n, n)) for _ in range(3))
        P0, B, one = P0 + 5 * np.eye(n), 0.3 * B, np.eye(n)
        th = np.diag(rng.random(n))
        SM, De = [0 * one] + [rng.normal(size=(n, n)) for _ in range(order)], [0 * one] + [rng.normal(size=(n, n)) for _ in range(order)]
        A, AM = np.linalg.inv(P0 + B), np.linalg.inv(P0)
        mul = lambda a, b: [sum(a[i] @ b[k - i] for i in range(k + 1)) for k in range(order + 1)]
        add = lambda a, b: [x + y for x, y in zip(a, b)]
        con = lambda m: [m] + [0 * one] * order

        def chain(line, S):                                    # line + line S line + ...
            tot = term = con(line)
            for _ in range(order):
                term = mul(mul(term, S), con(line))
                tot = add(tot, term)
            return tot

        true = chain(A, add([th @ s @ th for s in SM], De))
        Dp = chain(AM, SM)
        Dp[0] = 0 * one                                        # flat dressed line without its term of order zero
        F, Ft = P0 @ th - th @ P0 - th @ B, th @ P0 - P0 @ th - B @ th
        H = con((th @ th - one) @ P0 + F @ th + F @ A @ Ft)
        mid = term = Dp
        for _ in range(order):
            term = mul(mul(term, H), Dp)
            mid = add(mid, term)
        Dt = add(con(A), mul(mul(con(th + A @ Ft), mid), con(th + F @ A)))
        tot = term = Dt
        for _ in range(order):
            term = mul(mul(term, De), Dt)
            tot = add(tot, term)
        worst = max(worst, max(abs(a - b).max() / (1 + abs(a).max()) for a, b in zip(tot, true)))
    print(f"  largest relative error of the expansion, orders 0 to {order}, 20 sets of random matrices: {worst:.1e}")


def part_cut():
    """D = A S1 D' and its remainder D - A nu S1 D' = (1 - nu) D + A [P, nu] D, for random matrices."""
    worst, n = 0, 8
    for _ in range(200):
        P, S1, S2 = rng.normal(size=(n, n)) + 5 * np.eye(n), rng.normal(size=(n, n)), rng.normal(size=(n, n))
        A, nu, one = np.linalg.inv(P), np.diag(rng.random(n)), np.eye(n)
        D1 = A @ S2 @ A
        D = A @ S1 @ D1
        E = D - A @ nu @ S1 @ D1
        worst = max(worst, abs(E - (one - nu) @ D - A @ (P @ nu - nu @ P) @ D).max())
    print(f"  largest error: {worst:.1e}")


def part_near():
    """Sunset (z,z') on a line from y to x: integral of L(y,z) L(z,z')^3 L(z',x) divided by L(y,x), for z near y and for all z."""
    out = {"near": [], "all": []}
    for lg in (2, 3, 4, 5):
        worst = {"near": 0, "all": 0}
        for _ in range(40):
            R, N = 10.0**lg, 40000
            y = (0.0, R, np.array([[0.0], [0], [1]]))
            g, th = 10 ** (rng.random() * (lg + 1.5)), 3 * 10 ** (-rng.random() * lg / 2)
            x = (g * rng.choice([-1, 1]), R * 3 ** rng.uniform(-1, 1), np.array([[np.sin(th)], [0], [np.cos(th)]]))
            for kind in out:
                if kind == "near":                             # |du| < 10, R Q < 10, r within a factor 3
                    r, Q, p = R * 3 ** rng.uniform(-1, 1, N), rng.random(N) * 10 / R, rng.random(N) * 2 * np.pi
                    t = np.sqrt(Q * (1 - Q / 4))
                    z, w = (rng.uniform(-10, 10, N), r, np.array([t * np.cos(p), t * np.sin(p), 1 - Q / 2])), np.log(9) / r * 20 * np.pi * 10 / R
                else:
                    z = around(y, N)
                    w = weight(y, z)
                # second point of the sunset: close to z on all scales
                g2, r2 = np.exp(LO + rng.random(N) * (HI - LO)), np.exp(rng.random(N) * LR)
                b = (1 + g2) / np.minimum(r2, z[1])
                Q2, p2 = b * np.expm1(rng.random(N) * np.log1p(4 / b)), rng.random(N) * 2 * np.pi
                e = np.cross(z[2].T, np.array([1.0, 0.3, 0.2])).T
                e /= np.linalg.norm(e, axis=0)
                f, t2 = np.cross(z[2].T, e.T).T, np.sqrt(np.maximum(0, Q2 * (1 - Q2 / 4)))
                z2 = (z[0] + g2 * rng.choice([-1, 1], N), r2, (1 - Q2 / 2) * z[2] + t2 * (np.cos(p2) * e + np.sin(p2) * f))
                w2 = LR / r2 * 2 * g2 * (HI - LO) * np.pi * (Q2 + b) * np.log1p(4 / b)
                worst[kind] = max(worst[kind], np.mean(w * w2 * lam(y, z) * lam(z, z2) ** 3 * lam(z2, x)) / lam(y, x)[0])
        for kind in out:
            out[kind].append(worst[kind])
    for kind, v in out.items():
        print(f"  z {kind}: largest ratio of 40 pairs, R = 1e2..1e5:", " ".join(f"{a:.3g}" for a in v))


def part_far():
    """Lemma on composition with the restriction max(r_z, |du|) >= H N0: the ratio times H should stay bounded up to logarithms."""
    for H in (10, 100, 1000):
        best, N = 0, 60000
        for _ in range(150):
            y, x = ends(3)
            n0, tot = max(y[1], x[1], 1 + abs(y[0] - x[0])), 0
            for c in (y, x):
                z = around(c, N)
                ok = np.maximum(z[1], abs(z[0] - y[0])) >= H * n0
                tot += np.mean(ok * lam(y, z) * lam(z, x) * 2 / (1 / weight(y, z) + 1 / weight(x, z))) / 2
            best = max(best, tot * H / min(1, lam(y, (np.array([x[0]]), np.array([x[1]]), x[2]))[0]))
        print(f"  H = {H}: largest ratio times H: {best:.3g}")


def part_rows():
    """Integral of Lambda^2 over a row R', |du| >= H, divided by min(1,R/R') min(1,m/H)."""
    for H in (0, 1e2, 1e4, 1e6):
        worst = 0
        for lr, ls in itertools.product(range(7), range(7)):
            y, N = (0.0, 10.0**lr, np.array([[0.0], [0], [1]])), 40000
            z = around(y, N)
            r = 10.0**ls / (1 - rng.random(N) / 2)
            m, g = np.minimum(r, y[1]), np.exp(np.log(max(H, 1e-2)) + rng.random(N) * (HI - np.log(max(H, 1e-2))))
            I = np.mean(4 * np.pi * m / (1 + g) * (4 * m / (1 + g + 4 * m)) * g) * (HI - np.log(max(H, 1e-2))) / (2 * 10.0**ls)
            worst = max(worst, I / (min(1, 10.0 ** (lr - ls)) * min(1, min(10.0**lr, 10.0**ls) / max(H, 1))))
        print(f"  |du| >= {H:g}: largest ratio for radii from 1 to 1e6: {worst:.3g}")


# ---------------------------------------------------------------- graphs
def trees(n, L):
    """All spanning trees of points 0..n as sets of line numbers."""
    out = []
    for c in itertools.combinations(range(len(L)), n):
        comp = list(range(n + 1))
        for k in c:
            a, b = comp[L[k][0]], comp[L[k][1]]
            if a == b:
                break
            comp = [a if x == b else x for x in comp]
        else:
            out.append(frozenset(c))
    return out


def cut(S, L):
    return sum((i > 0 and S >> (i - 1) & 1) != (S >> (j - 1) & 1) for i, j in L)


def lines(M, o, loops):
    return [p for p in M for _ in range(M[p])] + [(0, i + 1) for i, k in enumerate(o) for _ in range(k)] + [(i + 1, i + 1) for i, k in enumerate(loops) for _ in range(k)]


def part_trees():
    for n, Es in SETS:
        sk = good = ins = fine = 0
        for E in Es:
            for M, o, loops in graphs(n, E):
                L = lines(M, o, loops)
                sets = [S for S in range(1, 1 << n) if cut(S, L) == 2]
                inner = [k for k, l in enumerate(L) if l[0] and l[0] != l[1]]
                if not sets:                                   # skeleton graph: two disjoint trees that contain all inner lines
                    sk += 1
                    T = trees(n, L)
                    good += any(not a & b and set(inner) <= a | b for a in T for b in T)
                if E == 2 and sets == [(1 << n) - 1]:          # two-line set whose proper subsets have at least four ends
                    ins += 1
                    I = [(i - 1, j - 1) for i, j in (L[k] for k in inner)]
                    T, all_ = trees(n - 1, I), frozenset(range(len(I)))
                    fine += all(any(all_ - {s} - a in T for a in T if s not in a) for s in range(len(I)))
        print(f"  order {n}: {sk} skeleton graphs, two disjoint trees for {good}; {ins} two-line sets with no smaller one inside, "
              f"two trees after removal of any one line for {fine}")


# ---------------------------------------------------------------- identities
def part_metric():
    """r^2 (box_g - box_flat) f = -(d_r r d_r) f for g = -(1-1/r)du^2 - 2 du dr + r^2 dOmega, on f = exp(a u) r^p P_l."""
    worst = 0
    for _ in range(2000):
        a, p, r = rng.uniform(-2, 2), rng.uniform(-3, 3), rng.uniform(2, 50)

        def radial(F, dF):                                     # box = r^-2 [ -d_u(r^2 d_r) - d_r(r^2 d_u) + d_r(r^2 F d_r) ] + sphere
            f, f1, f2 = r**p, p * r ** (p - 1), p * (p - 1) * r ** (p - 2)
            return -2 * a * f1 - 2 * a * f / r + F * f2 + (2 * F / r + dF) * f1

        lhs = r * r * (radial(1 - 1 / r, 1 / r**2) - radial(1, 0))
        worst = max(worst, abs(lhs + p * p * r ** (p - 1)) / (1 + abs(lhs)))
    print(f"  largest error of the identity for the two metrics: {worst:.1e}")


def part_flat():
    """box(log^i s/s) = 4(i(i-1) log^(i-2) s - i log^(i-1) s)/s^2 and box(log^i s/s^2) = (8 log^i s - 12 i log^(i-1) s + 4i(i-1) log^(i-2) s)/s^3."""
    P = lambda l, i, c: c * l**i if i >= 0 and c else 0
    for p, rhs in ((1, lambda l, i: P(l, i - 2, 4 * i * (i - 1)) - P(l, i - 1, 4 * i)), (2, lambda l, i: P(l, i, 8) - P(l, i - 1, 12 * i) + P(l, i - 2, 4 * i * (i - 1)))):
        worst = 0
        for i in range(5):
            for _ in range(300):
                x, h = rng.normal(size=4) + np.array([0, 3, 0, 0]), 2e-3
                s = lambda x: -(x[0] ** 2) + x[1] ** 2 + x[2] ** 2 + x[3] ** 2
                if s(x) < 2:
                    continue
                f = lambda x: np.log(s(x)) ** i / s(x) ** p
                e = np.eye(4) * h
                b = sum((-1 if k == 0 else 1) * (-f(x + 2 * e[k]) + 16 * f(x + e[k]) - 30 * f(x) + 16 * f(x - e[k]) - f(x - 2 * e[k])) / (12 * h * h) for k in range(4))
                l = np.log(s(x))
                worst = max(worst, abs(b * s(x) ** (p + 1) - rhs(l, i)) / (1 + abs(l)) ** i)
        print(f"  largest error of the wave identity for log^i(s)/s^{p}, i = 0 to 4: {worst:.1e}")


if __name__ == "__main__":
    parts = {"algebra": part_algebra, "triples": part_triples, "kernels-a": lambda: part_kernels(0), "kernels-c": lambda: part_kernels(1), "kernels-b": lambda: part_kernels(2), "cut": part_cut, "near": part_near, "far": part_far, "rows": part_rows, "trees": part_trees, "metric": part_metric, "flat": part_flat}
    for p in sys.argv[1:] or parts:
        t0, rng = time.time(), np.random.default_rng(3)
        print(p)
        parts[p]()
        print(f"  ({time.time() - t0:.0f} s)")
