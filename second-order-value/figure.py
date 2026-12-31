"""Figure: the change of the luminosity for a fixed coupling lam = 10 at 2M mu = 1, as a function of the scale used in the calculation."""
import numpy as np, matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
a1, a2, b = 1.363945e-3, 4.75e-5, 3/(16*np.pi**2); t = np.linspace(np.log(.4), np.log(16), 300); m = np.exp(t)/(4*np.pi); L = 10/(1 - 10*b*np.log(m)); one = -a1*L*100; two = one + (a2 + a1*b*np.log(m))*L**2*100
plt.rcParams.update({"font.family": "serif", "font.serif": ["CMU Serif", "Latin Modern Roman", "STIXGeneral"], "mathtext.fontset": "cm", "font.size": 9})
f, ax = plt.subplots(figsize=(5.2, 2.7)); ax.plot(np.exp(t), one, color="#f47230", lw=2); ax.plot(np.exp(t), two, color="#257de0", lw=2); ax.set_xscale("log"); s = 2.0
ax.plot([s], [np.interp(np.log(s), t, one)], "o", ms=8, color="#257de0", mec="white", mew=2, zorder=5); ax.annotate("equal at $\\mu=2.0\\,T_H$", (s, np.interp(np.log(s), t, one)), xytext=(2.25, -.955), fontsize=9, color="#191919")
ax.text(16.6, one[-1], "first order", va="center", color="#191919"); ax.text(16.6, two[-1], "second order", va="center", color="#191919")
ax.set_xticks([.5, 1, 2, 4, 8, 16], ["0.5", "1", "2", "4", "8", "16"]); ax.minorticks_off(); ax.set_xlabel("scale $\\mu$ in units of the Hawking temperature"); ax.set_ylabel("change of luminosity (%)"); ax.set_xlim(.4, 16); ax.grid(axis="y", color="#e6e6e6", lw=.7); ax.set_axisbelow(True)
for k in ("top", "right"): ax.spines[k].set_visible(False)
for k in ("left", "bottom"): ax.spines[k].set_color("#9a9a9a")
ax.tick_params(color="#9a9a9a"); f.savefig("scale.svg", bbox_inches="tight"); print(one[[0, -1]], two[[0, -1]], np.interp(np.log(s), t, one))
