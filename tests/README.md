# Tests of single steps

These programs test elementary steps of the proof by numbers. They do not test the theorems as a whole, and they are not part of the proof. Tables 4 and 5 in Appendix D of the paper list the outcomes. Some comments in the programs use the numbers of earlier drafts. The numbers below are those of the paper.

| Command | Statement in the paper | Time |
| --- | --- | --- |
| `check_algebra.py order vacuum factor` | Lemma 31 (`order`), Proposition 32 (`vacuum`, `factor`). Written independently of the proof. The part `mass` compares two formulas for the same factor | 30 s |
| `check_balanced.py` | Lemma 31 with dressed lines (`balanced`, `order`). The self-energies are resummed exactly. If the cancellation of inner pairs is broken on purpose, the test fails | 2 s |
| `check_places.py` | Two steps in the proof of Lemma 31: the operators and the compact region (`balanced`), the rewriting of the legs (`legs`) | under a minute |
| `check_line.py` | Lemma 5 (iii), explicit lines | 8 s |
| `check_early.py` | Lemma 9, explicit lines at early points | 4 s |
| `check_triples.py` | Lemma 11, second program | 3 s |
| `check_chains.py triples` | Lemma 11 | 41 s for all parts |
| `check_chains.py kernels-a kernels-b kernels-c far` | Lemma 13 | |
| `check_chains.py near cut` | Step 3 of Lemma 25 (`near`), Lemma 23 (`cut`) | |
| `check_chains.py trees` | Lemma 15 | |
| `check_chains.py algebra rows metric flat` | Proposition 19, Lemma 12, flat chain | |
| `check_infinity.py` | Proposition 29 (`legs`), Lemma 27 (`leg`), Lemma 13 for a chain that ends at a detector (`ends`), Lemma 28 (`transform`, `factor`) | 27 s |
| `check_corners.py` | Worst cases by exponents: Lemma 13 (`composition`), products of all lines (`graphs`, `graphs4-1` to `graphs4-8`), Proposition 26 (`self-1` to `self-3`), Lemma 21 (`covectors`) | 20 s |
| `check_blackhole.py` | Proposition 19 on Schwarzschild, and the logarithm of the radius | 9 s |
| `check_far.py 2500 1.6 0.1` and `check_far.py 2500 1.6 0.2` | Theorem 3 at order λ² | a few minutes |
| `check_thermal.py` | Theorem 36 (`fock`, `graph`, `flat`), numbers of Proposition 37 (`hole-6`, `hole-12`) | 14 s |
| `check_radii.py lemma equilibrium horizon` | Lemma 39, Theorem 40 (i) at first order, and the potential near the horizon in Section 15.1 | 20 s |
| `check_gauss.py` | Lemma 41 (`sphere`), Proposition 43 (`factor`, `euclid`, `cone`, `row`), first order with the cutoff (`limits`) | 40 s |
| `check_cutoff.py` | Proposition 43, the factor, independent of `check_gauss.py` | 4 s |

`check.py`, `direct.py`, `modes.py`, `modes_waves.py` and `square.csv` are used by the other programs. The remaining parts of `check_radii.py` belong to an older estimate that the paper does not use.

Set `OMP_NUM_THREADS=1` and `OPENBLAS_NUM_THREADS=1`. The times were measured on a laptop with several parts running at the same time.
