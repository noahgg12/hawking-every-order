"""Two constants of the short-distance part, tested in flat space where everything is known.   python check_scheme.py
 1. Sum over the grid without the point 0 plus h*(regular part) = cut at the distance eps = 2 h exp(1/2 - gamma_E);  MS-bar at mu: eps = 2 exp(-gamma_E - 1/2)/mu.
 2. G = M + q, M = 1/(4 pi^2 s^2), q constant:  G^3 (cut ball, power dropped) = box(G^2)/(32 pi^2) + [G^3 - |dG|^2/(16 pi^2)] (cut ball) + q/(16 pi^2) delta."""
import numpy as np
from scipy.integrate import quad
from scipy.special import j1
g, pi = np.euler_gamma, np.pi
K = lambda d: quad(lambda p: 4*pi*p*p*np.exp(-d*d - p*p)/(d*d + p*p)**2, 0, d, epsabs=1e-13)[0] + quad(lambda p: 4*pi*p*p*np.exp(-d*d - p*p)/(d*d + p*p)**2, d, 12, epsabs=1e-13, limit=200)[0]
for h in (.4, .2, .1):
    k = np.array([K(m*h) for m in range(1, int(6/h))]); M = np.array([[1/(m*h), 1, m*h] for m in (1, 2, 3)]); a, b, _ = np.linalg.solve(M, k[:3])
    eps = 2*h*np.exp(.5 - g); print("1. step %.1f: grid %.6f   ball of radius eps %.6f   (a = %.5f, pi^2 = %.5f)" % (h, h*(2*k.sum() + b), 2*pi**2*quad(lambda s: np.exp(-s*s)/s, eps, 12)[0] + 0*eps, a, pi**2), "  small-eps form %.6f" % (2*pi**2*(-np.log(eps) - g/2)))
for p in (.01, .02):
    eps = .001; v = 4*pi**2*(-.5*np.log(p*eps/2) + (.5 - g)/2); mu = 2*np.exp(-g - .5)/eps
    num = 4*pi**2*(quad(lambda u: (j1(u) - u/2*(u < 1))/u**2, p*eps, 1)[0] - .5*np.log(p*eps) + quad(lambda u: j1(u)/u**2, 1, 400, limit=4000)[0]); print("   bubble at p=%.2f: integral %.6f, formula %.6f, MS-bar pi^2 (2 - log p^2/mu^2) = %.6f" % (p, num, v, pi**2*(2 - np.log(p*p/mu**2))))
q, R, e = .37, 1.3, 1e-3; M = lambda s: 1/(4*pi**2*s*s); G = lambda s: M(s) + q; dG = lambda s: -2/(4*pi**2*s**3); A = 2*pi**2
left = A*quad(lambda s: s**3*(G(s)**3 - M(s)**3), e, R, limit=500)[0] - A/(2*R*R)/(4*pi**2)**3
box = A*R**3*2*G(R)*dG(R)/(32*pi**2); rem = A*quad(lambda s: s**3*(G(s)**3 - dG(s)**2/(16*pi**2)), e, R, limit=500)[0]
print("2. left %.8f   box + remainder %.8f   difference %.8f   q/(16 pi^2) = %.8f" % (left, box + rem, left - box - rem, q/(16*pi**2)))
