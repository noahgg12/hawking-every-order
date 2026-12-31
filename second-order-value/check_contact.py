"""Test of the contact term: the identity for G^3 with G (Hartle-Hawking) and with W (Unruh) must give the same flux at every position x.
   python check_contact.py DIR     (files m3_loc50_1, m10_loc50_1, m10_end50, each also with USEW=1)
The columns are the differences (version with W) - (version with G): short distances, points y close to the horizon, end of the vertical piece. Their sum must be the difference of the contact terms."""
import sys, os; from common2 import *
D = sys.argv[1]; L = lambda n: np.load(os.path.join(D, n + ".npz")); s = Waves(os.path.join(D, "m10.npz")); X, h = s.x, s.dx
J = np.einsum("l,k,lxk->x", s.g/(4*PI), s.w*s.n/(2*PI*s.k), np.abs(s.P)**2)/s.r**2; want = -4*PI*s.F*J*s.e/(12*16*PI**2)/s.L0                   # q_G - q_U = J at coincident points
a, b = L("m3_loc50_1"), L("m3_loc50_1W"); near = np.interp(X, a["X"], b["s1"] - a["s1"])
a, b = L("m10_loc50_1"), L("m10_loc50_1W"); deep = h*(b["S"] - a["S"])[:, (X < -4.6) & (X > -15)].sum(1)      # below -15 the integrand is < 1e-12; the version with W divides rounding errors by F there
f = lambda z: (z["M"].sum(1) + z["tail"])/h; end = f(L("m10_end50W")) - f(L("m10_end50")); T = near + deep + end
print("   x      near     y<-4.6     end        sum       wanted    ratio")
for x in (0, 4, 8, 12, 16, 20): i = np.argmin(abs(X - x)); print("%5.1f %10.2e %10.2e %10.2e  %10.3e %10.3e  %.3f" % (x, near[i], deep[i], end[i], T[i], want[i], T[i]/want[i]))
m = (X > -.1) & (X < 22.6); print("integrated 0<=x<22.6: %.4e  wanted %.4e  (without the contact term it would be 0)" % (h*T[m].sum(), h*want[m].sum()))
