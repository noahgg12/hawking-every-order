"""Tests for the paper on all orders. Run: python check.py [graphs grid integral chains early]"""
import itertools
import sys
import time

import numpy as np


# ---------------------------------------------------------------- graphs
def graphs(n, E):
    """Connected graphs: points 1..n with four half-lines, E lines to the detectors (vertex 0). Returns (pair counts, detector lines, loops)."""
    pairs = list(itertools.combinations(range(1, n + 1), 2))
    perms = list(itertools.permutations(range(n)))
    seen, out = set(), []

    def rec(k, deg, m):
        if k < len(pairs):
            i, j = pairs[k]
            for c in range(min(4 - deg[i - 1], 4 - deg[j - 1]) + 1):
                d = list(deg)
                d[i - 1] += c
                d[j - 1] += c
                rec(k + 1, d, m + [c])
            return
        for loops in itertools.product(*[range((4 - d) // 2 + 1) for d in deg]):
            o = [4 - d - 2 * l for d, l in zip(deg, loops)]
            if sum(o) != E:
                continue
            M = dict(zip(pairs, m))
            reach, stack = {0}, [0]
            while stack:
                a = stack.pop()
                for b in range(1, n + 1):
                    if b not in reach and (o[b - 1] if a == 0 else M[min(a, b), max(a, b)]):
                        reach.add(b)
                        stack.append(b)
            if len(reach) <= n:
                continue
            key = min(tuple(M[min(p[a - 1], p[b - 1]) + 1, max(p[a - 1], p[b - 1]) + 1] for a, b in pairs) + tuple(o[i] for i in p) for p in perms)
            if key not in seen:
                seen.add(key)
                out.append((M, o, loops))

    rec(0, [0] * n, [])
    return out


def labelled(n, Es, labels=True):
    """Lists of lines (i, j, soft). Loops and detector lines are soft; the others get every choice up to the order of equal lines."""
    for E in Es:
        for M, o, loops in graphs(n, E):
            ps = [p for p in M if M[p]]
            for js in itertools.product(*[range(M[p] + 1) if labels else (0,) for p in ps]):
                L = []
                for p, j in zip(ps, js):
                    L += [(*p, 1)] * j + [(*p, 0)] * (M[p] - j)
                for i in range(n):
                    L += [(0, i + 1, 1)] * o[i] + [(i + 1, i + 1, 1)] * loops[i]
                yield L


SETS = ((1, (2, 4)), (2, (2, 4, 6)), (3, (2, 4, 6)), (4, (2, 4)), (5, (2,)))


def two_forests(n, hard):
    """Divide the hard lines into two forests by augmenting paths (matroid union)."""
    side = {}

    def path(a, b, s, skip=None):
        prev, stack = {a: None}, [a]
        while stack:
            x = stack.pop()
            if x == b:
                out = []
                while prev[x]:
                    e, x = prev[x]
                    out.append(e)
                return out
            for e, t in side.items():
                if t == s and e != skip:
                    i, j = hard[e]
                    y = j if i == x else i if j == x else None
                    if y is not None and y not in prev:
                        prev[y] = (e, x)
                        stack.append(y)
        return None

    for new in range(len(hard)):
        queue, prev, done = [new], {new: None}, False
        while queue and not done:
            e = queue.pop(0)
            for s in (0, 1):
                if side.get(e) == s:
                    continue
                c = path(*hard[e], s)
                if c is None:
                    x, t = e, s                         # exchange along the path back to the new line
                    while x is not None:
                        old = side.get(x)
                        side[x] = t
                        x, t = prev[x], old
                    done = True
                    break
                for f in c:
                    if f not in prev:
                        prev[f] = e
                        queue.append(f)
        if not done:
            return False
    for s in (0, 1):                                    # verify: no cycles
        comp = list(range(n + 1))
        for e, t in side.items():
            if t == s:
                i, j = hard[e]
                if comp[i] == comp[j]:
                    return False
                a, b = comp[i], comp[j]
                comp = [a if c == b else c for c in comp]
    return True


def vacuum_part(n, L):
    """Is there a set of points with exactly two outer lines whose inner lines are all hard?"""
    for S in range(1, 1 << n):
        ins = [(i > 0 and S >> (i - 1) & 1) + (S >> (j - 1) & 1) for i, j, _ in L]
        if ins.count(1) == 2 and not any(c == 2 and l[2] for c, l in zip(ins, L)):
            return True
    return False


def skeleton(n, L):
    """Replace the maximal chains of vacuum parts by dressed lines. Returns (simple parts are disjoint or nested, every vacuum part is
    a union of simple ones, the rest without vacuum part and with two forests), or None if there is no vacuum part."""
    vac = []
    for S in range(1, 1 << n):
        ins = [(i > 0 and S >> (i - 1) & 1) + (S >> (j - 1) & 1) for i, j, _ in L]
        if ins.count(1) == 2 and not any(c == 2 and l[2] for c, l in zip(ins, L)):
            vac.append(S)
    if not vac:
        return None

    def connected(S, lines):
        seen = S & -S
        while True:
            new = seen
            for i, j, _ in lines:
                a, b = 1 << (i - 1), 1 << (j - 1)
                if seen & (a | b):
                    new |= a | b
            if new == seen:
                return seen == S
            seen = new

    simple = []
    for S in vac:
        ins = [l for l in L if l[0] and S >> (l[0] - 1) & 1 and S >> (l[1] - 1) & 1]
        if all(connected(S, ins[:k] + ins[k + 1:]) for k in range(len(ins))):
            simple.append(S)
    nested = all(a & b in (0, a, b) for a in simple for b in simple)
    unions = all(S == sum(T for T in simple if T & S == T and not any(T != V and T & V == T and V & S == V for V in simple)) for S in vac)
    top = [S for S in simple if not any(S != T and S & T == S for T in simple)]
    part = {i: next((S for S in top if S >> (i - 1) & 1), 0) for i in range(1, n + 1)}
    part[0] = 0
    keep = [i for i in range(1, n + 1) if not part[i]]
    new, used = [], set()
    for k, (i, j, s) in enumerate(L):
        if not part[i] and not part[j]:
            new.append((i, j, s))
        elif not part[i] or not part[j]:
            if k in used:
                continue
            start, at = (i, j) if not part[i] else (j, i)
            used.add(k)
            while part[at]:                                 # leave the part through its other outer line
                S = part[at]
                k = next(q for q, (a, b, _) in enumerate(L) if q not in used and (part[a] == S) != (part[b] == S))
                used.add(k)
                a, b, t = L[k]
                at, s = (b if part[a] == S else a), s | t
            new.append((min(start, at), max(start, at), s))
    name = {p: q + 1 for q, p in enumerate(keep)}
    name[0] = 0
    new = [(name[i], name[j], s) for i, j, s in new if j]             # a line between two detectors has no end in the skeleton
    four = all(sum((i == p) + (j == p) for i, j, _ in new) == 4 for p in range(1, len(keep) + 1))
    ok = four and not vacuum_part(len(keep), new) and two_forests(len(keep), [l[:2] for l in new if not l[2]])
    return nested, unions, ok


def part_graphs():
    for n, Es in SETS:
        tot = free = bad = 0
        chain = [0, 0]
        for L in labelled(n, Es):
            tot += 1
            split = two_forests(n, [l[:2] for l in L if not l[2]])
            vac = vacuum_part(n, L)
            free += not vac
            bad += (not vac) and (not split)
            if vac:
                chain[0] += 1
                chain[1] += all(skeleton(n, L))
        print(f"  order {n}: {tot} graphs with labels, {free} without vacuum part, of these {bad} not a union of two forests;"
              f" {chain[0]} with vacuum parts, reduction to a skeleton correct for {chain[1]}")


# ---------------------------------------------------------------- exponents on a grid
def partitions(N):
    out = []

    def f(a, m):
        if len(a) == N:
            out.append(a)
            return
        for c in range(m + 1):
            f(a + [c], max(m, c + 1))

    f([0], 1)
    return np.array(out)


def part_grid():
    """Points have radius 1 or X, retarded times and angles are equal or far apart: the exponent of X in the sum over such configurations,
    for all graphs, after multiplication by the largest radius. Separately for configurations with and without a vacuum part."""
    for n, Es in SETS:
        P, Q = partitions(n + 1), partitions(n)
        a = np.array(list(itertools.product((0, 1), repeat=n)))
        A = np.concatenate([np.zeros((len(a), 1), int), a], 1)
        t = (P[:, :, None] != P[:, None, :]).astype(np.int8)            # log of the difference of retarded times
        q = (Q[:, :, None] != Q[:, None, :]).astype(np.int8) - 1        # log of the angle
        base = -a.sum(1)[:, None, None] + P.max(1)[None, :, None] + Q.max(1)[None, None, :] - (n - 1) + a.max(1)[:, None, None]
        worst, count = {False: -99, True: -99}, 0
        for L in labelled(n, Es, labels=n < 5):
            count += 1
            F, soft = base.astype(np.int8).copy(), []
            for i, j, s in L:
                if i == j:
                    soft.append(np.ones((1, 1, 1), bool))
                    continue
                m, M, tt = np.minimum(A[:, i], A[:, j])[:, None, None], np.maximum(A[:, i], A[:, j])[:, None, None], t[:, i, j][None, :, None]
                qq = q[:, i - 1, j - 1][None, None, :] if i else np.full((1, 1, 1), -9)
                S = np.maximum(np.maximum(tt, m + qq), 0)
                near = tt >= m                                          # not flat, or one of the points near the hole
                val = m - S - np.maximum(tt - M, 0)
                F = F + (np.where(near, val, 0) if s and i else val).astype(np.int8)
                soft.append(np.broadcast_to(near | bool(s), np.broadcast_shapes(near.shape, (1, 1, 1))))
            vac = np.zeros((1, 1, 1), bool)
            for s in range(1, 1 << n):
                ins = [(i > 0 and s >> (i - 1) & 1) + (s >> (j - 1) & 1) for i, j, _ in L]
                if ins.count(1) == 2:
                    hard = np.ones((1, 1, 1), bool)
                    for c, x in zip(ins, soft):
                        if c == 2:
                            hard = hard & ~x
                    vac = vac | hard
            vac = np.broadcast_to(vac, F.shape)
            for v in (False, True):
                if (vac == v).any():
                    worst[v] = max(worst[v], int(F[vac == v].max()))
        print(f"  order {n}: {count} graphs, largest exponent without vacuum part {worst[False]}, with vacuum part {worst[True] if worst[True] > -99 else '-'}")


# ---------------------------------------------------------------- integrals
rng = np.random.default_rng(7)


def sphere(N):
    z, p = rng.uniform(-1, 1, N), rng.uniform(0, 2 * np.pi, N)
    s = np.sqrt(1 - z * z)
    return np.array([s * np.cos(p), s * np.sin(p), z])


def row(N, X):                                                          # r^-2 dr on [X, 2X]
    return X / (1 - rng.random(N) / 2), 1 / (2 * X)


def lam(y, z):
    m, M, du = np.minimum(y[1], z[1]), np.maximum(y[1], z[1]), abs(y[0] - z[0])
    return m / (1 + du + 2 * m * (1 - np.sum(y[2] * z[2], 0))) * M / (M + du)


def around(y, X, N):
    """A point in the same row with a density like (1+|du|+X Q)^-2 around y; returns the point and dmu/density."""
    r, w = row(N, X)
    lg = np.log1p(X)
    s = np.expm1(rng.random(N) * lg)                                    # 1+|du|+XQ - 1, log distributed
    f = rng.random(N)
    du, Q = s * f * rng.choice([-1, 1], N), s * (1 - f) / X
    ok = Q <= 4
    c = 1 - np.minimum(Q, 4) / 2
    e = np.cross(y[2].T, sphere(N).T).T
    e /= np.linalg.norm(e, axis=0)
    n = c * y[2] + np.sqrt(1 - c * c) * e
    return (y[0] + du, r, n), w * ok * 2 * s * (1 + s) * lg / X * np.pi  # du dQ = 2 s ds df / X, dOmega = pi dQ


def first(X, N):
    r, w = row(N, X)
    lg = np.log1p(X)
    v = np.expm1(rng.random(N) * lg)
    return (v * rng.choice([-1, 1], N), r, sphere(N)), w * 2 * (1 + v) * lg * 4 * np.pi


def det(y):
    return 1 / (1 + abs(y[0])) * y[1] / (y[1] + abs(y[0]))


def part_integral():
    """The integral (S) for all points at radii in [X, 2X], times X."""
    cases = {
        "order 4, all pairs joined, 4 detectors": (4, [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)], [0, 1, 2, 3], []),
        "order 4, a square with two double lines, 4 detectors": (4, [(0, 1), (0, 1), (1, 2), (2, 3), (2, 3), (3, 0)], [0, 1, 2, 3], []),
        "order 5, one line J, 2 detectors": (5, [(0, 1), (0, 2), (0, 3), (1, 2), (1, 4), (2, 3), (2, 4), (3, 4)], [1, 3], [(0, 4)]),
    }
    for name, (n, lines, dets, soft) in cases.items():
        out, ends = [], [i for l in lines + soft for i in l] + dets
        assert all(ends.count(i) == 4 for i in range(n))
        for X in (1e2, 1e3, 1e4, 1e5):
            N = 1500000
            pts, w = [None] * n, np.ones(N)
            pts[0], x = first(X, N)
            w = w * x
            for i in range(1, n):
                pts[i], x = around(pts[[j for j in range(i) if (j, i) in lines][-1]] if any((j, i) in lines for j in range(i)) else pts[0], X, N)
                w = w * x
            for i, j in lines:
                w = w * lam(pts[i], pts[j])
            for i in dets:
                w = w * det(pts[i])
            out.append(w.mean() * X)
        print(f"  {name}: X times the integral at X=1e2..1e5:", " ".join(f"{x:.3g}" for x in out))


def part_chains():
    """A point with two detectors and a closed chain of k sunsets."""
    def sunset(X, N=600000):
        r, w = row(N, X)
        ra = 1.4 * X
        m, M = np.minimum(r, ra), np.maximum(r, ra)
        lo = 1 / (1 + 4 * X)
        du = 1 / (1 - rng.random(N) * (1 - lo)) - 1
        hi, low = 1 / (1 + du), 1 / (1 + du + 4 * m)
        t = hi - rng.random(N) * (hi - low)
        L = m * t * M / (M + du)
        return np.mean(w * 2 * np.pi * (1 + du) ** 2 * (1 - lo) * (hi - low) / (m * t * t) * L**3)

    print("  integral of Lambda^3 over one row, divided by X:", " ".join(f"{sunset(X) / X:.4f}" for X in (1e2, 1e3, 1e4, 1e5)))
    for k in (1, 2, 3):
        out = []
        for X in (1e2, 1e3, 1e4, 1e5):
            N = 1000000
            c, w = first(X, N)
            w, last = w * det(c) ** 2, c
            for _ in range(k):
                r, x = row(N, X)
                a = (c[0] + rng.uniform(-X, X, N), r, sphere(N))
                w = w * x * 2 * X * 4 * np.pi * lam(last, a)
                last = a
            out.append((w * lam(last, c)).mean() * sunset(X) ** k)
        print(f"  {k} sunsets, order {2 * k + 1}:", " ".join(f"{x:.3g}" for x in out), "  growth exponent", " ".join(f"{np.log10(b / a):.2f}" for a, b in zip(out, out[1:])))


def part_early():
    """The integral over early points, divided by m^k."""
    for name, n, lines, k in (("4 points, all pairs joined, k=4", 4, list(itertools.combinations(range(4), 2)), 4),
                              ("4 points, two sunsets in a chain, k=2", 4, [(0, 1)] * 3 + [(1, 2)] + [(2, 3)] * 3, 2),
                              ("5 points, closed chain of two sunsets, k=2", 5, [(0, 1)] + [(1, 2)] * 3 + [(2, 3)] + [(3, 4)] * 3 + [(4, 0)], 2),
                              ("6 points, three sunsets in a chain, k=2", 6, [(0, 1)] * 3 + [(1, 2)] + [(2, 3)] * 3 + [(3, 4)] + [(4, 5)] * 3, 2)):
        out = []
        for m in (1e2, 1e3, 1e4, 1e5, 1e6):
            N, lg = 1500000, np.log(m)
            l, t, w = [], [], np.ones(N)
            for i in range(n):
                li = np.exp(rng.random(N) * lg)
                if i == 0:
                    ti, wt = -m * rng.random(N), m
                else:                                                   # time differences from l to m, log distributed
                    s = li + l[-1]
                    h = np.log1p(m / s)
                    d = s * np.expm1(rng.random(N) * h)
                    ti, wt = t[-1] + d * rng.choice([-1, 1], N), 2 * h * (d + s)
                l.append(li)
                t.append(ti)
                w = w * wt * li**3 * lg                                 # l^2 dl dt
            for i, j in lines:
                w = w / (l[i] + l[j] + abs(t[i] - t[j])) ** 2
            out.append(w.mean() / m**k)
        print(f"  {name}:", " ".join(f"{x:.3g}" for x in out))


if __name__ == "__main__":
    parts = {"graphs": part_graphs, "grid": part_grid, "integral": part_integral, "chains": part_chains, "early": part_early}
    for p in sys.argv[1:] or parts:
        t0, rng = time.time(), np.random.default_rng(7)         # the same numbers for one part and for all
        print(p)
        parts[p]()
        print(f"  ({time.time() - t0:.0f} s)")
