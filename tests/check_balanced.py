"""Lemma 31 with dressed lines. A model with a few points in time and arbitrary lines: the self-energies are resummed exactly, not graph by graph.
A product of k interacting fields has 2k places: anti-time-ordered, time-ordered, and so on. The legs are arbitrary functions that depend on a place only through left or right of each detector.
balanced: A, the self-energy, and the full line map balanced functions to balanced functions, and inner pairs drop out.
order:    the sum of graphs with full lines and dressed legs, for all orders of the detectors, against 'left or right of all detectors'."""
import itertools
import numpy as np
rng = np.random.default_rng(7)


def contour(W, k):
    """Lines A[(b, y), (c, z)] on 2k places. The points are numbered in their order in time. Even places are anti-time-ordered."""
    n = len(W); A = np.empty((2*k, n, 2*k, n), complex); y, z = np.indices((n, n)); later = y > z
    for b in range(2*k):
        for c in range(2*k): A[b, :, c, :] = W if b < c else W.T if b > c else np.where(later == bool(b % 2), W, W.T)   # W[y, z]: y stands first
    for b in range(2*k): A[b, :, b, :][np.diag_indices(n)] = np.diag(W).real
    return A.reshape(2*k*n, 2*k*n)


def model(k, n=5, lam=0.4, seed=0, squares=True):
    """squares=False leaves out the second order of the interaction at one point and one place, but not at two places. This breaks T Tbar = 1."""
    r = np.random.default_rng(seed); W = r.normal(size=(n, n)) + 1j*r.normal(size=(n, n)); W = (W + W.conj().T)/4
    A = contour(W, k); e = np.repeat([(-1j if b % 2 else 1j) for b in range(2*k)], n)                                 # the factor of a point at each place
    q = np.tile(np.diag(W).real, 2*k)
    B = A**3
    if not squares: B = B - np.diag(np.diag(B))
    S = np.diag(e*lam*q/2) + lam**2/6*e[:, None]*B*e[None, :]                                                       # loop and sunset, with a factor e at both ends
    D = np.linalg.solve(np.eye(len(A)) - A@S, A)
    return W, A, e, S, D, lam


def spread(f, n, k): f = f.reshape(2*k, n); return max(abs(f[2*i + 1] - f[2*i + 2]).max() for i in range(k - 1))


def part_balanced(squares=True):
    worst = drop = 0
    for s in range(20):
        k, n = 4, 5; W, A, e, S, D, _ = model(k, n, seed=s, squares=squares); f = rng.normal(size=(2*k, n)) + 1j*rng.normal(size=(2*k, n))
        for i in range(k - 1): f[2*i + 2] = f[2*i + 1]
        g = f.copy(); g[1:-1] = 0; g[1:-1] += rng.normal(size=n)                                  # another balanced function with the same outer places
        for M in (A*e[None, :], A@S, D@S, D*e[None, :]):
            a = M@f.ravel(); worst = max(worst, spread(a, n, k)/abs(a).max()); b = M@g.ravel()
            drop = max(drop, abs((a - b).reshape(2*k, n)[[0, -1]]).max()/abs(a).max())
    print(f"  largest difference inside an inner pair {worst:.1e}, largest effect of inner pairs on the outer places {drop:.1e}" + ("" if squares else "  (T Tbar = 1 broken on purpose)"))
    if squares: part_balanced(False)


def part_order():
    worst = change = naive = 0
    for s in range(20):
        n, k = 5, 4; W, A, e, S, D, lam = model(k, n, seed=100 + s); W2, A2, e2, S2, D2, _ = model(1, n, seed=100 + s)
        L = rng.normal(size=(k, n)) + 1j*rng.normal(size=(k, n)); R = rng.normal(size=(k, n)) + 1j*rng.normal(size=(k, n))

        def total(D, S, A, e, legs):
            psi = [x + D@(S@x) for x in legs]; t = lam*(e*psi[0]*psi[1]*psi[2]*psi[3]).sum()                             # one point, then two points joined by two full lines
            B = D**2
            for (a, b), (c, d) in (((0, 1), (2, 3)), ((0, 2), (1, 3)), ((0, 3), (1, 2))): t += lam**2/2*(e*psi[a]*psi[b])@B@(e*psi[c]*psi[d])
            two = (legs[0]*1)@S@(legs[1] + D@(S@legs[1]))                                                                # the chain between two detectors
            return np.array([t, two])
        ref = total(D2, S2, A2, e2, [np.concatenate([L[j], R[j]]) for j in range(k)])
        for o in itertools.permutations(range(k)):
            legs = [np.concatenate([L[j] if b <= 2*o.index(j) else R[j] for b in range(2*k)]) for j in range(k)]
            v = total(D, S, A, e, legs); worst = max(worst, (abs(v - ref)/abs(ref)).max())
        legs = [np.concatenate([L[j] if b < 2*j else R[j] for b in range(2*k)]) for j in range(k)]                       # not balanced: must fail
        naive = max(naive, (abs(total(D, S, A, e, legs) - ref)/abs(ref)).max())
    print(f"  20 models, all orders of 4 detectors: largest relative difference to 'left or right of all' {worst:.1e}; with legs that are not balanced {naive:.1e}")


if __name__ == "__main__":
    import sys
    for p in sys.argv[1:] or ["balanced", "order"]: print(p); globals()["part_" + p]()
