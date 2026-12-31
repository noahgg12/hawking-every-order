"""Tests for the algebra at null infinity. Parts are independent: python check_algebra.py [vacuum mass factor order]
vacuum: two far detectors in the vacuum of flat space. The integral over both positions, for the line r r' log^i(s) / (4 pi^2 s), against the formula with v(k).
mass:   the same factor from the spectrum of masses.
factor: v(k) is a product y * conjugate(y) order by order.
order:  points of interaction that are earlier than all detectors. The sum over all positions between the detectors, for random lines, does not depend on the order of the detectors, except through the lines between detectors."""
import sys, itertools, math
import numpy as np
from numpy.polynomial.legendre import leggauss


def radii():
    """The profile rho, a smooth bump on [1, 2]. The second detector is a little farther out, so that no two radii of the rule coincide."""
    x, w = leggauss(40); w = w*np.exp(-1/(1 - x*x)); w /= w.sum()
    return 1.5 + x/2, 1.5 + x/2 + 0.0061, w


INV = [1.0, -np.euler_gamma, np.euler_gamma**2 - math.pi**2/6, -np.euler_gamma**3 + np.euler_gamma*math.pi**2/2 - 2*1.2020569031595942]    # n! [t^n] 1/Gamma(1 - t)


def v(i, X, k):
    """The factor v(k) of the vacuum part for P = log^i: average over the radii of y_i(log X - log k + log 2|a-b| + i pi/2 sgn(a-b)),
    where int exp(-k sigma) y_i(l - log k) dk = (l + log sigma)^i / sigma, so sum_i y_i(l) t^i/i! = exp(t l)/Gamma(1 - t)."""
    a, b, w = radii(); d = a[:, None] - b[None, :]; l = np.log(2*np.abs(d)) + 0.5j*math.pi*np.sign(d); W = w[:, None]*w[None, :]; L = math.log(X) - np.log(k)
    return sum(math.comb(i, m)*INV[m]*sum(math.comb(i - m, j)*(W*l**j).sum()*L**(i - m - j) for j in range(i - m + 1)) for m in range(i + 1))


def part_vacuum():
    """f(u, direction) = exp(-u^2/2) (1 + cos of the angle to an axis) for both detectors."""
    a, b, w = radii(); d, wd = leggauss(120); d, wd = 9*d, 9*wd; D = d - 0.5j                    # difference of the times on a shifted line, since the operator on the left has u - i 0
    F2 = math.sqrt(math.pi)*np.exp(-D*D/4)*(D*D/4 - 0.5)                                         # second derivative of the convolution of the two weights in u
    y, wy = leggauss(400); k = np.exp(np.linspace(-40, 3, 6000)); dk = np.gradient(np.log(k))*k
    for i in range(4):
        out = []
        for X in (1e2, 1e3, 1e4, 1e5):
            lo, hi = math.log(1e-7/X), math.log(4.0); q = np.exp(lo + (hi - lo)*(y + 1)/2); wq = wy*(hi - lo)/2*q
            q, wq = np.append(q, math.exp(lo)/2), np.append(wq, math.exp(lo))                      # Q = 2 (1 - cos theta)
            wq = wq*math.pi*4*math.pi*(1 + (1 - q/2)/3); tot = 0                                  # average of the two weights over all pairs of directions
            for p, wa in zip(a, w):
                for r, wb in zip(b, w):
                    s = p*r*X*X*q[None, :] - D[:, None]*(D[:, None] + 2*X*(p - r))
                    tot += wa*wb*((-F2*wd)[:, None]*p*r*X*X/(4*math.pi**2*s)*np.log(s)**i*wq[None, :]).sum()
            form = 4/3*(k*v(i, X, k)*2*math.pi*np.exp(-k*k)*dk).sum(); out.append((tot, form))
        print(f"  log^{i}(s), X = 1e2 1e3 1e4 1e5: direct", *(f"{t.real:.4f}" for t, _ in out), " formula", *(f"{g.real:.4f}" for _, g in out), " relative difference", *(f"{abs(t - g)/abs(g):.0e}" for t, g in out))


def part_mass():
    """The same factor from the spectrum of masses: v(k) = int dM^2 w(M^2) |rho^(M^2 X / 2k)|^2, for the line s^(-1-e) with w = M^(2e-2) / (4^e Gamma(1+e) Gamma(e)).
    A field with the sharp mass m has v(k) = |rho^(m^2 X / 2k)|^2, which goes to zero for X -> infinity: such detectors measure nothing, not even in the vacuum."""
    x = (np.arange(20001) + 0.5)/20001*2 - 1; r = np.exp(-1/(1 - x*x)); r /= r.sum(); a = 1.5 + x/2
    hat2 = lambda q: abs((r*np.exp(-1j*np.outer(q, a))).sum(1))**2
    c = np.correlate(r[::10]/r[::10].sum(), r[::10]/r[::10].sum(), "full"); n = len(r[::10]); h = (a[10] - a[0]); lag = np.abs(np.arange(-n + 1, n)*h); worst = 0
    for e in (0.1, 0.3, 0.5):
        q = np.exp(np.linspace(-60/e**0.5, math.log(400), 6000 if e > 0.2 else 12000)); h2 = np.ones_like(q); big = q > 1e-7; h2[big] = np.concatenate([hat2(z) for z in np.array_split(q[big], 40)])
        for z in (1.0, 1e3):                                                                      # z = X/k, M^2 = 2 q/z
            left = (h2*(2*q/z)**e*np.gradient(np.log(q))).sum()/(4**e*math.gamma(1 + e)*math.gamma(e))
            avg = lag.copy(); avg[n - 1] = 1; avg = avg**-e; avg[n - 1] = (h/2)**-e/(1 - e)
            right = math.cos(math.pi*e/2)*(2*z)**-e*(c*avg).sum()/math.gamma(1 + e); worst = max(worst, abs(left/right - 1))
    print(f"  line s^(-1-e), e = 0.1 0.3 0.5: largest relative difference of the two formulas for v {worst:.1e}")
    y, wy = leggauss(2000); k = 4*(y + 1); wk = 4*wy
    print("  sharp mass 1, weight exp(-u^2/2): vacuum part divided by the massless one for X = 1 10 100 1000:", *(f"{(wk*k*np.exp(-k*k)*hat2(X/(2*k))).sum()/(wk*k*np.exp(-k*k)).sum():.1e}" for X in (1, 10, 100, 1000)))


def part_factor(seed=1):
    """v(L) = y(L + i pi/2) y(L - i pi/2) order by order, with real polynomials: y = 1 + sum lam^n y_n."""
    rng = np.random.default_rng(seed); P = np.polynomial.polynomial; worst = 0
    shift = lambda p, c: sum(np.append(P.polypow([c, 1], j)*z, np.zeros(len(p) - 1 - j)) for j, z in enumerate(p))
    for _ in range(50):
        n = 4; vs = [np.array([1.0])] + [rng.normal(size=m + 1) for m in range(1, n + 1)]; ys = [np.array([1.0])]
        prod = lambda m, ys: sum((np.pad(P.polymul(shift(ys[i].astype(complex), 0.5j*math.pi), shift(ys[m - i].astype(complex), -0.5j*math.pi)), (0, 20))[:20] for i in range(m + 1) if i < len(ys) and m - i < len(ys)), np.zeros(20, complex))
        for m in range(1, n + 1):
            rest = (np.pad(vs[m], (0, 20))[:20] - prod(m, ys)).real; y = np.zeros(m + 1)
            for j in range(m, -1, -1):                                                              # 2 Re y(L + i pi/2) = rest, from the highest power down
                y[j] = rest[j]/2; rest = rest - np.pad(2*shift(np.eye(m + 1)[j].astype(complex), 0.5j*math.pi).real*y[j], (0, 20))[:20]
            ys.append(y)
        worst = max(worst, max(abs(prod(m, ys) - np.pad(vs[m], (0, 20))[:20]).max() for m in range(n + 1)))
    print(f"  50 random series up to order 4: a real y exists, largest error {worst:.1e}")


def part_order(cases=60, seed=4):
    """k detectors, later than n points of interaction. A product of k interacting fields has 2k branches: anti-time-ordered, time-ordered, and so on. Detector j stands on the branch 2j+1."""
    rng = np.random.default_rng(seed); worst = change = 0; size = 0
    for _ in range(cases):
        k, n = int(rng.integers(2, 5)), int(rng.integers(1, 4)); N = k + n
        W = rng.normal(size=(N, N)) + 1j*rng.normal(size=(N, N)); W = W + W.conj().T                     # W[i, j] = <phi_i phi_j>, any hermitian matrix
        time = np.concatenate([rng.permutation(n), n + rng.permutation(k)])                           # points 0..n-1 are earlier than all detectors
        edges = [(int(i), int(j)) for i, j in (rng.choice(N, 2, replace=False) for _ in range(int(rng.integers(n + 1, 7)))) if not (i >= n and j >= n)]
        for v in range(n): edges.append((v, n + int(rng.integers(k))))

        def value(order):
            pos = {n + d: 2*order.index(d) + 1 for d in range(k)}; tot = 0; m = 0
            for br in itertools.product(range(2*k), repeat=n):
                b = [*br] + [pos[n + d] for d in range(k)]; p = 1
                for x in br: p *= (-1j if x % 2 else 1j)
                for i, j in edges:
                    if b[i] != b[j]: first = b[i] < b[j]
                    else: first = (time[i] > time[j]) == bool(b[i] % 2)                               # on odd branches the later one stands first
                    p *= W[i, j] if first else W[j, i]
                tot += p; m = max(m, abs(p))
            return tot, m
        def two():
            tot = 0
            for br in itertools.product((0, 2), repeat=n):                                          # left or right of all detectors
                p = 1
                for x in br: p *= (-1j if x else 1j)
                for i, j in edges:
                    bi, bj = (br[i] if i < n else 1), (br[j] if j < n else 1)
                    if bi != bj: first = bi < bj
                    else: first = (time[i] > time[j]) == (bi == 2)
                    p *= W[i, j] if first else W[j, i]
                tot += p
            return tot
        v = [value(list(o)) for o in itertools.permutations(range(k))]; ref = max(m for _, m in v); t = two()
        change = max(change, max(abs(x - v[0][0]) for x, _ in v)/ref); worst = max(worst, abs(v[0][0] - t)/ref); size = max(size, abs(t)/ref)
    print(f"  {cases} random graphs, all orders of 2 to 4 detectors: largest change {change:.1e}, largest difference to 'left or right of all detectors' {worst:.1e}; size of the sums {size:.1f}")


if __name__ == "__main__":
    for p in sys.argv[1:] or ["vacuum", "mass", "factor", "order"]: print(p); globals()["part_" + p]()
