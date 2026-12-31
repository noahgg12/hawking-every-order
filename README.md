# Hawking radiation of an interacting field at every order

[The paper](hawking-every-order.pdf) (66 pages) treats a massless scalar field with interaction λφ⁴/4! and a spherical star that collapses to a black hole. By Noah Gibson, prepared with the help of an AI system. **This is a claimed proof. No independent expert has checked it.** It concerns problem [G2](https://openquantumproblems.com/p/G2) of the Open Quantum Problems collection.

It takes facts about the free field from two earlier papers, on the [first order](https://github.com/noahgg12/hawking-first-order) and on the [second order](https://github.com/noahgg12/hawking-second-order). No independent expert has checked those either. An error there would carry over.

| Claim | Where | Status |
| --- | --- | --- |
| At every order in λ, detectors at a fixed distance see a state that converges at late times, with a rate, to the interacting Unruh state. The interaction acts at all radii | Theorem 1 | Claimed proof |
| The same for detectors at a large radius X, uniformly in X up to powers of log X | Theorem 2 | Claimed proof |
| For X → ∞ the excess over the vacuum depends on X only through one factor for each detector. The factor comes from the vacuum of flat space. Without it the excess has a limit that becomes stationary at late times | Theorem 3 | Claimed proof |
| Near null infinity the observables form the algebra of the free field at every order. The interaction is only in the state. The late state is stationary, positive in the sense of formal power series, and depends on X in an explicit way | Theorem 4 | Claimed proof |
| The late energy flux is finite at every order, needs no factor, and is the same at every radius | Theorem 33 | Claimed proof |
| The late state is the limit of equilibrium states at exactly the Hawking temperature, under the condition that nothing comes in from infinity | Theorems 36 and 40 | Claimed proof, newer and less checked. Theorems 1 to 4 and 33 do not depend on it |
| Late luminosity at order λ²: L/L₀ = 1 − 1.3639·10⁻³ λ + 4.75(5)·10⁻⁵ λ², with the MS-bar coupling at the scale 1/(2M) | [Short paper](second-order-value/hawking-second-order-value.pdf) | Numerical. The second-order number has no rigorous error bound, and no second calculation has confirmed it |
| The late state of local detectors is positive in the sense of formal power series, at every order | Short paper, Theorem 3 | Claimed proof |

## What is not shown

- The sum of the series, or anything at a fixed value of λ.
- Massive fields, collapse without spherical symmetry, rotating holes, the reaction of the radiation on the geometry.
- A limit X → ∞ of the complete state. Order by order it does not exist, because a quantum can split on its way out. The state is given for every large X.

Section 16 of the paper has the full list, and it names the steps that a reviewer should check first.

## Files

- `hawking-every-order.pdf`, `paper.typ`, `refs.yml`: the paper.
- `tests/`: numerical tests of single steps of the proof. They are not part of the proof. `tests/README.md` says which program belongs to which statement.
- `second-order-value/`: the short paper on the luminosity at second order, with its programs.

With Python 3.12:

```sh
python -m pip install -r requirements.txt
python -c "import typst; typst.compile('paper.typ', output='hawking-every-order.pdf')"
```
