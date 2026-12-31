"""Part A: second order of the transmission in the static potential lambda q_U / 2 (iterated tadpoles), by solving the radial equation."""
import sys; from common2 import *
from scipy.interpolate import CubicSpline as CS
s = Waves(sys.argv[1]); LM = 3; sys.path.insert(0, os.path.join(HERE, "..", "tests")); import direct
d = .02; x = np.arange(s.x[0], s.x[-1] + d/2, d); r = direct.radius(x); F = 1 - 1/r; q = CS(s.x, s.q*s.r**2)(x)/r**2
def second_direct(l, lam):
    """|T|^2 at +-lam and 0; the wave without incoming part at +infinity is psi_up' = psi(up start) - a/a2 psi(in start), done with the reflected start"""
    res = []
    for sg in (1, 0, -1):
        d2 = s.dx/20; X = np.arange(s.x[0], s.x[-1] + d2/4, d2/2); P, U = (CS(s.x, W[l], axis=0)(X) for W in (s.P, s.U)); T, k = s.T[l], s.k
        R = direct.radius(X); w = .5*sg*lam*CS(s.x, s.q*s.r**2)(X)/R**2*(1 - 1/R); D = 2j*k*T
        def f(i, y): ps = y[0]*P[i] + y[1]*U[i]; return np.array([-w[i]*U[i]*ps/D, w[i]*P[i]*ps/D])
        y = np.zeros((2, 2, len(k)), complex); y[0, 0] = 1; y[1, 1] = 1                    # columns: start as psi_in, start as psi_up
        for i in range(0, len(X) - 2, 2): a = f(i, y); b = f(i + 1, y + d2/2*a); c = f(i + 1, y + d2/2*b); e = f(i + 2, y + d2*c); y = y + d2/6*(a + 2*b + 2*c + e)
        # psi_in = T e^{-ikx} at the horizon, psi_up = e^{ikx} + R' e^{-ikx}. up-solution: amplitude one of e^{ikx} at the horizon, no psi_in at +infinity
        res.append(np.abs(T*(y[1, 1] - y[0, 1]/y[0, 0]*y[1, 0]))**2)
    return (res[0] - res[2])/(2*lam), (res[0] + res[2] - 2*res[1])/(2*lam**2)
def second(l):
    """T to second order by perturbation theory: psi1 = G_ret U psi_up; exact Volterra form on the grid with the free waves"""
    P, U = (CS(s.x, W[l], axis=0)(x) for W in (s.P, s.U)); T, k = s.T[l], s.k; w = .5*q*F*d; w[0] /= 2; w[-1] /= 2
    # G(x,y) = psi_in(x<) psi_up(x>)/(2ik T);  T -> T + <in|U|up>/(2ik) + <in|U G U|up>/(2ik)
    A = P*U*w[:, None]; t1 = A.sum(0)/(2j*k); PP = P*P*w[:, None]; UU = U*U*w[:, None]; c = np.cumsum(PP, 0) - PP/2; t2 = t1**2/(2*T) + (c*UU).sum(0)/(2j*k)**2/T
    return 2*np.real(np.conj(T)*t1), np.abs(t1)**2 + 2*np.real(np.conj(T)*t2)
if __name__ == "__main__":
    a = np.array([[(2*l + 1)*(s.w*s.k*s.n*v).sum()/(2*PI)/s.L0 for v in second(l)] for l in range(LM + 1)])
    print("first order by l", a[:, 0], " sum %.6e" % a[:, 0].sum()); print("part A by l     ", a[:, 1], " sum %.5e" % a[:, 1].sum())
    v = [(s.w*s.k*s.n*u).sum()/(2*PI)/s.L0 for u in second_direct(0, 20.)]; print("check l=0 by a direct solution with lambda = +-20:  %.6e   %.5e" % tuple(v))
