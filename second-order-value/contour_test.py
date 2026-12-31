"""Contour test: [line at 0.5 beta] - [line at DEP2 beta] must be minus the vertical piece between them, for every pair of points (after adding both orders). No fit, no cut.
   python contour_test.py WAVES.npz STEP2 DEP2   (needs the files of part_mid.py and part_loc.py at both depths on the same waves)"""
import sys; import numpy as np
b, ev, d2 = sys.argv[1].replace(".npz", ""), int(sys.argv[2]), int(sys.argv[3]); m = [np.load("%s_mid%02d.npz" % (b, d)) for d in (50, d2)]; l = [np.load("%s_loc%02d_%d.npz" % (b, d, ev)) for d in (50, d2)]
x = np.load(b + ".npz")["x"]; X = l[0]["X"]; j = np.searchsorted(x, X - 1e-9); dx = x[1] - x[0]; g = np.ix_(j, j)
for name, a, v in (("sunset", (m[0]["M"][0] - m[1]["M"][0])[g]/dx**2, l[0]["Raw"] - l[1]["Raw"]), ("bubble", (m[0]["B"] - m[1]["B"])[g]/dx**2, l[0]["B"] - l[1]["B"])):
    a, v = a + a.T, v + v.T; D = np.abs(X[:, None] - X[None]); far = (D > .9) & (X[:, None] > -3.9) & (X[None] > -3.9); print("%s: line difference, vertical piece" % name)
    for z, d in ((-2, 1), (0, 1), (0, 3), (2, 2), (4, 5)): i = np.argmin(abs(X - z)); k = np.argmin(abs(X - z - d)); print("    x=%g y=%g:  %.6e  %.6e" % (z, z + d, a[i, k], -v[i, k]))
    print("  all pairs with |x-y| >= 1: largest |sum| %.2e, largest entry %.2e;  integrated: %.6e  %.6e" % (abs(a + v)[far].max(), abs(a)[far].max(), a[far].sum()*(X[1] - X[0])**2/2, -v[far].sum()*(X[1] - X[0])**2/2))
