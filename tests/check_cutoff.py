"""Independent check of the cutoff factor (Proposition 43, eq. psi and psith of g2-paper): random networks of lines, space part of the Gaussian integral over the inner points with exp(-|z|^2/Y^2) at each of them,
all parameters rotated by one angle. Direct Gaussian elimination against the formula; then |Psi| <= 1 and the bound on the exponent."""
import numpy as np
rng = np.random.default_rng(5); worst = 0; big = 0; ex = 0; dl = 0
for trial in range(20000):
    n = rng.integers(1, 6); N = n + 2; al = np.exp(rng.uniform(-7, 7, (N, N))); on = rng.random((N, N)) < .6; path = rng.permutation(np.arange(1, n + 1)); c = [0, *path, N - 1]
    for a, b in zip(c[:-1], c[1:]): on[min(a, b), max(a, b)] = True                                    # point 0 is x, N-1 is y; every inner point is connected to both ends
    A = np.triu(np.where(on, 1/al, 0), 1); A = A + A.T; Lp = np.diag(A.sum(1)) - A; Y = np.exp(rng.uniform(-3, 3)); th = rng.uniform(-np.pi/2, np.pi/2); x, y = rng.normal(size=3)*3, rng.normal(size=3)*3; i = np.arange(1, n + 1)
    M = Lp/4*np.exp(-1j*th)                                                                            # exponent -(z, M z); inner block, ends fixed
    def gauss(cut):
        Q = M[np.ix_(i, i)] + cut*np.eye(n); B = M[i][:, [0, N - 1]]@np.array([x, y]); E = np.array([x, y]); C = np.einsum("ab,ak,bk->", M[np.ix_([0, N - 1], [0, N - 1])], E, E); return -1.5*np.linalg.slogdet(Q)[1] - 1.5j*np.angle(np.linalg.eigvals(Q)).sum() + np.einsum("ak,ab,bk->", B, np.linalg.inv(Q), B) - C
    direct = gauss(1/Y**2) - gauss(0)
    K = Lp[np.ix_(i, i)]/4*Y*Y; pot = -np.linalg.solve(Lp[np.ix_(i, i)], Lp[i, N - 1]); m = x + pot[:, None]*(y - x); w, V = np.linalg.eigh(K); g = w/(w + np.exp(1j*th)); mv = V.T@m; S = (g[:, None]*mv*mv).sum()/Y**2
    form = -1.5*np.log(1 + np.exp(1j*th)/w).sum() - S; d = direct - form; scale = 1 + abs(form) + abs(gauss(0)); worst = max(worst, abs(np.exp(1j*d.imag) - 1), abs(d.real)/scale); big = max(big, form.real); ex = max(ex, abs(S)/(n*max(x@x, y@y)/Y**2)); dl = max(dl, -min(pot.min(), 1 - pot.max(), 0))
print("20000 random networks, up to 5 inner points, angles in [-pi/2, pi/2]"); print("largest difference, direct integral against the formula: %.1e" % worst); print("largest log|Psi| (must be <= 0): %.1e;  |exponent| over its bound (must be <= 1): %.3f;  potentials outside [0,1] by %.0e" % (big, ex, dl))
