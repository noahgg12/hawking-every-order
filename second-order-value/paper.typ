#set document(title: "How much an interaction changes the luminosity of a black hole: second order")
#let ink = rgb("#191919")
#let soft = rgb("#5c5c5c")
#let blue = rgb("#257de0")
#let orange = rgb("#f47230")
#let aqua = rgb("#00b894")
#set page(paper: "us-letter", margin: (x: 1.18in, top: 1.0in, bottom: 0.88in),
  header: context if counter(page).get().first() > 1 [
    #set text(8.5pt, fill: soft)
    #smallcaps[The luminosity at second order] #h(1fr) #counter(page).display()])
#set text(font: "New Computer Modern", size: 10.5pt, fill: ink, lang: "en")
#show math.equation: set text(font: "New Computer Modern Math")
#set par(justify: true, leading: 0.62em, spacing: 0.62em, first-line-indent: 1.4em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => block(above: 1.9em, below: 0.9em, text(12.5pt, weight: "bold", it))
#show heading.where(level: 2): it => block(above: 1.35em, below: 0.7em, text(10.5pt, weight: "bold", it))
#show link: set text(fill: rgb("#1c4f8f"))
#show ref: set text(fill: rgb("#1c4f8f"))
#show ref: it => {
  let e = it.element
  if e != none and e.func() == math.equation { link(e.location(), [(#counter(math.equation).at(e.location()).first())]) } else { it }
}
#set math.equation(supplement: none)
#show math.equation.where(block: true): set block(above: 0.95em, below: 0.95em)
#set enum(numbering: "(i)", indent: 0.4em, spacing: 0.6em)
#set list(indent: 0.4em, spacing: 0.6em)
#show list: set block(above: 0.9em, below: 0.95em)
#show enum: set block(above: 0.8em, below: 0.8em)
#set footnote.entry(separator: line(length: 25%, stroke: 0.4pt))

// numbered equation with a label
#let eqn(lab, e) = [#math.equation(block: true, numbering: "(1)", e.body)#label(lab)]
// theorem-like environments, one global count
#let env(kind, lab, title: none, body) = [#figure(kind: "thm", supplement: kind, numbering: "1", caption: none,
  { if title != none [ (#title)]; [. ]; emph(body) })#label(lab)]
#show figure.where(kind: "thm"): set block(breakable: true)
#show figure.where(kind: "thm"): it => block(width: 100%, breakable: true, above: 1.15em, below: 1.0em,
  align(left)[#set par(first-line-indent: 0pt)
    *#it.supplement #context counter(figure.where(kind: "thm")).display("1")*#it.body])
#let theorem = env.with("Theorem")
#let lemma = env.with("Lemma")
#let prop = env.with("Proposition")
#let proof(of: none, body) = block(above: 0.9em, below: 1.05em)[
  _Proof#if of != none [ of #of]._ #body #h(1fr) $square$]
#let remark(title, body) = block(above: 1.05em, below: 1.05em)[#set par(first-line-indent: 0pt)
  _Remark (#title)._ #body]
#show figure.where(kind: image): set figure.caption(separator: [. ])
#show figure.where(kind: table): set figure.caption(separator: [. ], position: top)
#show figure: set block(above: 1.5em, below: 1.5em)
#show figure.caption: it => block(width: 94%, text(9pt, it))
#show figure.where(kind: image): set par(justify: true)

#let scr = $cal(I)$
#let ang(x) = $chevron.l #x chevron.r$
#let jb(x) = $chevron.l #x chevron.r$
#let Tr = $cal(T)$
#let Rf = $cal(R)$
#let dvol = $upright("dvol")$
#let wick(x) = $class("normal", :) #x class("normal", :)$
#let dvol = $upright("dvol")$
#let wick(x) = $class("normal", :) #x class("normal", :)$
#let up = "up"
#let inn = "in"

#align(center)[
  #text(16pt, weight: "bold")[How much an interaction changes\ the luminosity of a black hole: second order]
  #v(0.3em)
  Noah Gibson
  #v(0.1em)
  #text(9.5pt, fill: soft)[Working draft, 30 December 2026#footnote[*The results are claimed, not established.* The paper was prepared with the help of an AI system, which also wrote and ran the tests. No independent expert has checked it. It uses the first-order paper @one and the main paper @every, which is in the folder above this one. No independent expert has checked them either.]]
]
#v(0.6em)

#block(inset: (x: 0.35in))[#set par(first-line-indent: 0pt)
  *Abstract.* A massless scalar field with the interaction $lambda phi^4\/4!$ radiates from a black hole of mass $M$. The late luminosity is known at first order in $lambda$. We calculate it at second order. With the $overline("MS")$ coupling at the scale $mu=1\/(2M)$,
  $ L=L_0 [1-1.3639 times 10^(-3) lambda+4.75(5) times 10^(-5) lambda^2+O(lambda^3)] . $
  The second-order number has no rigorous error bound, and no second calculation has confirmed it. The second-order term vanishes if the coupling is taken at $mu=2.0 thin T_H$, twice the Hawking temperature. The logarithm in it is fixed by the running of the coupling, and the calculation reproduces its coefficient. It follows that $M^2 L$ depends on the mass only through the running coupling at the scale $1\/M$. We also show that the interacting late state is positive in the sense of formal power series, at every order, and we extend the numbers to $N$ fields.
]

= Results <sec:results>

We use units with $ħ=c=G=1$, and $2M=1$ in the calculations. $L_0=7.4387 times 10^(-5) M^(-2)$ is the luminosity of the free massless scalar field, and $T_H=1\/(8pi M)$. The state is the late state after a collapse, that is, the interacting Unruh state. That the late energy flux exists at every order is argued in @every.

*The value.* Let $lambda(mu)$ be the coupling in the $overline("MS")$ scheme. Then
#eqn("eq:main", $ L/L_0=1-a_1 lambda(mu)+[a_2+(3a_1)/(16pi^2) log(2M mu)] lambda(mu)^2+O(lambda^3) , $)
$ a_1=1.3639 times 10^(-3) , quad quad a_2=4.75(5) times 10^(-5) . $
The value $a_1$ agrees with the one in @one, which has a computer-assisted error bound. The uncertainty of $a_2$ is an estimate from the refinement of all grids, not a bound. The three contributions to $a_2$ are listed in @tab:parts.

*The scale of the hole.* The bracket in @eq:main vanishes for
$ mu_*=0.160\/(2M)=2.0 thin T_H . $
So the first-order formula with the coupling at twice the Hawking temperature is already correct at second order. This gives the question "which coupling does the hole feel?" a definite answer. @fig:scale shows how the dependence on the arbitrary scale becomes weaker from first to second order.

#figure(image("scale.svg", width: 78%), placement: top, caption: [Change of the luminosity for a coupling that is 10 at $2M mu=1$, as a function of the scale $mu$ at which the expansion is made. The exact answer does not depend on $mu$.]) <fig:scale>

*Dependence on the mass.* For a free massless field $L ∝ M^(-2)$ exactly. With the interaction this law changes only through the running of the coupling (@prop:mass):
#eqn("eq:index", $ (d log L)/(d log M)=-2+(3a_1)/(16pi^2) lambda^2+O(lambda^3)=-2+2.59 times 10^(-5) lambda^2+O(lambda^3) . $)

*Positivity.* At every order the interacting late state of local detectors is a state in the sense of formal power series (@thm:pos).

= The luminosity as a sum of closed graphs <sec:graphs>

Let $psi^inn_(k l)$ and $psi^up_(k l)$ be the radial waves that come in from infinity and from the past horizon, with reflection $R$ and transmission $T$, and let $n(k)=1\/(e^(4pi k)-1)$. In the Unruh state the waves from the horizon have the occupation number $n$, those from infinity are empty. Let $H_b$ be the free energy of all quanta that leave to infinity, and $cal(S)$ the scattering operator. The luminosity is the expectation value of $cal(S)^* H_b cal(S)-H_b$ per unit of time, plus $L_0$. Let
$ W(x,y)=ang(phi(x) phi(y)) , quad quad C(x,y)=ang(phi(x) [H_b,phi(y)]) , quad quad E(x,y)=ang([H_b,phi(x) phi(y)])=i e(x,y) . $
$H_b$ does not commute with the state, so $E$ is not zero. But a commutator is a number, so $E$ is symmetric, and one finds
#eqn("eq:e", $ e(x,y)=-1/pi sum_l (2l+1)/(4pi r r') P_l (cos gamma) integral_0^infinity dif k thin n(k) cos(k t) thin "Im"[overline(R_l (k)) thin psi^inn_(k l) (r) thin psi^inn_(k l) (r')] . $)
This is a smooth function that solves the free wave equation in both points. Let $q=ang(phi^2)$ be the renormalized square. Wick's theorem gives at first order
#eqn("eq:first", $ L_1=lambda/4 integral q(x) thin e(x,x) thin dif^3 x , $)
which is the formula of @one written differently, and at second order three terms:
#block(inset: (left: 0.2in))[#set par(first-line-indent: 0pt)
- $A$, _repeated potential._ The second order of the transmission through the static potential $lambda q\/2$.
- $B$, _bubble._ The change of $q$ by the interaction itself:
  #eqn("eq:B", $ L_B=lambda^2/4 integral.double dif^3 x thin dif^3 y thin e(x,x) thin q(y) integral_0^infinity "Im" W(x,y;t)^2 dif t . $)
- $S$, _sunset._ Splitting into three quanta, the reverse process, and the corresponding shift of the waves:
  #eqn("eq:S", $ L_S=lambda^2/3 "Re" integral.double dif^3 x thin dif^3 y integral_(-infinity)^0 W(x,y;t)^3 thin C(x,y;t) thin dif t . $)
]
For @eq:S one writes $cal(S)=exp(-i V-i K+dots.c)$, where $V$ is the interaction and $K$ comes from the time order. The terms $-1/2 [V,[V,H_b]]$ and $i[K,H_b]$ combine, after an exchange of $x$ and $y$ in a half of the first one, to an integral over the past of the later point $y$ only.

*Far away.* Quanta that split along a light ray far from the hole do not change the energy that arrives. In @eq:S this is visible point by point: one may subtract $h(x,y) W^3 dot i partial_t W$ with any symmetric function $h$ without changing the sum over both orders of $x$ and $y$, because the integral is $i W^4\/4$ at the end point, and this is imaginary. For $h=1$ at large radii what is left decreases faster. The number of quanta per mode, in contrast, grows like a logarithm of the radius @every.

= Short distances <sec:short>

*Contour.* All functions are analytic in the strip $-4pi<"Im" t<0$. Move the line $"Re" t<0$ to $"Im" t=-tau_1$, for example $tau_1=2pi$, half a period of the thermal state. On the shifted line everything is smooth. What remains is a vertical piece:
#eqn("eq:vert", $ L_S=lambda^2/3 "Re" integral.double integral_(-infinity)^0 [W^3 C](t-i tau_1) dif t-lambda^2/6 integral.double integral_0^(tau_1) "Re"[W^3 e](-i tau) dif tau , $)
and similarly for $B$. Only $e$ occurs in the second term, and not $C$. This is important, because $C$ is not smooth at coincident points: it distinguishes directions that escape from directions that fall into the hole.

*The strongest singularity.* Write $W=G-J$, where $G$ belongs to the thermal equilibrium and $J$ is the smooth contribution of incoming thermal waves. On the vertical piece $G$ is the Green function of the Euclidean black hole, and $G tilde 1\/(4pi^2 s^2)$ at the distance $s$. So $G^3 tilde s^(-6)$ has to be renormalized. This can be done without an expansion of the geometry.

#lemma("lem:box", title: "removal of the strongest singularity")[
  Let $square G=-delta$ on a Ricci-flat Euclidean space of dimension four, and $q_G$ the renormalized value of $G$ at coincident points. Define $G^3$ by a cut at the geodesic distance $epsilon$, without the term $epsilon^(-2)$. Then up to multiples of $square delta$
  #eqn("eq:box", $ G^3=1/(32pi^2) square (G^2)+[G^3-(|nabla G|^2)/(16pi^2)]_epsilon+q_G/(16pi^2) thin delta . $)
  The bracket is only as singular as $3q_G\/(16pi^4 s^4)$.
]
#proof[
  Outside coincident points $square(G^2)=2|nabla G|^2$. Let $m=1\/(4pi^2 s^2)$. In a Ricci-flat space $G=m+w$ with $w->q_G$, up to relative corrections of order $s^4$. Since $|nabla s^2|^2=4s^2$, we have $|nabla m|^2=16pi^2 m^3$, so the terms $m^3$ cancel in the bracket. As distributions, $square(m w)$ contains $w square m$ and thus $-q_G delta$, in addition to the function that one obtains outside coincident points. This gives $-2q_G delta\/(32pi^2)$ in the first term of @eq:box, which the last term compensates. A term $square delta$ is not determined, and curvature terms are absent because the Ricci tensor vanishes.
]
Now multiply by $e$ and integrate. Since $square e=0$, the first term gives only a contribution from the end $tau=tau_1$, and a term $square delta$ gives nothing. So the sunset needs no renormalization of its own, and all that is left is the logarithm in the bracket. Together with $3G^2 J$ it is the renormalization of the coupling. A cut at the distance $epsilon$ corresponds to the $overline("MS")$ scheme with $epsilon=2mu^(-1) e^(-gamma_"E"-1\/2)$.

*The logarithm.* The coefficients of $log(1\/epsilon)$ in $B$ and $S$ are $-lambda^2\/(64pi^2)$ and $-2lambda^2\/(64pi^2)$ times $integral q e$. By @eq:first the sum is $3a_1 lambda^2 L_0\/(16pi^2)$, exactly what the running of the coupling, $mu thin dif lambda\/dif mu=3lambda^2\/(16pi^2)$, requires.

= Numbers and tests <sec:num>

The waves are calculated for degrees up to 80, near the horizon also up to 110, and $G$ from Euclidean mode sums with degrees up to 900. Positions are given by $x=r+log(r-1)$. The programs are in the folder of this paper.

#figure(kind: table, placement: none, caption: [Contributions to $a_2$ at $2M mu=1$ in units of $10^(-6)$, for two contours. The single parts of $S$ depend on the contour, their sum does not.])[
  #set text(9.2pt)
  #table(columns: (3fr, 1fr, 1fr), align: (left, right, right), stroke: none, inset: (x: 5pt, y: 3.6pt),
    table.hline(stroke: 0.8pt), table.header([Part], [$tau_1=0.50 beta$], [$tau_1=0.35 beta$]), table.hline(stroke: 0.4pt),
    [$S$: shifted line], [$-2.62$], [$12.59$],
    [#h(1em) bracket in @eq:box and terms with $J$], [$33.62$], [$30.00$],
    [#h(1em) end of the vertical piece], [$-14.34$], [$-26.00$],
    [#h(1em) contact term $q_G delta$], [$12.36$], [$12.36$],
    [$S$ together], [$29.03$], [$28.95$],
    [$B$ together], [$17.33$], [$17.33$],
    [$A$], [$1.20$], [$1.20$],
    table.hline(stroke: 0.4pt), [$a_2$], [$47.56$], [$47.49$], table.hline(stroke: 0.8pt))
] <tab:parts>

#figure(kind: table, placement: none, caption: [Tests.])[
  #set text(9.2pt)
  #set par(justify: false)
  #table(columns: (2.3fr, 2.5fr), align: left, stroke: none, inset: (x: 5pt, y: 3.6pt),
    table.hline(stroke: 0.8pt), table.header([Test], [Outcome]), table.hline(stroke: 0.4pt),
    [$L_0$ and $a_1$ from @eq:first against @one], [$L_0$: 7 digits. $a_1$: $1.36394$ and $1.36396(times 10^(-3))$],
    [$A$, degree 0, against a direct solution of the wave equation with $lambda=plus.minus 20$], [$1.1676$ and $1.1678 (times 10^(-6))$],
    [Shifted lines at $0.50 beta$ and $0.35 beta$ against the vertical piece between them, for each pair of points with $|x-x'|>=1$], [Largest deviation $3 times 10^(-4)$ of the largest entry; integrated $-9.4333$ and $-9.4323$ $(times 10^(-6))$],
    [Coefficient of the logarithm in the numerical integrand of $S$ and $B$, divided by the expected one, $-2<=x<=6$], [$S$: 0.98 to 1.01. $B$: 1.000],
    [@eq:box with $W$ in place of $G$, whose contact term is about 4 times smaller. The other parts must compensate the difference at each $x$], [At $x=0,4,8$ within $0.4%$, at $x=12,16,20$, where the contribution is small, within $5%$. Integrated $8.86$ and $8.84$ $(times 10^(-6))$],
    [Exact tail at the horizon against a grid down to $x=-45$, and twice as many frequencies on the shifted line], [Change of $a_2$ by $0.03$ and less than $0.01$ $(times 10^(-6))$],
    [@eq:box and the relation between $epsilon$, the grid and $overline("MS")$ in flat space], [Agree with the exact values],
    table.hline(stroke: 0.8pt))
]

The contact term was missing at first. The fifth test was made because of its size, and it fails clearly without it. No test compares the complete value of $a_2$ with an independent calculation.

= The mass law <sec:mass>

#prop("prop:mass", title: "dependence on the mass")[
  At every order there is one function $f$, a formal power series, with $M^2 L=f(lambda(1\/2M))$. Its logarithms of $M mu$ are determined by the $beta$ function.
]
#proof[
  $L$ is a function of $M$, $mu$ and $lambda(mu)$, and $M^2 L$ has no dimension. So $M^2 L=F(M mu,lambda(mu))$. A change of $mu$ is a change of the renormalization. By the uniqueness theorem for time-ordered products @hw it can be compensated by local terms: a change of $lambda$, a factor for the field, and terms $R phi^2$, $m^2 phi^2$ and multiples of the unit operator. The Ricci scalar vanishes, and a mass is not generated since no other scale is present. A multiple of the unit operator does not change the state. The factor of the field drops out, since $L$ is the flux of the conserved stress tensor, whose normalization is fixed by the energy. A total derivative in the stress tensor does not contribute to a stationary flux at infinity. So $F(M mu,lambda(mu))$ does not depend on $mu$. Choose $mu=1\/(2M)$.
]
With $f=f_0 (1-a_1 lambda+a_2 lambda^2+dots.c)$ this gives @eq:main and @eq:index. The coupling decreases with the distance. So a larger hole radiates a little more like a free one, and $M^2 L$ grows with $M$. For $lambda>0$ the emission is reduced. If the coupling hardly changes during the evaporation, the lifetime is longer by the factor $1+a_1 lambda$.

= Several fields <sec:N>

Take $N$ fields with the interaction $lambda (phi dot phi)^2\/4!$. Every closed loop of a single line gives a factor $(N+2)\/3$, and the sunset as a whole gives the same factor once. So for each field
$ a_1 (N)=(N+2)/3 thin a_1 , quad quad a_2 (N)=((N+2)/3)^2 (A+B)+(N+2)/3 thin S . $
The logarithm becomes $a_1 (N) (N+8)/9 dot 3\/(16pi^2)$, which agrees with the known $beta$ function for $N$ fields. This is another test of the relative factor of $B$ and $S$. For $N=4$ we find $a_1=2.728 times 10^(-3)$ and $a_2=1.32 times 10^(-4)$.

*An illustration.* The Higgs field has $N=4$ and $lambda=6lambda_H$ in the normalization $lambda_H |H|^4$, with $lambda_H approx 0.13$ at the weak scale. For a hole with a temperature well above this scale the self-interaction alone would reduce the emission of these four fields by about $0.2%$. The gauge and top quark couplings are larger and are not included, so this is not a prediction.

*Large $N$.* Let $N->infinity$ with $lambda N$ fixed. Then only $A$, $B$ and their iterations are left. Each field is a free field in the static potential $U$ which it creates itself, $U=lambda N\/6 dot q[U]$. If this equation has a stationary solution, the mean number of quanta is exactly the Planck factor at the temperature $T_H$ times the transmission probability of the new potential, for every value of $lambda N$ for which the solution exists. The sunset, and with it the deviation from Kirchhoff's law found in @every, is suppressed by $1\/N$. We have not shown that a solution exists. The first two orders are the terms given above.

= Positivity at every order <sec:pos>

A formal power series $b=sum b_n lambda^n$ with real coefficients is called positive if $b=overline(c) c$ for a formal power series $c$ @fr. A functional $omega$ on an algebra of formal power series is a state if $omega(1)=1$ and $omega(B^* B)$ is always positive. For finite times the interacting state is positive. But positivity does not pass to limits by itself: $(T^(-1)-lambda T\/2+c_T lambda^2+dots.c)^2$ is positive for every $T$. With suitable $c_T$ and further terms all its coefficients converge, and the limit is $-lambda$.

Let $cal(A)$ be the algebra of the interacting fields in a bounded region outside the hole. More precisely, it contains all formal power series $B=sum B_n lambda^n$ of elements of the free algebra for which $lambda^m B$ is, for some $m$, a finite combination of products of smeared interacting fields. Let $omega_U$ be the limit of the interacting state at late times, order by order @every.

#theorem("thm:pos", title: "positivity of the late state")[
  $omega_U$ is a state on $cal(A)$ in the sense of formal power series. If $B!=0$, then $omega_U (B^* B)=lambda^(2k) (b_0+b_1 lambda+dots.c)$ with $b_0>0$, where $k$ is the order of the first coefficient $B_k!=0$.
]
#proof[
  _Reduction to the lowest order._ For finite times $omega_T (B^* B)$ begins at the order $2k$ with the coefficient $omega_T^0 (B_k^* B_k)$ of the free state. The limit exists for $lambda^(2m) B^* B$ and therefore also for $B^* B$. All coefficients below $2k$ vanish, and the coefficient $2k$ converges to $omega_U^0 (B_k^* B_k)$, the value in the free Unruh state. The interaction at early times does not matter here: it changes $B$ by a transformation with a unitary $1+O(lambda)$, which leaves the first coefficient $B_k$ unchanged. So $B_k$ belongs to the free algebra of a bounded region.

  _The free Unruh state is strictly positive._ Expand $B_k$ in normal-ordered products of the Unruh state with the kernels $beta_j$, which have compact support. Then $omega_U^0 (B_k^* B_k)=sum_j j! thin norm(kappa^(times.o j) beta_j)^2$. Here $kappa$ maps a function $f$ to its one-particle vector: the solution generated by $f$ is restricted to the past horizon, with positive weights for all frequencies, and to past null infinity, where only positive frequencies count. Let $kappa f=0$. Then the solution vanishes on the past horizon, and on past null infinity it contains only negative frequencies. So there it is the boundary value of an analytic function. It is also zero for all late advanced times, because $f$ has compact support. Hence it vanishes identically, and $f$ generates the solution zero. Apply this to one argument of $beta_j$ after the other. If the sum is zero, then all $beta_j$ vanish modulo the wave equation, and $B_k=0$.

  _Conclusion._ $b_0>0$. A formal power series with real coefficients that begins with $b_0>0$ has a real square root. So $omega_U (B^* B)=(lambda^k sqrt(b_0+b_1 lambda+dots.c))^2$. The coefficients are real since $omega_U$ is a limit of hermitian functionals.
]

So the late state has a Hilbert space representation over the formal power series, and the inequality of Cauchy and Schwarz holds at every order. The proof uses about the interaction only that the limit exists. It says nothing about a fixed number $lambda>0$, for which the series need not converge. The proof here is for local detectors at a finite distance. For detectors near null infinity the corresponding statement is Theorem 4 (iii) in @every.

= What is not shown <sec:open>

- $a_2$ has no rigorous error bound, and no second program has confirmed the complete value.
- That the graphs in @sec:graphs give the late flux of the interacting state is taken from @every. That paper has not been reviewed.
- $a_2$ refers to the $overline("MS")$ scheme. With another definition of the coupling at the same scale it changes by a multiple of $a_1$. The coefficient of the logarithm does not change.
- The large-$N$ equation was not solved.

#v(0.5em)
#show bibliography: set text(8.6pt)
#show bibliography: set par(first-line-indent: 0pt, leading: 0.46em, spacing: 0.5em)
#bibliography("refs.yml", title: "References", style: "springer-mathphys")
