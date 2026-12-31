# Second-order luminosity, mass law, positivity

`hawking-second-order-value.pdf` (source `paper.typ`): working draft, 30 December 2026. The results are claimed. No independent expert has checked them, and the programs and proofs were prepared with the help of an AI system.

Result: L/L0 = 1 - 1.3639e-3 lambda + 4.75(5)e-5 lambda^2 with the MS-bar coupling at 2M mu = 1. The second-order number has no rigorous error bound, and no second calculation has confirmed it.

## Programs

Python 3.12 with numpy, scipy and matplotlib. The scripts use `../tests/direct.py` (waves) and `../tests/square.csv` (local square). Work in an empty folder DIR; each command takes between a few seconds and about 90 seconds. Set `OPENBLAS_NUM_THREADS=2`.

    python waves2.py m7.npz -14 56 0.5 80        # waves: output, x from, x to, step, highest degree
    python waves2.py m6.npz -5 13 0.125 25
    python waves2.py m3.npz -8 24 0.25 45        # copy it to m3b.npz and m3c.npz
    python waves2.py m10.npz -45 24 0.5 40       # only for check_contact.py
    python part_a.py m7.npz                      # part A, with a direct check
    python part_mid.py m7.npz 150 162 0.5        # shifted line, also with 0.35
    python part_end.py m7.npz 162 0.5            # end of the vertical piece, also with 0.35
    python part_loc.py m6.npz -4.5 12 900 170 0.0125 0.5 1      # short distances, also with 0.35
    python part_loc.py m6.npz -4.5 12 600 120 0.0125 0.5 2      # coarser, for the extrapolation, also with 0.35
    python part_loc.py m3b.npz -4.5 23.5 600 100 0.0125 0.5 1   # larger range, also with 0.35
    python part_loc.py m3c.npz -6.5 12 900 80 0.0125 0.5 1      # closer to the horizon, also with 0.35
    python total.py DIR                          # adds everything

Tests: `check_scheme.py` (constants in flat space), `contour_test.py` (two contours, pair by pair), `check_contact.py` (contact term at every position). The last one needs these runs, each also with `USEW=1` in front:

    python part_loc.py m3.npz -4.5 23.5 500 70 0.0125 0.5 1
    python part_loc.py m10.npz -45 24 300 40 0.0125 0.5 1
    python part_end.py m10.npz 100 0.5

`KEXTRA=60 python waves2.py ...` makes the frequency grid finer; the shifted line does not change in the first four digits. `figure.py` draws the figure.
