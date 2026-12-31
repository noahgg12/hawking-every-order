"""Independent test of the theorem "the limit of large radius" (g2-paper/paper.typ) at order lambda^2, with thermal lines, on Schwarzschild (2M=1), Unruh state, l=0.

Number of quanta at the frequency k that a detector at the radius X reads:  N_2(k;X) = coefficient of lambda^2 in G^<(X,X).
Claim: N_2(k;X) = -2 gamma log X * N_0(k) + const(k) + O(log X / X), gamma = 1/(3072 pi^4), and the logarithm comes only from the
vacuum part of the self-energy. The parts with one thermal line J (l=0) must converge without a logarithm.

Everything is done at a fixed frequency.  G_R = 1/((k+i0)^2 - H), H = -d^2/dx^2 + V_0, G^> = 2 pi delta(k^2-H), eigenfunctions from
direct.waves (exact waves of the hole).  Self-energy for r*phi:  1/6 F F' [W^3/(r r')^2],  F = 1-1/r,  p^2 = k^2 - H:
  vacuum   [W^3/(r r')^2]^> = 2 pi p^2 theta(p^2)/(512 pi^4),   retarded  p^2 log(-p^2)/(512 pi^4)
  one J    3 J_0/(4 pi r r') [W^2/(r r')],   [W^2/(r r')]^> = 2 pi theta(p^2)/(16 pi^2),   retarded  log(-p^2)/(16 pi^2)
as in direct.py (exact in flat space, relative errors O(1/r) near the hole, which do not change the claim).

    python check_far.py [cutoff radius of the interaction] [step] [k ...]
"""
import sys, numpy as np
import direct as d
GAM = 1/(3072*np.pi**4)


def grid(rc, dx):
    """step dx far away and dx/4 near the hole, with trapezoidal weights; smooth end of the interaction at rc"""
    top = d.tort(rc*1.9); x = np.concatenate([dx/4*np.arange(np.ceil(-22/(dx/4)), 4*np.ceil(20/dx)), dx*np.arange(np.ceil(20/dx), top/dx)])
    w = np.gradient(x); w[0] = (x[1] - x[0])/2; r = d.radius(x); return x, w, r, 1 - d.step((np.log(r/rc) + .1)/.65)


def run(k, Xs, rc, dx, qm=1.6, block=48):
    x, w, r, cut = grid(rc, dx); F = 1 - 1/r; dq = 2*np.pi/(3.2*x[-1]); q = (np.arange(int(qm/dq)) + .5)*dq
    inn, h, _, T = d.waves(0, q, x); M = (np.concatenate([inn, T*h], 1)*np.sqrt(dq/(2*np.pi))).astype(np.complex64); Mc = np.conj(M.T); q2 = np.concatenate([q, q])**2
    n = (np.arange(int(1.3/dq)) + .5)*dq; _, hn, _, Tn = d.waves(0, n, x); occ = dq/(4*np.pi*n)/np.expm1(4*np.pi*n)*np.abs(Tn)**2      # J_0 = sum occ (h h'^* e^{-int} + c.c.)
    ik, hk, Rk, Tk = d.waves(0, np.array([k]), x); ik, hk = ik[:, 0], hk[:, 0]; up = Tk[0]*hk; nk = 1/np.expm1(4*np.pi*k); proj = lambda V: Mc @ (w[:, None]*V).astype(np.complex64)
    log = lambda p2, s: np.log(np.abs(p2)) - 1j*np.pi*s*(p2 > 0)
    p2 = k*k - q2; sV = cut*F*(M @ (GAM*p2*log(p2, 1)*proj((cut*F*up)[:, None])[:, 0])); c = cut*F/r/(4*np.pi)*np.sqrt(3/6/(16*np.pi**2)); sJ = 0j*x
    green = lambda i: np.where(x < x[i], hk[i]*ik, ik[i]*hk)/(2j*k); row, a0, N0 = [], [], []
    for X in Xs:                                                 # detector: envelope of the outgoing wave, averaged over log r with a Gaussian of the width .15
        idx = np.where(np.abs(np.log(r/X)) < .5)[0]; wt = w[idx]/r[idx]*np.exp(-np.log(r[idx]/X)**2/(2*.15**2)); wt = wt/wt.sum()*np.exp(-1j*k*x[idx])
        row.append(sum(a*green(i) for a, i in zip(wt, idx))); a0.append((wt*up[idx]).sum())
    row, a0 = np.array(row), np.array(a0); gain = np.zeros(len(Xs))
    for j in np.array_split(np.arange(len(n)), max(1, len(n)//block)):
        for sg in (1, -1):
            e = hn[:, j] if sg > 0 else hn[:, j].conj(); nu = k - sg*n[j]; P2 = nu[None, :]**2 - q2[:, None]; f = log(P2, np.sign(nu)[None, :])
            sJ = sJ + c*((e*(M @ (f*proj(c[:, None]*e.conj()*up[:, None])).astype(np.complex64))) @ occ[j])
        use = j[n[j] > k]
        for a in range(len(Xs)):                                 # gain: a thermal quantum n -> k + pair of vacuum lines with the energy n - k
            if len(use): y = M.T @ (w[:, None]*(c*row[a])[:, None]*hn[:, use]).astype(np.complex64); gain[a] += 2*np.pi*((q2[:, None] < (n[use] - k)**2)*np.abs(y)**2).sum(0) @ occ[use]
    one = lambda s: 2*np.real((row @ (w*s))*np.conj(a0))*nk      # response, for the amplitude normalized as N_0 = nk |a0|^2
    return nk*np.abs(a0)**2, one(sV), one(sJ), gain*2*k          # G_0^< = 2 pi delta -> n_k |up|^2/(2k), hence the factor 2k


if __name__ == "__main__":
    rc = float(sys.argv[1]) if len(sys.argv) > 1 else 1500.; dx = float(sys.argv[2]) if len(sys.argv) > 2 else 2.; ks = [float(z) for z in sys.argv[3:]] or [.1, .2]
    Xs = np.array([z for z in (25., 50, 100, 200, 400, 800, 1600) if z <= rc/2.5]); L = np.log(Xs[1:]/Xs[:-1])
    for k in ks:
        N0, vac, resp, gain = run(k, Xs, rc, dx); n0 = N0[-1]; g = GAM*n0
        print("k=%.2f, interaction up to r=%.0f, step %.1f, X = %s, N_0 = %.5f" % (k, rc, dx, " ".join("%.0f" % z for z in Xs), n0))
        print("  vacuum part, slope in log X / (-2 gamma N_0), claim 1:   ", np.round(np.diff(vac)/L/(-2*g), 4))
        print("  vacuum part + 2 gamma log X N_0, divided by gamma N_0:    ", np.round((vac + 2*GAM*np.log(Xs)*n0)/g, 3))
        print("  one J, response / gamma N_0, claim: converges:            ", np.round(resp/g, 3))
        print("  one J, gain / gamma N_0, claim: converges:                ", np.round(gain/g, 3), flush=True)
