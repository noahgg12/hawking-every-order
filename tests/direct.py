"""Whole graphs of step 1 with direct lines between the two neighbours p, q of a sunset (a,b):  p - a = b - q  and one or two lines p - q.

The first point has -2U <= u_p - T <= -U and the last point u_q - T >= -U/2, with Gaussian windows, also for the radii. All points a, b with radii in given
cells and all times are summed over both sides. Detectors have l = 0, so that the graph is  sum_l (2l+1) [direct lines]_l [chain]_l.
All lines are exact waves of the hole (Unruh state). Products of vacuum lines are functions of p^2 = k^2 - H_l, where H_l is the radial operator:
  W^2 / (r r')     =  1/(16 pi^2) * theta(p^2),            time-ordered   i/(16 pi^2)/(2 pi) log(-p^2-i0)
  W^3 / (r r')^2   =  1/(512 pi^4) * p^2 theta(p^2),       time-ordered   i/(512 pi^4)/(2 pi) p^2 log(-p^2-i0)
This is exact in flat space and has relative errors O(1/R) here. "products" checks it, and "causality" the order of the points.
Since q is never before p, the two sides of q have the same lines, and q carries the commutator with the detector.

Types:  2 lines          one detector at p and at q, two vacuum lines
        2 lines, J       the terms with thermal lines J (l=0) in addition
        2 lines, rough   the function of p has the opposite frequencies. It is as large as the true one, but does not occur in the series, and the
                         bound for graphs does not cover it: on the reflected ray the ratio to the bound grows. This shows that the test can fail
        1 line           two detectors at p and at q, one line (vacuum and J)
        1 line, rough    the same with the opposite frequencies at p
        1 line, free     no detector at p, two at q

Parts: waves, products, causality: checks of the ingredients.   graphs: U = 50 and 100.   Not run by default, because they take 5 to 8 minutes
and up to 5 GB:  large: U = 100 and 200;   fixed: radii 10, 100, 250 and U = 40, 80, 160;
late: the same radii, U = 320 and 640 (about 15 minutes). Run these one at a time.
"""
import sys, tempfile, time
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from scipy.special import eval_legendre
import modes_waves as modes

TYPES = ["2 lines", "2 lines, J", "2 lines, rough", "1 line", "1 line, rough", "1 line, free"]
KAPPA = .3                                                       # detector: exp(-(k/KAPPA)^2)
SR, SU = .15, .17                                                # widths of the Gaussian windows in log r and in log(T-u_p)
tort = lambda r: r + np.log(r - 1)


def step(s):
    """smooth step from 0 (s <= 0) to 1 (s >= 1)"""
    a, b = (np.where(z > 0, np.exp(-1/np.maximum(z, 1e-9)), 0.) for z in (s, 1 - s)); return a/(a + b)


def radius(x):
    f = np.where(x > 2, np.maximum(x - np.log(np.maximum(x, 2)), .5), np.exp(np.minimum(x, 2) - 1))      # f = r - 1 solves 1 + f + log f = x
    for _ in range(60): f = f*np.maximum(1 - (1 + f + np.log(f) - x)/(1 + f), .1)
    return 1 + f


def potential(l, x): f = radius(x) - 1; r = 1 + f; return f/r*(l*(l + 1)/r**2 + 1/r**3), r


def waves(l, k, x, fine=.05):
    """psi_in, h, R, T at the points x (multiples of one step) for all k > 0; Numerov's method for all k at once"""
    k = np.asarray(k, float); xs = np.unique(x); step = np.gcd.reduce(np.round(np.diff(xs)/1e-6).astype(np.int64))*1e-6 if len(xs) > 1 else 1.
    n = int(np.ceil(step/fine)); d = step/n; top = xs[-1] + 2*step; low = xs[0] - step*np.ceil((xs[0] + 25)/step); m = int(round((top - low)/d)) + 1
    grid = low + d*np.arange(m); V, r = potential(l, grid); at = {int(round((z - low)/d)): i for i, z in enumerate(xs)}
    r1 = r[-1]; r0 = np.maximum((60 + l*l/8)/k, r1*1.0001); L = l*(l + 1); steps = int(6000 + 20*l); ds = np.log(r1/r0)/steps
    c = np.ones(len(k), complex); prev = np.zeros(len(k), complex); chi = c.copy(); dchi = np.zeros(len(k), complex); last = np.full(len(k), np.inf); on = np.ones(len(k), bool)
    for j in range(60):                                          # series in 1/r at r0
        c, prev = ((j*(j + 1) - L)*c - j*j*prev)/(2j*k*(j + 1)), c; t = c*r0**(-(j + 1.)); on &= (np.abs(t) < last) | (j < l + 2); last = np.abs(t)
        chi += np.where(on, t, 0); dchi += np.where(on, -(j + 1)*t/r0, 0)

    def rhs(r, y): f = 1 - 1/r; return np.array([r*y[1], r*((L/r**2 + 1/r**3)*y[0]/f - 2j*k*y[1]/f - y[1]/(r*r*f))])      # d/dlog r of (chi, dchi/dr)
    y = np.array([chi, dchi]); rr = r0.copy()
    for j in range(steps):
        a = rhs(rr, y); b = rhs(rr*np.exp(ds/2), y + ds/2*a); e = rhs(rr*np.exp(ds/2), y + ds/2*b); g = rhs(rr*np.exp(ds), y + ds*e); y = y + ds/6*(a + 2*b + 2*e + g); rr = rr*np.exp(ds)
    ph = np.exp(1j*k*grid[-1]); p0 = y[0]*ph; p1 = (y[1]*(1 - 1/r1) + 1j*k*y[0])*ph; v = V[-1]; v1 = (V[-1] - V[-3])/(2*d); q = v - k*k
    h = np.zeros((len(xs), len(k)), complex); G = np.zeros_like(h); f = lambda i: 1 - d*d/12*(V[i] - k*k)
    B, A = p0, p0 - d*p1 + d*d/2*q*p0 - d**3/6*(v1*p0 + q*p1) + d**4/24*(q*q*p0 + 2*v1*p1)
    for i in range(m - 2, 0, -1):                                # inwards: h
        if i in at: h[at[i]] = A
        A, B = ((12 - 10*f(i))*A - f(i + 1)*B)/f(i - 1), A
    if 0 in at: h[at[0]] = A
    A, B = np.exp(-1j*k*grid[0]), np.exp(-1j*k*grid[1]); keep = {}
    for i in range(1, m - 1):                                    # outwards: g, equal to e^{-ikx} at the horizon
        if i in at: G[at[i]] = B
        A, B = B, ((12 - 10*f(i))*B - f(i - 1)*A)/f(i + 1)
        if i + 1 == m - 2: keep[0] = B
        if i + 1 == m - 1: keep[1] = B
    e0 = p0 - d*p1 + d*d/2*q*p0 - d**3/6*(v1*p0 + q*p1) + d**4/24*(q*q*p0 + 2*v1*p1); g0, g1 = keep[0], keep[1]
    w = lambda a0, a1, b0, b1: a0*b1 - a1*b0                     # discrete Wronskian (times d)
    free = 2j*np.sin(k*d); al = w(g0, g1, e0, p0)/free; be = w(np.conj(e0), np.conj(p0), g0, g1)/free
    pick = np.searchsorted(xs, x); return (G/al)[pick], h[pick], be/al, 1/al


class Graph:
    def __init__(self, U, radii=None, span=None, dx=2.2, km=.8, neg=.5):
        self.U = U; self.Rs = radii or (10., .7*U, 1.7*U); X, w, D = [], [], []
        for R in self.Rs:
            d = dx if R > 25 else dx/2; x = d*np.arange(np.ceil(tort(R*np.exp(-4.5*SR))/d), tort(R*np.exp(4.5*SR))/d); X.append(x); D.append(d + 0*x); w.append(np.exp(-np.log(radius(x)/R)**2/(2*SR**2)))
        self.edge = np.cumsum([0] + [len(x) for x in X]); self.x = np.concatenate(X); self.dx = np.concatenate(D); self.w = np.concatenate(w); self.r = radius(self.x)
        self.dk = dk = 2*np.pi/(span*U if span else max(16*U, 6.4*self.Rs[-1])); self.k = (np.arange(int(km/dk)) + .5)*dk; self.neg = int(neg/dk); self.k1 = (np.arange(int((km + neg)/dk)) + .5)*dk
        self.q = np.arange(1, int(np.pi/dx/dk))*dk; self.n1 = len(self.k1); self.band = 1 - step((self.q - km)/(np.pi/dx - km))      # waves with q > k_max do not occur
        self.dt = dt = 2*np.pi/(2*km + neg + KAPPA*3); self.tail = 8.5/KAPPA; self.lag = np.arange(int(.05*U/dt), int((3.1*U + self.tail)/dt) + 1)*dt; self.detectors()

    def detectors(self):
        """<det phi(u,x)> on a grid of u, exact for the Unruh state; correlations of the functions at p and q over the difference of u"""
        k = self.k; inn, h, R, T = waves(0, k, self.x); F = np.exp(-(k/KAPPA)**2)*self.dk/(4*np.pi); e = np.exp(-1j*np.outer(self.x, k)); n = 1/np.expm1(4*np.pi*k)
        plus = (R*np.conj(inn) + np.abs(T)**2*np.conj(h)*(1 + n))*F*np.conj(e); minus = np.abs(T)**2*h*n*F*e               # frequencies +k and -k at fixed u
        u = np.arange(-3.1*self.U, self.tail, self.dt); E = np.exp(1j*np.outer(u, k)); fR = -1j*(E @ plus.T + np.conj(E) @ minus.T); fL = np.conj(fR)
        win = np.where(u < 0, np.exp(-np.log(np.maximum(-u, 1e-9)/(2**.5*self.U))**2/(2*SU**2)), 0)[:, None]; end = np.exp(-(u/(.3*self.U))**4)[:, None]; self.u, self.fR = u, fR; one = self.w/self.r; two = one/self.r
        P = {"A": fR*win*one, "Ar": fL*win*one, "B": fR**2*win*two, "Br": fL**2*win*two, "C": win*two + 0j*fR}
        Q = {"A": -1j*(fR - fL)*end*one, "B": -1j*(fR**2 - fL**2)*end*two}; lags = np.round(self.lag/self.dt).astype(int); N = 2*len(u); s = self.dt**2*np.outer(self.dx, self.dx)
        Ph = {a: np.conj(np.fft.fft(np.conj(b), N, axis=0)) for a, b in P.items()}; Qh = {a: np.fft.fft(b, N, axis=0) for a, b in Q.items()}; self.C = {}
        n = len(self.x); K = np.exp(2j*np.pi*np.outer(lags, np.arange(N))/N)/N
        for a in P: q = Qh["A" if a[0] == "A" else "B"]; self.C[a] = self.store((len(lags), n, n)); self.fill(self.C[a], lambda i: np.stack([((K*q[:, j]) @ Ph[a])*s[j] for j in range(n)[i]], 1))
        g = np.sqrt(self.dk*n_over(k))*np.abs(T)*h*e; E = np.exp(-1j*np.outer(self.lag, k)); self.J = 2*np.real(self.to_lag(E, g, g))

    def store(self, shape):
        """an array that does not depend on l; large ones are kept in a temporary file"""
        if np.prod(shape) < 3e7: return np.zeros(shape, np.complex64)
        f = tempfile.TemporaryFile(); return np.memmap(f, np.complex64, "w+", shape=shape)

    def fill(self, out, f):
        """out[:, i] = f(i) for blocks i of the points q"""
        for i in range(0, len(self.x), 32): i = slice(i, i + 32); out[:, i] = f(i)
        return out

    def to_lag(self, E, a, b):
        """sum over k of E(lag,k) a(x,k) conj b(x',k)"""
        n = len(self.x); E = E.astype(np.complex64); b = np.conj(b.T).astype(np.complex64); a = a.T.astype(np.complex64)
        return self.fill(np.zeros((len(E), n, n), np.complex64), lambda i: (E @ (a[:, i, None]*b[:, None, :]).reshape(len(b), -1)).reshape(len(E), -1, n))

    def chain(self, m, i, sides="L", sign=1):
        """the corrected line from p to q at the frequency k, for all cells of a and b: array (b cell, a cell, q, p)"""
        k = sign*self.k[i]; c = np.conj if sign < 0 else (lambda z: z); inn, h = c(m["in"][:, i]), c(m["h"][:, i]); up = c(m["T"][i])*h; dx = self.dx; x = self.x
        gi = lambda s: (s*k > 0)/(4*np.pi*abs(k)); gu = lambda s: 1/(-np.expm1(-4*np.pi*s*k))/(4*np.pi*s*k); ii, uu = np.outer(inn, np.conj(inn)), np.outer(up, np.conj(up))
        big, small = gi(1)*ii + gu(1)*uu, gi(-1)*ii + gu(-1)*uu; o = np.outer(inn, h); ret = np.where(x[:, None] < x[None, :], o, o.T)/(4*np.pi*k)
        ret = ret + (x[:, None] == x[None, :])*dx/12*1j/(2*np.pi); T, Tb = small + ret, big - ret; p2 = k*k - self.q**2; lg = p2*np.log(np.abs(p2))*self.band; pos = p2*(p2 > 0)
        M = m["M"]; w = self.w*(1 - 1/self.r)*dx; S = lambda f: (M*np.concatenate([f, f])) @ M.conj().T*w[:, None]*w[None, :]; re, im = S(lg), S(pos); STT = 1j/(2*np.pi)*re + im/2; SBB = -1j/(2*np.pi)*re + im/2
        SLR, SRL = (im, 0*im) if k > 0 else (0*im, im); first = {"R": -1j*T, "L": 1j*big}; last = {"R": -1j*big, "L": 1j*Tb} if sides == "L" else {"R": -1j*T, "L": 1j*small}
        S4 = {("R", "R"): STT, ("L", "L"): SBB, ("L", "R"): SLR, ("R", "L"): SRL}; n = len(x); out = np.zeros((3, 3, n, n), complex); cells = [slice(*self.edge[j:j + 2]) for j in range(3)]
        for ia, a in enumerate(cells):
            for t in "RL":
                X = sum(S4[t, s][:, a] @ first[s][a] for s in "RL")
                for ib, b in enumerate(cells): out[ib, ia] += last[t][:, b] @ X[b]
        ph = np.exp(-1j*k*x); return out*ph[:, None]*np.conj(ph)[None, :]

    def modes(self, l):
        inn, h, R, T = waves(l, self.k, self.x); qi, qh, _, qT = waves(l, self.q, self.x)
        return {"in": inn, "h": h, "T": T, "M": np.concatenate([qi, qT*qh], 1)*np.sqrt(self.dk/(2*np.pi)), "qi": qi, "qu": qT*qh}

    def direct(self, m):
        """[W^2/(r r')]_l and the vacuum and thermal parts of W_l for the differences of u in self.lag"""
        # theta(k_1 - q) is a cumulative sum over q; the frequencies k_1 lie between the points of the grid of q
        n = len(self.x); c = self.dk/(2*np.pi)/(16*np.pi**2)*self.dk; nq = self.n1; a, b = m["qi"][:, :nq - 1].T, m["qu"][:, :nq - 1].T; E = np.exp(-1j*np.outer(self.lag, self.k1)).astype(np.complex64)
        ph = np.exp(-1j*np.outer(self.k1, self.x))

        def block(i):
            z = np.zeros((nq, len(self.x[i]), n), complex); z[1:1 + len(a)] = a[:, i, None]*np.conj(a[:, None, :]) + b[:, i, None]*np.conj(b[:, None, :])
            z = np.cumsum(z, 0)*ph[:, i, None]*np.conj(ph[:, None, :])*c; return (E @ z.astype(np.complex64).reshape(nq, -1)).reshape(len(E), -1, n)
        two = self.fill(np.zeros((len(self.lag), n, n), np.complex64), block); k = self.k; e = np.exp(-1j*np.outer(self.x, k)); E = np.exp(-1j*np.outer(self.lag, k))
        a, b = (g*np.sqrt(self.dk/(4*np.pi*k))*e for g in (m["in"], m["T"]*m["h"])); th = np.sqrt(self.dk*n_over(k))*m["T"]*m["h"]*e
        return two, self.to_lag(E, a, a) + self.to_lag(E, b, b), 2*np.real(self.to_lag(E, th, th))

    def degree(self, l):
        """(2l+1) times the contribution of l: array (type, b cell, a cell, q cell, p cell)"""
        m = self.modes(l); two, vac, J = self.direct(m); C = self.C; r2 = np.outer(self.r, self.r)
        n = len(self.x); extra = lambda i: (2*self.J[:, i]*vac[:, i] + (self.J[:, i]**2 if l == 0 else 0))/(4*np.pi*r2[i]); single = lambda i: vac[:, i] + J[:, i]
        parts = [("A", lambda i: two[:, i]), ("A", extra), ("Ar", lambda i: two[:, i]), ("B", single), ("Br", single), ("C", single)]; out = np.zeros((6, 3, 3, 3, 3), complex); cells = [slice(*self.edge[j:j + 2]) for j in range(3)]
        ks = [(1, i) for i in range(len(self.k))] + [(-1, i) for i in range(self.neg)]
        for part in np.array_split(np.arange(len(ks)), 8):       # in portions, to save memory
            E = np.exp(-1j*np.outer([ks[j][0]*self.k[ks[j][1]] for j in part], self.lag)).astype(np.complex64)
            Y = np.zeros((6, len(part), n, n), np.complex64)
            for y, (a, b) in zip(Y, parts): self.fill(y, lambda i: (E @ ((2*l + 1)*self.dk*C[a][:, i]*b(i)).astype(np.complex64).reshape(len(self.lag), -1)).reshape(len(E), -1, n))
            for y, j in enumerate(part):
                ch = self.chain(m, ks[j][1], "L", ks[j][0])
                for iq, q in enumerate(cells):
                    for ip, p in enumerate(cells): out[:, :, :, iq, ip] += (Y[:, y, q, p].reshape(6, -1) @ ch[:, :, q, p].reshape(9, -1).T).reshape(6, 3, 3)
        return out


def one(args): U, l, opts = args; return Graph(U, **opts).degree(l)


def graphs(U, workers=1, degrees=9, **opts):
    """the sum over l, and the contribution of the last degree relative to the largest value of each type"""
    with ProcessPoolExecutor(workers) as p: g = np.array(list(p.map(one, [(U, l, opts) for l in range(degrees)])))
    a = np.abs(g.sum(0)); return a, (np.abs(g[-1]).max((1, 2, 3, 4))/a.max((1, 2, 3, 4))).max()


def ratio(a, U, R):
    """the size of the graphs with two lines, divided by the right side of the bound for a detector before S, by the cell of p"""
    b, c, q, p = np.ix_(*4*[np.array(R)]); return (a/(np.maximum(np.minimum(c, p), np.minimum(b, q))/(U*np.maximum(p, q)))).max((0, 1, 2))


def report(Us, workers, **opts):
    res = []
    for U in Us:
        a, last = graphs(U, workers, **opts); R = opts.get("radii") or (10., .7*U, 1.7*U); res.append(a)
        print("  U=%d, radii %s: " % (U, " ".join("%.0f" % z for z in R)) + "  ".join("%s %.2e" % (n, z) for n, z in zip(TYPES, a.max((1, 2, 3, 4)))) + "  (last degree: %.0e)" % last)
        print("     size / bound for p in each cell: 2 lines " + " ".join("%.1e" % z for z in ratio(a[0], U, R)) + "  2 lines, rough " + " ".join("%.1e" % z for z in ratio(a[2], U, R)), flush=True)
    for x, y, a, b in zip(Us, Us[1:], res, res[1:]):
        f = lambda g: np.log(g(b)/g(a))/np.log(y/x)
        print("  power of U from %d to %d: " % (x, y) + "  ".join("%s %.2f" % (n, f(lambda z: z[i].max())) for i, n in enumerate(TYPES)) + "  | rough, p not on the reflected ray: %.2f and %.2f" % tuple(f(lambda z: z[i][..., 2].max()) for i in (2, 4)))


def n_over(k): return 1/np.expm1(4*np.pi*k)/(4*np.pi*k)


def waves_check():
    """comparison with modes.py"""
    for l in (0, 1, 5):
        k = np.array([.02, .1, .4, 1.2]); x = 1.1*np.array([8, 20, 60]); a, h, R, T = waves(l, k, x); R2, T2, c = modes.table(l, k, radius(x), 1); hh = c.T*np.exp(1j*np.outer(x, k)); b = np.conj(hh) + R2*hh
        print("  l=%d: | |R|^2+|T|^2-1 | <= %.1e, difference from modes.py: h %.1e, R %.1e, psi_in %.1e" % (l, abs(abs(R)**2 + abs(T)**2 - 1).max(), abs(h/hh - 1).max(), abs(R - R2).max(), abs(a - b)[:, 1:].max()))


def products(f, eps=8., degrees=45):
    """W^2 and W^3 at complex time from sums over l, against the spectral forms, for two points at the radii 30f and 45f"""
    x = tort(np.array([30., 45.])*f); x = np.round(x*4)/4; r = radius(x); tau = f*np.array([0., 10., 30.]); dk = 2*np.pi/(720*f); k = (np.arange(int(9/eps/f/dk)) + .5)*dk; q = np.arange(1, len(k))*dk; w1 = w2 = w3 = 0.
    E = np.exp(-eps*f*k - 1j*np.outer(tau, k))*dk; above = k[:, None] > q[None, :]; A2 = E @ above; A3 = E @ (above*(k[:, None]**2 - q[None, :]**2))
    for l in range(degrees):
        d, e = (a[1]*np.conj(a[0]) + T*h[1]*np.conj(T*h[0]) for a, h, _, T in (waves(l, z, x) for z in (k, q))); c = (2*l + 1)/(4*np.pi)*eval_legendre(l, np.cos(.35)); e = e*dk/(2*np.pi)
        w1, w2, w3 = w1 + c*(E @ (d/(4*np.pi*k))), w2 + c*(A2 @ e), w3 + c*(A3 @ e)
    a, b = w2*r[0]*r[1]/(16*np.pi**2)/w1**2 - 1, w3*(r[0]*r[1])**2/(512*np.pi**4)/w1**3 - 1
    return "  radii %.0f and %.0f: relative error of the spectral form, W^2: " % tuple(r) + " ".join("%.3f" % v for v in abs(a)) + " | W^3: " + " ".join("%.3f" % v for v in abs(b))


def causality(l, U=30.):
    """the chain p -> q with q on the right or on the left side must agree where q is later than p by more than the smoothing in time"""
    G = Graph(U, km=3., dx=.75, span=10.); m = G.modes(l); lag = np.array([-30., -15, 6, 8, 12, 20, 40, 60]); F = np.exp(-G.k**2)*G.dk; cells = [slice(*G.edge[c:c + 2]) for c in range(3)]; z = {"L": 0, "R": 0}
    for s in "LR":
        for sg in (1, -1):
            for i in range(len(G.k)):
                if sg < 0 and s == "L" and G.k[i] > .8: continue                         # only thermal frequencies
                c = G.chain(m, i, s, sg)*G.w[:, None]*G.w[None, :]; z[s] = z[s] + np.multiply.outer(np.exp(-1j*sg*G.k[i]*lag)*F[i], np.array([[c[..., q, p].sum((2, 3)) for p in cells[1:]] for q in cells]))
    d = abs(z["L"] - z["R"]); top = np.maximum(abs(z["L"]), abs(z["R"])).max((0, 3, 4), keepdims=True)
    return "  l=%d: largest |difference| / largest value for u_q-u_p = " % l + "  ".join("%d: %.4f" % (a, b) for a, b in zip(lag, (d/top).max((1, 2, 3, 4))))


def main(parts):
    for part in parts:
        t = time.time(); print(part)
        if part == "waves": waves_check()
        if part in ("products", "causality"):
            with ProcessPoolExecutor(4) as p: [print(x, flush=True) for x in (p.map(products, (1., 2., 4., 8.)) if part == "products" else p.map(causality, (0, 3, 8)))]
        if part == "graphs": report((50., 100.), 2)
        if part == "large": report((100., 200.), 1)
        if part == "fixed": report((40., 80., 160.), 1, degrees=13, radii=(10., 100., 250.))
        if part == "late": report((320., 640.), 1, degrees=5, radii=(10., 100., 250.))
        print("[%.0f s]" % (time.time() - t), flush=True)


if __name__ == "__main__": main(sys.argv[1:] or ["waves", "products", "causality", "graphs"])
