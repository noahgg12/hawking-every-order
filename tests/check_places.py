"""Tests for Lemma 31 (the order of the detectors), on a model with finitely many points in causal order. Matrices over (place, point), exact up to rounding.
Places: 2k branches, odd ones time-ordered (sign -i), even ones anti-time-ordered (+i). A commutator is zero between points that are not causally related. Parts:
balanced: legs, lines, self-energies and chains have the same value at the two places of an inner pair, and at all places outside the causal past of the cut.
legs:     all connected graphs with bare legs against skeletons with dressed legs and lines, orders 2 and 3."""
import sys, itertools
import numpy as np


def model(rng, k, n):
    """Random partial order on n points (a causal set in 1+1 dimensions), a hermitian W with W_ij - W_ji = 0 for unrelated points, and all lines between places."""
    u, v = rng.permutation(n), rng.permutation(n); later = (u[:, None] > u[None, :]) & (v[:, None] > v[None, :])          # later[i, j]: i is in the future of j
    S = rng.normal(size=(n, n)); S = S + S.T; C = rng.normal(size=(n, n)); C = C - C.T; C = C*(later | later.T); W = S + 1j*C
    A = np.zeros((2*k, n, 2*k, n), complex)
    for a in range(2*k):
        for b in range(2*k):
            if a != b: A[a, :, b, :] = W if a < b else W.T
            else: A[a, :, a, :] = np.where(later, W, W.T) if a % 2 else np.where(later, W.T, W)                             # odd: the later one stands first
    sign = np.array([-1j if a % 2 else 1j for a in range(2*k)])
    return u, v, later, A, sign


def balanced(f, k): return max([0.0] + [abs(f[2*i + 1] - f[2*i + 2]).max() for i in range(k - 1)])
def full(f): return abs(f - f[:1]).max()


def part_balanced(cases=400, seed=2):
    """A leg is a function that only knows left or right of its detector, multiplied by a cut. Then: (a) A * weight * leg is balanced; (b) so is a self-energy A^3 and any chain;
    (c) at points outside the causal past of the support of the cut the result is the same at ALL places, so that such points cancel."""
    rng = np.random.default_rng(seed); worst = [0]*3; control = 0; outside = 0
    for _ in range(cases):
        k, n = int(rng.integers(2, 5)), int(rng.integers(3, 9)); u, v, later, A, sign = model(rng, k, n); d = int(rng.integers(k))
        gl, gr = rng.normal(size=(2, n)) + 1j*rng.normal(size=(2, n)); cut = rng.integers(0, 2, n); cut[rng.integers(n)] = 1
        leg = np.array([(gl if a <= 2*d else gr)*cut for a in range(2*k)]); w = rng.normal(size=n)
        op = lambda K, f, w=w: np.einsum("aibj,b,j,bj->ai", K, sign, w, f)
        past = np.array([cut[i] or any(cut[j] and later[j, i] for j in range(n)) for i in range(n)], bool)
        f, mag = leg, abs(leg)
        for step in range(4):
            K = A if step % 2 == 0 else A**3; size = np.einsum("aibj,j,bj->ai", abs(K), abs(w), mag).max(); mag = np.einsum("aibj,j,bj->ai", abs(K), abs(w), mag); f = op(K, f)      # the sums can cancel completely, so errors are compared with the size of their terms
            worst[step % 2] = max(worst[step % 2], balanced(f, k)/size)
            if (~past).any(): worst[2] = max(worst[2], full(f[:, ~past])/size); outside += 1
        bad = leg.copy(); bad[1:3] *= np.array([[1], [2]]); control = max(control, balanced(op(A, bad), k)/np.einsum("aibj,j,bj->ai", abs(A), abs(w), abs(bad)).max())
    print(f"  {cases} models with 2 to 4 detectors, 3 to 8 points: line {worst[0]:.1e}, self-energy and chains {worst[1]:.1e}; the same at all places outside the past of the cut {worst[2]:.1e} ({outside} cases); control with a leg that is not balanced {control:.2f}")


def graphs(m):
    """All connected graphs of phi^4 with m numbered points and four numbered outer legs that end at points, with the number of pairings. Entry: (ends of the legs, matrix of line numbers, loops)."""
    from math import factorial as F
    out = []; pairs = list(itertools.combinations(range(m), 2))
    for ends in itertools.product(range(m), repeat=4):
        for lines in itertools.product(range(5), repeat=len(pairs)):
            deg = [ends.count(x) + sum(q for q, p in zip(lines, pairs) if x in p) for x in range(m)]
            if any(z > 4 or z % 2 for z in deg): continue
            loops = [(4 - z)//2 for z in deg]; seen = {0}
            for _ in range(m): seen |= {y for q, p in zip(lines, pairs) if q and (p[0] in seen or p[1] in seen) for y in p}
            if len(seen) < m: continue
            count = F(4)**m
            for q in lines: count //= F(q)
            for q in loops: count //= 2**q*F(q)
            two = any(sum(e in B for e in ends) + sum(q for q, p in zip(lines, pairs) if (p[0] in B) != (p[1] in B)) == 2 for r in range(1, m + 1) for B in itertools.combinations(range(m), r))
            out.append((ends, tuple(zip(lines, pairs)), tuple(loops), count, two))
    return out


def part_legs(cases=12, seed=5):
    """Four legs, orders 2 and 3 of phi^4, two positions in space, all graphs with their counting factors. The sum over all connected graphs with the bare legs psi0 is compared with the sum over the skeletons
    (graphs without a set of points that has two outer lines) with dressed legs psi = psi0 + C Sigma psi and dressed lines D = C + C Sigma D. Self-energies: loop, sunset, loop with a loop on it."""
    from math import factorial
    rng = np.random.default_rng(seed); worst = [0, 0]; G = {m: graphs(m) for m in (1, 2, 3)}; n = 2; print("  number of graphs", [len(G[m]) for m in (1, 2, 3)], " skeletons", [sum(not x[4] for x in G[m]) for m in (1, 2, 3)])
    def total(m, C, legs, skeletons=False):
        s = 0
        for ends, lines, loops, count, two in G[m]:
            if skeletons and two: continue
            for pos in itertools.product(range(n), repeat=m):
                t = count/24**m/factorial(m)
                for x in pos: t = t*g[x]
                for a, x in enumerate(ends): t = t*legs[a][pos[x]]
                for q, p in lines: t = t*C[pos[p[0]], pos[p[1]]]**q
                for x, q in enumerate(loops): t = t*C[pos[x], pos[x]]**q
                s += t
        return s
    for _ in range(cases):
        C = rng.normal(size=(n, n)) + 1j*rng.normal(size=(n, n)); C = 0.4*(C + C.T); g = rng.normal(size=n) + 1j*rng.normal(size=n); psi0 = rng.normal(size=(4, n)) + 1j*rng.normal(size=(4, n))
        S1 = np.diag(g*np.diag(C)/2); D1 = C @ S1 @ C; S2 = np.outer(g, g)*C**3/6 + np.diag(g*np.diag(D1)/2); D2 = C @ S1 @ D1 + C @ S2 @ C
        def dressed(e): return C + e*D1 + e*e*D2, [q + e*(C @ S1 @ q) + e*e*(C @ S1 @ C @ S1 @ q + C @ S2 @ q) for q in psi0]
        # coefficients of lambda^2 and lambda^3 of sum_m lambda^m Skel_m(D, psi), read off on a circle
        N = 32; r = 0.05; z = r*np.exp(2j*np.pi*np.arange(N)/N); val = np.array([sum(x**m*total(m, *dressed(x), skeletons=True) for m in (1, 2, 3)) for x in z])
        for i, m in enumerate((2, 3)):
            full = total(m, C, psi0); worst[i] = max(worst[i], abs((val*z**-m).mean() - full)/abs(full))
    print(f"  {cases} models: all graphs with bare legs against skeletons with dressed legs and lines, order 2: {worst[0]:.1e}, order 3: {worst[1]:.1e}")


if __name__ == "__main__":
    for p in sys.argv[1:] or ["balanced", "legs"]: print(p); globals()["part_" + p]()
