#set document(title: "Hawking radiation of an interacting field at late times and near null infinity, at every order in the coupling")
#let ink = rgb("#191919")
#let soft = rgb("#5c5c5c")
#let faint = rgb("#c9ced6")
#let blue = rgb("#257de0")
#let deep = rgb("#1c4f8f")
#let orange = rgb("#f47230")
#let aqua = rgb("#00a383")
#set page(paper: "us-letter", margin: (x: 1.18in, top: 1.0in, bottom: 0.9in),
  header: context if counter(page).get().first() > 1 [
    #set text(8.5pt, fill: soft)
    #smallcaps[Late times at every order] #h(1fr) #counter(page).display()])
#set text(font: "New Computer Modern", size: 10.5pt, fill: ink, lang: "en")
#show math.equation: set text(font: "New Computer Modern Math")
#set par(justify: true, leading: 0.64em, spacing: 0.64em, first-line-indent: 1.4em)
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => block(above: 2.1em, below: 1.0em, text(13.5pt, weight: "bold", {
  if it.numbering != none [#text(fill: deep)[#if it.supplement == [Appendix] [Appendix ]#counter(heading).display(it.numbering)]#h(0.7em)]
  it.body }))
#show heading.where(level: 2): it => block(above: 1.5em, below: 0.75em, text(11pt, weight: "bold", {
  if it.numbering != none [#text(fill: deep)[#counter(heading).display(it.numbering)]#h(0.6em)]
  it.body }))
#show link: set text(fill: deep)
#show ref: set text(fill: deep)
#show ref: it => {
  let e = it.element
  if e != none and e.func() == math.equation { link(e.location(), [(#counter(math.equation).at(e.location()).first())]) } else { it }
}
#set math.equation(supplement: none)
#show math.equation.where(block: true): set block(above: 0.98em, below: 0.98em)
#set enum(numbering: "(i)", indent: 0.4em, spacing: 0.62em)
#set list(indent: 0.4em, spacing: 0.62em, marker: text(fill: deep)[•])
#show list: it => block(above: 0.85em, below: 0.95em, width: 100%, it)
#show enum: it => block(above: 0.85em, below: 0.95em, width: 100%, it)
#set footnote.entry(separator: line(length: 25%, stroke: 0.4pt))

// numbered equation with a label
#let eqn(lab, e) = [#math.equation(block: true, numbering: "(1)", e.body)#label(lab)]
// theorem-like environments, one global count, with a line at the left side
#let env(kind, lab, title: none, body) = [#figure(kind: "thm", supplement: kind, numbering: "1", caption: none,
  { if title != none [ (#title)]; [. ]; emph(body) })#label(lab)]
#show figure.where(kind: "thm"): it => block(width: 100%, breakable: false, above: 1.25em, below: 1.15em,
  stroke: (left: if it.supplement == [Theorem] { 2pt + blue } else { 1.2pt + faint }), inset: (left: 10pt, top: 1.5pt, bottom: 2.5pt),
  align(left)[#set par(first-line-indent: 0pt)
    *#it.supplement #context counter(figure.where(kind: "thm")).display("1")*#it.body])
#let theorem = env.with("Theorem")
#let lemma = env.with("Lemma")
#let prop = env.with("Proposition")
#let proof(of: none, body) = block(width: 100%, above: 0.9em, below: 1.15em)[
  _Proof#if of != none [ of #of]._ #body #h(0.5em) #h(1fr) $square$]
// the list of facts about the free field
#let facts(body) = block(width: 100%, above: 1.15em, below: 1.1em, inset: (left: 1.2em))[#set par(first-line-indent: 0pt, spacing: 1.0em)
  #body]
// a statement without a number, a definition, a list of facts
#let framed(body) = block(width: 100%, breakable: false, above: 1.15em, below: 1.1em, stroke: (left: 1.2pt + faint), inset: (left: 10pt, top: 1.5pt, bottom: 2.5pt))[#set par(first-line-indent: 0pt)
  #body]
#show figure.where(kind: image): set figure.caption(separator: [. ])
#show figure.where(kind: table): set figure.caption(separator: [. ], position: top)
#show figure.caption: it => block(width: 94%, align(left, text(9pt, [*#it.supplement #context it.counter.display(it.numbering)#it.separator*#it.body])))
#show figure.where(kind: image): set par(justify: true)
#show figure: set block(above: 1.4em, below: 1.4em)
#set place(clearance: 1.9em)

#let scr = $cal(I)$
#let ang(x) = $chevron.l #x chevron.r$
#let jb(x) = $chevron.l #x chevron.r$
#let Tr = $cal(T)$
#let Rf = $cal(R)$
#let dvol = $upright("dvol")$
#let wick(x) = $class("normal", :) #x class("normal", :)$
#let up = "up"
#let inn = "in"
#let vac = "vac"
#let ls = $class("relation", lt.tilde)$
#let vartheta = $theta.alt$
#let varrho = $rho.alt$
#let varsigma = $sigma.alt$
#let cone = $cal(C)$

#let mk = "M"
#let late = $pi.alt$
#let Alg = $frak(A)$
#let sf = $underline(Lambda)$
#let hf = $1\/2$
#let zo = $z_+$
#let zi = $z_-$
#let Fn = $cal(F)$
#let diag = math.op("diag")
#let trace = math.op("Tr")
#let determ = math.op("det")

// small drawing tools
#let vtx(x, y, name, dx: 0pt, dy: 0pt, col: ink) = {
  place(dx: x - 2.4pt, dy: y - 2.4pt, circle(radius: 2.4pt, fill: col))
  place(dx: x + dx, dy: y + dy, text(9pt, name))
}
#let seg(x1, y1, x2, y2, col: ink, w: 1pt) = place(line(start: (x1, y1), end: (x2, y2), stroke: w + col))
#let det(x, y) = place(dx: x - 3.5pt, dy: y - 3.5pt, rect(width: 7pt, height: 7pt, fill: white, stroke: 0.9pt + orange))
#let arc(x1, y1, x2, y2, h, col: ink, w: 1pt, dash: none) = place(curve(stroke: (paint: col, thickness: w, dash: dash), curve.move((x1, y1)),
  curve.cubic((x1 + (x2 - x1)*0.3, y1 + (y2 - y1)*0.3 + h), (x1 + (x2 - x1)*0.7, y1 + (y2 - y1)*0.7 + h), (x2, y2))))
#let ring(x, y, rad, st) = place(dx: x - rad, dy: y - rad, circle(radius: rad, stroke: st))
#let note(x, y, body, s: 9pt) = place(dx: x, dy: y, text(s, body))

#align(center)[
  #v(0.12in)
  #text(17.5pt, weight: "bold")[Hawking radiation of an interacting field\ at late times and near null infinity,\ at every order in the coupling]
  #v(0.75em)
  #text(11.5pt)[Noah Gibson]
  #v(0.15em)
  #text(9.5pt, fill: soft)[Working draft, 30 December 2026#footnote[*This is a claimed proof.* It was prepared with the help of an AI system, which also checked it. No independent expert has checked it, and none has checked the two papers @one @two from which it takes the facts about the free field. @sec:scope names the steps that should be checked first.]]
]
#v(0.8em)
#block(inset: (x: 0.42in))[
  #set text(9.7pt)
  #set par(first-line-indent: 0pt, leading: 0.6em)
  *Abstract.* A massless scalar field with the interaction $lambda phi^4\/4!$ lives on the spacetime of a spherical star that collapses to a black hole. We argue that at every order in $lambda$ the state seen by detectors at late times converges to a stationary state that does not remember the star, the interacting Unruh state. This holds at any fixed distance from the hole. It also holds at a large radius $X$, up to powers of $log X$. For large $X$ the whole dependence on $X$ is explicit and comes from the vacuum of flat space. The observables near null infinity form the algebra of the free field at every order, and the interaction appears only in their state, which is positive in the sense of formal power series. The late energy flux is the same at every radius. We also ask whether the late radiation is thermal. It is, in the following sense: at every order the late state is the limit of equilibrium states at exactly the Hawking temperature, under the condition that nothing comes in from infinity. Together these statements would answer problem G2 of the Open Quantum Problems collection, order by order, for the massless field and a collapse that starts from a static star. They say nothing about the sum of the series. This is a claimed proof: no independent expert has checked it.
]
#v(0.7em)
#block[
  #set text(9.3pt)
  #set par(first-line-indent: 0pt, leading: 0.5em)
  #line(length: 100%, stroke: 0.5pt + faint)
  #v(-0.3em)
  #show outline.entry: it => block(above: 0.52em, link(it.element.location(), {
    set text(fill: ink)
    box(width: 1.7em, text(fill: deep, if it.element.numbering != none { numbering(it.element.numbering, ..counter(heading).at(it.element.location())) }))
    it.body(); box(width: 1fr, repeat(justify: true, text(fill: faint)[~.])); [ ]; it.page() }))
  #block(height: 123pt, columns(2, gutter: 2.2em, outline(title: none, depth: 1)))
  #v(-0.2em)
  #line(length: 100%, stroke: 0.5pt + faint)
]

= Introduction <sec:intro>

*The question.* A star that collapses to a black hole leaves behind radiation with the Hawking temperature @hawking. For a free field Fredenhagen and Haag @fh showed why. Whatever the state was before the collapse, detectors at late times see the same state, the Unruh state. Gralla, Mizuno and Salamat @gms recently adapted their argument to the full state outside the hole. Problem G2 of the Open Quantum Problems collection @g2 asks whether this remains true if the field interacts with itself. We take the simplest interaction, $lambda phi^4\/4!$, and expand in $lambda$. Does the state that is seen near future null infinity converge at late times to a stationary state, order by order, which is the Unruh state at the order zero?

*What was known.* The first order was treated in @one and the second one in @two. At second order something new happens. A massless quantum can split into three nearly parallel ones on its way out, and the probability for this grows like $log X$ with the distance $X$. So a detector that counts quanta in a given mode has no limit at null infinity. One has to put the detectors at a finite radius, or divide by the factor that grows. We do both.

*The answer.* We argue that the following is true at every order in $lambda$. The precise statements are in @sec:result.
- _At a finite distance_ (@thm:fin). If the detectors wait for the time $T$, their expectation values converge to those of the interacting Unruh state, with an error $O(T^(-c))$.
- _At a large radius $X$_ (@thm:conv). The same is true, uniformly in $X$ up to powers of $log X$.
- _At null infinity_ (@thm:lim). All dependence on $X$ is one factor $Z_X$ for each detector. It is determined by the vacuum of flat space and knows nothing about the hole. Without this factor the limit $X->infinity$ exists, and it becomes stationary at late times.
- _The algebra_ (@thm:alg). Near null infinity the observables form the algebra of the free field at every order. The interaction is only in the state. This state is positive in the sense of formal power series, and its dependence on $X$ is explicit.
- _Energy_ (@thm:flux). The late energy flux is finite and the same at every radius. It needs no factor.
- _Temperature_ (@thm:db, @thm:all). The late state is the limit of equilibrium states at exactly the Hawking temperature, under the condition that nothing comes in from infinity. This part is newer than the others, and none of them depends on it.

*Why this is not obvious.* At the order $n$ one has to integrate over the positions of $n$ interaction points. The interaction acts everywhere outside the hole, so these points can be arbitrarily far away and arbitrarily early. Two things could go wrong.

_Light rays are long._ Two points on one outgoing ray are close to each other in the sense of singularities, however far apart they are. We divide the spacetime into cells that are stretched along the rays. Seen from inside such a cell the geometry is nearly flat, and all products of fields can be bounded at once. The result is that every graph is at most an integral of positive functions (@prop:graph).

_The interaction is only just renormalizable._ Count the powers of the radius in this integral. A group of points that is joined to the rest by four or more lines does no harm. A group that is joined by two lines, a self-energy, gives a factor that grows with the radius. In flat space this growth is not real, because there a self-energy only multiplies the propagator by a logarithm. Near a hole one has to show that the deviation from flat space is harmless.

#figure(kind: image, placement: auto, caption: [One line to spare. A group with two outer lines (gray), here with two and with three points, has exactly one line more than two spanning trees need. The two trees (blue and green) control the integral over the positions. The remaining line (dashed) is the factor that grows with the radius. If any one line of the group is bounded, one can take it as the remaining one, and nothing grows.])[
  #grid(columns: (1fr, 1fr), align: center,
    box(width: 190pt, height: 76pt)[
      #seg(6pt, 36pt, 50pt, 36pt, col: soft) #seg(140pt, 36pt, 184pt, 36pt, col: soft)
      #arc(50pt, 36pt, 140pt, 36pt, -34pt, col: blue, w: 1.6pt) #arc(50pt, 36pt, 140pt, 36pt, 0pt, col: aqua, w: 1.6pt) #arc(50pt, 36pt, 140pt, 36pt, 34pt, col: orange, w: 1.6pt, dash: "dashed")
      #vtx(50pt, 36pt, $z$, dx: -11pt, dy: 4pt) #vtx(140pt, 36pt, $z'$, dx: 5pt, dy: 4pt)
    ],
    box(width: 190pt, height: 76pt)[
      #seg(6pt, 20pt, 45pt, 20pt, col: soft) #seg(145pt, 20pt, 184pt, 20pt, col: soft)
      #arc(45pt, 20pt, 95pt, 64pt, -9pt, col: blue, w: 1.6pt) #arc(45pt, 20pt, 95pt, 64pt, 9pt, col: aqua, w: 1.6pt)
      #arc(95pt, 64pt, 145pt, 20pt, -9pt, col: blue, w: 1.6pt) #arc(95pt, 64pt, 145pt, 20pt, 9pt, col: aqua, w: 1.6pt)
      #seg(45pt, 20pt, 145pt, 20pt) #place(line(start: (45pt, 20pt), end: (145pt, 20pt), stroke: 2pt + white)) #place(line(start: (45pt, 20pt), end: (145pt, 20pt), stroke: (paint: orange, thickness: 1.6pt, dash: "dashed")))
      #vtx(45pt, 20pt, $z$, dx: -11pt, dy: 4pt) #vtx(145pt, 20pt, $z'$, dx: 5pt, dy: 4pt) #vtx(95pt, 64pt, [])
    ])
] <fig:spare>

*The idea of the proof* is to use this in four steps.
+ A group with two outer lines has exactly one line more than two spanning trees need (@fig:spare, @lem:trees). If any one of its lines is _soft_, that is, bounded near the light cone, there is no growth.
+ The exact chain of self-energies is expanded around the chain of flat space (@prop:exp). The flat chain is known explicitly, by Lorentz invariance and scaling, so it never has to be estimated by its integrand. Every correction contains the difference of a true and a flat line, and this difference is soft.
+ So a line that contains any number of self-energies obeys the same bounds as an ordinary line, also if its ends are close to each other or to points inside the chain (@lem:near).
+ For far detectors the expansion can be arranged such that the detectors enter only through the two-point function $G$ of the flat vacuum (@prop:out). This gives the factor $Z_X$. Everything else happens before the detectors, so their order does not matter (@lem:order). This gives the algebra.

*How to read this paper.* @fig:map is a map of the proof. @sec:result contains the results and compares them with the question. @sec:used lists what is taken from the free field, and @tab:sym lists the symbols. @sec:line and @sec:graph turn a graph into an integral of positive functions, and @sec:ineq estimates this integral. The heart of the proof is the treatment of self-energies in @sec:flat to @sec:self. If you read only one statement there, read @prop:exp. The theorems are then proved in @sec:proof to @sec:other. @sec:thermal and @sec:all ask whether the radiation is thermal. @sec:scope says what is not shown and what should be checked first. Long proofs of technical lemmas are in @app:line to @app:near, and @app:tests contains numerical tests of the single steps.

#let nod(x, y, name, body, w: 76pt, fill: white, st: 0.8pt + soft) = place(dx: x, dy: y, rect(width: w, height: 33pt, radius: 3pt, inset: 3pt, fill: fill, stroke: st,
  align(center + horizon, { set text(8pt); set par(justify: false, leading: 0.42em, first-line-indent: 0pt); body; linebreak(); name })))
#let arr(..p) = { let q = p.pos(); place(curve(stroke: 0.9pt + ink, curve.move(q.first()), ..q.slice(1).map(z => curve.line(z))))
  let (a, b) = (q.at(-2), q.last()); let d = if a.at(0) == b.at(0) { if b.at(1) > a.at(1) { 90deg } else { -90deg } } else { if b.at(0) > a.at(0) { 0deg } else { 180deg } }
  place(dx: b.at(0) - 3.2pt - 2.4pt*calc.cos(d), dy: b.at(1) - 3pt - 2.4pt*calc.sin(d), rotate(d, polygon(fill: ink, (0pt, 0pt), (6.4pt, 3pt), (0pt, 6pt)))) }
#figure(kind: image, placement: auto, caption: [How the statements depend on each other. The first row turns graphs into integrals of positive functions. The second row treats self-energies by induction over the number of points. The inequalities are used everywhere in it. The thermal part (@sec:thermal and @sec:all) is not shown. It uses the other results, but they do not use it.])[
  #let X(i) = i*90pt
  #box(width: 442pt, height: 172pt)[
    #place(dx: X(2) - 6pt, dy: 53pt, rect(width: 268pt, height: 59pt, radius: 4pt, fill: rgb("#eef4fc"), stroke: none))
    #nod(X(0), 0pt, [@lem:line])[one line] #nod(X(1), 0pt, [@lem:fam, @lem:earlyn])[products] #nod(X(2), 0pt, [@prop:graph])[bound for a graph]
    #nod(X(0), 59pt, [@prop:flat])[flat chain] #nod(X(1), 59pt, [@prop:exp])[exact expansion] #nod(X(2), 59pt, [@lem:chain2])[dressed lines] #nod(X(3), 59pt, [@lem:near])[clusters with dressed lines] #nod(X(4), 59pt, [@prop:tame])[corrections]
    #nod(X(0), 136pt, [@lem:comp, @lem:trees])[inequalities]
    #nod(X(2), 136pt, [@thm:fin], st: 1.2pt + blue)[finite distance] #nod(X(3), 136pt, [@prop:out])[far detectors] #nod(X(4), 136pt, [@thm:conv[Theorems]–@thm:alg[]], st: 1.2pt + blue)[null infinity]
    #arr((76pt, 16.5pt), (90pt, 16.5pt)) #arr((166pt, 16.5pt), (180pt, 16.5pt)) #arr((218pt, 33pt), (218pt, 53pt))
    #arr((76pt, 75.5pt), (90pt, 75.5pt)) #arr((166pt, 75.5pt), (180pt, 75.5pt)) #arr((256pt, 75.5pt), (270pt, 75.5pt)) #arr((346pt, 75.5pt), (360pt, 75.5pt))
    #arr((398pt, 92pt), (398pt, 102pt), (218pt, 102pt), (218pt, 92pt)) #note(292pt, 103.2pt, [induction], s: 8pt)
    #arr((76pt, 152.5pt), (128pt, 152.5pt), (128pt, 106pt), (174pt, 106pt)) #arr((232pt, 112pt), (232pt, 136pt)) #arr((412pt, 112pt), (412pt, 136pt)) #arr((346pt, 152.5pt), (360pt, 152.5pt))
  ]
] <fig:map>

*What is taken from elsewhere.* From @one and @two we use facts about the free field alone: the decay of waves, the late state, and the singular form of the vacuum. From the literature we use the axioms and the existence of time-ordered products @hw1 @hw2, the theorem of Nash-Williams on spanning trees @nash, the existence of the massless theory in flat space @duch, and, for the energy flux, the conserved stress tensor of @hwt. For the thermal character we also use the parametric form of renormalization @bz. Everything else that is needed about graphs is proved here.

= Setting and results <sec:result>

== The spacetime and the field

*The spacetime.* Units are $ℏ=c=k_B=2M=1$. Outside the star
$ dif s^2=-F dif t^2+F^(-1) dif r^2+r^2 dif Omega^2 , quad F=1-1/r , quad x=r+log(r-1) , quad u=t-x , quad v=t+x . $
For $t<0$ the star is static, and then it collapses with spherical symmetry (@fig:collapse). Near the horizon $t$ is replaced by a regular time $tilde(t)$.

*The free field.* The free state $omega$ is quasi-free, and before the collapse it is the ground state of the static star. A hat multiplies by radii: $hat(phi)=r phi$, and $hat(W)(y,y')=r r' omega(phi(y) phi(y'))$. We use the measure
$ dif mu=r^(-2) dif t dif r dif Omega , quad quad phi^4 dvol=hat(phi)^4 dif mu , quad quad integral_1^infinity r^(-2) dif r=1 . $

#figure(kind: image, placement: auto, caption: [The collapse. The gray region is the star, the zigzag line the singularity, and the blue line the horizon. The squares are two detectors that wait for the time $T$, one at a fixed distance (dashed line) and one at the large radius $X$. For $T->infinity$ both move to the upper corner. An interaction point can lie anywhere in the past of a detector (light orange), also very far away or very early.])[
  #box(width: 214pt, height: 184pt, place(dy: -42pt, box(width: 214pt, height: 226pt)[
    #let L = 44pt
    #place(polygon(fill: rgb("#fdeadf"), stroke: none, (L + 74pt, 88pt), (L + 104pt, 118pt), (L, 222pt), (L, 162pt)))
    #place(curve(fill: rgb("#dcdcdc"), stroke: 0.9pt + soft, curve.move((L, 222pt)), curve.cubic((L + 26pt, 190pt), (L + 36pt, 150pt), (L + 24pt, 104pt)), curve.cubic((L + 20pt, 88pt), (L + 12pt, 74pt), (L, 62pt)), curve.line((L, 222pt))))
    #seg(L, 222pt, L, 62pt, w: 0.8pt)
    #seg(L, 222pt, L + 108pt, 114pt, w: 0.8pt) #seg(L + 108pt, 114pt, L + 56pt, 62pt, w: 0.8pt)
    #seg(L, 118pt, L + 56pt, 62pt, col: blue, w: 1.5pt)
    #place(curve(stroke: 1pt + ink, curve.move((L, 62pt)), ..range(1, 15).map(i => curve.line((L + i*4pt, 62pt + if calc.odd(i) { -2.6pt } else { if i == 14 { 0pt } else { 2.6pt } })))))
    #place(line(start: (L + 74pt, 88pt), end: (L + 104pt, 118pt), stroke: (paint: orange, thickness: 0.7pt, dash: "dotted")))
    #place(line(start: (L + 74pt, 88pt), end: (L, 162pt), stroke: (paint: orange, thickness: 0.7pt, dash: "dotted")))
    #place(curve(stroke: (paint: soft, thickness: 0.6pt, dash: "dashed"), curve.move((L + 56pt, 62pt)), curve.cubic((L + 50pt, 100pt), (L + 38pt, 160pt), (L, 222pt))))
    #det(L + 53pt, 82pt) #det(L + 74pt, 88pt)
    #note(L + 58pt, 50pt)[$T->infinity$] #note(L + 91pt, 82pt)[$scr^+$] #note(L + 62pt, 168pt)[$scr^-$] #note(L + 113pt, 109pt)[$i^0$] #note(L + 3pt, 172pt)[star] #note(L - 37pt, 113pt)[horizon] #note(L + 4pt, 46pt)[singularity]
  ]))
] <fig:collapse>

*The interacting field.* The interaction is $V=integral g thin phi^4\/4! dvol$. The function $g$ is one, except that the interaction is switched on slowly at a time $-L$ long before the collapse, on the scale $L$ in time. There is no cutoff in space. We always take $L->infinity$ first. Time-ordered products $upright(T)$ are locally covariant in the sense of Hollands and Wald @hw1 @hw2 (@sec:used). With $S=upright(T) exp(-i lambda V)$ the interacting field is $phi_"int" (h)=S^(-1) upright(T)(S phi(h))$, a formal power series in $lambda$ by Bogoliubov's formula.

*The Unruh state.* The index $U$ stands for the Unruh state $omega_U$ of the eternal hole @dmp. With an interaction it stands for the same expressions, computed with $omega_U$ and with an interaction that acts at all times and everywhere outside the hole. @sec:proof says precisely what this means and shows that these expressions exist.

== Detectors at a finite distance

Let $h_1,...,h_k$ be test functions with compact support outside the hole and the star. They are moved by the time $T$. Let $A$ be the product of the interacting fields smeared with them, and $omega_T^((n))(A)$ the coefficient of $lambda^n$ in its expectation value.

#theorem("thm:fin", title: "every order at a finite distance")[
  For every $n$ the limit $L->infinity$ exists, and there are $C$ and $c>0$ such that for all $T>=1$
  $ |omega_T^((n))(A)|<=C , quad quad |omega_T^((n))(A)-omega_U^((n))(A)|<=C T^(-c) . $
  $omega_U^((n))(A)$ is the same expression in the Unruh state, see @sec:proof. It is invariant under translations in time and does not depend on the star or the collapse.
]

@prop:wick extends this to Wick polynomials, for example the stress tensor, and @prop:other to every choice of time-ordered products that satisfies the axioms.

== Detectors near null infinity

Let $f$ be a smooth real function of $u$ and $Omega$ with compact support, and $rho$ a smooth function with support in $[1,2]$ and $integral rho=1$. The detector at the radius $X$ and the time $T$ is
#eqn("eq:N", $ N_X (f)=integral f(u-T,Omega) thin rho(r/X) thin partial_u hat(phi)(u,r,Omega) thin dif u thin dif r/X dif Omega , $)
where $partial_u$ is taken at fixed $r$ and $phi$ is the interacting field. This is a local observable. In the free theory $N_X (f)->N(f)=integral f(u-T,Omega) partial_u Phi dif u dif Omega$ for $X->infinity$, with $Phi=lim r phi$ at null infinity. Let $omega_(T,X)^((n)) (f_1,...,f_k)$ be the coefficient of $lambda^n$ in the expectation value of the product $N_X (f_1) dots.c N_X (f_k)$.

#theorem("thm:conv", title: "convergence near null infinity")[
  For every $n$ the limit $L->infinity$ exists, and there are $C$, $p$ and $c>0$ such that for all $T>=1$ and $X>=X_0$
  $ |omega_(T,X)^((n))|<=C(1+log X)^p , quad quad |omega_(T,X)^((n))-omega_(U,X)^((n))|<=C(1+log X)^p T^(-c) . $
  The value $omega_(U,X)^((n))$ is invariant under a common shift of the detectors in time and does not depend on the star or the collapse. For $n=0$ it is the free Unruh state.
]

So at every order the late state is stationary, at every radius, and up to logarithms the convergence is not slower for detectors that are farther away. The second result describes the limit $X->infinity$ itself.

*The vacuum factor.* Let $G$ be the two-point function of the interacting field in the vacuum of flat space, multiplied by $r r'$. By @prop:flat it has the form
#eqn("eq:G", $ G=(r r')/(4pi^2 s) P(log s) , quad quad P=1+sum_(n>=2) lambda^n P_n , $)
where $P_n$ are polynomials and $s$ is the square of the distance. There is a unique series $Z(ell)=1+sum_(n>=2) lambda^n Z_n (ell)$ with polynomials $Z_n$ such that
#eqn("eq:Z", $ integral_0^infinity e^(-k sigma) Z(ell-log k) dif k=1/sigma P(ell+log sigma) quad quad (sigma>0) . $)
Indeed $integral_0^infinity e^(-k sigma) (ell-log k)^i dif k$ is $sigma^(-1)$ times $(ell+log sigma)^i$ plus lower powers. Put
#eqn("eq:ZX", $ Z_X=integral rho(a) thin Z(log(2 a X)-log(-partial_u)) thin dif a . $)
It is the transpose of the retarded operator
#eqn("eq:logd", $ (log partial_u Phi)(u)=-gamma_"E" Phi(u)-integral_0^infinity [Phi(u-a)-theta(1-a) Phi(u)] (dif a)/a , $)
which multiplies $e^(-i k u)$ by $log(-i k+0)=log|k|-(i pi\/2) "sgn" k$ and uses only the past of $u$. The function $log(-partial_u) f$ is smooth. It vanishes to the future of the support of $f$ and falls off like $1\/|u|$ in the past.

*The excess.* Let $cal(E)_(T,X) (f_1,...,f_k)$ be the connected part of the expectation value of $N_X (f_1) dots.c N_X (f_k)$. For $k=2$ we subtract the same quantity for the interacting vacuum of flat space, which does not depend on $T$. It describes the fluctuations that a detector sees without any black hole. All expectation values are sums of products of $cal(E)_(T,X)$ and of this vacuum part.

#theorem("thm:lim", title: "the limit of large radius")[
  For every $k$ there is a formal power series $cal(E)_T$ of multilinear functionals of $f_1,...,f_k$, which can also be applied to the functions $log^i (-partial_u) f$, with the following properties at every order in $lambda$.
  + Uniformly in $T>=1$
    #eqn("eq:fact", $ cal(E)_(T,X) (f_1,...,f_k)=cal(E)_T (Z_X f_1,...,Z_X f_k)+O(X^(-c)) . $)
  + $|cal(E)_T-cal(E)_U|<=C T^(-c)$, where $cal(E)_U$ is invariant under a common shift in time and does not depend on the star or the collapse.
  + At the order zero $cal(E)_T (f_1,f_2)$ is the free two-point function minus the one of the vacuum, and $cal(E)_U$ is the same for the Unruh state.
]

So the renormalized functionals $cal(E)_(T,X) (Z_X^(-1) f_1,...,Z_X^(-1) f_k)$, defined order by order through @eq:fact, have a limit for $X->infinity$, and this limit converges for $T->infinity$. All logarithms of the distance are in the factors $Z_X$ (@fig:fact). They come from the vacuum: a massless quantum can split into nearly parallel quanta on its way, and this happens far from the hole.

#figure(kind: image, placement: auto, caption: [The factorization @eq:fact. The gray region contains the black hole and all interaction points whose position matters. It gives $cal(E)_T$, up to $O(X^(-c))$. Each thick line is the full two-point function $G$ of flat space, which can be calculated exactly. It gives the factor $Z_X$. The squares are the detectors at the radius $X$.])[
  #box(width: 300pt, height: 112pt)[
    #seg(88pt, 40pt, 262pt, 14pt, col: blue, w: 2.2pt) #seg(94pt, 56pt, 270pt, 56pt, col: blue, w: 2.2pt) #seg(88pt, 72pt, 262pt, 98pt, col: blue, w: 2.2pt)
    #place(dx: 32pt, dy: 24pt, ellipse(width: 66pt, height: 64pt, fill: rgb("#e6e6e6"), stroke: 0.7pt + soft))
    #place(dx: 44pt, dy: 42pt, circle(radius: 9pt, fill: ink))
    #vtx(78pt, 42pt, []) #vtx(84pt, 56pt, []) #vtx(76pt, 72pt, [])
    #seg(78pt, 42pt, 84pt, 56pt) #seg(84pt, 56pt, 76pt, 72pt) #seg(78pt, 42pt, 76pt, 72pt)
    #det(265pt, 14pt) #det(273pt, 56pt) #det(265pt, 98pt)
    #place(dx: 56pt, dy: 92pt, text(9pt)[$cal(E)_T$]) #place(dx: 172pt, dy: 38pt, text(9pt)[$G$, gives $Z_X$])
    #place(dx: 282pt, dy: 51pt, text(9pt)[$r tilde X$])
  ]
] <fig:fact>

*Check against the low orders.* The polynomial $P_2$ is $-gamma log s$ plus a constant, with $gamma=1\/(3072 pi^4)$, the coefficient of the anomalous dimension of the field. So $Z_X=1-gamma lambda^2 log X+O(lambda^2)$, and at order $lambda^2$ the excess of the two-point function is multiplied by $1-2gamma lambda^2 log X$. In @two the factor is $1-gamma lambda^2 log X$. There the interaction ends at the radius $X$, and the detectors measure a free field. Here they measure the interacting field, which creates the outgoing quantum with a further amplitude of the same size. So each detector contributes the factor $Z=1-gamma lambda^2 log X$ here and its square root there, as usual for a field and for the quanta that it creates. At order $lambda$ there is no logarithm, and $cal(E)_T$ is the state of @one: the two-point function has the Hawking temperature and other grey-body factors, and there are correlations between four quanta. @fig:log shows a numerical test of the logarithm at order $lambda^2$.

*The observables near null infinity.* @thm:lim is about the excess over the vacuum. Now we describe the complete observables and their state. For the free field the observables at null infinity are the fields $N(f)$, and their commutator is a number:
#eqn("eq:ccr", $ N(f)N(h)-N(h)N(f)=i/2 integral f thin partial_u h dif u dif Omega . $)
Let $cal(V)$ be the space of finite sums of functions $log^i (-partial_u) f$ with $i>=0$ and complex test functions $f$. Let $Alg$ be the algebra that is generated by symbols $n(h)$ with $h in cal(V)$. They are linear in $h$, have the commutator @eq:ccr, and $n(h)^*=n(overline(h))$. This is the algebra of the free field at null infinity. It contains neither $lambda$ nor $X$ nor $T$.

#theorem("thm:alg", title: "the algebra near null infinity")[
  There is a series $Y_X=1+sum_(n>=2) lambda^n Y_n (log X-log(-partial_u))$ with real polynomials $Y_n$, which is determined by the vacuum of flat space and the weight $rho$, and there are linear functionals $late_(T,X)$ and $late_(U,X)$ on $Alg$ with values in the formal power series, such that the following holds at every order in $lambda$.
  + Uniformly in $T>=1$ the expectation value of $N_X (f_1) dots.c N_X (f_k)$ is
    #eqn("eq:repr", $ late_(T,X) (n(Y_X f_1) dots.c n(Y_X f_k))+O(X^(-c)) . $)
  + For every $B in Alg$ there are $C$ and $p$ with $|late_(T,X) (B)-late_(U,X) (B)|<=C(1+log X)^p T^(-c)$. The functional $late_(U,X)$ is invariant under translations in time and does not depend on the star or the collapse. At the order zero it is the free Unruh state at null infinity.
  + $late_(U,X)$ is a state in the sense of formal power series: if $B=sum lambda^n B_n$ with $B_n in Alg$ and $B_m$ is the first coefficient that is not zero, then $late_(U,X) (B^* B)=lambda^(2m) (b_0+b_1 lambda+dots.c)$ with real numbers $b_i$ and $b_0>0$.
  + The dependence on $X$ is explicit. The connected functions of $late_(T,X)$ are $cal(E)_T (R_X h_1,...,R_X h_k)$ with $R_X=Z_X Y_X^(-1)$, and for $k=2$ in addition the two-point function of the free vacuum at null infinity.
]

So near null infinity the observables form the algebra of the free field, at every order. The interaction does not change the algebra. It changes only the state, and it changes which element of the algebra a detector at the radius $X$ measures, namely $n(Y_X f)$ for $N_X (f)$. In particular the commutator of two far detectors is a number up to $O(X^(-c))$, although the field is interacting.

*Why the radius remains.* We have $Y_X=1-gamma/2 lambda^2 log X+dots.c$ and $R_X=1-gamma/2 lambda^2 log X+dots.c$, where the dots contain no $log X$ at order $lambda^2$. So the vacuum fluctuations contain the factor $Z$ once and the excess contains it twice. No normalization of the detectors removes both logarithms (@sec:alg). A quantum can split on its way, so what arrives at the radius $X$ depends on $X$, by the explicit factor $R_X$. The late state exists for every $X$, and the convergence in $T$ is uniform up to powers of $log X$.

#let plot(w, h, y0, y1, ticks, title, sets, claim: none) = box(width: w + 34pt, height: h + 42pt)[
  #let px(X) = 28pt + (calc.log(X) - calc.log(20))/(calc.log(1000) - calc.log(20))*w
  #let py(y) = 16pt + (y1 - y)/(y1 - y0)*h
  #note(28pt, 0pt, title, s: 8.8pt)
  #for t in ticks { place(line(start: (28pt, py(t)), end: (28pt + w, py(t)), stroke: 0.4pt + rgb("#dfe2e7"))); place(dx: 0pt, dy: py(t) - 3.6pt, box(width: 23pt, align(right, text(8pt, fill: soft, [#str(t).replace("-", "−")])))) }
  #for X in (25, 50, 100, 200, 400, 800) { place(dx: px(X) - 12pt, dy: 20pt + h, box(width: 24pt, align(center, text(8pt, fill: soft, [#X])))) }
  #place(dx: 28pt, dy: 31pt + h, box(width: w, align(center, text(8.5pt)[radius $X$ of the detector])))
  #for (col, ys, name, dy) in sets {
    let Xs = (25, 50, 100, 200, 400, 800)
    if claim != none {
      let f(X) = ys.last() + claim*(calc.ln(X) - calc.ln(800))
      place(line(start: (px(22), py(f(22))), end: (px(900), py(f(900))), stroke: (paint: col, thickness: 0.8pt, dash: "dashed")))
    } else { for i in range(5) { place(line(start: (px(Xs.at(i)), py(ys.at(i))), end: (px(Xs.at(i + 1)), py(ys.at(i + 1))), stroke: 1.2pt + col)) } }
    for i in range(6) { place(dx: px(Xs.at(i)) - 3pt, dy: py(ys.at(i)) - 3pt, circle(radius: 3pt, fill: col, stroke: 0.8pt + white)) }
    note(px(name.at(1)), py(name.at(2)), text(fill: ink, name.at(0)), s: 8.8pt)
  }
]
#figure(kind: image, placement: auto, caption: [The logarithm at order $lambda^2$, calculated on Schwarzschild with the waves of the hole, for $l=0$ and two frequencies $k$. Both panels show the change of the number of quanta, divided by $gamma lambda^2 N_0$. (a) The part with vacuum lines only. The dashed lines have the slope that @thm:lim predicts, $-2$ in $log X$. (b) The part with one thermal line. It converges without a logarithm, also as predicted. The numbers are in @tab:checks.])[
  #grid(columns: (1fr, 1fr), align: center,
    plot(160pt, 104pt, -16, -6, (-16, -14, -12, -10, -8, -6), [(a) vacuum lines only], (
      (blue, (-8.489, -9.951, -11.394, -12.827, -14.237, -15.634), ([$k=0.1$], 34, -11.6), 0),
      (orange, (-6.417, -7.959, -9.409, -10.836, -12.244, -13.641), ([$k=0.2$], 110, -8.6), 0)), claim: -2),
    plot(160pt, 104pt, 0, 1.5, (0, 0.5, 1, 1.5), [(b) one thermal line], (
      (blue, (1.213, 1.319, 1.365, 1.380, 1.384, 1.384), ([$k=0.1$], 420, 1.32), 0),
      (orange, (0.304, 0.322, 0.328, 0.331, 0.332, 0.332), ([$k=0.2$], 420, 0.53), 0))))
] <fig:log>

== The parts of problem G2 <sec:g2>

@tab:g2 compares the question with the results.

#figure(kind: table, placement: auto, caption: [What is asked and what is stated here.])[
  #set text(9.2pt)
  #set par(justify: false)
  #table(columns: (1.5fr, 2.6fr, 0.9fr), align: left, stroke: none, inset: (x: 5pt, y: 4pt),
    table.hline(stroke: 0.8pt),
    table.header([Asked in @g2], [Statement], [Where]),
    table.hline(stroke: 0.4pt),
    [Observables near null infinity], [Local observables @eq:N at the radius $X$, for all large $X$. In the limit $X->infinity$ the excess over the vacuum, with the factor $Z_X^(-1)$ for each detector], [@thm:conv, @thm:lim],
    [Convergence as $u->infinity$, order by order], [At every order, with a rate, uniformly in $X$ up to logarithms], [@thm:conv, @thm:lim],
    [A stationary limit, with the Unruh state at the order zero], [Yes. The limit does not depend on the star or the collapse], [@thm:conv, @thm:lim],
    [Asymptotics of the collapse], [Decay of the free field after the collapse and its rate of change], [(A) to (C), from @one],
    [Renormalization], [Every locally covariant prescription @hw1 @hw2. In addition one factor $Z_X$ for each far detector, fixed by the vacuum of flat space], [@eq:ZX, @prop:other],
    [Algebra of the asymptotic observables], [The algebra of the free field at null infinity, at every order. The interaction is only in the state, which is positive in the sense of formal power series], [@thm:alg],
    [Removal of a cutoff in the radius], [There is none. The interaction acts everywhere], [],
    [Energy flux], [Finite at every order without a factor, the same at every radius], [@thm:flux],
    [The first correction], [Order $lambda$: the temperature is unchanged and the grey-body factors change. The late luminosity at order $lambda^2$ is calculated in a separate paper, without rigorous error bounds], [@one, @value],
    [Only grey-body factors, or also the thermal spectrum], [At order $lambda$ only grey-body factors. At every order the late state is the limit of conditioned equilibrium states with exactly the Hawking temperature. The mean number of quanta is not the Planck factor times an absorption probability from order $lambda^2$ on (numerical). Newer and less checked], [@thm:all, @thm:db, @prop:mean],
    table.hline(stroke: 0.8pt))
] <tab:g2>

*How the question is read.* The question speaks of observables near null infinity. Quanta with a mass do not arrive there, so we take the massless field. "Near" is taken literally: the detectors stand at a large radius $X$, and the results are uniform in $X$ up to powers of $log X$. The complete state has no limit for $X->infinity$ order by order, but its dependence on $X$ is explicit (@thm:alg). The spacetime is a smooth spherical collapse that starts from a static star, and the field starts in the ground state of this star, its vacuum in the far past.

*What is not covered.* Other fields and other geometries are not covered. Massive waves decay more slowly near a hole. Without spherical symmetry the arguments about graphs remain, but the facts in @sec:used would have to be proved again. Single quanta that are counted infinitely far away have no limit, so detailed balance for them is shown only if the interaction disappears far away (@sec:thermal). @sec:scope contains the complete list.

= What is used <sec:used>

*The free field.* $S_0$ and $S_1$ are spacelike slices that cross the horizon after the star has passed a radius $r_e<1$, with $t=-2c_0 r$ and $t=-c_0 r$ at large $r$. The function $sigma$ equals $u$ at large $r$ and is the elapsed time $tilde(t)$, up to a constant, at bounded radius. We write $jb(a)=1+|a|$ and $y_a$ for the point $y$ moved by the time $a$. After $S_0$ let $dot(W)=(partial_t+partial_(t'))W$. The following is proved in @one and @two.

#facts[
  *(A) Decay.* Let a solution of the free wave equation have data on $S_0$ or $S_1$, split into the shells $r tilde R'=2^j$, and let $a_(R')$ bound $R'^2 abs(phi)+R'^3 abs(partial_t phi)$ on the shell with finitely many scaled derivatives. By Tataru's theorem @tataru a shell with $R'<=8 jb(sigma)$ contributes to $hat(phi)$ at most $C R' a_(R') jb(sigma)^(-2) r\/(jb(sigma)+r)$. A shell with $R'>8jb(sigma)$ contributes at most $C a_(R')\/R'$, and only for $r>=R'\/6$. A time derivative gains $jb(sigma)^(-1)$ in the first case and $1\/R'$ in the second.

  *(B) Rate of change.* $dot(W)$ is smooth in $r,r'>=r_e$ after $S_0$. It is zero if neither point is in the future of the collapse. Otherwise
  #eqn("eq:rate", $ |r r' dot(W)|<=C r/(jb(sigma)+r) r'/(jb(sigma')+r') (jb(sigma)^(-2) jb(sigma')^(-1)+jb(sigma)^(-1) jb(sigma')^(-2)) , $)
  and each time derivative in $y$ or $y'$ gains $jb(sigma)^(-1)$ or $jb(sigma')^(-1)$. Rotations keep the bound.

  *(C) The late state.* For $r,r'>=r_e$ the limit $W_U (y,y')=lim_(a->infinity) W(y_a,y'_a)$ exists. In the exterior it is the two-point function of the Unruh state, and $W-W_U=-integral_0^infinity dot(W)(y_a,y'_a) dif a$ after $S_0$. $W_U$ is a stationary Hadamard distribution.

  *(D) Static star.* Let $K(z;bold(x),bold(y))$ be the kernel of the ground state $W_A$ of the star that never collapses, $z=i(t-t')+0$. Then $|K|<=C("Re" z)^(-2)$, and $|K|<=C(|z|+d)^(-2)$ if $|"Im" z|<=b("Re" z+d)$, with $d$ the distance of $bold(x)$ and $bold(y)$.

  *(E) Local square.* $q=omega(phi^2)$ obeys $|r^2 q|<=C$, and $r^2 q$ is smooth in the coordinates of the cells that are introduced below. In the Unruh state the same is true, and $|r^2 (q-q_U)|<=C T^(-2)$ for $sigma>=T\/2$ by (B) and (C).

  *(F) Far from the hole.* Let $W_B$ be the vacuum of the static hole with respect to $t$, and write $hat(W)=hat(W)_B+J$. For $r,r'>=R_3$ after $S_0$ the radiation $J$ is bounded, together with its derivatives in $t$, $t'$, $x$, $x'$ and its rotations. Let $m$ be the smaller and $M$ the larger radius. For $|u-u'|<=c_1 m$
  #eqn("eq:had", $ hat(W)_B=(r r' a)/(4pi^2 s_B)+cal(B)+w , quad quad s_B=(x-x')^2+r r' Q_B-(t-t')^2 , $)
  if the angle between the points is small, and $hat(W)_B$ is bounded otherwise. Here $a=1+O(1\/m)$ and $Q_B=Q(1+O(1\/m))$ with $Q=2(1-cos theta)$, with the same bounds for derivatives in the logarithms of the radii, in $(t-t')\/m$ and in the angles. $cal(B)$ has a logarithmic singularity at $s_B=0$ with coefficients that are bounded in this sense, and $w$ is bounded in this sense.
]

In @sec:line we also use three lemmas of @two on waves that start in one cell. They are quoted there.

*Time-ordered products.* We use the axioms of Hollands and Wald: locality and covariance, causal factorization, unitarity ($S^(-1)=overline(upright(T)) exp(i lambda V)$), Wick's expansion, the microlocal spectrum condition, smooth dependence on the metric, and scaling up to logarithms. Such products exist @hw2.

_Graph by graph._ We use products for which all these axioms hold for the coefficient function of each graph separately. They exist: take an independent copy $phi_e$ of the free field for every line $e$ of a graph, and at each point $x_v$ the product of the fields $phi_e$ of the lines that end there. For these monomials the time-ordered product has only one term without external fields, and this is the coefficient function of the graph. The proof in @hw2 applies without change to several free fields. So the coefficient function exists with all properties, in particular covariance, smooth dependence on the metric and scaling up to logarithms. (Lines that begin and end at the same point only give factors $q$.) The time-ordered products of $phi^4$ are then defined by Wick's expansion, as sums over graphs. In addition we make one choice.

#facts[
  *(G) Bridges.* If a graph falls into two parts when one line is cut, its coefficient function is the product of this line and the functions of the two parts.
]
This is possible in the recursive construction, because the product satisfies all axioms if the two factors do. @prop:other shows that the choice does not restrict the theorems.

#figure(kind: table, placement: auto, caption: [Symbols that are used throughout.])[
  #set text(9.2pt)
  #set par(justify: false)
  #table(columns: (0.6fr, 2.75fr, 0.8fr, 2.85fr), align: left, stroke: none, inset: (x: 5pt, y: 3.6pt),
    table.hline(stroke: 0.8pt),
    [$T$, $X$], [time that the detectors wait, their radius], [$Lambda(y,x)$], [bound for a line, @eq:lam],
    [$-L$], [time at which the interaction is switched on], [$D(z)$], [bound for a line to a detector, @eq:lam],
    [$dif mu$], [measure $r^(-2) dif t dif r dif Omega$], [$sf$], [$min(1,Lambda)$, bound for a soft line],
    [$hat(W)$, $hat(W)_U$], [two-point functions times $r r'$, before and after the limit of late times], [$E(S)$, $I(S)$], [number of lines that leave the set $S$, and of those inside, $E=4|S|-2I$],
    [$A$, $A_mk$], [true and flat line, with all orders of the operators], [$Sigma_S$, $Sigma_S^mk$], [self-energy of a two-line set, true and flat],
    [$s$, $s_0$], [square of the distance in flat space and its typical size, @eq:s], [$Delta_S$], [correction $Sigma_S-theta Sigma_S^mk theta$],
    [$sigma$], [equal to $u$ far away and to $tilde(t)$ near the hole], [$D_+$, $G$], [flat chains with self-energies, $G=A_mk+D_+$],
    [$N(z)$], [$max(r_z,1+|u_z-T|)$], [$a ls b$], [$a<=C_epsilon N^epsilon b$ for every $epsilon>0$],
    table.hline(stroke: 0.8pt))
] <tab:sym>

*Conventions.* $C$, $c$ are positive constants that can change from line to line. We write $a ls b$ if for every $epsilon>0$ there is a $C_epsilon$ with $a<=C_epsilon N^epsilon b$, where $N$ is the largest of the radii and time differences that occur, including $X$. So logarithms are free.

= Cells and lines <sec:line>

The first task is a bound for a single line. A line is singular along whole light rays, so there is no bound at single points. But its average over a cell can be bounded. We also have to know the signs of the frequencies in it, because products of lines exist only thanks to these signs. The property (L) below contains both pieces of information.

#figure(kind: image, placement: auto, caption: [The cells in the plane of $r$ and $t$. The blue line is the horizon. Near the hole the cells have unit size. Far away they are stretched along the outgoing light rays: they have unit length in $u$, but their length in $r$ is comparable to $r$. In the angles their size is $r^(-1\/2)$. One cell of each row is colored.])[
  #let k = 14pt
  #let H = 10*k
  #let P(r, t) = (r*k, H - t*k)
  #let cell(R, u, fill) = place(polygon(fill: fill, stroke: 0.5pt + soft, P(R, R + u), P(2*R, 2*R + u), P(2*R, 2*R + u + 1), P(R, R + u + 1)))
  #box(width: 16*k + 24pt, height: H + 18pt)[
    #place(box(width: 16*k, height: H, clip: true)[
      #for t in range(0, 10) { place(polygon(fill: if t == 2 { rgb("#cfe2f8") } else { white }, stroke: 0.5pt + soft, P(1, t), P(2, t), P(2, t + 1), P(1, t + 1))) }
      #for (R, pick) in ((2, 0), (4, -1), (8, -7)) { for u in range(-17, 9) { cell(R, u, if u == pick { rgb("#cfe2f8") } else { white }) } }
      #place(line(start: P(1, 0), end: P(1, 10), stroke: 2pt + blue))
    ])
    #for r in (1, 2, 4, 8, 16) { note(r*k - 6pt, H + 5pt, box(width: 12pt, align(center, $#r$)), s: 8.5pt) }
    #note(16*k + 12pt, H + 5pt, $r$, s: 9pt) #note(0pt, 2pt, $t$, s: 9pt)
  ]
] <fig:cells>

*Cells* (@fig:cells). In a region $r<=2R_2$ we use _near cells_ of a small unit size $c$ in regular coordinates, and put $R=1$ there. In the region $r>=R_2$ we use _tube cells_, one row for each $R=2^i R_2$. A tube cell has the size
$ Delta u tilde 1 , quad quad Delta r tilde c R , quad quad Delta Omega tilde R^(-1\/2) . $
Its measure is $mu(beta) tilde R^(-2)$. In the coordinates $u$, $r\/R$, $vartheta=R^(1\/2) Omega$, and with $varrho=r\/R$, the metric is
#eqn("eq:tube", $ R^(-1) g=-2 dif u dif varrho+varrho^2 |dif vartheta|^2+O(R^(-1)) . $)
The first two terms are flat space: with $y=varrho vartheta$ and $w=u+varrho|vartheta|^2\/2$ they become $-2 dif w dif varrho+|dif y|^2$. So the metrics $R^(-1) g$ on tube cells form a compact family. In finitely many rows near cells and tube cells are equivalent, and we may use either. A function is _smooth on the cell with bound $e$_ if all its derivatives in these coordinates are $ls e$. Thermal quanta are smooth functions in this sense. We write $2beta$ for a tube cell with doubled size, and for a near cell with four times the size.

By causality only points in the causal past of the detectors matter (@lem:contour). So near cells for which $2beta$ contains no point with $r>=1+c$ can be left out, and so can points that are later than all detectors.

*The bounds for lines.* For two points with the smaller radius $m$ and the larger radius $M$ (radii less than $R_2$ count as 1) let
#eqn("eq:lam", $ Lambda=m/(1+|Delta u|+m Q) dot M/(M+|Delta u|) , quad quad D=1/(1+|u-T|) dot r/(r+|u-T|) . $)
At bounded radius $u$ is replaced by $sigma$. These functions vary by bounded factors within a cell. $D(z)$ is $Lambda(z,x_0)$ for a point $x_0$ near the hole at the time $T$, up to a constant. It will be the bound for lines to detectors. (With one argument $D$ always means this bound. With two arguments, as in $D(y,x)$, it is a line.) A line is called _soft_ if it is $ls sf$, where $sf=min(1,Lambda)$. For the function
#eqn("eq:s", $ s=r r' Q-Delta u(Delta u+2Delta r) , quad quad s_0=(M+|Delta u|)(1+|Delta u|+m Q) , $)
we have $Lambda=r r'\/s_0$. If $u=tau-r$ with the flat time $tau$, then $s$ is the square of the distance in flat space.

*Clusters.* We always consider finitely many cells, at most $n$. Enlarge all cells by a factor $K$. Take $K_1,...,K_(n+1)$ with $K_(i+1)=C n K_i$. The division of the cells into groups that are linked by intersections of the $K_i$-enlargements becomes coarser when $i$ increases. This can happen at most $n-1$ times, so there is an $i<=n$ for which $K_i$ and $K_(i+1)$ give the same groups. These groups are the _clusters_. The size $c$ of the cells is small compared to $1\/K_(n+1)$. Suppose that causal curves lead from one cluster to a second one, and so on back to the first. Along the whole path $u$ and $v$ return to their initial values. They increase along the curves up to small constants, and inside the clusters they change by at most the sizes of the clusters. So all these clusters are linked by $K_(i+1)$-enlargements, a contradiction. Hence the clusters can be numbered so that no causal curve leads from a doubled cell of a later one to a doubled cell of an earlier one.

*One line.* On a cell let $cone$ be a closed convex cone without lines, whose interior contains the nonzero covectors that are causal for the metrics of the cell and negative on future-directed vectors. The opening of $cone$ may change from line to line. For a function $h$ on $beta$ let $h_xi=h e^(-i xi dot)$ in the coordinates of the cell.

#framed[
  *Property (L).* Let $beta$ and $alpha$ be cells in different clusters, such that no causal curve leads from $2alpha$ to $2beta$. A line $D(y,x)$ has the _property (L) with the bound $b$_ if the following is true for $y in beta$ and $x in alpha$. It does not matter whether $x$ stands first or last. Let $y$ stand first, and let $h$ be smooth on $beta$ with bound 1. The average $D[h_xi]$ over $beta$ is smooth on $alpha$ with the bound $(1+|xi|)^p b(beta,alpha)$, and for $xi in.not cone$ with $(1+|xi|)^(-N) b(beta,alpha)$ for every $N$. If $y$ stands last, this holds with $-cone$. Here $p$ may depend on the number of derivatives.]

"$y$ stands first" means that $phi(y)$ belongs to the anti-time-ordered product on the left. For lines between separated points the sign $ls$ is always meant in the sense of (L). The free line $hat(W)$ has the first property by definition: if $y$ stands first and $x$ is not earlier, the line is $hat(W)(y,x)$ for both positions of $x$.

#lemma("lem:line", title: "one line")[
  + $hat(W)$ and $hat(W)_U$ have the property (L) with a bound $ls Lambda$.
  + For $|Delta u|<=c_1 m$ and large radii this holds for $hat(W)_B$ and $J$ separately, and $J$ is smooth in both points with a bound $ls 1$.
  + _Explicit lines._ Let the radii be at least $R_5$, and let causal relations be those of flat space. For $i,j>=0$ the function $r r' s^(-1-j) log^i s$, with the prescription of $hat(W)_mk$ below, has the property (L) with a bound $ls Lambda s_0^(-j)$. If one of the points lies in the region $r<=R_5$ of flat space, this holds with $r$ replaced by 1 there.
]

_Idea of the proof._ For the explicit lines in (iii) this is a calculation with the function $s$. Its gradient does not vanish where $s$ is small, and it has the right sign. By (F) the lines $hat(W)_B$ near the light cone are of the same kind, up to bounded functions. All other pairs of points are far apart in time or in radius. For them one uses the decay (A), (B) and three lemmas of @two on waves that start in one cell. The proof is in @app:line.

= Products of interacting fields <sec:graph>

This section turns a graph into an integral of positive functions. The points are integrated cluster by cluster, beginning with the earliest one. Inside a cluster the renormalized products are bounded uniformly (@lem:fam). Between clusters the lines have the property (L). The result is @prop:graph, and most of the later sections use only this result.

== The order of the points

Expand the product of the interacting fields in graphs. Each interaction point stands to the left or to the right of the operators that it surrounds, with the factor $+i lambda$ or $-i lambda$. For a set $Gamma$ of points and an operator $B$ let
$ D_Gamma (B)=sum_(Gamma=I union.sq I') i^(|I|) (-i)^(|I'|) thin overline(upright(T))(V_I) thin B thin upright(T)(V_(I')) . $

#lemma("lem:contour", title: "order of the points")[
  Let the interaction points and the detectors lie in clusters $Gamma_1,...,Gamma_k$ as in @sec:line.
  + The clusters without detectors can be divided into earlier and later ones, such that the expectation value of the product of the interacting fields, restricted to these cells and summed over all positions of the interaction points, is zero if there is a later one, and otherwise
    $ omega(D_(Gamma_1) (dots.c D_(Gamma_j) (A_*) dots.c)) , $
    where $Gamma_1,...,Gamma_j$ are the clusters without detectors in their order and $A_*$ is a sum of products of factors $overline(upright(T))(dots.c)$ and $upright(T)(dots.c)$ for the points of the clusters with detectors.
  + If no causal curve leads from a group of points without detectors to any other point, the sum over the positions of the points of the group is zero.
  + (i) and (ii) hold for each graph, and if some of the lines are multiplied by functions that do not depend on the positions of the points.
]
#proof[
  _Detectors at a finite distance._ Choose the first enlargement factor so large that all detectors are in one cluster and that this cluster contains all points that lie on causal curves from one detector to another. _Detectors at a large radius $X$._ Two detectors @eq:N in different clusters are spacelike to each other. Indeed they have $|Delta u|<=C$, radii between $X$ and $2X$, and $Q>=K\/X$ for their directions, so that $s>=X^2 Q-C X>0$ for large $K$. In both cases no cluster without detectors lies in the future of one detector and in the past of another one, since such a curve would link their cells.

  So the clusters without detectors from which a causal curve leads to a detector, directly or through other clusters, can be put before the clusters with detectors, and the others behind them. Let $S=S_2 S_* S_1$ be the corresponding factorization, where $S_2$ belongs to the later clusters. In $S^(-1) upright(T)(S phi(h))$ the factors $S_2^(-1) S_2=1$ cancel, and the factors $S_1^(-1)$ and $S_1$ act from outside. In a product of several fields all inner factors $S_1 S_1^(-1)$ cancel, so that $S_1^(-1) [dots.c] S_1$ remains. This is (i), again by causal factorization for the clusters in $S_1$. For (ii) take the group as a part of $S_2$, or as the last cluster in $S_1$ or $S_*$ with respect to the points it is joined to. It occurs as $S_Gamma^(-1) S_Gamma=1$. (iii) The products are given graph by graph, and $S^(-1) S=1$ holds for arbitrary local interactions, so also for Wick powers $phi^j$, $j<=4$, with arbitrary weights.
]

== Points in one cluster <sec:fam>

Inside a cluster the points can coincide, and the products must be renormalized. We need bounds that hold for all clusters at once. A family of distributions on a bounded open set is _bounded with decay in a closed cone $V$_ of covectors, if it is bounded in the space of distributions and if for all cutoffs $chi$ the Fourier transforms of $chi u$ are at most $C_N (1+|zeta|)^(-N)$ for $zeta in V$, uniformly in the family.

We consider clusters of three kinds: clusters of tube cells, with the metric $R^(-1)g$ and the state $W_B$; clusters of near cells, with $g$ and $W$ or $W_U$; clusters of cells of the size $c(1+r)$ in the static star, or at outer points outside the hole, with $(1+r)^(-2) g$ and $W_A$ or $W_B$. The two-point functions are multiplied by $R$ or by $(1+r)^2$, so that they belong to the field of the rescaled metric. Clusters of tube cells in flat space are included, with $g_mk$ and the vacuum of flat space.

*One parameter.* In the tube let $R$ be the radius of the center of the cluster. Translations in time and rotations are isometries. So the metric depends only on $eta=1\/R$:
$ R^(-1) g=-eta(1-eta\/varrho) dif u^2-2 dif u dif varrho+varrho^2 h_eta , $
where $h_eta$ is the metric of the sphere of radius $eta^(-1\/2)$ in normal coordinates. This is a smooth function of $eta$ for $|eta|<=1\/R_2$, also at $eta=0$, where it is flat. The metric $g_mk$ gives another family with the same limit. For near cells $eta$ is the radius of the center. For the star it is this radius or its inverse. We write $g_eta$ for these metrics and $W_eta$ for the rescaled two-point functions. In small cells, and in the tube for large $R_2$, all metrics are small perturbations of a flat one, which can be continued to $RR^4$ such that the perturbation has compact support. By causal factorization and locality only the metric in a neighborhood of the cluster matters. For each $eta$ let $W''_eta$ be the two-point function that agrees with the Minkowski vacuum in the past of the perturbation. It has the Hadamard form.

#lemma("lem:state", title: "the state in a cluster")[
  $W''_eta$ is a smooth family in $eta$, and it is admissible in the axiom of smooth dependence on the metric. $W_eta$ is bounded with decay in every closed cone of covectors $(xi,xi')$ that does not meet $cone times (-cone)$. The difference $w_eta=W_eta-W''_eta$ is smooth with bounded derivatives, uniformly in all clusters. The same holds after one derivative with respect to $eta$ at fixed coordinates of the cluster.
]

#lemma("lem:fam", title: [products of $n$ points])[
  Consider the clusters, the metrics $g_eta$ and the two-point functions $W_eta$ described above. Let $I_1,I'_1,...,I_k,I'_k$ be disjoint finite sets, and let $B_y$ be Wick powers. The coefficient functions of
  $ overline(upright(T))(product_(I_1) B_y) thin upright(T)(product_(I'_1) B_y) dots.c overline(upright(T))(product_(I_k) B_y) thin upright(T)(product_(I'_k) B_y) $
  are a polynomial in $log R$ whose coefficients are bounded families of distributions. The same holds for their first derivatives with respect to $eta$. For $k=1$ they decay in every closed cone inside a small neighborhood of
  $ {(xi_y): xi_y in -cone "for" y in I_1, quad xi_y in cone "for" y in I'_1} . $
]

_Idea of the proofs._ The metrics $g_eta$ form a smooth family that is flat at $eta=0$. By the axiom of smooth dependence on the metric the products are smooth in $eta$ in a precise sense, and so their bounds are uniform down to $eta=0$. This is where the choice of long cells pays off. The rest is a count of the signs of frequencies: whatever stands to the left has frequencies in $cone$, and whatever stands to the right has them in $-cone$. The proofs are in @app:fam.

For a cluster without detectors we use $k=1$ in the following way. The points of $I$ stand first, in $overline(upright(T))$, and those of $I'$ stand last, in $upright(T)$. The family decays rapidly for covectors with $xi_y in -cone$ for $y in I$ and $xi_y in cone$ for $y in I'$. The case $k>1$ occurs for clusters that contain detectors. There all other functions are smooth, and no decay is needed.

== Early points <sec:early>

Points before the slice $S_1$, with $t<=-c_0 r$, and points in the compact region of the collapse are called _early_. We use a smooth partition of unity between early and late points in $t\/r$. An early point has the _age_ $m=1,2,4,...$ if $|t|+r tilde m$.

#lemma("lem:earlyn", title: [$n$ early points])[
  Let $G$ be a connected group of $n$ points with $|t|+r tilde m$ in the static region $t<=-c m$, or in the compact region that contains the collapse for $m=1$, with weights that are smooth on the scale $m$ in time and $1+r$ in space. Let $k>=2$ lines lead from $G$ to later points or detectors $y_i$. The sum over all positions of the points of $G$ to the left and right of the later operators, integrated over $G$, is a smooth solution in each $y_i$, and its data after the static region are at most
  $ C(1+log m)^p thin m^k product_(i=1)^k (m+r_i)^(-2) . $
]

_Idea of the proof._ Before the collapse the star is static, and the state is its ground state. So the lines are analytic in the time differences. The times of the points in $G$ can be rotated into the complex plane, in one direction for points on the left and in the other one for points on the right. After the rotation all lines decrease, and powers can be counted. The proof is in @app:early.

*Consequences.* By (A) the solutions decay after $S_1$. So for the later points $G$ acts like a single cell with $R=m$ and measure one: its lines are smooth in the later points, with bounds $ls Lambda_m (y')=m r'\/((m+jb(sigma'))(m+jb(sigma')+r'))$, and $Lambda_m<=1$. In this sense all lines from early points are soft. If early points lie at very different ages, the ones with the larger age come first in the order. Late points that are causally before an early point lie in the static region at a comparable scale, and are included in its group. The lines from an earlier group to a later one are smooth on the larger scale and can be included in its weights. So we use the groups as further cells, the _early cells_, with $R=m$, and extend the notation $Lambda$, $D$ to them.

*Explicit lines at early points.* In @sec:flat some lines between early and other points are the explicit functions of @lem:line (iii), and they appear with the differential operators of @prop:exp. @lem:earlyn remains true if some lines are replaced by such functions, with the same bound $ls Lambda_m$. This is checked in @app:explicit.

== The bound for a graph

A _composite graph_ has finitely many points in given cells. Some of the points can be fixed. Lines between points in different clusters have the property (L) with bounds $b_e$. The points of each cluster are joined by a coefficient function that is $R^a$, times powers of $log R$, times a bounded family that decays as in @lem:fam. All weights are smooth on the cells.

#prop("prop:graph", title: "bound for a graph")[
  A composite graph, summed over the positions of its points, is $ls integral product_e b_e product R^a product dif mu$, where one integrates over the points that are not fixed. The integral extends only over those configurations of cells that do not vanish by @lem:contour. If a line, a weight or a coefficient function is changed by a function of the same kind with the bound $eta$ times the old one, the change is at most $eta$ times this bound. In particular a graph with free lines is at most
  #eqn("eq:S", $ ls integral product_"lines" Lambda(y_i,y_j) product_"detectors" D(y_i) product_i dif mu(y_i) . $)
]
#proof[
  Insert the partition of unity. For given cells let $Gamma_1,...,Gamma_k$ be the clusters in their order. By @lem:contour (i) the operators of $Gamma_1$ stand first or last. Let $I$ be the set of points of $Gamma_1$ that stand first. Each line that leaves a point $y$ of $I$ is a function of $y$ whose Fourier transform decreases rapidly outside $cone$, by (L), and these functions do not depend on the order of the later clusters. For the points that stand last take complex conjugates.

  Let $zeta_1,zeta_2,...$ be the frequencies of the outgoing lines. In the integral over the points of $Gamma_1$ the coefficient functions are evaluated at minus the sums of these frequencies at the points. Let $Z$ be the largest length of those $zeta_i$ that lie in $cone$ (for points in $I$) or in $-cone$ (for the others). If one of the remaining ones is longer than $c Z$, its rapid decrease controls everything. If not, the sums lie in a small conic neighborhood of the cone in @lem:fam, and one of them is at least $c' Z$, because $cone$ contains no line. Then the coefficient functions decrease rapidly in $Z$. So the integral over the points of $Gamma_1$ is an absolutely convergent integral over the frequencies. The result is $ls R^a product mu(beta)$ times a superposition of products of smooth functions of the later points, with the bounds $b_e$.

  In the next step the smooth functions are part of the weights of the later points. Repeat the argument for $Gamma_2$, and so on. Early cells stand first, and @lem:earlyn gives their contribution. For the clusters with detectors all other functions are smooth, and the products of several factors are bounded families by @lem:fam. The statement on changes holds because every step is linear in each factor.

  For free lines expand $hat(W)=hat(W)_B+J$ in outer clusters, where $J$ is smooth. In the coordinates of the tube cell $hat(W)_B$ is $R$ times a two-point function for the metric @eq:tube. So by @lem:fam the coefficient functions are $ls R^n$ times a bounded family, where $n$ is the number of lines in the cluster. Inside a cluster $Lambda$ is comparable to $R$, or to 1 for near cells. A factor $r^2 q$ is smooth with bound 1 by (E).
]

The estimate of a graph has become the estimate of an integral over positive functions. The signs of energy have been used up, except in the terms that vanish by causality. We say that an expression is _dominated_ by $P$ if it is a finite sum of composite graphs, summed over the cells of the points that are not fixed, and if the sum of the bounds in @prop:graph is $ls P$.

= Inequalities <sec:ineq>

This section contains no quantum field theory. It collects inequalities for the function $Lambda$ and a statement about graphs with four lines at every point. For points $y,z,x$ write $delta_(y z)=|u_y-u_z|$.

#lemma("lem:tri", title: "three points")[
  With $kappa_y=max(1,r_z\/r_y)$ and $kappa_x=max(1,r_z\/r_x)$ and a universal constant $C$
  $ min(Lambda(z,x)\/kappa_y , thin Lambda(y,z)\/kappa_x)<=C Lambda(y,x) . $
]
#proof[
  We have $1\/Lambda=((1+|Delta u|)\/m+Q)(1+|Delta u|\/M)$. Since $Q<=4$ and $m M=r r'$, this is at most $5(1+|Delta u|)\/m+Delta u^2\/(r r')+Q+|Delta u|\/(r r')$, and it is at least $(1+|Delta u|)\/m$, $Delta u^2\/(r r')$ and $Q$. Let $P$ be the maximum of $kappa_y\/Lambda(z,x)$ and $kappa_x\/Lambda(y,z)$. We have to show $1\/Lambda(y,x)<=C P$. Use $delta_(y x)<=delta_(y z)+delta_(z x)$, $delta_(y x)^2<=2delta_(y z)^2+2delta_(z x)^2$ and $Q_(y x)<=2Q_(y z)+2Q_(z x)$. By symmetry it is enough to consider the terms with $y z$. First, $(1+delta_(y z))\/r_y<=1\/Lambda(y,z)$ and $(1+delta_(y z))\/r_x<=kappa_x (1+delta_(y z))\/r_z<=kappa_x\/Lambda(y,z)$. Second, $delta_(y z)^2\/(r_y r_x)<=kappa_x delta_(y z)^2\/(r_y r_z)<=kappa_x\/Lambda(y,z)$. Third, $Q_(y z)<=1\/Lambda(y,z)$.
]

The simpler inequality without $kappa_y$ and $kappa_x$ is false.

#lemma("lem:row", title: "a row of cells")[
  Let $y$ have the radius $R$, and integrate over the cells at the radius $R'$. Then
  #eqn("eq:row", $ integral_"row" Lambda(y,z)^a dif mu(z) ls min(1,R/R') quad (1<=a<=2) , quad quad integral_"row" D dif mu ls 1/R' . $)
  For $a=2$ and with the restriction $|Delta u|>=H$ there is an additional factor $min(1,m\/H)$ with $m=min(R,R')$. For an early cell with the age $m$, in place of $y$ or of the row, the same bounds hold with $m$ in place of the radius.
]
#proof[
  In a row $dif mu$ is comparable to $R'^(-1) dif u dif Q$. For $|Delta u|<=M$ the integral is at most $C R'^(-1) m^(a-1) integral.double (1+|Delta u|+q)^(-a) dif u dif q$ with $q=m Q<=4m$. For $a=2$ the double integral is logarithmic. For $a=1$ the integral over $q$ is at most $C min(1+log m,m\/|Delta u|)$, which gives $m(1+log M)^2$. So the result is $ls m\/R'$ in both cases, and for $1<a<2$ by Hölder's inequality. The region $|Delta u|>=M$ adds nothing larger. The integral of $Lambda^2$ over the angles is $ls m\/(1+|Delta u|)$ for $|Delta u|<=m$ and at most $C m^2\/Delta u^2$ otherwise, which gives the factor for $|Delta u|>=H$. The integral of $D$ is a computation in one variable. For early cells $Lambda_m$ is a function of $u$ on the scale $m$, and $R'^(-1) integral Lambda_m^a dif u<=C min(1,m\/R')$.
]

#lemma("lem:comp", title: "composition")[
  Integrated over all $z$,
  $ "(a)" & quad integral Lambda(y,z)^2 Lambda(z,x) dif mu(z) ls Lambda(y,x) , quad quad "(b)" quad integral Lambda(y,z)^2 sf(z,x) dif mu(z) ls sf(y,x) , \
    "(c)" & quad integral Lambda(y,z) Lambda(z,x) dif mu(z) ls sf(y,x) . $
  Let $N_0=max(r_y,r_x,1+delta_(y x))$. If the integrals are restricted to $max(r_z,delta_(y z))>=H$ with $H>=N_0$, there is an additional factor $N_0\/H$.
]
#proof[
  _Near cells: $max(r_z,delta_(y z))<=C' N_0$ with a constant $C'$._ They belong to $ls 1$ many rows. In (c) the inequality $2Lambda Lambda'<=Lambda^2+Lambda'^2$ and @eq:row give the bound $1$. For the bound $Lambda(y,x)$ in (a) and (c) we use @lem:tri. Where $Lambda(z,x)<=C kappa_y Lambda(y,x)$, the integral over a row is at most $C Lambda(y,x)$ times $kappa_y integral Lambda(y,z)^a dif mu ls 1$, with $a=2$ or $1$. Where $Lambda(y,z)<=C kappa_x Lambda(y,x)$, it is at most $C Lambda(y,x)$ times $kappa_x integral Lambda(z,x) dif mu ls 1$ in (c), and times
  $ kappa_x integral_"row" Lambda(y,z) Lambda(z,x) dif mu(z) $
  in (a). For $r_z<=r_x$ this is $ls 1$ as before. For $r_z>r_x$ use $Lambda(z,x)<=r_x\/(1+delta_(z x))$ and $integral Lambda(y,z) dif Omega_z ls 1$. The integral is $ls (r_z\/r_x) dot r_z^(-1) dot r_x integral dif u_z\/(1+delta_(z x)) ls 1$. Finally (b) follows from (a) and from $integral Lambda(y,z)^2 dif mu ls 1$.

  _Far cells: $max(r_z,delta_(y z))>=H>=C' N_0$._ It is enough to consider (c). In (a) and (b) the second factor $Lambda(y,z)$ is at most $r_y\/(1+delta_(y z))$, hence $<=1$ for $delta_(y z)>=N_0$, and for smaller $delta_(y z)$ one argues in the same way as below.

  First let $delta=delta_(y z)>=H$. Then $delta_(z x)>=delta\/2$. By @eq:lam $Lambda(y,z)<=(r_y\/delta) min(1,r_z\/delta)$, and $Lambda(z,x)$ is bounded in the same way. So the integral is at most
  $ C r_y r_x integral_H^infinity (dif delta)/delta^2 integral_0^infinity min(1,r_z/delta)^2 (dif r_z)/(r_z^2)<=C (r_y r_x)/H^2 . $
  Now let $delta<H<=r_z$. The region $delta>=2N_0$ contributes at most $H^(-1) integral_(2N_0)^infinity C r_y r_x delta^(-2) dif delta<=C r_y r_x\/(H N_0)$. For $delta<=2N_0$ the functions $Lambda(y,z)$ and $Lambda(z,x)$ are at most $C$ times their values at the point with the same $u,Omega$ and with the radius $N_0$. In that row the integral is $ls sf(y,x)$ by the first part, and $dif mu$ contains the factor $r^(-2) dif r$. So the contribution is $ls (N_0\/H) sf(y,x)$. Finally $Lambda(y,x)>=c thin r_y r_x\/N_0^2$ and $r_y r_x<=N_0^2$, so that all terms are $ls (N_0\/H) sf(y,x)$. For $N_0<=H<=C' N_0$ the factor $N_0\/H$ is bounded from below.
]

*Two-line sets.* Let $G$ be a connected graph, where all detectors are one point $0$. For a set $S$ of interaction points let $E(S)$ be the number of lines that leave it and $I(S)$ the number of lines inside, so that $E(S)=4|S|-2I(S)$. This is an even number, and it is not zero for nonempty $S$ that are not joined to anything else. A _two-line set_ is a nonempty $S$ with $E(S)=2$. It is _simple_ if it does not fall into two parts when one inner line is cut.

#lemma("lem:nested", title: "chains of simple sets")[
  Two simple two-line sets are disjoint or nested. Every two-line set is a chain of simple ones, joined by single lines.
]
#proof[
  Let $S$ and $S'$ be two-line sets with nonempty $A=S without S'$, $B=S inter S'$ and $C=S' without S$. Count each line by its ends: $E(S)+E(S')$ is $E(B)+E(S union S')$ plus twice the number of lines between $A$ and $C$, and it is $E(A)+E(C)$ plus twice the number of lines from $B$ to the outside of $S union S'$. All these $E$ are at least 2 and $E(S)+E(S')=4$, or $S union S'$ is everything and has no outer lines, which is impossible for a set of interaction points in a connected graph with detectors. So there are no lines of the two kinds, and $E(A)=E(B)=E(C)=2$. Let $a$ be the number of lines between $A$ and $B$, $a'$ the one between $B$ and $C$, and $e$ the one from $A$ to the outside. Then $a+a'=2$, $a+e=2$ and $a'+e=E(S)=2$, so $a=1$. So $S$ falls into the parts $A$ and $B$ when one line is cut, and is not simple.

  If a two-line set falls into two parts when one line is cut, then the numbers $E$ of the parts add up to 4. Both are even, so each part is a two-line set, with the cut line as one of its outer lines. The second claim follows by induction.
]

Let $S$ be simple, with the outer lines ending at $z$ and $z'$ in $S$. Replace every maximal chain of smaller simple sets inside $S$ by one line, a _dressed line_. The points that are left form the _skeleton_ $overline(S)$. It contains $z$ and $z'$, still has four lines at every point, and has $E(overline(S))=2$. Every proper nonempty subset $B$ of $overline(S)$ has $E(B)>=4$, since otherwise its points would belong to a smaller two-line set.

#lemma("lem:trees", title: "one line to spare")[
  Let $overline(S)$ have at least two points, and remove any one of its lines. The remaining lines form two disjoint spanning trees of $overline(S)$.
]
#proof[
  $overline(S)$ has $2|overline(S)|-1$ lines inside, and a proper subset $B$ has at most $2|B|-2$. After the removal every subset $B$ has at most $2(|B|-1)$ lines inside. By the theorem of Nash-Williams @nash the lines form two forests. Together they have $2(|overline(S)|-1)$ lines, so both are spanning trees.
]

This line to spare is the reason for the growth: it can be as large as $R$. If one line is soft, we remove it, and nothing is lost.

#framed[
  *Definition.* A kernel $K(z,z')$ is _tame_ if it is a sum of kernels of two kinds. The first kind is bounded by $ls integral product_(e in tau) Lambda_e^2$, where $tau$ is a tree that connects $z$, $z'$ and finitely many other points, over which one integrates with $dif mu$. The second kind is $kappa(z) delta(z,z')$ with $|kappa| ls 1$, where $delta$ belongs to $dif mu$.]

#lemma("lem:tame", title: "tame kernels")[
  For a tame kernel $integral Lambda(y,z) K(z,z') Lambda(z',x) dif mu(z) dif mu(z') ls sf(y,x)$. The same is true if one of the functions $Lambda$ is replaced by $sf$. If one of the integration points has $max(r,|u-u_y|)>=H>=N_0$, there is an additional factor $(N_0\/H)^c$ with $c>0$.
]
#proof[
  For the second kind this is @lem:comp (c). For the first kind integrate over the points outside the path in $tau$ from $z$ to $z'$, beginning at the ends of the tree. Each integral is $ls 1$ by @eq:row. Then integrate along the path from $z'$ to $z$ with @lem:comp (a). What remains is $integral Lambda(y,z) Lambda(z,x) dif mu(z)$. For the last statement, some step on the way to the far point increases $max(r,|u-u_y|)$ by a factor of at least $(H\/N_0)^c$. This step gives the factor, by @lem:comp or by @eq:row.
]

= The flat chain <sec:flat>

Now we turn to groups with two outer lines. In flat space a chain of such groups is an explicit function. In this section we find its form, and then we write the chain near the hole as the flat chain plus corrections. This is an exact identity (@prop:exp), and it is the center of the proof.

*Flat space.* In the coordinates $u,r,Omega$ the metrics outside the hole and of flat space are
$ g=-(1-1/r) dif u^2-2 dif u dif r+r^2 dif Omega^2 , quad quad g_mk=-dif u^2-2 dif u dif r+r^2 dif Omega^2 . $
They have the same volume, the same time translations and the same outgoing light rays, and every causal curve of $g$ is causal for $g_mk$. We identify points with the same $(u,r,Omega)$. The massless vacuum of flat space has $hat(W)_mk=r r'\/(4pi^2 s)$ with $s$ from @eq:s and the usual prescription. Let
$ cal(P)=r^3 square_g r^(-1) , quad quad cal(P)_mk=r^3 square_mk r^(-1)=r^2 (partial_r^2-2partial_u partial_r)+Delta_(S^2) , quad quad B=cal(P)-cal(P)_mk=-r^(-1) (r partial_r-1)^2 . $
The last equation is an exact computation. The operators are symmetric with respect to $dif mu$. Let $A$ and $A_mk$ be the lines $hat(W)$ and $hat(W)_mk$ with all orderings: they are matrices, whose indices say whether a point stands to the left or right in the operator product, and compositions include the sum over the index and the sign of the point. With a suitable normalization $cal(P)A=A cal(P)=1$ in the exterior and $cal(P)_mk A_mk=A_mk cal(P)_mk=1$.

#lemma("lem:diff", title: "lines")[
  Let $R_0>=R_5$. For two points with $r>=R_0$ and $t>=-2c_0 r$ the difference $A-A_mk$ is soft.
]
#proof[
  If $|Delta u|>c_1 m$, both lines are $ls Lambda<=C$ by @lem:line. Otherwise $hat(W)=hat(W)_B+J$ with $|J|ls 1$. By (F) the difference $hat(W)_B-hat(W)_mk$ consists of a function that is $ls 1$, of a logarithm with a bounded coefficient, and of
  $ (r r')/(4pi^2) (a/s_B-1/s) , quad quad a=1+O(1\/m) , quad quad |s_B-s|<=C s_0\/m , $
  see @eq:sB. The bounds hold for derivatives in the cells as well. After smearing, inverse powers of $s$ and $s_B$ count like inverse powers of $s_0$ by @lem:line (iii) and its proof. So the last term is $ls r r'\/(s_0 m)=Lambda\/m<=1$. Since $r r'\/s_0=Lambda$ is at least a constant for $|Delta u|<=c_1 m$ and small angles, and both lines are bounded otherwise, the difference is $ls sf$.
]

*Self-energies.* For a simple two-line set $S$ let $Sigma_S (z,z')$ be the contribution of $S$ without its two outer lines, integrated over all points except $z,z'$ and summed over their positions. Let $Sigma_S^mk$ be the same expression in flat space, with integrations over all of flat space.

#prop("prop:flat", title: "chains in flat space")[
  Let $S_1,...,S_j$ be simple two-line sets, $j>=1$. The chain $A_mk Sigma_1^mk A_mk Sigma_2^mk dots.c Sigma_j^mk A_mk$ exists and is $r r'\/s$ times a polynomial in $log s$, with the prescriptions of a line. If the two outer lines of $S$ end at the same point of $overline(S)$ and $overline(S)$ is this point, then $Sigma_S^mk=0$. For all other $S$ and separated points $Sigma_S^mk$ is $(r r'\/s)^3$ times a polynomial in $log s$.
]
#proof[
  _Existence._ Let the points of a set $B$ of inner points move away to the distance $ell$. Counting powers gives $ell^(4|B|)$ for the integration, $ell^(-2)$ for each of the $I(B)$ lines inside and for each of the $E(B)$ lines that leave $B$. The sum of the exponents is $4|B|-2I(B)-2E(B)=-E(B)<=-2$. This holds for every $B$, so the integrals over the inner points of one simple set converge absolutely at Euclidean points, by Weinberg's theorem. Coinciding points are treated by renormalization, which respects Poincaré covariance and scaling up to logarithms for each graph. The values at all orders of the operators are the boundary values of these functions. The Wightman and Green functions of the massless theory are constructed in this way in @duch. For the chain use momentum space. By the second part of the proof the time-ordered function $Sigma_i^mk$ is, without the factors $r r'$, equal to $p^2$ times a polynomial in $log(p^2-i 0)$. So the time-ordered chain is $(p^2-i 0)^(-1)$ times a polynomial in $log(p^2-i 0)$. This is a distribution, because its degree in $p$ is $-2>-4$. The other orders are its boundary values in position space.

  _Form._ The result is Lorentz invariant and satisfies the spectrum condition, so for separated points it is a function of $s$. It is homogeneous up to logarithms. Without the factors $r r'$ the degree in length is $-2$ for the chain and $-6$ for $Sigma_S^mk$. The scale transformations act on the finite-dimensional space spanned by such a function. So it is a power of $s$ times a polynomial in $log s$, which gives the form. The time-ordered chain is determined by its values at separated points, because $s^(-1) log^i s$ has only one extension that is homogeneous up to logarithms. In the exceptional case $Sigma_S^mk$ is a multiple of the $delta$ function. The factor has the degree $-2$ in length up to logarithms, and it depends on no length. So it vanishes.
]

*The expansion.* Let $theta$ be a smooth function of $r$ and $t\/r$ with $theta=1$ for $r>=2R_0$, $t>=-c_0 r$ and $theta=0$ for $r<=R_0$ or $t<=-2c_0 r$. Consider a chain of simple sets $S_1,...,S_j$ in the true spacetime. For each of them write
#eqn("eq:split", $ Sigma_i=theta Sigma_i^mk theta+Delta_i . $)
Let $D_+$ stand for the flat chains of @prop:flat with at least one self-energy. In products of several $D_+$ the sets $S_i$ are distributed in their order in all possible ways.

#prop("prop:exp", title: "expansion around the flat chain")[
  Let $F=[cal(P)_mk,theta]-theta B$, let $F^*=[theta,cal(P)_mk]-B theta$ be its transpose, and
  $ H=(theta^2-1)cal(P)_mk+F theta+F A F^* . $
  The sum of all chains in which every $Sigma_i$ is replaced by $theta Sigma_i^mk theta$ or $Delta_i$ is
  $ D&=tilde(D)+tilde(D) Delta tilde(D)+tilde(D) Delta tilde(D) Delta tilde(D)+dots.c , \
    tilde(D)&=A+(theta+A F^*) (D_+ + D_+ H D_+ + D_+ H D_+ H D_+ +dots.c) (theta+F A) . $
]
#proof[
  This is algebra with formal power series that count the self-energies. The first equation orders the chain by its factors $Delta$. For the second one write $Sigma$ for the sum of the $Sigma_i^mk$ and put $h=theta A theta-A_mk$ and $S=Sigma+Sigma A_mk Sigma+dots.c$, so that $D_+=A_mk S A_mk$ and $S=cal(P)_mk D_+ cal(P)_mk$. Then
  $ tilde(D)=A+A theta (Sigma+Sigma theta A theta Sigma+dots.c) theta A=A+A theta (S+S h S+S h S h S+dots.c) theta A . $
  Now $cal(P)_mk theta A=theta cal(P)_mk A+[cal(P)_mk,theta]A=theta+F A$, because $cal(P)_mk A=1-B A$. In the same way $A theta cal(P)_mk=theta+A F^*$. Therefore
  $ cal(P)_mk h cal(P)_mk=(theta+F A) theta cal(P)_mk-cal(P)_mk=theta^2 cal(P)_mk+F(theta+A F^*)-cal(P)_mk=H . $
  Insert $S=cal(P)_mk D_+ cal(P)_mk$ everywhere.
]

The gain is that no self-energy of flat space appears alone. The factors $D_+$ are explicit and no larger than a line, up to logarithms, and between them stand only the small operators $H$ and the corrections $Delta$.

#lemma("lem:chain2", title: "dressed lines")[
  Suppose that all $Delta_i$ in @eq:split are tame. Then $D ls Lambda$. If $theta=1$ at both ends, then $D-D_mk$ is soft, where $D_mk$ is the same chain in flat space. If the integration points of the terms with $H$, $F$ or $Delta$ are restricted as in @lem:tame, there is the additional factor given there.
]
#proof[
  By @prop:flat and @lem:line (iii) $D_+ ls Lambda$, and the same holds for $A$. We go through the operators between them. All their derivatives can be put on the explicit functions $D_+$, because $F$ and $B$ stand next to at least one of them.

  _The term $B$._ For the explicit functions $r partial_r$ costs at most a factor $ls 1$, since $|r partial_r s|<=C s_0$. So $D_+ theta B theta D_+$ and similar terms are $ls integral Lambda r_z^(-1) Lambda dif mu(z)$, and @lem:comp (c) applies.

  _The commutators._ The function $[cal(P)_mk,theta]$ is supported where $R_0<=r<=2R_0$, or where $-2c_0 r<=t<=-c_0 r$. In the first region all its coefficients are bounded and all lines are soft. In the second region the points are early points of the age $m tilde r$, and the operator is a sum of terms with coefficients of the size of $m partial$ and $1$, smooth on the scale $m$. By @lem:earlyn, and by the remark on explicit lines after it, the integral over such a group is estimated with the lines after the rotation. These lines are soft, and derivatives $m partial$ cost only a constant.

  _The term $(theta^2-1)cal(P)_mk$._ Here $cal(P)_mk D_+$ is $r_z^3 r_x s^(-2)$ times a polynomial in $log s$, or a sum of such a term and a multiple of $delta$, which has no effect worse than that of the second kind of tame kernels. The point $z$ has a radius of at most $2R_0$ or is early. In both cases the kernel is $ls Lambda(z,x)$: in the first one $r_z^3 r_x\/s_0^2<=C r_z r_x\/s_0=C Lambda$ because $r_z^2<=C s_0$, with $r$ replaced by 1 for small radii, and in the second one $r_z^2<=C m^2<=C|s|$ after the rotation, so that it is at most $C r_z r_x\/|s| ls Lambda_m$. So @lem:comp (c) applies again.

  Hence all terms of $tilde(D)$ except $A$ and $theta D_+ theta$ are $ls sf$. Terms with several factors $H$ are integrated one after the other, because $sf<=Lambda$. The terms with $Delta$ are $ls sf$ by @lem:tame. If $theta=1$ at both ends, then $D$ differs from $D_mk$ by these terms and, for $j=0$, by $A-A_mk$, which is soft by @lem:diff.
]

= Clusters with dressed lines <sec:near>

A dressed line is not multiplied with other lines at its inner points, but at its ends it is. If both ends are close to each other, the product has to be renormalized, and points of the chain can be close to them as well. This section shows that dressed lines can still be estimated like ordinary ones. A composite graph and the word _dominated_ were defined in @sec:graph.

== Separated ends

#lemma("lem:mark", title: "marked points")[
  Consider a family as in @lem:fam with $k=1$, $I=I_1$ and $I'=I'_1$, and mark one point $y in I$ and one point $x$ in $I'$ or $I$. Evaluate the family at covectors of the following kind: $-c_w$ at the points $w in I$ and $c_w$ at the points $w in I'$, with $c_w in cone$, and in addition $xi$ at $y$ and $eta$ at $x$. Let $epsilon>0$. The family decays rapidly in $|xi|+|eta|+sum |c_w|$ in each of the following cases.
  + $x in I'$, $xi$ is outside a neighborhood of $cone without {0}$, and $|eta|<=epsilon^(-1)|xi|$.
  + $x in I'$, $eta$ is outside a neighborhood of $-cone without {0}$, and $|xi|<=epsilon^(-1)|eta|$.
  + $x in I$, $eta$ is outside a neighborhood of $cone without {0}$, and $|xi|<=epsilon|eta|$, where $epsilon$ is small, depending on the neighborhood.
  If only one of the two points is in the cluster, the same holds without the other covector.
]
#proof[
  As in the proof of @lem:fam we have to show: if a sum of covectors of lines and of renormalized products has the given form, then $xi$, $eta$ and all $c_w$ vanish. The decay is then uniform by compactness, because all conditions are closed and homogeneous.

  _From the left._ Let $P$ be the set of all points of $I$ at one place, chosen such that no other point of $I$ lies in its causal past. Earlier points of $I$ stand to the left, and all points of $I'$ stand to the right of $I$, also those at the same place. So $P$ stands to the left of all points outside $P$, and the covectors at $P$ of the lines to these points add up to some $k in cone$, which is zero only if all of them vanish. The renormalized product inside $P$ adds only covectors with the sum zero. So the sum of the given covectors over $P$ is $k$. If $P$ contains no marked point, then $k=-sum c_w in cone inter (-cone)={0}$, and all $c_w$ with $w in P$ vanish. If $P$ contains one marked point with the covector $zeta$, then $zeta=k+sum c_w in cone$. If $zeta$ is outside a neighborhood of $cone without {0}$, then $zeta=0$, and again everything at $P$ vanishes. Remove $P$ and repeat.

  _From the right._ In the same way let $P$ be a set of points of $I'$ at one place without other points of $I'$ in its causal past. It stands to the right of all others. Without a marked point all $c_w$ in $P$ vanish, and with one $eta=-k-sum c_w in -cone$.

  In case (i) argue from the left. All covectors on $I$ vanish, also $xi$. So $eta=0$, and the argument from the right gives $c_w=0$ on $I'$. In case (ii) argue first from the right. Then $eta=0$, hence $xi=0$, and the rest follows from the left. In case (iii) suppose that there is a nonzero solution for every $epsilon$. The solutions have a limit after normalization, and this limit is a nonzero solution with $xi=0$. The argument from the left with the marked point $x$ gives $eta=0$ and $c_w=0$ on $I$, and the argument from the right gives $c_w=0$ on $I'$. This is a contradiction.
]

The conditions on the size cannot be dropped. If all covectors on $I$ vanish, those on $I'$ need not vanish: two points of $I'$ on a light ray can carry $c$ and $-c$, and one of them can be the marked point $x$. So the frequencies at $y$ and $x$ have to be estimated together.

#lemma("lem:sep", title: "separated ends")[
  Let $D(y,x)$ be an expression with two fixed points, built from local interactions with a sum over the positions of all other points. If it is dominated by $P(y,x)$, it has the property (L) with the bound $P$.
]
#proof[
  _The position of $x$._ No causal curve leads from $x$ to $y$. Consider $x$ together with the points in its causal future. The sum over all their positions, including that of $x$ with its sign, vanishes by @lem:contour (ii). So the two positions of $x$ give the same function. This holds after the integration over all other points, not for each choice of cells.

  _What has to be shown._ Let $y$ stand first. Let $b(xi,eta)$ be the average of $D$ over the cells of $y$ and $x$ with the weights $h e^(-i xi dot)$ and $h' e^(-i eta dot)$. We show for all $N$ and $N'$, with $p$ independent of them, that $b$ is
  $ ls (1+|xi|+|eta|)^(-N) P quad "for" xi in.not cone , quad quad ls (1+|xi|)^(p+N') (1+|eta|)^(-N') P quad "for all" xi . $
  This is (L), since the decay in $eta$ gives the derivatives in $x$. By the last paragraph we may compute $b(xi,eta)$ with $x$ first or with $x$ last, and choose this for each pair $(xi,eta)$, but then for all composite graphs at once.

  _The covectors._ Integrate over the clusters in their order. Earlier clusters give smooth weights. A line that leaves a point on the left has there frequencies in $cone$, and on the right in $-cone$, up to rapidly decreasing terms. So the coefficient functions are evaluated at covectors as in @lem:mark. The cone in @lem:mark can be taken slightly smaller than the one in (L), so that $xi in.not cone$ is outside a neighborhood of it. Without any condition the coefficient functions are bounded by powers of $1+|xi|+|eta|$.

  _Large $|eta|$._ Let $|eta|>=epsilon^(-1)|xi|$. If $eta in.not -cone$, put $x$ last. If $eta in -cone$, then $eta$ is outside a neighborhood of $cone without {0}$, and we put $x$ first. By @lem:mark (ii) or (iii) all terms in which $y$ and $x$ are in one cluster decay rapidly in $|xi|+|eta|$. If they are in different clusters, the cluster of $x$ gives the decay in $eta$ and the one of $y$ at most a power of $1+|xi|$. Since $|xi|<=epsilon|eta|$, both estimates hold in this region, for all $xi$.

  _Small $|eta|$._ Let $|eta|<=epsilon^(-1)|xi|$. The second estimate is trivial here. For $xi in.not cone$ put $x$ last. The first estimate follows from @lem:mark (i), or for different clusters from the decay in $xi$ that the cluster of $y$ gives.
]

*Consequence.* @lem:sep completes the proof of @lem:chain2. There $D$ is written with the lines $A$ and $D_+$, the operators $F$ and $H$, and the corrections $Delta_i$. In a cluster the explicit functions $D_+$ are $R$ times a bounded family with the decay of @lem:fam, because @lem:state covers the explicit lines. The factors of the chain are joined at single points, and the arguments in @lem:mark apply to their product. So $D$ is dominated by the integrals that were estimated there.

== Cutting a chain

#lemma("lem:cut", title: "cutting a line")[
  Let $ell$ be a line of a graph $G$ between the points $y$ and $z$. On the set $y!=z$ the coefficient function of $G$ is the product of the line $ell$ and the coefficient function of $G$ without $ell$, for all positions of the points.
]
#proof[
  If $y$ and $z$ stand on different sides, this is Wick's theorem. Let both stand on the right, and consider a configuration with $y!=z$. By symmetry we may assume that $y$ is not in the causal past of $z$. Let $K$ be the set of points of $G$ in the causal future of $y$, including $y$. Then $z in.not K$, and no point of $K$ lies in the causal past of a point outside $K$. The same is true in a neighborhood of the configuration. By causal factorization, graph by graph, the coefficient function is there the product of those of the two groups and of the lines between them. The line $ell$ is one of them, and the two groups are the same for $G$ and for $G$ without $ell$.
]

This holds although points of the chain may coincide with other points of the graph. No choice of the renormalization is involved.

Consider a dressed line $D$ with the simple sets $S_1,...,S_j$, $j>=1$, and with the ends $y$ and $x$. Let $z$ be the point of $S_1$ to which the line from $y$ leads, and let $D'$ be the rest of the chain after $Sigma_1$, so that $D=A Sigma_1 D'$ and $cal(P)D=Sigma_1 D'$. For a smooth function $nu(z)$ with compact support we have (@fig:cut)
#eqn("eq:cut", $ D=A nu Sigma_1 D'+E , quad quad E=(1-nu(y))D+A[cal(P),nu]D . $)
Indeed $A nu Sigma_1 D'=A nu cal(P)D=A cal(P) nu D-A[cal(P),nu]D$, and $A cal(P)=1$. Since $nu$ has compact support, there are no boundary terms.

#figure(kind: image, placement: auto, caption: [The two terms of @eq:cut for a chain with both ends in one cluster (inner circle). The function $nu$ is one inside the outer circle. (a) The first point $z$ of the chain is near. The points of the first simple set, here a sunset, become points of the graph. The thick line is the rest of the chain. (b) What is left is supported where $nu$ changes. There $z$ is joined to $x$ by the whole dressed line. This term is a smooth function of $y$ and $x$.])[
  #grid(columns: (1fr, 1fr), align: center,
    box(width: 170pt, height: 122pt)[
      #ring(70pt, 54pt, 22pt, 0.8pt + soft) #ring(70pt, 54pt, 50pt, (paint: soft, thickness: 0.6pt, dash: "dashed"))
      #arc(60pt, 60pt, 62pt, 20pt, 0pt, col: blue)
      #arc(62pt, 20pt, 146pt, 24pt, -9pt) #arc(62pt, 20pt, 146pt, 24pt, 0pt) #arc(62pt, 20pt, 146pt, 24pt, 9pt)
      #arc(146pt, 24pt, 80pt, 60pt, 8pt, col: orange, w: 2.4pt)
      #vtx(60pt, 60pt, $y$, dx: -10pt, dy: -2pt) #vtx(80pt, 60pt, $x$, dx: 2pt, dy: 4pt)
      #vtx(62pt, 20pt, $z$, dx: -10pt, dy: -5pt) #vtx(146pt, 24pt, $z'$, dx: 5pt, dy: -5pt)
      #place(dx: 64pt, dy: 110pt, text(9pt)[(a)])
    ],
    box(width: 170pt, height: 122pt)[
      #ring(70pt, 54pt, 22pt, 0.8pt + soft) #ring(70pt, 54pt, 50pt, (paint: soft, thickness: 0.6pt, dash: "dashed"))
      #arc(60pt, 60pt, 105pt, 18pt, 0pt, col: blue)
      #arc(105pt, 18pt, 80pt, 60pt, 12pt, col: orange, w: 2.4pt)
      #vtx(60pt, 60pt, $y$, dx: -10pt, dy: -2pt) #vtx(80pt, 60pt, $x$, dx: 2pt, dy: 4pt)
      #vtx(105pt, 18pt, $z$, dx: 5pt, dy: -8pt)
      #place(dx: 64pt, dy: 110pt, text(9pt)[(b)])
    ])
] <fig:cut>

#lemma("lem:edge", title: "the remainder is smooth")[
  Let $y$ and $x$ lie in the same cluster at the radius $R$, and let $nu$ be one on a sufficiently large enlargement of the cluster, zero outside of a larger one, and smooth on the cells. If $D$ has the property (L) with the bound $Lambda$, then $E(y,x)$ is the same for all positions of $y$ and $x$, and it is a smooth function on the cluster with the bound $ls R$.
]
#proof[
  Since $nu(y)=1$, we have $E(y,x)=sum plus.minus integral A(y,z)[cal(P),nu]_z D(z,x) dif mu(z)$, with the sum over the two positions of $z$. Only cells $zeta$ at the edge contribute, where $nu$ is not constant. The cluster consists of at most $n$ cells that are linked by $K$-enlargements. So if $nu$ is one on the $C n K$-enlargement, then $zeta$ is separated from the cells of $y$ and of $x$, and there cannot be causal curves both from $zeta$ to the cluster and back, because $u$ and $v$ would increase along them by more than the size of the cluster.

  If no causal curve leads from $2zeta$ to the cluster, neither $A(y,z)$ nor $D(z,x)$ depends on the position of $z$, by (L). The two terms cancel. Otherwise none leads from the cluster to $2zeta$. Then the positions of $y$ and $x$ do not matter. If $z$ stands first, then $A(y,z)$ and $D(z,x)$, as functions of $z$, have frequencies in $cone$ up to rapidly decreasing terms. The weight is smooth in $z$, so the sum of the two frequencies has to be small, up to rapidly decreasing terms, and hence each of them. So the integral over $z$ converges absolutely in the frequencies, and by (L) the result is smooth in $y$ and in $x$. If $z$ stands last, take the complex conjugate cone.

  The size follows from the coordinates of the cell. With $rho=r\/R$ and $vartheta=R^(1\/2)Omega$ the operator $cal(P)=r^2 (-2partial_u partial_r+(1-1\/r) partial_r^2)+Delta_(S^2)$, up to terms of lower order, has coefficients $ls R$, and so has $[cal(P),nu]$. The measure of the cells is $ls R^(-2)$, and each of the two lines is $ls Lambda<=C R$. The product is $ls R$. For clusters near the hole all these numbers are bounded, and the argument is the same with $R=1$.
]

== Chains with both ends in one cluster

Let $cal(S)$ be the skeleton of a simple set, with fixed $z,z'$, or the skeleton of a graph with detectors. Its lines are ordinary or dressed. The points inside its dressed lines are called _hidden_. For a line $e$ between two points $Lambda_e$ is their $Lambda$, and for a loop at a point $w$ we put $Lambda_e=r_w$ and $sf_e=1$. Lines to detectors have $D$ in place of $Lambda$.

#lemma("lem:near", title: "clusters with dressed lines")[
  Suppose that the corrections $Delta_i$ of all simple sets in the chains of $cal(S)$ are tame. Fix the cells of the points of $cal(S)$, and integrate over all hidden points.
  + The contribution of these cells is dominated by $product_e Lambda_e$.
  + Let all these cells lie in the region $theta=1$. The difference between the contribution and the one of the same cells in flat space is dominated by $sum_f sf_f product_(e!=f) Lambda_e$, where $f$ runs over the lines of $cal(S)$ between its points.
]

_Idea of the proof._ A chain with both ends in one cluster is opened at its first point $z$ with @eq:cut. If $z$ is far from the ends, the rest of the chain is a smooth function by @lem:edge. If $z$ is near, the points of the first self-energy become ordinary points of the graph. This does not increase the bound, because of the line to spare. After finitely many steps no dressed line has both ends in one cluster, and then @lem:fam and the property (L) are sufficient. For (ii) one does the same in both spacetimes and exchanges the factors one after the other. The proof is in @app:near.

= Self-energies <sec:self>

The expansion around the flat chain is useful only if the corrections $Delta_S$ are tame. This is now proved by induction.

#prop("prop:tame", title: "corrections are tame")[
  For every simple two-line set $S$ the kernel $Delta_S=Sigma_S-theta Sigma_S^mk theta$ is tame.
]
#proof[
  We use induction over the number of points of $S$. The chains inside $S$ consist of smaller simple sets, whose corrections are tame. So @lem:near applies to $cal(S)=overline(S)$, in the true spacetime and in flat space.

  _At least two points in $overline(S)$, one of them with $theta<1$._ This point has a radius of at most $2R_0$, or it is early. All lines that end at it are soft, and there is at least one, because $overline(S)$ is connected. By @lem:near (i) both $Sigma_S$ and $theta Sigma_S^mk theta$ are dominated by the integral of the product of all $Lambda_e$. Remove one soft line. By @lem:trees the others form two spanning trees, and
  #eqn("eq:amgm", $ product_(e in tau_1) Lambda_e product_(e in tau_2) Lambda_e<=1/2 product_(e in tau_1) Lambda_e^2+1/2 product_(e in tau_2) Lambda_e^2 . $)
  This is a tame kernel of the first kind. An early group with several points counts as one point. If its points are identified, each tree becomes a connected graph that contains all points. Every closed path in it passes through the group. So one can remove lines that end at the group until a tree is left, and these lines are soft.

  _At least two points in $overline(S)$, all with $theta=1$._ By @lem:near (ii) the difference is dominated by a sum of products in which one line is soft. We remove this line and conclude as before.

  _One point in $overline(S)$._ This is the only case in which both outer lines end at the same point $z$: otherwise $overline(S)$ without $z$ would have two outer lines. The point carries a dressed loop, and $Sigma_S=kappa(z)delta(z,z')$. In flat space it vanishes by @prop:flat. If $theta(z)=1$, then $|kappa| ls sf_f=1$ by @lem:near (ii). If $theta(z)<1$, then $|kappa| ls Lambda_f<=C$ by @lem:near (i) for bounded radii, and for early points because all lines at $z$ are soft. So the kernel is tame of the second kind.
]

@lem:chain2 now holds without assumptions: lines that contain vacuum self-energies obey the same bounds as lines without them, up to logarithms.

= Detectors at a finite distance <sec:proof>

This section proves @thm:fin. All tools are ready. The two spanning trees bound the integral over the positions of the points. Distant and early points contribute little, and near the hole the free field has reached the Unruh state.

*The bound.* A product of connected parts is treated factor by factor. Let $G$ be connected, and let $overline(G)$ be its skeleton: all maximal chains of simple two-line sets are replaced by dressed lines. If no interaction point is left, the graph is one dressed line between two detectors. The detectors are near the hole, so it is $ls 1$ by @lem:chain2. The far points have the factor of @lem:tame with $N_0<=C$.

Otherwise every nonempty set $B$ of points of $overline(G)$ has $E(B)>=4$, and so at most $2|B|-2$ lines inside. By the theorem of Nash-Williams the lines between interaction points can be divided into two forests. The graph is connected, so they can be extended to spanning trees $tau_1,tau_2$ of $overline(G)$ with the point $0$. By @lem:near (i) the contribution of $overline(G)$ is dominated by the product of all $Lambda_e$ and $D$, with dressed lines in place of lines. Let $n_e=1$ if $e$ belongs to both trees or ends at $0$, and $n_e=2$ otherwise. Since $D<=1$, the product of all lines is
$ ls product_(i=1,2) product_(e in tau_i) Lambda_e^(n_e\/2)<=1/2 sum_(i=1,2) product_(e in tau_i) Lambda_e^(n_e) . $
Integrate over the points, beginning at the ends of the tree, with the point $0$ as the root. By @eq:row and $integral_"row" D dif mu ls 1\/R$ the steps on the path to a point at the radius $R$ give at most $ls 1\/R$. The same is true for an early group with its age $m$ in place of $R$, where the first factor is even $1\/(m+T)$. For late points with $|u-T|>=H$ one step on the path from the root has $|Delta u|>=H\/n$. By @eq:lam this step or the radius gives a factor $ls H^(-c)$. Together:

#framed[
  _Tails._ The part of $omega_T^((n))(A)$ in which some integration point has a radius, an age or a distance $|u-T|$ of at least $H$ is at most $C H^(-c)$, uniformly in $T$ and $L$.]

The logarithms in the sign $ls$ are absorbed by a smaller $c$. For points inside chains the claim follows from @lem:tame. Here the integration points are those that are left after the expansion of @prop:exp; the flat chains $D_+$ are explicit functions and contain no integration. The sum over $H=1,2,4,...$ shows that $omega_T^((n))(A)$ is bounded.

*Switching on.* Let $L>=C T$. All points with $t>=-2c_0 r$ in the causal past of the detectors have $r<=C T$, and the interaction is fully switched on there. By causality the expectation value does not change if the interaction is modified outside this past. So we may assume that it is fully switched on at all points with $t>=-2c_0 r$, and that the switching function is smooth on the scale $m$ at early points. This was used in @sec:self: without it, $Delta_S$ would not be small at late points with $t< -L$. Now $L$ enters only through early points of an age comparable to $L$. They contribute at most $C L^(-c)$, and the limit $L->infinity$ exists.

*The interacting Unruh state.* Put $N(z)=max(r_z,1+|u_z-T|)$, with $sigma$ in place of $u$ at bounded radius. Let $chi$ be a smooth function with $chi=1$ on $[0,1]$ and $chi=0$ on $[2,infinity)$. After the expansion of @prop:exp let $omega_T^((n))(A;H)$ be the part in which every integration point carries the factor $chi(N(z)\/H)$. For fixed $H$ and large $T$ it contains only late points, at which $theta$ depends on $r$ alone. The star does not occur in it. The state enters through the lines and loops at points of one bounded set that is moved by the time $T$. So by (C) and (E) the limit
$ omega_U^((n))(A;H)=lim_(T->infinity) omega_T^((n))(A;H) $
exists, and it is the same finite sum of integrals with $hat(W)_U$ in place of $hat(W)$. The tails are at most $C H^(-c)$ uniformly in $T$. This passes to the limit: $|omega_U^((n))(A;H)-omega_U^((n))(A;H')|<=C H^(-c)$ for $H'>=H$. Hence
$ omega_U^((n))(A)=lim_(H->infinity) omega_U^((n))(A;H) $
exists. This is the definition of the interacting Unruh state. It uses only $W_U$ and the geometry outside the hole, and the interaction acts at all times.

The function $sigma$ in $N(z)$ is regular at the horizon, and so are all other cut functions and cells of this paper. This is important. A cut as a function of $r-1$ or of the static time $t$ near the horizon would leave a potential in the radial equation that does not become weaker at larger depth, see @sec:obst.

No switching function occurs here. In the Unruh state it would need an argument of its own, because the thermal part $J$ is not analytic on the scale $m$, so that the rotation in the proof of @lem:earlyn is not possible. We do not claim that every way to switch on the interaction in the Unruh state leads to $omega_U^((n))$. For the late times of a collapse this is not needed.

*Late times.* Let $H=T^eta$ with a small $eta>0$. The tails of both states are at most $C H^(-c)$. All other points have $N(z)<=2H$. There $|hat(W)-hat(W)_U|<=C H^C T^(-2)$, with the same bound for derivatives in the cells and for the loops, by (B), (C) and (E). The number of cells and all other factors are at most $C H^C$, and the flat chains are the same for both states. So the difference is at most $C H^C T^(-2)+C H^(-c)$. For small $eta$ this is at most $C T^(-c')$.

So $omega_U^((n))$ is the limit of $omega_T^((n))$. The limit does not change if $T$ is replaced by $T+a$, so it is invariant under translations in time. The field equation and the commutation relations of the interacting field hold in every $omega_T$, and hence in $omega_U$. #h(1fr) $square$

= Detectors near null infinity <sec:inf>

This section proves @thm:conv and @thm:lim. The new difficulty is that the lines to the detectors are long and contain self-energies all along the way. We show that these can be collected exactly in the two-point function $G$ of flat space.

== Far flat legs <sec:far>

The function $D$ of @eq:lam is the bound for a line to a detector at a bounded radius. Up to a constant it is $Lambda(z,x_0)$ for a point $x_0$ with $u=T$, $r=1$. Put $N(z)=max(r_z,1+|u_z-T|)$. The cutoff $theta$ of @eq:split is one for $r>=2R_0$, $t>=-c_0 r$, so in particular at the detectors.

We say that $z$ is in the _near zone_ if $|u_z-T|<=K$ and $X\/K<=r_z<=K X$, with a large constant $K$. Outside the near zone the cells of $z$ and of all detectors are in different clusters. Recall that the sign $ls$ also allows factors $X^epsilon$. We write $O_(ls) (b)$ for a function that is $ls b$.

#lemma("lem:leg", title: "far flat legs")[
  For $i>=0$ let $G_i (z,x)=r_z r_x s^(-1) log^i s$, and let $G_i (z;f)$ be this function with $partial_(u_x)$, averaged over $x$ with the weight of @eq:N.
  + Outside the near zone $G_i (z;f)$ is $ls D(z)$ in the sense of the property (L). In the near zone the integral of $Lambda(z,x)$ over $x$ with the weight of @eq:N is $ls 1<=C D(z)$.
  + Let $N(z)<=X\/K$. Put $sigma=r_z Q\/2-(u_x-u_z)$ with the prescription of $s$. Then
    $ G_i (z;f)=integral f(u_x-T,Omega_x) thin rho(a) thin partial_(u_x) [r_z/(2sigma) log^i (2a X sigma)] dif u_x dif a dif Omega_x+O_(ls) (N(z)/X D(z)) , $
    and the main term is $ls D(z)$ as well.
]
#proof[
  Write $Delta u=u_x-u_z$, $Delta r=r_x-r_z$, let $m$ and $M$ be the smaller and the larger one of $r_z$, $r_x$, and $s_0=r_z r_x\/Lambda=(M+|Delta u|)(1+|Delta u|+m Q)$. We have $s=r_z r_x Q-Delta u(Delta u+2Delta r)$, so
  $ partial_(u_x) s=-2(Delta u+Delta r) , quad quad |partial_(u_x) s|<=C(M+|Delta u|)=C s_0/(1+|Delta u|+m Q) . $
  By @lem:line (iii) inverse powers of $s$ count like inverse powers of $s_0$ in the sense of (L), and powers of $log s$ are free. So $partial_(u_x) G_i$ is $ls Lambda\/(1+|Delta u|+m Q)$. The weight in @eq:N is a probability measure in $r_x$ times a bounded function of $u_x$ and $Omega_x$. Because of
  $ integral (m dif Q)/((1+|Delta u|+m Q)^2)<=C min(1/(1+|Delta u|),m/((1+|Delta u|)^2)) $
  the average is $ls (1+|Delta u|)^(-1) min(1,m\/(1+|Delta u|)) M\/(M+|Delta u|)$. For $r_z<=r_x$ the second factor is at most $C r_z\/(r_z+|Delta u|)$. For $r_z>r_x$ this is true for the third one. Since $|Delta u-(T-u_z)|<=C$, this gives (i) outside the near zone. In the near zone no derivative is needed: the integral of $Lambda$ over the angles is $ls 1$, and $D(z)>=c$.

  (ii) We have $s=2r_x sigma+Delta u(2r_z-Delta u)$. Relative to $s_0>=c thin r_x (1+|Delta u|+r_z Q)$ the second term is at most $C(r_z+|Delta u|)\/r_x<=C N(z)\/X$. The same holds for its derivatives in the cells and for the derivative with respect to $u_x$. Insert this into $s^(-1) log^i s$ and use the estimate of (i) for the difference. The main term has the same form as in (i), with $s_0$ replaced by $r_x (1+|Delta u|+r_z Q)$.
]

#lemma("lem:Z", title: "the factor")[
  Let $G(z;f)$ be the function $G$ of @eq:G with $partial_(u_x)$, averaged as in @eq:N, and let
  $ g(z;f)=1/(4pi^2) integral f(u_x-T,Omega_x) thin partial_(u_x) r_z/(2sigma) thin dif u_x dif Omega_x $
  be the same for the free vacuum and a detector at null infinity. Then $G(z;f)=g(z;Z_X f)+O_(ls) (N(z) D(z)\/X)$ for $N(z)<=X\/K$, at every order in $lambda$ and for both orders of the two operators. Moreover $g(z;log^i (-partial_u) f)$ is $ls D(z)$ for every $i$.
]
#proof[
  Let first $x$ stand to the left of $z$. Then $u_x$ has the imaginary part $-i 0$, and $sigma=i a$ with $a=i(u_x-u_z-r_z Q\/2)+0$. By @eq:Z, which extends to $"Re" (e^(i alpha) sigma)>0$ if one rotates the path of $k$,
  $ 1/sigma P(ell+log sigma)=1/(i a) P(ell+(i pi)/2+log a)=1/i integral_0^infinity e^(-k a) Z(ell+(i pi)/2-log k) dif k . $
  Here $e^(-k a)$ is a multiple of $e^(-i k u_x)$. The operator $log partial_u$ multiplies $e^(-i k u)$ by $log k-i pi\/2$, see @eq:logd. So the right side is $Z(ell-log partial_(u_x))$ applied to $1\/sigma$. If $x$ stands to the right, take the complex conjugate. The operator $log partial_u$ is real, so it is the same in both cases. Now insert $ell=log(2a X)$, move the operator to $f$, integrate over $a$, and use @lem:leg (ii). The last claim follows from @lem:leg (ii) as well, because by the triangular form of @eq:Z the functions $Z=(ell-log k)^i$ with $ell=0$ correspond to combinations of $sigma^(-1) log^j sigma$, $j<=i$.
]

== The exact chain, seen from far away <sec:chain>

We recall the expansion of @prop:exp. $A$ is the free line in the true spacetime and $A_mk$ the one in flat space, both as matrices of all orderings, and $D_+$ is the sum of all flat chains with at least one self-energy, so that
$ G=A_mk+D_+ . $
Let $F$, $F^*$, $H$ and $tilde(D)$ be as in @prop:exp, and let $D$ be the sum of all chains. All expressions are power series in $lambda$. In a graph the skeleton is given and we need the terms of $D$ with a given order; the next statement is an identity between power series in the self-energies, so it can be used graph by graph.

#prop("prop:out", title: "all dependence on the detector is in G")[
  Put $cal(N)=D_+ + D_+ H D_+ + D_+ H D_+ H D_+ +dots.c$ and $cal(L)=(theta+A F^*)(1+cal(N)H)$. For points $x$, $x'$ with $theta=1$
  $ tilde(D)(dot,x)=cal(L)G(dot,x) , quad quad D(dot,x)=(1+D Delta)cal(L)G(dot,x) , quad quad D(x',x)=G(x',x)+(G cal(K) G)(x',x) , $
  with $cal(K)=H+H cal(N)H+cal(L)^* (Delta+Delta D Delta)cal(L)$, where $cal(L)^*$ is the transpose of $cal(L)$.
]
#proof[
  By @prop:exp $tilde(D)=A+(theta+A F^*)cal(N)(theta+F A)$, and $A theta cal(P)_mk=theta+A F^*$. Multiply the last equation by $A_mk$ from the right. There are no boundary terms, because the support of $theta$ and the causal past of $x$ have a compact intersection. At points $x$ with $theta=1$ this gives
  #eqn("eq:A", $ A(dot,x)=(theta+A F^*)A_mk (dot,x) . $)
  The definition of $H$ says $F(theta+A F^*)=H-(theta^2-1)cal(P)_mk$. With @eq:A
  $ (theta+F A)(dot,x)=1+F(theta+A F^*)A_mk (dot,x)=1+H A_mk (dot,x) , $
  because $(theta^2-1)cal(P)_mk A_mk=theta^2-1$ vanishes at $x$. So
  $ tilde(D)(dot,x)=(theta+A F^*)[A_mk+cal(N)+cal(N)H A_mk] (dot,x) . $
  Now $cal(N)=D_+ +cal(N)H D_+$. So the bracket is $A_mk+D_+ +cal(N)H(A_mk+D_+)=(1+cal(N)H)G$. This is the first claim, and the second one follows from $D=tilde(D)+D Delta tilde(D)$.

  For the third one multiply the first claim from the left by $delta(x',dot)$. The transpose of @eq:A is $A(x',dot)=A_mk (theta+F A)(x',dot)$. The transpose of the definition of $H$ gives $(theta+F A)F^*=H-cal(P)_mk (theta^2-1)$, because $H=cal(P)_mk (theta A theta-A_mk)cal(P)_mk$ is symmetric, see the proof of @prop:exp. So $A F^* (x',dot)=A_mk H(x',dot)$, and
  $ tilde(D)(x',x)=(1+A_mk H)(1+cal(N)H)G=G+(A_mk+cal(N)+A_mk H cal(N))H G=G+G(H+H cal(N)H)G . $
  In the last step $cal(N)=D_+ +D_+ H cal(N)$ was used. Finally $D=tilde(D)+tilde(D)(Delta+Delta D Delta)tilde(D)$, and $tilde(D)(x',dot)=G cal(L)^* (x',dot)$.
]

The formula is exact. As an identity between power series in the self-energies it holds for each order of the simple sets in a chain, and the sum over all chains gives the full series $G$ at the end. The operators $cal(L)$, $Delta$, $D$ and $cal(K)$ do not contain the detectors. True lines to the detectors do not occur any more, only the explicit function $G$.

#lemma("lem:dressed", title: "dressed legs")[
  Let $D(y;f)$ be a dressed line from $y$ to the detector @eq:N.
  + $D(y;f)$ is $ls D(y)$ outside the near zone, uniformly in $X$, and in the near zone the integral of the bound over $x$ is $ls D(y)$. The part in which an integration point $z$ of the operators in @prop:out has $N(z)>=H>=N(y)$ has the additional factor $(N(y)\/H)^c$.
  + For two detectors $G cal(K) G$ is $ls 1$, and the part with $N(z)>=H$ is $ls H^(-c)$.
  + Both statements remain true if $G(z;f)$ is replaced by $g(z;log^i (-partial_u) f)$.
]
#proof[
  By @lem:leg and @lem:Z the last factor $G(z;f)$ is $ls D(z)=Lambda(z,x_0)$. So the estimates in the proof of @lem:chain2 for a dressed line between $y$ and the fixed point $x_0$ apply. We go through the terms. The operators $B$ in $F$, $F^*$ and $H$ give $integral Lambda(y,z) r_z^(-1) D(z) dif mu(z) ls sf(y,x_0)<=C D(y)$. The commutators with $theta$ live at bounded radii or at early points, where all lines are soft. In $(theta^2-1)cal(P)_mk G$ the function $cal(P)_mk G$ is $r_z^3 r_x s^(-2)$ times a polynomial in $log s$, up to $delta(z,x)$, which does not contribute because $theta(x)=1$. For $r_z<=2R_0$ this is $ls D(z)$ by @lem:line (iii) and @lem:leg. For an early point $z$ of the age $m$ use the rotation in @lem:earlyn. By @app:explicit $|s|>=c Theta^2 (m+|u_x|)(m+|u_x|+r_x)$ on the rotated path, and $r_z<=C m$. So the additional factor $r_z^2\/|s|$ is at most $C Theta^(-2)$, and $cal(P)_mk G$ has the same bound as $G$. The operators $Delta$ are tame. The composition with a tame kernel is $ls sf(y,x_0)$ by @lem:tame. The factors for distant points are given by the same lemmas with $N_0=max(r_y,1,1+|u_y-T|)=N(y)$, and $N_0<=C$ if both ends are detectors. In the near zone the integral over $x$ is done at the end, and @lem:leg (i) gives the bound.
]

== Proof of @thm:lim and @thm:conv <sec:proofinf>

*Order.* By @lem:contour the clusters with the detectors stand inside, and all other clusters that contribute act from outside. In the last step, for the clusters with detectors, products of several $overline(upright(T))$ and $upright(T)$ occur, and all other functions are smooth. These products are bounded families by @lem:fam. So the bound for graphs holds as before.

*The skeleton.* Let $G_0$ be a connected graph with the detectors $x_1,...,x_k$ and with interaction points. Replace all maximal chains of simple two-line sets by dressed lines. If no interaction point is left, then $k=2$, the graph belongs to the dressed line $D(x_1,x_2)$, and by @prop:out its part in $cal(E)_(T,X)$ is a part of $G cal(K) G$. Otherwise all nonempty sets of points of the skeleton have $E>=4$. The bounds of the dressed lines inside the skeleton, also if their ends are in one cluster, are those of @lem:near. For the lines to the detectors take @lem:dressed (i). If the end $y$ is in the near zone, @lem:near applies with $x_i$ as a further point, and the integral over $x_i$ gives $ls 1<=C D(y)$. Nothing has to be renormalized at $x_i$: only one line ends there, and after the integration with the smooth weight of @eq:N it is a smooth function of its other end, for every order of the operators. So the graph is dominated by
#eqn("eq:pos", $ integral product_"lines" Lambda_e product_(i=1)^k D(y_i) product dif mu . $)
This is the same positive integral as for detectors at a bounded radius. It does not contain $X$. By the argument with two spanning trees in @sec:proof it is $ls 1$, and the part in which a point of the skeleton has $N(z)>=H$, or an early group has an age of at least $H$, is $ls H^(-c)$.

Together with @lem:dressed: let a _visible point_ be a point of the skeleton or an integration point of the operators in @prop:out and in @prop:exp. Then:

#framed[
  _Tails._ The part of $cal(E)^((n))_(T,X)$ in which some visible point has $N(z)>=H$ is at most $C_epsilon (X H)^epsilon H^(-c)$, uniformly in $T$ and $L$. The factor $X^epsilon$ is absent if the functions $G(z;f)$ are replaced by $g(z;log^i (-partial_u) f)$.]

Here $X^epsilon$ comes from the powers of $log s$ in $G$. After the replacement there is no $X$ left.

*Switching on.* Let $L>=C(X+T)$. As in @sec:proof we may assume, by causality, that the interaction is fully switched on at all late points. So $L$ enters only through early points of an age comparable to $L$. These parts are tails with $H=c L$. So the limit $L->infinity$ exists.

*Large radius.* Let $H=X^eta$ with a small $eta>0$. Insert smooth functions of $N(z)\/H$ for all visible points. If a visible point has $N(z)>=H$, the contribution is $O(X^(-c))$. Otherwise no visible point is in the near zone. Every detector occurs in exactly one factor $G(z;f_i)$, and $N(z)<=2H$ there. By @lem:Z this factor is $g(z;Z_X f_i)$ up to $ls X^(-1+eta) D(z)$. After the replacement remove the restriction to $N(z)<=H$. This changes the result again by $O(X^(-c))$, since the coefficients of $Z_X$ are only powers of $log X$. The result is $cal(E)_T (Z_X f_1,...,Z_X f_k)$, where $cal(E)_T$ is the same sum of graphs with $g(z;f_i)$ in place of $G(z;f_i)$. By the remark on tails it is bounded uniformly in $T$, for the functions $log^i (-partial_u) f$ as well. This proves part (i) of @thm:lim. At the order zero only $A=A_mk+A_mk H A_mk$ is left for $k=2$, where $H$ is taken without interaction. By @prop:out this is the free two-point function of the detectors, and for $X->infinity$ its difference to the vacuum is the one in (iii).

*Late times.* Define $cal(E)_U$ and $cal(E)_(U,X)$ as in @sec:proof: restrict all visible points to $N(z)<=2H$, let $T->infinity$ at fixed $H$ and $X$, and then $H->infinity$. The limits exist, because the bounds on the tails are uniform in $T$, and they have the same tails. Now let $H=T^eta$. The tails of $cal(E)_T$ and $cal(E)_U$ are at most $C T^(-c)$. For the other visible points $N(z)<=2H$, and there $|hat(W)-hat(W)_U|<=C H^C T^(-2)$ with all derivatives in the cells, also for loops. The functions $g$, $F$, $H-F A F^*$ and $Sigma^mk$ are the same for both states. Replace the lines $A$ one after the other. The number of cells and all other factors are at most $C H^C$. So the difference is at most $C H^C T^(-2)+C T^(-c)$. In the Unruh state all graphs are invariant under translations in time and do not contain the star. This proves part (ii).

*Proof of @thm:conv.* The coefficients of $Z_X$ are polynomials in $log X$. So @thm:lim gives
$ |cal(E)^((n))_(T,X)|<=C(1+log X)^p , quad quad |cal(E)^((n))_(T,X)-cal(E)^((n))_(U,X)|<=C(1+log X)^p T^(-c)+C X^(-c) . $
If $X>=T$, the last term is at most $C T^(-c)$. For $X<=T$ apply the argument for late times to $cal(E)_(T,X)$ itself, with $H=T^eta$. The tails are $ls X^epsilon T^(-eta c)$, and $X^epsilon<=T^epsilon$. The other visible points have $N(z)<=2H$. If $X>2K H$, none of them is in the near zone. Then the detectors enter only through $G(z;f)$, which is the same for both states, and the lines $A$ differ by $C H^C T^(-2)$. If $X<=2K H$, all points and all detectors lie in the region $N(z)<=C H$, and all lines differ by $C H^C T^(-2)$, also those to the detectors. So the bound $C T^(-c)$ holds in both cases with some $c>0$. For $k=2$ the vacuum part is
$ integral.double f_1 f_2 rho rho partial_u partial_(u') G . $
It does not depend on $T$ and is the same for both states. Integrate over the angle between the two detectors first. Since $r r' s^(-1) log^i s$ is the derivative of $log^(i+1) s\/(i+1)$ with respect to $Q$, only the value at $Q=0$ is left, up to $O(X^(-1) (1+log X)^p)$. There $s=-Delta u(Delta u+2Delta r)$ with $Delta r$ of the order $X$, and the integral is a polynomial in $log X$ up to $O(X^(-1) (1+log X)^p)$. Products of connected parts are treated factor by factor. #h(1fr) $square$

As a by-product, $omega^((n))_(T,X)$ is a polynomial in $log X$ up to $O(X^(-c))$, uniformly in $T$, and its coefficients converge at the rate $T^(-c)$.

== The algebra near null infinity <sec:alg>

This part proves @thm:alg. First we show that the excess does not depend on the order in which the detectors stand in the product. Then we compute the vacuum part. For a function $h$ of $u$ and $Omega$ let $tilde(h)(k,Omega)=integral h thin e^(i k u) dif u$. The vacuum part of the free field at null infinity is
#eqn("eq:W0", $ cal(W)_0 (f,h)=1/(4pi) integral dif Omega integral_0^infinity k thin tilde(f)(-k,Omega) thin tilde(h)(k,Omega) dif k , $)
and Fourier's formula gives $cal(W)_0 (f,h)-cal(W)_0 (h,f)=i/2 integral f thin partial_u h dif u dif Omega$.

#lemma("lem:order", title: "the order of the detectors")[
  At every order in $lambda$ the numbers $cal(E)_T (h_1,...,h_k)$ and $cal(E)_U (h_1,...,h_k)$ with $h_i in cal(V)$ do not change if the detectors are exchanged. If all $h_i$ are real, they are real.
]
#proof[
  $cal(E)_U$ is the limit of $cal(E)_T$, so it is enough to consider $cal(E)_T$.

  _Places._ The product of $k$ interacting fields is a product of the factors $overline(upright(T))_1, upright(T)_1, overline(upright(T))_2, upright(T)_2,...,overline(upright(T))_k, upright(T)_k$, and the detector $i$ belongs to $upright(T)_i$. So every interaction point has $2k$ possible places. In @sec:proofinf the visible points have $N(z)<=2H$ with $H=X^eta$, up to tails. Along causal curves $v$ does not decrease. It is at most $T+C H$ at these points and at least $T+2X-C$ at the detectors, so none of these points lies in the future of a detector. Hence a point at the place $upright(T)_i$ stands to the right of the detector $i$, and one at $overline(upright(T))_i$ stands to the left of it. So for every place of $z$ the function $g(z;h_i)$ in $cal(E)_T$ depends only on whether $z$ stands to the left or to the right of the detector $i$. The hidden points of the flat chains are not restricted, and they can lie in the future of a detector. This does no harm, since $G$ depends only on the order of its two ends.

  _Inner pairs._ Between the detectors $i$ and $i+1$ there are the two places $upright(T)_i$ and $overline(upright(T))_(i+1)$. We call them an inner pair. Both stand to the right of the detectors $1,...,i$ and to the left of the others. A function of a point and its place is called _balanced_ if it has the same value at the two places of every inner pair. So $g(z;h_i)$ is balanced. An operator is called balanced if it maps balanced functions to balanced functions, and if the two places of an inner pair cancel in the sum over the place of the integration point whenever the other point stands outside this pair. Sums and products of balanced operators are balanced.

  The operators in @prop:out are balanced. For local operators, such as $F$, $F^*$ or multiplication by $theta$, this is clear. Consider $A(y,z)$, integrated over $z$ with a balanced function. The two places of a pair have opposite signs. If $y$ stands outside the pair, $A(y,z)$ is the same for both places of $z$, and they cancel. If $y$ stands at one of the places of the pair, the difference of the two values of $A(y,z)$ is $hat(W)(z,y)-hat(W)(y,z)$ if $z$ is later than $y$ and zero otherwise. This is the same for both places of $y$. For self-energies, summed over the places of their hidden points, the claim says that $upright(T)(e^(-i lambda V')) thin overline(upright(T))(e^(i lambda V'))=1$ for every local interaction $V'$. This holds graph by graph, see @lem:contour (iii).

  _The legs._ Multiply $g(z;h_i)$ by $chi(N(z)\/H)$, which does not depend on the place. By the bound on the tails the error vanishes for $H->infinity$, for each order of the detectors. By @prop:out the dressed leg of the detector $i$ is $psi_i=(1+D Delta)cal(L)chi g(dot;h_i)$. It is a smooth function, and it is balanced.

  _Only a compact region matters._ Let $cal(Q)$ be the causal past of the support of $chi(N(z)\/H)$. Outside $cal(Q)$ the function $psi_i$ does not vanish, but there it has the same value at all $2k$ places. To see this, let $f$ be a balanced function with this property, and compare the values of $A f$ at two neighboring places of $y$. At an inner pair they agree, since $A f$ is balanced. At the places $overline(upright(T))_i$ and $upright(T)_i$ they differ only by an integral over points $z$ in the future of $y$, in which the same two places of $z$ occur with opposite signs. If $y$ lies outside $cal(Q)$, so do these $z$, and the two terms cancel. For self-energies use $overline(upright(T))(e^(i lambda V')) thin upright(T)(e^(-i lambda V'))=1$ in the same way. So the property is preserved by all operators in $psi_i$, and $chi g$ has it because it vanishes outside $cal(Q)$. Therefore interaction points outside $cal(Q)$ cancel by @lem:contour (ii). At finite $L$ the points that are left lie in $cal(Q)$ and after the time $-2L$, that is, in a compact region, and all expressions below are finite sums of distributions with compact support.

  _Graphs whose skeleton has no interaction point._ Here $k=2$, and the contribution is the sum over the places in $(chi g(h_1)) thin cal(K) thin (chi g(h_2))$. Both $chi g(h_1)$ and $cal(K) chi g(h_2)$ are balanced. So the two places of an inner pair cancel.

  _All other graphs._ Now the legs $psi_i$ end at a skeleton with dressed lines. Let $Sigma$ be the sum of the self-energies of all simple sets, and put $psi_i^0=psi_i-A Sigma psi_i$. This is a balanced function, it also has the same value at all places outside $cal(Q)$, and $psi_i=psi_i^0+A Sigma psi_i^0+A Sigma A Sigma psi_i^0+dots.c$. By (G) a chain is the product of its self-energies and of the lines between them. So the sum over all skeletons with dressed lines and with the legs $psi_i$ is the sum over all connected graphs with ordinary lines and with the legs $psi_i^0$, except for the chains between two legs, which are treated as before. The sum over all connected graphs is the coefficient of $t_1 dots.c t_k$ in the logarithm of the expectation value of
  $ overline(upright(T))_1 upright(T)_1 dots.c overline(upright(T))_k upright(T)_k $
  without detectors, where in the interaction at every place $phi$ is replaced by $phi+sum_i t_i psi_i^0$ (up to the factor $r$), with the values of the functions $psi_i^0$ at this place. The new interaction is a polynomial in $phi$ with smooth coefficients. At the two places of an inner pair the coefficients agree, and therefore $upright(T)_i overline(upright(T))_(i+1)=1$. Only $overline(upright(T))_1$ and $upright(T)_k$ remain.

  So in all cases only points contribute that stand to the left of all detectors or to the right of all detectors. The expression contains the functions $g(z;h_i)$ for these two places and the sum over all ways to attach the detectors. It does not contain their order. Complex conjugation reverses the order of all operators. So for real $h_i$ the values are real.
]

The lemma says that far detectors do not notice in which order they are read, except through the vacuum. The reason is simple. A commutator travels forward in time from one detector to the other, and on this way it meets only flat space. Everything that depends on the hole has happened before.

#prop("prop:vac", title: "the vacuum part")[
  The vacuum part of the expectation value of $N_X (f)N_X (h)$ is, at every order in $lambda$ and for test functions $f$, $h$,
  #eqn("eq:vX", $ cal(W)_X (f,h)&=1/(4pi) integral dif Omega integral_0^infinity k thin v_X (k) thin tilde(f)(-k,Omega) thin tilde(h)(k,Omega) dif k+O(X^(-1) (1+log X)^p) , \
    v_X (k)&=integral.double rho(a)rho(b) "Re" Z(log (2 X|a-b|)/k+(i pi)/2) dif a dif b . $)
  There is exactly one series $Y_X=1+sum_(n>=2) lambda^n Y_n (log X-log(-partial_u))$ with real polynomials $Y_n$ such that
  $ cal(W)_X (f,h)=cal(W)_0 (Y_X f,Y_X h)+O(X^(-1) (1+log X)^p) . $
]
#proof[
  _The integral over the angle._ The vacuum part is the integral of $f h rho rho thin partial_u partial_(u') G$. Fix the direction $Omega$ of the first detector. For the second one $dif Omega'=1/2 dif Q dif phi.alt$ with the azimuth $phi.alt$, and the average of $h$ over $phi.alt$ is a smooth function of $Q$. Let $overline(P)$ be an antiderivative of $P$, so that $r r' s^(-1) P(log s)=partial_Q overline(P)(log s)$. Integrate by parts in $Q$. This leaves the value at $Q=0$, the value at $Q=4$, and an integral that contains the derivative of $h$. All of them carry the derivatives $partial_u partial_(u')$, and we leave one of these on $overline(P)$. Up to powers of logarithms, and after smearing, $partial_u overline(P)(log s)$ is at most $C(1+|Delta u|+X Q)^(-1)$. The integral over $Q$ and the value at $Q=4$ are therefore $O(X^(-1) (1+log X)^p)$. So
  $ cal(W)_X (f,h)=-1/(4pi) integral f(u,Omega)h(u',Omega) rho(a)rho(b) thin partial_u partial_(u') overline(P)(log s)|_(Q=0) dif u dif u' dif a dif b dif Omega , $
  up to $O(X^(-1) (1+log X)^p)$.

  _The value at $Q=0$._ There $s=(i Delta u)(i(Delta u+2 Delta r))$ with $Delta r=X(a-b)$. The operator on the left has $u-i 0$, so both factors have a positive real part. Hence
  $ log s=log(i Delta u)+log(2X|a-b|)+(i pi)/2 "sgn"(a-b) , $
  up to a term that is $O(X^(-1) (1+log X))$ after the integration over $a$ and $b$. By @eq:Z with $sigma=i Delta u$
  $ -partial_u partial_(u') overline(P)(ell+log sigma)=integral_0^infinity k thin e^(-i k Delta u) Z(ell-log k) dif k . $
  Exchange of $a$ and $b$ gives the complex conjugate of $Z$, and both have the same weight. This is @eq:vX.

  _The factor $Y_X$._ The operator $log(-partial_u)$ multiplies $tilde(h)(k)$ by $log|k|+(i pi\/2) "sgn" k$. Let $y=1+sum lambda^n Y_n$ and $ell=log X-log k$. The claim is
  $ y(ell+(i pi)/2) thin y(ell-(i pi)/2)=v_X (k) , $
  where the right side is a series $1+sum_(n>=2) lambda^n v_n (ell)$ with real polynomials $v_n$. At the order $n$ this says that $2 cos(pi/2 dif/(dif ell)) Y_n$ is equal to $v_n$ minus the sum of $Y_m (ell+i pi\/2) Y_(n-m) (ell-i pi\/2)$ over $0<m<n$. This sum is real, because $m$ and $n-m$ give complex conjugates. On polynomials the cosine is one plus an operator that lowers the degree. So it is invertible, and there is exactly one solution $Y_n$, and it is real.
]

*Proof of @thm:alg.* Let $R_X=Z_X Y_X^(-1)$. All these operators are series in $lambda$ with polynomials in $log X$ and $log(-partial_u)$ as coefficients. They map $cal(V)$ into itself, commute, and are real. For $h_1,...,h_k in cal(V)$ let
#eqn("eq:late", $ late_(T,X) (n(h_1) dots.c n(h_k))=sum_"partitions" product_J [cal(E)_T (R_X h_J)+cal(W)_0 (h_J)] , $)
where $J$ runs over the sets of a partition of ${1,...,k}$, the arguments $h_J$ stand in their given order, and $cal(W)_0$ occurs only if $J$ has two elements. If two neighbors $h_i$ and $h_(i+1)$ are exchanged, then by @lem:order only the terms with $J={i,i+1}$ change, and by @eq:W0 the change is the one that the commutator @eq:ccr requires. So @eq:late is a linear functional on $Alg$. Define $late_(U,X)$ in the same way with $cal(E)_U$. This gives (iv).

_Part (i)._ The expectation value of the product is the sum over all partitions of the products of $cal(E)_(T,X) (f_J)$ and, for two elements, of $cal(W)_X (f_J)$. By @thm:lim $cal(E)_(T,X) (f_J)=cal(E)_T (Z_X f_J)+O(X^(-c))$, and $Z_X=R_X Y_X$. By @prop:vac $cal(W)_X (f_J)=cal(W)_0 (Y_X f_J)+O(X^(-c))$. The other factors are at most powers of $log X$, uniformly in $T$.

_Part (ii)._ By @thm:lim (ii) $cal(E)_T$ and $cal(E)_U$ differ by $O(T^(-c))$, also on $cal(V)$, and the coefficients of $R_X$ are polynomials in $log X$. $cal(E)_U$ and $cal(W)_0$ are invariant under translations, and the operators commute with these. At the order zero $R_X=1$. By @thm:lim (iii) the two-point function is then the one of the free Unruh state, and there are no other connected functions.

_Part (iii)._ Let $late^0$ be the order zero of $late_(U,X)$. It is quasi-free. Expand $h$ in spherical harmonics, let $Gamma_l (k)$ be the probability that a wave passes from the hole to infinity, and $n_k=(e^(4pi k)-1)^(-1)$. Then
#eqn("eq:pos0", $ late^0 (n(h)^* n(h))=1/(4pi) sum_(l m) integral_0^infinity k [(1+Gamma_l (k)n_k)|tilde(h)_(l m) (k)|^2+Gamma_l (k)n_k |tilde(h)_(l m) (-k)|^2] dif k . $)
For $k>0$ we have $Gamma_l (k)>0$, since otherwise a solution of the radial equation would vanish at the horizon together with its derivative. So @eq:pos0 is the square of a norm on $cal(V)$, given by a weight that is positive for almost all $k in RR$. The same is true for the tensor products of this norm. Every $B in Alg$ has a unique normal-ordered expansion with symmetric kernels $beta_j in cal(V)^(times.o j)$, $j=0,1,...$, and $late^0 (B^* B)=sum_j j! thin norm(beta_j)^2$. This is positive for $B!=0$. For a series $B$ with the first coefficient $B_m$ the first coefficient of $late_(U,X) (B^* B)$ is $late^0 (B_m^* B_m)=b_0>0$, at the order $2m$. The others are real, because $overline(late_(U,X) (B))=late_(U,X) (B^*)$: the operators are real, $cal(E)_U$ is real and symmetric, and $overline(cal(W)_0 (f,h))=cal(W)_0 (overline(h),overline(f))$. #h(1fr) $square$

A series $b_0+b_1 lambda+dots.c$ with $b_0>0$ has a real square root. So $late_(U,X) (B^* B)$ is the square of a real series, which is the usual meaning of positivity for formal power series. For $T<infinity$ the same proof works for every given $B$, if $T$ is large enough that $late^0$ at the time $T$ is positive on $B_m$.

*No normalization removes the radius.* Suppose that the detectors are multiplied by a real operator that commutes with translations in time. At the frequency $k$ it is a number $m(k)$, which may depend on $X$ and $lambda$. The commutator of two detectors is then multiplied by $|m|^2 v_X$. The free excess $cal(E)_U$ at the order zero is an integral over $k$ of $tilde(f)(-k)tilde(h)(k)$ with the weight $k Gamma_l n_k$, so at this order the excess is multiplied by $|m|^2|zeta_X|^2$, where $zeta_X (k)$ is the number that belongs to $Z_X$. Both cannot converge for $X->infinity$ order by order, because
$ (|zeta_X (k)|^2)/(v_X (k))=1-gamma lambda^2 log X/k+dots.c $
does not depend on $m$ and has no limit. Here the dots stand for a constant at the order $lambda^2$ and for higher orders. In @two, where the detectors measure a free field, the excess has the same factor $1-gamma lambda^2 log X$. As we recall in @sec:flux, $gamma lambda^2 log(X\/k)$ is the probability that a quantum has split before it reaches the radius $X$.

*Other weights.* For detectors with different weights $rho$ the excess contains one factor $Z_X$ for each of them, with its own $rho$, and @lem:order holds as before. So the commutators are still numbers. The vacuum part is given by @eq:vX with both weights. We do not need this.

= The energy flux <sec:flux>

The factor $Z_X$ belongs to detectors that count quanta in a given mode. A quantum that splits into three parallel ones is lost for such a detector. Its energy is not lost. So one expects that the energy flux contains no logarithm of the distance. At late times this follows from the conservation of energy, without any estimate at large radius.

Let $T_(mu nu)$ be the stress tensor of the interacting field, with the interaction fully switched on. Hollands and Wald have shown that the time-ordered products can be chosen such that it is conserved at every order @hwt. Let $xi=partial_t$ be the Killing field.

#theorem("thm:flux", title: "the luminosity at every order")[
  + At every order in $lambda$ the expectation value of $T_(mu nu)$, smeared with a test function supported outside the hole and the star and moved by the time $T$, converges for $T->infinity$ to its value in the Unruh state, with an error of at most $C T^(-c)$.
  + In the limit $ell_n=-4 pi r^2 omega_U^((n)) (T^r_(thick thick t))$ does not depend on $r>1$. So the late luminosity $sum_n lambda^n ell_n$ is at every order finite and the same at every radius. It contains no $log r$ and no factor $Z_X$.
  + The numbers $ell_n$ depend on the choice of the renormalization only through the definition of $lambda$.
]
#proof[
  (i) $T_(mu nu)$ is a combination of local Wick polynomials of the interacting field, with derivatives. So the statement is @prop:wick. If the prescription of @hwt differs from ours, the difference amounts to a change of $lambda$ and of the normalization of the field, as in @prop:other, and to a combination of other local Wick polynomials. For these @prop:wick holds as well.

  (ii) The limit is invariant under translations in time and under rotations. The current $J^mu=-T^mu_(thick thick nu) xi^nu$ is conserved, since $nabla_mu T^mu_(thick thick nu)=0$ and $nabla_((mu) xi_(nu))=0$. In an invariant state the terms of $nabla_mu omega_U (J^mu)$ with derivatives in $t$ and in the angles vanish. What is left is $r^(-2) partial_r (r^2 omega_U (J^r))=0$, first in the sense of distributions. So $r^2 omega_U (J^r)$ is constant for $r>1$.

  (iii) A change of the field by a factor does not change $T_(mu nu)$ as an operator, if $T_(mu nu)$ is normalized as the generator of translations. The remaining freedom outside the star consists of multiples of $(nabla_mu nabla_nu-g_(mu nu) square_g) phi^2$ and of functions that are built locally from the curvature. The second kind has no component $T^r_(thick thick t)$, because the metric is invariant under $t->-t$. The first kind contributes $nabla_r nabla_t F=-Gamma^t_(thick r t) partial_t F=0$, where $F=omega_U (phi^2)$ depends on $r$ only.
]

*Remarks.* At the orders $0$ and $1$ the numbers $ell_n$ are those of @one, which were calculated at null infinity: $ell_1\/ell_0=-1.364(2) times 10^(-3)$. In the theorem the limit $T->infinity$ is taken at a fixed radius. We do not claim a bound for the flux that is uniform in the radius at finite $T$. That mode-counting detectors need a factor and the energy flux does not is known from scattering theory with massless particles. The mechanism is the same: by unitarity the spectral density of the flat two-point function is $gamma lambda^2\/M^2$ at order $lambda^2$, so $gamma$ is the probability per unit of $log M^2$ that a quantum turns into three with the total mass $M$. Up to the distance $X$ a quantum of frequency $k$ can reach masses $M^2 gt.tilde k\/X$. This gives $gamma lambda^2 log(X\/k)$, the combination of $log X$ and $log(-partial_u)$ in @eq:ZX.

= Other detectors and other prescriptions <sec:other>

== Wick polynomials

@thm:fin is stated for products of the field. The stress tensor needs more.

#prop("prop:wick", title: "Wick polynomials as detectors")[
  Let $B_1,...,B_k$ be local and covariant Wick polynomials in $phi$ and its derivatives, smeared with test functions that have compact support outside the hole and the star, and moved by the time $T$. Then @thm:fin holds for the expectation value of the product of the corresponding interacting fields.
]
#proof[
  The interacting fields are $S^(-1) upright(T)(S B_j)$. We go through the proof of @thm:fin.

  _Normal ordering._ Write every $B_j$ as a polynomial that is normal ordered in the free state. The coefficients are products of derivatives of the smooth part of the two-point function at coinciding points and of functions of the curvature. At bounded radii they are bounded, and they converge to their values in the Unruh state at the rate $T^(-2)$, as in (E). So we may assume that each $B_j$ is a normal ordered monomial $wick(B_j)$, multiplied by a bounded smooth function. Lines of the free field that begin and end at the same detector do not occur any more. Dressed lines of this kind do occur.

  _The skeleton._ Let the detectors be the point $0$, and let $G$ be a connected graph. The number $E(B)$ for a set $B$ of interaction points is still even, because it is $4|B|-2I(B)$. If the set of all interaction points has only two outer lines, then it is a two-line set, and the graph is a dressed line that begins and ends at $0$, multiplied by free lines between detectors. Otherwise every nonempty set $B$ of points of the skeleton has $E(B)>=4$, so that there are two spanning trees with the point $0$ as before. Further lines at $0$, and also free lines and dressed lines from $0$ to $0$, are not needed for the trees. Each of them is $ls 1$, because the detectors are at bounded radii.

  _Bounds in cells._ We treat the detectors $x_1,...,x_k$ as points of the skeleton with fixed cells near the hole and with a smooth weight, the test function. Now several lines can end at the same $x_j$, and the integral over $x_j$ is common to them. For ordinary lines the necessary bounds are those of @lem:fam, which holds for Wick powers $B_y$ of any degree at each point. For derivatives of the field the axioms of smooth dependence and of scaling are those of @hwt. A derivative changes the power $a$ of $R$, which does not matter at bounded radii. Dressed lines with one or both ends in the cluster of a detector are removed by the steps 1 to 4 in the proof of @lem:near. These steps use only the chain itself, its first skeleton and the weight at its ends. Step 1 replaces the remainder by the function $E(y,x)$, which is smooth by @lem:edge, also for $y=x$. So it covers dressed lines from a detector to itself. In step 3 the new lines are integrated with $y=x_j$ fixed. This gives the bound $ls Lambda(y,x)$, or $ls r_y ls 1$ for $y=x$. A derivative at $x_j$ is put on the test function, on the smooth function $E$, or on ordinary lines in the cluster. Hence @lem:near (i) holds for the graph, with $Lambda(y,x_j)<=C D(y)$ for the lines to the detectors.

  _The end of the proof._ The integral over the trees, the tails, the switching on and the comparison with the Unruh state are the same as in @sec:proof. If the graph is a dressed line from $0$ to $0$, the far points have the factor of @lem:tame with $N_0<=C$.
]

== Every admissible renormalization

The choice (G) does not restrict the theorems.

#prop("prop:other", title: "every admissible renormalization")[
  Let another definition of the Wick powers and time-ordered products be given that satisfies the axioms of Hollands and Wald. Then there are power series $lambda'=lambda+O(lambda^2)$ and $zeta=1+O(lambda)$ with real coefficients such that at every order in $lambda$ the expectation value of $phi(h_1) dots.c phi(h_k)$ in the new definition is $zeta^k$ times the one in the old definition with $lambda'$ in place of $lambda$, up to $C T^(-c)$, and the limits in the Unruh state are related in the same way without an error. In particular @thm:fin holds for every such definition.
]
#proof[
  By the uniqueness theorem @hw2 the new scattering operator is the old one for another local interaction. By locality, covariance and scaling the difference to $lambda phi^4\/4!$ is, where the interaction is fully switched on,
  $ a_1 phi^4\/4!+a_2/2 (nabla phi)^2+a_3 R_g phi^2+a_4 , $
  with real power series $a_1,a_2,a_3=O(lambda^2)$, or $O(lambda)$ for $a_3$, and a function $a_4$. A function drops out, because $S^(-1) dots.c S$ does not contain it.

  _The kinetic term._ It is a vertex with two lines, and up to a derivative it is a multiple of $phi square_g phi$. By (G) a chain of such vertices is a product of lines. The wave operator turns one of its two lines into $delta$, so every vertex only multiplies the line by a constant. The sum over all chains multiplies each line by $(1+a_2)^(-1)$. This is the same as the factor $zeta=(1+a_2)^(-hf)$ for each detector and the coupling $lambda'=(lambda+a_1)(1+a_2)^(-2)$. Where the interaction is being switched on, the same step leaves a term $q phi^2$, where $q$ contains two derivatives of the switching function. So $q$ is of the size $L^(-2)$ and smooth on the scale $L$, for points of an age of the order of $L$. A vertex with two lines and this weight has the same dimension as a vertex $phi^4$. In @lem:earlyn it is allowed as one of the points of a group: for one such point with $l tilde varrho<=C L$ the integral over the position is at most $C varrho^(k_S+1) L^(-2)<=C varrho^(k_S-1)$, as the proof requires. Between two lines it acts like the early terms of the operator $H$ in @prop:exp, which have coefficients of the same size. So by the estimate of the tails these terms are at most $C L^(-c)$, and they vanish in the limit $L->infinity$.

  _The curvature term._ $R_g$ vanishes outside the star. So the vertices $R_g phi^2$ lie at bounded radii at early points, or in the compact region of the collapse. They have two lines and a weight with a spatial volume of order one. In @lem:earlyn they are allowed for the same reason: the integral over the position is at most $C<=C varrho^(k_S-1)$ with $k_S=2$. Between two lines they are a bounded potential at bounded radii, like the operator $B$ in @prop:exp. All these points have $|u-T|>=c T$ for large $T$. So by the estimate of the tails such terms are at most $C T^(-c)$. In the Unruh state of the eternal hole they do not occur.
]

For far detectors the same argument applies to @thm:conv and @thm:lim. The factor $zeta$ and the change of $lambda$ enter the vacuum function $G$ of flat space in the same way, so $Z_X$ is the factor that belongs to the new prescription.

= Is the late radiation thermal? <sec:thermal>

Problem G2 @g2 also asks whether the interaction "changes only grey-body factors or also the thermal spectrum". This section and the next one treat this question. They use the results of the previous sections, but no earlier statement uses them. They are newer than the rest and have been checked less.

_Notation._ In these two sections some letters have a meaning of their own. $N(k)$ is a mean number of quanta, $nu(k)$ the Planck factor, $H$ an energy or a cut in time, $chi$ a wave or a cut function, and $psi$ a wave with a sharp frequency. $bb(T)$ is the reversal of time, and $bb(E)$ the Euclidean black hole.

== The question and the answer

Without interaction the late radiation of a black hole has the mean occupation number
$ N(k)=nu(k) thin Gamma_l (k) , quad quad nu=1/(e^(beta k)-1) , $
where $1\/beta$ is the Hawking temperature and $Gamma_l$ the probability that a quantum sent in from infinity is absorbed. In our units $beta=4pi$. The word thermal needs a definition here. Any function $N(k)$ can be written as $nu(k)$ times something. There are two statements with a content:

- _Kirchhoff's law for the mean._ $N(k)=nu(k) thin A(k)$, where $A(k)$ is the probability that a quantum sent in is absorbed, _in the interacting theory_.
- _Detailed balance._ The probability to emit a set of quanta and the probability to absorb this set are related by the Boltzmann factor $e^(-beta E)$ of the total energy $E$.

For the free field both are true. The relation between emission and absorption by a hole was studied by Bekenstein and Meisels @bm. With an interaction the first one fails and the second one stays true. In two dimensions Leahy and Unruh @lu found already in 1983 that a $lambda phi^4$ interaction destroys the thermal form of the flux if the incoming state is the vacuum, and that detailed balance maintains it if the incoming radiation has the temperature of the hole.

*Setting.* We consider the late, stationary situation. By @thm:fin it does not depend on the collapse. The free field outside the hole has two kinds of incoming quanta for every frequency $k>0$ and every real spherical harmonic: those from the past horizon, with the operators $a$, and those from past infinity, with the operators $c$. In the Unruh state the first ones are thermal, with weight $w^n$ for $n$ quanta, $w=e^(-beta k)$, and the second ones are absent. The outgoing quanta fall into the hole (operators $d$) or reach infinity (operators $b$). We have
#eqn("eq:U", $ vec(d,b)=U vec(a,c) , quad quad U=mat(sans(R)',sans(T);sans(T),sans(R)) , $)
where $sans(R)$ and $sans(R)'$ are the amplitudes of reflection on the two sides and $sans(T)$ is the one of transmission, $|sans(T)|^2=Gamma_l$. The matrix $U(k)$ is unitary, and it is _symmetric_. This is the invariance under time reversal: complex conjugation exchanges incoming and outgoing waves.

The interaction is $lambda integral g(r) phi^4\/4! dvol$ with a smooth function $g$ that does not depend on time. In this section it has compact support in $1<r<infinity$. The interaction at all radii follows in @sec:all. The products are renormalized according to Hollands and Wald @hw1 @hw2 @hwt, and we choose them to be invariant under the reversal of time.#footnote[This is always possible. The time-reversed prescription satisfies the same axioms, and by the uniqueness theorem it differs from the original one by local terms with real coefficients. Take the mean of the coefficients.] Let $S$ be the scattering operator.

*Counting all quanta.* Let $zo(k)$ and $zi(k)$ be functions of the frequency and of the harmonic. We put a counter at future infinity that gives each outgoing quantum the factor $zo$, and we send in from past infinity a state with the weight $zi^n$ for $n$ quanta. So we consider
#eqn("eq:trace", $ cal(Z)[zi,zo]=trace_"in" [w^(N_a) zi^(N_c) thin S^* thin zo^(N_b) thin S] , quad quad chevron.l zo^(N_b) chevron.r_U=(cal(Z)[0,zo])/(cal(Z)[0,1]) . $)
The second formula is the generating function of all counting statistics in the Unruh state: its expansion around $zo=1$ gives the mean numbers and all correlations, and the one around $zo=0$ gives the weights of single events. For an infinitely long time a hole emits infinitely many quanta, and $cal(Z)$ is zero or infinite. The quantity with a meaning is the logarithm per unit of time,
$ Fn[zi,zo]=lim_(tau->infinity) 1/tau log (cal(Z)_tau [zi,zo])/(cal(Z)_tau^0 [0,1]) , $
where $cal(Z)_tau$ belongs to an interaction and to counters that act during the time $tau$, and $cal(Z)^0_tau [0,1]$ is the free trace without counters. It is a constant that does not affect the ratios in @eq:trace. We divide by it because every harmonic contributes the same amount to it, so that the sum over all harmonics is infinite. In perturbation theory it is a sum of connected graphs with one vertex held fixed (@sec:lines).

#theorem("thm:db", title: "detailed balance at every order")[
  Let $1-zo$ and $zeta=zi\/w$ be smooth functions of $k>=0$ that vanish except for finitely many harmonics, with $0<=zo,zeta<=1$, and let $1-zo$ decrease rapidly. Then all coefficients of the power series $Fn[zi,zo]$ in $lambda$ exist, and at every order
  #eqn("eq:db", $ Fn[zi,zo]=Fn[w zo,thin zi\/w] , quad quad "in particular" quad Fn[0,z]=Fn[w z,thin 0] . $)
]

The left side of the last equation describes a hole that radiates into empty space, with a counter that gives every quantum the factor $z$. The right side describes the opposite experiment: quanta are sent in with the weight $(w z)^n$, and one asks that _nothing_ comes out. Compare the coefficients of $z(k_1) dots.c z(k_j)$ in the expansion around $z=0$:

#framed[
  _The weight for the emission of exactly the quanta $k_1,...,k_j$ is $e^(-beta(k_1+dots.c+k_j))$ times the weight for the complete absorption of these quanta._]

This refers to the modes that have a counter. In a mode without a counter $z=1$. There the emitted quanta are not observed, and one sums over all possibilities. On the other side this corresponds to incoming quanta with the thermal weight $w^n$ in this mode. The theorem allows counters in any finite number of harmonics.

Both weights change with $lambda$, and quanta are no longer independent of each other. But the relation between the two does not change, and $beta$ gets no correction. In this sense the interacting hole is a thermal body with exactly the Hawking temperature. The law holds for any strength and form of $g$, order by order.

The mean number is a different matter. Let $r(k)$ be the amplitude that a quantum sent in at the frequency $k$ comes back as the same quantum, defined by $chevron.l [b(k),c^* (k')] chevron.r=r(k) delta(k-k')$. Then $A=1-|r|^2$ is the probability that it does not come back.

#prop("prop:mean", title: "the mean number")[
  At every order in $lambda$
  #eqn("eq:mean", $ N-nu thin (1-|r|^2)=(1+nu)/(4pi k) integral.double chi thin (Sigma^(lt)-e^(-beta k) thin Sigma^(gt)) thin overline(chi') , $)
  where $chi$ is the wave of the incoming quantum with all corrections, and $Sigma^(gt)$ and $Sigma^(lt)$ are the parts of the self-energy that describe the loss and the gain of quanta of frequency $k$. The right side is zero at order $lambda$. It is also zero at every order if the incoming radiation has the temperature of the hole. In the Unruh state it is not zero at order $lambda^2$ in the cases of @tab:mean.
]

#figure(kind: table, placement: none, caption: [The difference $N-nu(1-|r|^2)$ at order $lambda^2$, divided by $gamma lambda^2 nu Gamma_l$, with $gamma=1\/(3072 pi^4)=3.34 times 10^(-6)$. The interaction has full strength for $r<=r_"max"\/2$ and is switched off smoothly up to $r_"max"$. Inner lines have degrees up to 15; with degrees up to 9 the values for $r_"max"=6$ change by less than $10^(-3)$. Numerical values without error bounds.])[
  #set text(9.2pt)
  #table(columns: (1.3fr, 0.8fr, 1fr, 1fr, 1fr, 1fr, 1fr), align: (left, left, right, right, right, right, right), stroke: none, inset: (x: 5pt, y: 4pt),
    table.hline(stroke: 0.8pt),
    table.header([Region], [Degree], [$k=0.1$], [$0.2$], [$0.3$], [$0.4$], [$0.6$]),
    table.hline(stroke: 0.4pt),
    [$r_"max"=6$], [0], [$-1.11$], [$-1.44$], [$-1.62$], [$-1.60$], [$-1.35$],
    [], [1], [$-2.03$], [$-2.82$], [$-3.35$], [$-3.48$], [$-2.22$],
    [$r_"max"=12$], [0], [$-3.99$], [$-4.21$], [$-2.68$], [$-1.74$], [$-1.57$],
    [], [1], [$-100$], [$-100$], [$-85$], [$-35$], [$-2.4$],
    table.hline(stroke: 0.8pt))
] <tab:mean>

The sign is negative in all cases: the hole emits fewer quanta than Kirchhoff's law would give. The reason is the environment. A quantum sent in can be lost because it splits into three, also far from the hole. In equilibrium the reverse process, in which three quanta of the environment combine, makes up for this. Around a hole in empty space these quanta are missing. The large values for degree one at low frequency show this clearly. There the hole itself absorbs almost nothing, $Gamma_1 (0.1)=2 times 10^(-5)$, and the splitting outside dominates $1-|r|^2$.

*Interaction at all radii.* For the actual problem $g=1$ everywhere outside the hole. A number of quanta per mode at infinity then has no limit, because quanta split far away (@sec:inf). But the statement about the state survives. @thm:all says: the late state of the hole is the limit of equilibrium states at exactly the Hawking temperature, conditioned on the event that nothing comes in.

*Answer to the question of G2.* At order $lambda$ only the grey-body factors change, in both senses, and @one contains the numbers. From order $lambda^2$ on, according to @tab:mean, the mean spectrum is no longer the Planck factor times the absorption probability of a single quantum. What is thermal at every order is the complete statistics, in the form @eq:db and @eq:cond, with the unchanged Hawking temperature.

== Lines and graphs <sec:lines>

For a one-particle operator $q$ let $Gamma(q)$ be the operator that acts as $q times.o dots.c times.o q$ on several particles. In the basis $(a,c)$ let
$ n=mat(w,0;0,zi) , quad quad M=U^* mat(1,0;0,zo) U . $
Then $w^(N_a) zi^(N_c)=Gamma(n)$ and $zo^(N_b)=Gamma(M)$, where a factor one stands for quanta that fall into the hole. Let $psi=(psi^up,psi^inn)$ be the waves of the two incoming channels, so that a component of $r phi$ is $integral_0^infinity (4pi k)^(-hf) [e^(-i k t) psi dot vec(a,c)+"h.c."] dif k$. The interaction occurs in $S$, on the branch $+$, and in $S^*$, on the branch $-$. By Wick's theorem for $trace[Gamma(n) dots.c Gamma(M) dots.c]$ the lines are
#eqn("eq:lines", $ W(x,x')=integral_0^infinity (dif k)/(4pi k) [e^(-i k t) psi(x) dot D^(gt) overline(psi(x'))+e^(i k t) psi(x') dot D^(lt) overline(psi(x))] , quad t=t_x-t_(x') , $)
with the matrices
#figure(kind: table, placement: none, caption: none, numbering: none)[
  #table(columns: 3, align: (left, center, center), stroke: none, inset: (x: 9pt, y: 4pt),
    table.hline(stroke: 0.8pt),
    table.header([$x$, $x'$], [$D^(gt)$], [$D^(lt)$]),
    table.hline(stroke: 0.4pt),
    [$x$ on $-$, $x'$ on $+$], [$(1-M n)^(-1) M$], [$n(1-M n)^(-1)$],
    [both on $+$ ($x$ to the left)], [$(1-n M)^(-1)$], [$n M(1-n M)^(-1)$],
    [both on $-$ ($x$ to the left)], [$(1-M n)^(-1)$], [$M n(1-M n)^(-1)$],
    table.hline(stroke: 0.8pt))]
For example, $Gamma(M) A^*_j=sum_l A^*_l M_(l j) Gamma(M)$ gives the first entry. For $zi=0$, $zo=1$ all of them are the two-point function of the Unruh state. On the branch $+$ the products are time-ordered, on the branch $-$ they are ordered in the opposite way. $Fn-Fn_0$ is the sum of all connected graphs without external lines, with the factors $-i lambda$ for vertices on $+$ and $+i lambda$ for vertices on $-$, integrated over all vertices except for the time of one of them. The free part is $Fn_0=-integral (dif k)/(2pi) sum log [determ(1-M n)\/(1-w)]$, where the sum over the harmonics is finite because of the denominator.

#lemma("lem:conv", title: "convergence")[
  Under the assumptions of @thm:db these integrals converge, at every order.
]
#proof[
  _One line._ Smear the ends over a unit of time and over the support of $g$. Then high frequencies and high degrees are suppressed faster than every power, since derivatives of the waves with respect to $k$ grow at most like powers. For low frequencies $psi(x)=O(k)$. A factor $1\/k$ comes from $(1-M n)^(-1)$ if $M n$ has the eigenvalue one at $k=0$. On the corresponding eigenvectors $M$ and $n$ are one at $k=0$, so the terms of order $k^(-1)$ in $D^(gt)$ and $D^(lt)$ are the same. Therefore the integrand of @eq:lines, seen as a function on the whole line with $k<0$ for the second term, is continuous at $k=0$. Its derivative may jump there, or have a logarithm. So the smeared line is at most $C_epsilon (1+|t|)^(-2+epsilon)$ for every $epsilon>0$.

  _Singularities._ $n$ decreases rapidly in $k$. So the lines on one branch differ from those of the vacuum by smooth functions. The line from $-$ to $+$ contains the additional $M$, which differs from one in finitely many harmonics only. It has covectors of positive energy on the left and of negative energy on the right, as before. Hence all products of lines exist, and time-ordered products are renormalized as usual. Cut the time into unit slabs. By causal factorization $S=V_J dots.c V_1 V_0$ with one local factor for each slab, and in $Gamma(n) V_0^* dots.c V_J^* Gamma(M) V_J dots.c V_0$ the factors of the earliest slab stand outside. So all its lines lead to one side and carry energy of the same sign. A local operator suppresses this: its coefficients decrease faster than every power of the momenta, so the integral over them converges. A line that starts as a plane wave in this slab is a smooth function in the later slabs, and its derivatives grow at most like powers of the momentum. So what is left after the integration is smooth in the later slabs. Now take the next factor. The lines from the factors before it are smooth there, so their momenta are damped faster than every power. All its other lines lead to factors that are taken later. These stand on one side again, so the energies have one sign. If the momenta of these lines are much larger than the damped ones, the local operator suppresses them. If not, they are damped as well. So this integral converges too, and the result is again smooth in the slabs that are left. In this way all factors are taken one after the other. A graph is thus at most a constant times $product (1+|t_e|)^(-2+epsilon)$ over the lines between different slabs.

  _Sum over the slabs._ Every group of vertices is joined to the rest by an even number of lines, so by at least two. Sort the time gaps, $delta_1>=delta_2>=dots.c$. If one cuts at the $j$ largest gaps, there are $j+1$ groups and at least $j+1$ lines between them. So the product is at most $(1+delta_1)^(-4+2epsilon) (1+delta_2)^(-2+epsilon) (1+delta_3)^(-2+epsilon) dots.c$, and the sum over all gaps converges.
]

== Proof of @thm:db

The formal reason is short. Since the interaction does not depend on time, $S$ commutes with the energy $H$ of the free quanta, and $w^(N_a+N_c)=e^(-beta H)$. Move this factor through $S^*$:
$ trace[e^(-beta H) (zi\/w)^(N_c) S^* zo^(N_b) S]=trace[(zi\/w)^(N_c) S^* w^(N_d) (w zo)^(N_b) S] . $
Time reversal is an antiunitary operator that exchanges $a$ with $d$, $c$ with $b$, and $S$ with $S^*$. It turns the right side into $cal(Z)[w zo,zi\/w]$. For an infinite system these traces do not exist. The proof shows that both steps are true for each graph.

_Step 1: energy._ Put $n'=n\/w$ and $M'=w M$. Then $n M=n' M'$ and $M n=M' n'$, so the lines on one branch do not change. The line from $-$ to $+$ becomes
$ D^(gt) =w^(-1) (1-M' n')^(-1) M' , quad quad D^(lt) =w thin n' (1-M' n')^(-1) . $
Move all times on the branch $-$ by $-i s$, with $0<=s<=beta$. The lines on one branch depend on differences of times and do not notice this. In @eq:lines the factor $e^(-i k t)$ becomes $e^(-k s) e^(-i k t)$, and $e^(i k t)$ becomes $e^(k s) e^(i k t)$. Since $n<=C w$, the line is analytic in $s$ inside the strip, with the same bound for large $|t|$ as in @lem:conv, and it has boundary values at both ends. In a connected graph with vertices on both branches the integral over the time between the two branches can therefore be moved from $s=0$ to $s=beta$ by Cauchy's theorem. At $s=beta$ the factors $w^(-1)$ and $w$ have disappeared. A graph on one branch does not change at all. So the value of each graph is the same with $(n',M')$ in place of $(n,M)$.

_Step 2: time reversal._ Let a second set of lines belong to $n_1=diag(w,w zo)$ and $M_1=U^* diag(1,zi\/w) U$. These are the lines of $Fn[w zo,zi\/w]$. Take the complex conjugate of a graph of this second kind, replace all times by their negatives, and exchange the two branches. We show that this is the graph of step 1.
- _Vertices._ The conjugate of $-i lambda$ is $+i lambda$, which is the factor of the other branch.
- _Lines on one branch._ The conjugate of a time-ordered function is the function with the opposite order. A time-ordered line is an even function of $t$, so the reversal of the time does not change this. For the renormalized products it is the assumed invariance.
- _Lines between the branches._ Since $U$ is symmetric, $overline(psi)=psi U^(-1)$. The term with $D^(gt)$ of the second kind becomes the integral of $e^(i k t) thin overline(psi(x')) dot overline((1-M_1 n_1)^(-1) M_1) thin psi(x)$, where $x$ is now on the branch $-$ and $x'$ on $+$. Because of $U^T=U$ we have $overline(M_1)=U n' U^*$, and $n_1=U M' U^*$. So the matrix is $U(1-n' M')^(-1) n' U^*=U n' (1-M' n')^(-1) U^*$. Together with $overline(psi)=psi U^(-1)$ this gives $psi(x') dot n'(1-M' n')^(-1) overline(psi(x))$, which is the second term of the line of step 1. The other term and the lines on one branch follow in the same way.

So $Fn[zi,zo]$ is the complex conjugate of $Fn[w zo,zi\/w]$. Both are real, because the exchange of the two branches and conjugation map the set of graphs with the lines @eq:lines to itself. For the free part the same calculation gives $determ(1-M n)=determ(1-M_1 n_1)$, and the denominator $1-w$ is the same on both sides. #h(1fr) $square$

In the last step $n_1$ and $M_1$ need not satisfy the assumptions of @lem:conv. For $zi=0$ the function $zo$ on the right side is zero for all harmonics. The identity then shows that the right side exists as well.

== Proof of @prop:mean

The interacting two-point functions on the two branches satisfy Dyson's equations. With the retarded and advanced functions $G_R$, $G_A$ and the two parts $Sigma^(gt\/lt)$ of the self-energy they read
$ G^(gt\/lt)=(1+G_R Sigma_R) G_0^(gt\/lt) (1+Sigma_A G_A)+G_R Sigma^(gt\/lt) G_A . $
Let both points tend to future infinity and project on a mode. The first term contains the incoming quanta, propagated by the interacting retarded function. The second one contains quanta that were created by the interaction. With the amplitudes $r$ from $c$ to $b$ and $t$ from $a$ to $b$ this means
$ 1+N=|r|^2+(1+nu)|t|^2+sigma^(gt) , quad quad N=nu|t|^2+sigma^(lt) , quad quad sigma^(gt\/lt)=1/(4pi k) integral.double chi thin Sigma^(gt\/lt) thin overline(chi') . $
The function $chi$ is the interacting continuation of the wave that is purely outgoing in the future. By time reversal it is the conjugate of the wave of a quantum that is sent in. The difference of the two equations is $1=|r|^2+|t|^2+sigma^(gt) -sigma^(lt)$. Eliminate $|t|^2$:
$ N-nu(1-|r|^2)=sigma^(lt)-nu(sigma^(gt) -sigma^(lt))=(1+nu)(sigma^(lt)-e^(-beta k) sigma^(gt)) , $
because $nu\/(1+nu)=e^(-beta k)$. This is @eq:mean. At order $lambda$ the self-energy is a real potential, and $Sigma^(gt\/lt)=0$. If the incoming quanta have the temperature of the hole, all lines satisfy the condition of Kubo, Martin and Schwinger, and so does the self-energy: $Sigma^(lt)=e^(-beta k) Sigma^(gt)$. #h(1fr) $square$

At order $lambda^2$ we have $Sigma^(gt)(y,y')=lambda^2\/6 thin g g' W(y,y')^3$ and $Sigma^(lt)$ with the reversed order, where $W$ is the two-point function of the Unruh state. All frequencies in $e^(-beta k) Sigma^(gt)$ and in $Sigma^(lt)$ are limited by Boltzmann factors or by $k$, and no renormalization is needed. @tab:mean was calculated from this formula. If all three lines come from the past horizon, the two terms cancel exactly. So every contribution contains at least one quantum of the empty channel.

= The late state as a conditioned equilibrium <sec:all>

In the last section the interaction acted in a bounded region outside the hole. Now it acts at all radii, as in the original problem. Numbers of single quanta have no limit then, but a statement about the state survives: the late state is the limit of equilibrium states at the Hawking temperature, under the condition that nothing comes in from infinity.

== Two obstacles <sec:obst>

Why not simply let the region in @thm:db grow? There is a problem at each end.

*Far away.* In @eq:db the right side contains incoming quanta with the thermal weight in all modes without a counter. If they fill the whole space, the field acquires a thermal mass in an infinite region, and the expansion in $lambda$ has no limit. Already at first order the change of the two-point function near the hole grows in proportion to the size of the region (@tab:tests). In flat space it is known that the return to equilibrium can fail if the interaction acts in an unbounded region @dfp.

*At the horizon.* One could switch off the interaction near the horizon, with $g=kappa((r-1)\/delta)$, and let $delta->0$. This looks harmless, but it is not. In the coordinate $x=r+log(r-1)$ the cutoff sits at $x approx log delta$, and its shape does not depend on $delta$. The waves near the horizon are those of a string, so distance does not weaken its effect. The two-line set of order $lambda^2$ needs a renormalization that depends on the scale. If the scale of length changes by the factor $e$, the self-energy changes by $plus.minus 2gamma lambda^2 g square g$. Up to terms that vanish by the field equation this is a mass term $plus.minus 2gamma lambda^2 (nabla g)^2$. Lengths near the horizon scale like $delta^(1\/2)$. So the radial equation contains the potential
$ plus.minus gamma lambda^2 log(1\/delta) thin ((dif g)/(dif x))^2 , quad quad integral ((dif g)/(dif x))^2 dif x quad "independent of" delta , $
besides parts that keep their size. A weak potential with the integral one at the depth $x=-a$ changes the two-point function of $r phi$ in the Unruh state, for $l=0$ and at equal points, for $a->infinity$ by
#eqn("eq:bump", $ -1/(4beta) lim_(k->0) (|psi^up|^2)/k^2 , quad quad "at" r=3 "this is" class("normal", -)0.118 . $)
It does not decrease with $a$. Hence the state with this cutoff has no limit for $delta->0$ at order $lambda^2$. The same happens if the interaction is switched on near the horizon as a function of the static time $t$: then $(dif g\/dif x)^2$ is replaced by $(partial_t g)^2$ on an infinite interval of $x$. So near the horizon we neither cut nor switch as functions of $x$ or $t$. In the complete geometry nothing special happens at $r=1$.

== The statement

We leave the horizon alone and switch off the interaction only far away, by the Gaussian function
#eqn("eq:gY", $ g_Y (r)=e^(-r^2\/Y^2) . $)
The interaction $lambda g_Y$ has nearly full strength up to radii of the order $Y$ and then falls off faster than every power. In the end $Y->infinity$. A Gaussian function is convenient because the lines can be written as Gaussian functions too (@prop:cut).

*Equilibrium.* The metric $F dif tau^2+F^(-1) dif r^2+r^2 dif Omega^2$ with $F=1-1\/r$ is smooth at $r=1$ if $tau$ has the period $beta=4pi$, and only then. The result is a complete Riemannian manifold $bb(E)$ without boundary @gp. Let $omega_"eq"^Y$ be the state whose correlation functions are the continuations of those on $bb(E)$: sums over graphs with the Green function of $bb(E)$ as lines and the factor $-lambda g_Y$ at each point, divided by the graphs without external points. Every graph is finite after renormalization, because $g_Y$ falls off so fast. The state is defined by these functions. It satisfies the condition of Kubo, Martin and Schwinger with the inverse temperature $beta$, because $tau$ is periodic. It is invariant under the reversal $bb(T)$ of time, because the functions on $bb(E)$ are real and invariant under $tau->-tau$. For the interacting equilibrium of a hole see @gp, for the horizon @jac, and for the analogous theorem in flat space @uw.

*Conditioned states.* Let $omega_H$ be the free equilibrium state (the Hartle--Hawking state @sanders) with the two-point function $W_H$. Then
#eqn("eq:C", $ W_U=W_H-C , quad quad C(y,y')=integral_0^infinity (dif k)/(4pi k) nu(k) [e^(-i k t) psi^inn (y) dot overline(psi^inn (y'))+"c.c."] , $)
since the two states differ only in the incoming quanta $c$.

#lemma("lem:cond", title: "an empty mode")[
  Let $c$ satisfy $[c,c^*]=1$, and let $omega$ be a state with $omega(X c)=w thin omega(c X)$ and $omega(c^* X)=w thin omega(X c^*)$ for all $X$, where $0<w<1$ and $nu=w\/(1-w)$. Let $P$ be the projection on the states with $c=0$. With $delta X=[X,c^*]$ and $overline(delta) X=[c,X]$
  $ (omega(P X))/(omega(P))=omega(bb(V)_c X) , quad quad bb(V)_c=sum_(j>=0) (-nu)^j/j! (overline(delta) delta)^j . $
]
#proof[
  The assumptions give $omega(X c)=nu thin omega(overline(delta) X)$ and $omega(c^* X)=nu thin omega(delta X)$. The maps $delta$ and $overline(delta)$ commute, and $overline(delta) delta(X c)=(overline(delta) delta X)c+overline(delta) X$. By induction $bb(V)_c (X c)=(bb(V)_c X)c-nu thin overline(delta) bb(V)_c X$. So $omega(bb(V)_c (X c))=0$, and in the same way $omega(bb(V)_c (c^* X))=0$. The left side has these two properties as well: $omega(P X c)=w thin omega(c P X)=0$ and $P c^*=0$. Every polynomial $X$ is a sum of terms $c^(* i) X_(i j) c^j$, where $X_(i j)$ commutes with $c$ and $c^*$. So it is enough to compare both sides for such an $X_(00)$. There $bb(V)_c X_(00)=X_(00)$. On the left let $P_n=c^(* n) P c^n\/n!$ be the projection on $n$ quanta. The assumptions give $omega(P_n X_(00))=w^n omega(P c^n c^(* n) X_(00))\/n! = w^n thin omega(P X_(00))$. The sum over $n$ is $omega(X_(00))=omega(P X_(00))\/(1-w)$. With $X_(00)=1$ this gives $omega(P)=1-w$, so $omega(P X_(00))=omega(P) omega(X_(00))$.
]

For all incoming modes together let $bb(V)_"in"=exp(-sum integral dif k thin nu(k) overline(delta)_k delta_k)$. At a given order in $lambda$ an observable is a polynomial in the free field, and only finitely many commutators occur. So $omega(bb(V)_"in" X)$ makes sense although the probability of the condition itself is zero. We write
$ omega(X | "nothing comes in")=omega(bb(V)_"in" X) , quad quad omega(X | "nothing goes out")=omega(bb(V)_"out" X) , $
where $bb(V)_"out"$ is the same expression with the modes $b$ of the interacting field at future infinity. For fixed $Y$ the interaction disappears far away, and the modes $c$ and $b$ are limits of the interacting field at past and future infinity.

#theorem("thm:all", title: "the hole as a conditioned equilibrium")[
  Let $A$ be a product of interacting fields, smeared with test functions that are supported outside the hole. At every order in $lambda$:
  + _One equilibrium state._ If the incoming free field is in the state $omega_H$, then the interacting field is in the state $omega_"eq"^Y$.
  + _Conditions._ Let $omega_U^Y$ be the Unruh state with the interaction $lambda g_Y$. Then
    #eqn("eq:cond", $ omega_U^Y (A)=omega_"eq"^Y (A | "nothing comes in")=overline(omega_"eq"^Y (bb(T) A bb(T) | "nothing goes out")) . $)
  + _All radii._ There is a $c>0$ with $|omega_U^Y (A)-omega_U (A)|<=C Y^(-c)$, where $omega_U$ is the Unruh state with the interaction at all radii, as defined in @sec:proof.
]

In words: take a hole in equilibrium with its own radiation at the Hawking temperature. Look only at those cases in which infinity sends nothing. What one sees near the hole is the late state after a collapse. Read backward in time, it is the same equilibrium in those cases in which nothing escapes to infinity. The interaction changes all correlation functions, but the temperature in this statement is $1\/(4pi)$ at every order. It is fixed by the geometry, since $bb(E)$ is smooth for one period only. The equilibrium state itself has no limit for $Y->infinity$. The conditioned state has one, because the condition removes the radiation that comes in.

*Detailed balance.* Let $Q_J$ be the projection on the states with the numbers $J=(n_1,...,n_m)$ of quanta in finitely many packets with sharp frequencies $k_1,...,k_m$. In equilibrium the incoming packets contain $J$ with the probability $product_i (1-w_i) w_i^(n_i)$. So for fixed $Y$ @eq:cond and the rule for conditional probabilities give for the emission of $J$ into empty space
#eqn("eq:bayes", $ p(J)=e^(-beta E_J) product_i (1-w_i) thin (p("nothing goes out" | J "is sent in"))/(p("nothing goes out")) , quad quad E_J=sum_i n_i k_i . $)
Here all other incoming modes are thermal. This is the content of @thm:db for finitely many packets, now with the full interaction at the horizon. The ratio on the right is defined by $bb(V)_"out"$.

*After a collapse, and at infinity.* By @thm:fin the state $omega_T$ after a collapse satisfies $|omega_T (A)-omega_U (A)|<=C T^(-c)$ for detectors that wait for the time $T$. So $omega_T (A)$ is given by @eq:cond up to $C T^(-c)+C Y^(-c)$. For detectors at the radius $X$ first let $Y->infinity$. The equality holds for each $X$. By @thm:lim the excess over the vacuum on the left is, up to $O(X^(-c))$, one factor $Z_X$ for each detector times a limit. So the same is true on the right, with the same factors and the same limit.

The proof needs two preparations. Part (i) compares two ways to bring the hole into equilibrium, and for this we have to know what happens near the sphere $r=1$ of $bb(E)$ (@sec:sphere). Part (iii) needs bounds for the flat chain with a cutoff that do not depend on $Y$ (@sec:cutchain).

== Early points near the horizon <sec:sphere>

#let cnt(x, y, body, s: 9pt) = place(dx: x, dy: y, text(s, body))
#let ln(x1, y1, x2, y2, col: ink, w: 1pt) = place(line(start: (x1, y1), end: (x2, y2), stroke: w + col))
#let tip(x, y, ang, col: ink) = place(dx: x - 3pt, dy: y - 3pt, rotate(ang, polygon(fill: col, (0pt, 0pt), (6.4pt, 3pt), (0pt, 6pt))))
#figure(kind: image, placement: auto, caption: [Two ways to bring a hole into equilibrium. (a) The contour in the complex plane of the time $t$, for points at $x>=-ell$. The two horizontal pieces are drawn apart for clarity. The square is the detector. Points in the shaded part are called early. (b) The points with all these times form a closed manifold: the Euclidean hole $bb(E)$, with a fold inserted along a slice. The center is the sphere $r=1$, where nothing is cut. Points near the center are always early, and there a line to the detector does not become small. The dashed circles are the shells of @lem:shell.])[
  #grid(columns: (1fr, 1fr), align: center,
    box(width: 205pt, height: 128pt)[
      #place(dx: 8pt, dy: 10pt, rect(width: 40pt, height: 104pt, fill: rgb("#ececec"), stroke: none))
      #ln(20pt, 24pt, 180pt, 24pt, w: 1.3pt, col: blue) #ln(180pt, 24pt, 180pt, 32pt, w: 1.3pt, col: blue) #ln(20pt, 32pt, 180pt, 32pt, w: 1.3pt, col: blue)
      #ln(20pt, 32pt, 20pt, 104pt, w: 1.3pt, col: blue)
      #tip(100pt, 24pt, 0deg, col: blue) #tip(100pt, 32pt, 180deg, col: blue) #tip(20pt, 70pt, 90deg, col: blue)
      #place(dx: 149pt, dy: 20.5pt, rect(width: 7pt, height: 7pt, fill: white, stroke: 0.9pt + orange))
      #cnt(22pt, 12.5pt)[$-L$] #cnt(26pt, 98pt)[$-L-i beta$] #cnt(147pt, 7pt)[$A$] #cnt(172pt, 38pt)[$T_A$] #cnt(98pt, 112pt)[(a)]
      #cnt(58pt, 60pt)[early] #ln(56pt, 65pt, 46pt, 65pt, w: 0.6pt, col: soft)
    ],
    box(width: 205pt, height: 128pt)[
      #place(dx: 12pt, dy: 10pt, circle(radius: 50pt, fill: rgb("#ececec"), stroke: 0.8pt + soft))
      #place(dx: 62pt - 12pt, dy: 60pt - 12pt, circle(radius: 12pt, stroke: (paint: soft, thickness: 0.6pt, dash: "dashed")))
      #place(dx: 62pt - 24pt, dy: 60pt - 24pt, circle(radius: 24pt, stroke: (paint: soft, thickness: 0.6pt, dash: "dashed")))
      #place(polygon(fill: rgb("#dbe9fa"), stroke: 1pt + blue, (68pt, 60pt), (112pt, 60pt), (186pt, 34pt), (118pt, 42pt)))
      #place(dx: 160pt, dy: 37pt, rect(width: 7pt, height: 7pt, fill: white, stroke: 0.9pt + orange))
      #place(dx: 62pt - 2.4pt, dy: 60pt - 2.4pt, circle(radius: 2.4pt, fill: ink))
      #cnt(20pt, 55pt)[$bb(E)$] #ln(62pt, 64pt, 62pt, 89pt, w: 0.5pt, col: soft) #cnt(50pt, 91pt)[$r=1$] #cnt(130pt, 62pt)[fold] #cnt(170pt, 44pt)[$A$] #cnt(98pt, 112pt)[(b)]
    ])
] <fig:contour>

In the proof of part (i) we shall start with the free equilibrium state in the far past, at the time $-L$, and compare the result with the state that is defined by $bb(E)$ (@fig:contour). The difference consists of graphs with points that are very early. One expects that they are small, because lines decrease with the time difference. But all static time slices meet in the sphere $r=1$ of $bb(E)$. Near this sphere lines do _not_ become small, however early the points are. What helps is that they become constant.

Let $t'=t+L$ be the time after the beginning. The coordinates
$ U=-e^(-(t'-x)\/2) , quad quad V=e^((t'+x)\/2) , quad quad -U V=(r-1)e^r $
are regular at the horizons. The sphere is $U=V=0$, and on $bb(E)$, where $t'=-i tau$, we have $|U|=|V|$. For $d=1/2,1/4,...$ let the _shell_ of width $d$ consist of the points with $d\/2<=max(|U|,|V|)<=d$, and divide it into cells of the size $d$ in $U$, $V$ and the angles. Let $F$ be a line from a point $(U,V,Omega)$ to a later field that is smeared over a unit of time around $t'=g$.

#lemma("lem:shell", title: "a line near the sphere")[
  In the cells of the shell of width $d$ the line $F$ has the property (L) with the bound
  $ C_epsilon thin b_g (d) , quad quad b_g (d)=(1+(g-2log(1\/d))_+)^(-2+epsilon) . $
  The derivatives $d thin partial_V F$ and $d thin partial_Omega F$ have it with the bound $C_epsilon thin d thin b_g (d)$.
]
#proof[
  The state $omega_H$ does not depend on the static time. So $F(U,V,Omega)=h(e^(g\/2)U,e^(-g\/2)V,Omega)$, where $h$ belongs to $g=0$. The function $h$ is smooth at the horizon, because the other end of the line is smeared.

  First let $V=0$. On this horizon the state $omega_H$ is the vacuum with respect to translations of $hat(U)$ @sanders. So $h(hat(U),0,Omega)$ contains only frequencies of one sign with respect to $hat(U)$. It decreases like $(1+log|hat(U)|)^(-2+epsilon)$ for large $|hat(U)|$, because $2log|hat(U)|$ is a time difference. In the shell $|hat(U)|<=d thin e^(g\/2)$. So the average of $F$ over a cell is at most $C b_g (d)$, and it decreases rapidly for frequencies of the wrong sign.

  By the wave equation $partial_(hat(U)) partial_(hat(V)) (r h)$ is a bounded function times $r h$ and its second derivatives in the angles. Hence
  $ |partial_(hat(V)) h(hat(U),hat(V))|<=|partial_(hat(V)) h(0,hat(V))|+C integral_0^(|hat(U)|) |h| dif hat(U)' , $
  and $d|partial_V F|<=C d thin e^(-g\/2)+C d^2 b_g (d)<=C d thin b_g (d)$, in the sense of averages. An angular derivative of $h$ is as large as $h$. This also bounds the difference between $F$ and its value at $V=0$.
]

For example, for $l=0$ and a detector at $r=3$ the line has at the sphere the value $0.097$ for $g=10$, $20$ and $40$ (@tab:tests).

We call points _early_ if they lie on $bb(E)$ or in the part of the fold where a time coordinate that is regular at the future horizon is at most $2$ after the beginning.

#lemma("lem:cap", title: "early points")[
  Let a group of early points have $k>=2$ lines to later fields that are smeared over a unit of time around the times $g_1,...,g_k$ after the beginning. The sum over all orders and positions of these points is at most $C product_i (1+g_i)^(-2+epsilon)$, where $C$ depends on $Y$ and $epsilon$.
]
#proof[
  _Away from the sphere._ Where $max(|U|,|V|)$ is larger than a constant, every line to a later field has the property (L) in cells of unit size, with the bound $C(1+g_i)^(-2+epsilon)$. On the piece of the contour that runs forward the early points stand to the right of all later ones, and on the piece that runs back they stand to the left. So the frequencies of these lines have one sign at each point, and @lem:fam applies as in the proof of @prop:graph. On $bb(E)$ the times are complex and the lines are analytic. At the two corners of the contour one can turn it smoothly, since everything is analytic in the time there.

  _Counting near the sphere._ Measured in units of $d$, the metric and the two-point function in the shell of width $d$ form a smooth family in $d$, and for $d=0$ they are those of flat space. So by @lem:fam the renormalized products are bounded by powers of $d$, up to logarithms. Let $S$ be a set of points in this shell. If all points lie in one cell, the volume gives $d^(4|S|)$ and the $I(S)$ inner lines give $d^(-2I(S))$. There are $d^(-2)$ cells in the angles. Together this is
  $ d^(4|S|-2I(S)-2)=d^(E(S)-2) . $
  For $E(S)>=4$ this is at most $d^2$. If the points are spread over an angular distance $omega>>d$, every line between the separated parts gains the factor $(d\/omega)^2$, while there are only $(omega\/d)^2$ cells to sum over. So this changes at most the powers of the logarithm. If some of the points, a set $S'$, lie in a smaller shell of width $d'$, the same count relative to $d$ gives them the factor $(d'\/d)^(E(S')-2)$.

  _Two outer lines._ For $E(S)=2$ the count gives $d^0$, and this would not be enough. Here we use the field equation. Let $S$ be simple with the outer lines $F$ and $F'$. By @prop:flat the self-energy in flat space is $p^2$ times a polynomial in $log p^2$, so it has the form $partial_mu frak(k) thin partial^mu$ with a kernel $frak(k)$. Hence near the sphere $Sigma_S=nabla_mu frak(k) nabla^mu+rho$, where $rho$ contains the curvature and is smaller than $Sigma_S$ by a factor $d^2$, up to logarithms. (If $S$ is a single point with a loop, only such a $rho$ is there.) There is no edge at the sphere. So both derivatives can be put on the two lines. The only boundary terms arise where we stop, at $max(|U|,|V|)$ of order one, and there the lines are small by the first paragraph. In the coordinates $U$, $V$, $Omega$
  $ nabla_mu F nabla^mu F' quad "contains only" quad partial_U F partial_V F' , quad partial_V F partial_U F' , quad partial_Omega F partial_Omega F' . $
  Every term has a derivative in $V$ or $Omega$. By @lem:shell it gains the factor $d$. In a chain of several sets the lines between them receive both derivatives, which does not change their size. If the outer lines of $S$ lead to other early points at a distance $d'>>d$ from the sphere, every derivative gains a factor $d\/d'$, and the sum over the scales converges.

  _The sum._ So the shell of width $d$ contributes at most $C d^(1-epsilon) product_i b_(g_i) (d)$. Since $1+g<=(1+(g-m)_+)(1+m)$ for $m=2log(1\/d)$, this is at most $C d^(1-epsilon) (1+m)^(2k) product_i (1+g_i)^(-2+epsilon)$, and the sum over the shells converges.
]

A cutoff at $r-1 tilde d^2$ would spoil the step with two outer lines, because then derivatives also fall on the cutoff. This is the effect described in @sec:obst.

== The flat chain with a cutoff <sec:cutchain>

The proof of part (iii) follows the earlier sections with a factor $g_Y$ at each point. One step needs a new argument. In @sec:flat the chains of flat self-energies are explicit functions, and with the cutoff they are not. But the cutoff can be integrated exactly. It multiplies the integrand by a factor of modulus at most one, also at real times.

Let $D_+$ be a chain of simple two-line sets as in @prop:flat, none of them a single point, and $D_+^Y$ the same chain with a factor $g_Y$ at each point. In the sign $ls$ the number $N$ is now the largest of $Y$, the radii and the time differences.

#prop("prop:cut", title: "chains with a cutoff")[
  + $D_+^Y ls Lambda$ in the sense of the property (L), at all radii and uniformly in $Y$. As for the explicit lines, a derivative $r partial_r$ costs at most a factor $ls 1$, and at radii $r_z<=2R_0$ the function $cal(P)_mk D_+^Y$ obeys the same bound as $cal(P)_mk D_+$.
  + For $r,r'<=Y$ $ D_+^Y-D_+ ls ((r+r')^2)/Y^2 Lambda+(r r')/Y^2 . $
]
#proof[
  _A factor of modulus one._ Leave out the factors $r r'$. At Euclidean points a line of flat space is an integral of Gaussian functions,
  $ 1/(4pi^2 s)=integral_0^infinity e^(-s\/(4alpha)) thin (dif alpha)/(16 pi^2 alpha^2) . $
  Take one parameter $alpha_e$ for every line of the chain, and let $z_1,...,z_n$ be the inner points. The exponent is $-sum_e (z_a-z_b)^2\/(4alpha_e)$. This is the energy of a network of resistors. Let $c_j$ be the potential at $z_j$ if $x$ has the potential 0 and $y$ the potential 1, so that $0<=c_j<=1$. Let $cal(A)$ be the resistance between $x$ and $y$, and let $Y^(-2)K$ be the matrix of the quadratic form in the inner points. The integrals over the $z_j$ are Gaussian. The cutoff adds $sum_j |bold(z)_j|^2\/Y^2$ to the part that belongs to space, and nothing to the part that belongs to time. So it multiplies the integrand by
  #eqn("eq:psi", $ Psi=determ(1+K^(-1))^(-3\/2) exp(-1/Y^2 chevron.l bold(m),K(K+1)^(-1) bold(m) chevron.r) , quad quad bold(m)_j=bold(x)+c_j (bold(y)-bold(x)) . $)
  The points $bold(m)_j$ lie on the segment between $bold(x)$ and $bold(y)$.

  At real times the parameters are rotated. One common angle is enough: replace every $alpha_e$ by $e^(i vartheta) alpha_e$ with $|vartheta|<=pi\/2$. The integral over the common scale of the parameters converges for $"Re"(e^(-i vartheta) s)>0$, so these angles cover the plane of $s$ without the negative axis, and $vartheta=plus.minus pi\/2$ gives the two sides of this axis. The $c_j$ do not change, and $K$ becomes $e^(-i vartheta) K$. So
  #eqn("eq:psith", $ Psi_vartheta=determ(1+e^(i vartheta) K^(-1))^(-3\/2) exp(-1/Y^2 chevron.l bold(m),K(K+e^(i vartheta))^(-1) bold(m) chevron.r) . $)
  $K$ is a positive matrix, and $cos vartheta>=0$. For every eigenvalue $k$ of $K$ the number $k\/(k+e^(i vartheta))$ has modulus at most one and a real part $>=0$. Hence
  $ |Psi_vartheta|<=1 , quad quad 1/Y^2 abs(chevron.l bold(m)\, K(K+e^(i vartheta))^(-1) bold(m) chevron.r)<=n max(r,r')^2/Y^2 . $

  _Derivatives._ Write $K=sum_e K_e$ with the contributions $K_e>=0$ of the lines. Then $0<=K^(-1\/2) K_e K^(-1\/2)<=1$, and $K(K+e^(i vartheta))^(-1)$, $K^(1\/2)(K+e^(i vartheta))^(-1)$ and $(K+e^(i vartheta))^(-1)$ have norms of at most one. The $c_j$ are quotients of polynomials in the numbers $alpha_e^(-1)$ with positive coefficients, and every term of the numerator occurs in the denominator. So all derivatives $alpha_e partial_(alpha_e)$, $Y partial_bold(x)$ and $Y partial_bold(y)$ of $log Psi_vartheta$ are bounded by powers of $1+(r+r')\/Y$. Every estimate of the chain without cutoff that uses only the size of the integrand and such derivatives remains true.

  _Renormalization._ The subtraction of @bz replaces the integrand by the remainder of a Taylor expansion in $xi$, where the parameters of a set $S$ that has to be renormalized are multiplied by $xi^2$. Nested sets are treated one after the other. We use the remainder if $S$ is smaller than its surroundings and smaller than $Y$. The derivative of $K^(-1)$ with respect to $alpha_e$ is $4\/Y^2$ times a product of two currents of at most one. So shrinking $S$ changes $Psi_vartheta$ by the ratio of the size of $S$ to $Y^2$ or to the size of its surroundings, as it does for the other factors. In all other cases we estimate the terms one by one. Since the field is massless, the constant term of a quadratically divergent set is subtracted at all scales. Otherwise one would create a mass. Only the logarithmic terms get a cutoff. We take $(1+mu^2 tau)^(-N)$, where $tau$ is the sum of the parameters of the set. Since $|1+mu^2 tau e^(i vartheta)|>=1$, it is bounded for all angles.

  At large parameters the graph itself converges by the power counting of @prop:flat. A constant term is the chain with $S$ contracted to a point, times $integral_(tau>=Y^2) tau^(-2) log^i tau dif tau ls Y^(-2)$. In such a contracted chain let $q>=1$ lines have parameters of the order $ell>>Y^2$. They separate $q-1$ groups of points from $x$ and $y$. The parameters and the free lines give the power $ell^(q-2)$, and the determinant in @eq:psith gives $ell^(-3(q-1)\/2)$. Together this is $ell^(-(q+1)\/2)$, so these integrals converge as well.

  _Form._ What is left is the integral over $w=cal(A)$,
  $ D_+^Y=r r' integral_0^infinity e^(-s\/(4w)) thin Phi_Y (w) (dif w)/w^2 , quad quad |(w partial_w)^j Phi_Y|<=C_j (1+(r+r')/Y)^(p_j) (1+|log w|)^(p_j) , $
  and the same is true for derivatives $Y partial_bold(x)$, $Y partial_bold(y)$. So $D_+^Y\/(r r')$ is an analytic function of $s$ in the plane without the negative axis. Partial integration in $w$ gives, up to both sides of this axis,
  #eqn("eq:ana", $ abs((s partial_s)^j (D_+^Y)/(r r'))<=C_j/(|s|) (1+(r+r')/Y)^(p_j) (1+|log|s||)^(p_j) . $)
  These are the properties of $s^(-1) log^i s$ that were used in the proof of @lem:line (iii). Fix a small $epsilon'>0$. For $r,r'<=4Y^(1+epsilon')$ the powers of $(r+r')\/Y$ are free, and (i) follows. The bound for $cal(P)_mk D_+^Y$ is obtained in the same way, because $square_mk$ acts on functions of $s$, $bold(x)\/Y$ and $bold(y)\/Y$.

  _Ends far away._ Let $R=Y^(1+epsilon')$, and let $chi(r)$ be a smooth function with $chi=1$ for $r<=R$ and $chi=0$ for $r>=2R$. Interaction points at $r>=R$ carry a factor $g_Y<=e^(-Y^(2epsilon'))$. They can be left out, since all other factors grow at most like powers. So for $r_z>=2R$ we may insert $chi$ in front of the last line of the chain and obtain, as in @eq:cut,
  #eqn("eq:sphere", $ D_+^Y (y,z)=integral D_+^Y (y,w) thin [cal(P)_mk,chi]_w thin A_mk (w,z) thin dif mu(w) . $)
  This expresses the chain by its values on the shell $R<=r_w<=2R$. The largest term of the commutator is $R partial_u$. Since $chi$ does not depend on time, this derivative can be put on either factor. It costs $R\/(1+a)$ on the first and $R\/(1+b)$ on the second one, where $a=|Delta u_(y w)|+m Q_(y w)$ and $b=|Delta u_(w z)|+m Q_(w z)$ with the smaller radius $m$ of each pair. In the shell $dif mu$ is comparable to $R^(-1) dif u dif Omega$. So we have to show
  #eqn("eq:shellint", $ integral Lambda(y,w) Lambda(w,z) min(1/(1+a),1/(1+b)) dif u_w dif Omega_w ls Lambda(y,z) . $)
  By @lem:tri one of the two functions $Lambda$ can be replaced by $Lambda(y,z)$. If it is the first one, there remains at most $integral R thin (1+b)^(-2) dif u dif Omega ls 1$. If it is the second one, there is an additional factor $max(1,R\/r_y)$. For $r_y<=R$ there remains at most
  $ R/r_y integral r_y/(1+a) thin 1/(1+b) dif u dif Omega=integral R/((1+a)(1+b)) dif u dif Omega ls 1 , $
  since the integral of $R\/(1+b)$ over the angles is $ls 1$. For $r_y>R$ use $(1+a)^(-2)$ as in the first case. By the argument in @lem:sep $D_+^Y$ has the property (L) with this bound. Derivatives $r_z partial_(r_z)$ act on the explicit function $A_mk$. If both ends are far away, use @eq:sphere at both ends.

  _(ii)_ By @eq:psith $|Psi_vartheta-1|<=C min(1,(r^2+r'^2)\/Y^2+sum_e alpha_e\/Y^2)$, and the logarithmic derivatives obey the same bound. The first term gives the first part of the claim. The second one gives $r r'integral e^(-s\/(4w)) min(1,w\/Y^2) w^(-2) dif w ls r r'\/Y^2$.
]

== Proof of @thm:all <sec:proofall>

_Part (i)._ Let $A_"ret"$ be the interacting observable as a power series in the incoming free field. As in @sec:proof it is defined without a switching function: every interaction point $z$ gets a factor $chi(N(z)\/H)$, where $N$ is the largest of 1, the radius and the time before $A$, and then $H->infinity$. The time is measured by a coordinate $tilde(t)$ that is regular at the future horizon and equal to $t+log(r-1)$ near it, up to a regular function.

_The contour._ Let $T_A$ be larger than all times in $A$, and let $ell>=L+T_A$. Let $kappa$ run from $-L$ to $T_A$, back to $-L$, and then to $-L-i beta$. The point with the parameter $kappa$ and the coordinate $x$ is given the time
#eqn("eq:contour", $ t=-L+a(x)("Re" kappa+L)+i "Im" kappa , $)
where $a$ is smooth, $a=1$ for $x>=-ell$, $a=0$ for $x<=-4ell$ and $|a'|<=1\/(2ell)$. The last piece is $bb(E)$, cut along the slice $t'=0$. The first two pieces form a fold that covers a region of the true spacetime twice (@fig:contour). For $x<=-4ell$ the fold is shut. So the result is a closed manifold, and at the sphere $r=1$ it is just $bb(E)$. The surfaces of constant $kappa$ are spacelike, so that the order along the contour agrees with the causal order.

The sum of all graphs with the lines $W_H$ and with all points on this manifold, divided by the graphs without $A$, is $omega_"eq"^Y (A)$. To see this, give the contour a small slope, so that the imaginary part of the time decreases strictly, and let the real parts grow from zero to their final values. Two points with different $kappa$ differ by a time in the strip where $W_H$ is analytic, and two points with the same $kappa$ are spacelike to each other. So singularities occur only at coinciding points, as on $bb(E)$. There the renormalized products are analytic in the time, because the metric does not depend on it. Hence the value does not change. Then let the slope tend to zero.

_Early and late points._ Let $psi$ be a smooth function of $tilde(t)+L$ that is zero up to $1$ and one from $2$ on, with $psi=0$ on $bb(E)$. Insert $psi+(1-psi)$ at each point. If all points have the factor $psi$, they lie in the fold. Points outside the causal past of $A$ cancel between its two sheets, and what is left is $omega_H (A_"ret")$ with an interaction that is switched on between the times $-L+1$ and $-L+2$. All other terms contain a group of early points. Groups that are not connected with $A$ cancel against the denominator. So at least two lines lead from the early points to later ones.

_The sum over the gaps._ Divide the later points into slabs of unit length in $tilde(t)$. As in @lem:conv at least two lines cross every gap between groups of points. At bounded radii, up to the future horizon, a smeared line is at most $C_(Y,epsilon) (1+|Delta tilde(t)|)^(-2+epsilon)$, and $g_Y$ suppresses large radii. For $W_U$ this is contained in @lem:line. In @eq:C the integrand is a continuous even function of $k$ with a derivative that may jump at $k=0$, decreases exponentially in $k$ and rapidly in $l$, and is smooth at the horizon as a function of $t+x$ and $r$. For the early points take @lem:cap. The gaps add up to at least $c L$. So all terms with early points are together at most $C L^(-4+2epsilon)$. By the same estimate the terms without early points converge for $L->infinity$. The limit is the one that defines $A_"ret"$, since the two ways to cut differ only at times before $-c min(L,H)$. So
#eqn("eq:ret", $ omega_H (A_"ret")=omega_"eq"^Y (A) . $)

_Part (ii)._ @eq:ret holds for fields at arbitrary radii, and so in the limit for the modes at infinity. In particular the interacting field at past infinity has the modes $c$ of the incoming free field. By @eq:C and Wick's theorem $omega_U^Y (A)=omega_H (bb(V)_"in" A_"ret")$, because $bb(V)_"in"$ removes the contraction $C$. The state $omega_H$ satisfies the assumptions of @lem:cond for these modes. With @eq:ret this is the first equality in @eq:cond. For the second one, $bb(T)$ exchanges past and future infinity, so it maps the modes $c$ to the modes $b$ of the interacting field and $bb(V)_"in" A$ to $bb(V)_"out" (bb(T) A bb(T))$. The equilibrium state is invariant, $omega_"eq"^Y (bb(T) X bb(T))=overline(omega_"eq"^Y (X))$. This gives the second equality.

_Part (iii)._ We follow the proof of @thm:fin with $g_Y$ at each point. We use the lines of the Unruh state from the beginning and a function $theta$ that depends on $r$ only. So the star does not occur, there are no early points, and no times have to be rotated. The function $g_Y$ is at most one, and all its derivatives $(r partial_r)^j$ are bounded uniformly in $Y$. We go through the statements that were used.
- _Lines_ (@lem:line, @lem:diff). They do not contain the interaction. The bounds hold for $W_U$, since it is a limit of translates of $W$.
- _Clusters_ (@lem:contour, @lem:fam, @prop:graph, @lem:mark, @lem:sep, @lem:cut). These statements allow weights that are smooth on the cells, and $g_Y$ is such a weight.
- _Counting_ (@sec:ineq). It concerns only $Lambda$ and the graphs. Nothing changes.
- _The flat chain._ @prop:cut replaces @prop:flat.
- _The expansion_ (@prop:exp). This is algebra and holds with $D_+^Y$ in place of $D_+$. But the causal past of a point is not compact here. Insert a function $chi(t\/H)$ of the time $t$ before the detectors. Its commutator with $cal(P)_mk=r^2 (partial_r^2-partial_t^2)+Delta_(S^2)$, written in $t$ and $r$, has the coefficients $O(r^2\/H^2)$ and $O(r^2\/H) partial_t$. On its support $|t|>=H$, in the causal past $r<=C|t|$, and $partial_t$ gains the factor $1\/H$. So by @lem:comp the additional term is $ls N_0\/H$, where $N_0$ belongs to the ends. It vanishes for $H->infinity$.
- _Dressed lines_ (@lem:chain2). The proof uses the size of $D_+$, the cost of $r partial_r$, and $cal(P)_mk D_+$ at bounded radii. All this is in @prop:cut (i).
- _Clusters with dressed lines_ (@lem:edge, @lem:near). The weight $g_Y<=1$ is the same in both spacetimes, so the estimates and the comparison do not change.
- _Corrections_ (@prop:tame). For a set of one point the flat self-energy does not vanish any more. It is $g_Y$ times a chain with both ends at $z$, and it is given by the same integral over $w$ at $s=0$. The constant term is subtracted at all scales. The next term contains a factor $w\/Y^2$ for $w<=Y^2$, and the part $w>=Y^2$ is $ls Y^(-2)$ as before. So the self-energy is $ls g_Y r^2\/Y^2 ls 1$. We count it as a part of $Delta$, where it is a tame kernel of the second kind.

It follows that $omega_U^Y (A)$ is at most $C_epsilon Y^epsilon$, and that the part with a point at $N(z)=max(r,1+|u|)>=H$ is at most $C_epsilon Y^epsilon H^(-c)$. Take $H=Y^eta$ with a small $eta>0$. This part is $O(Y^(-c'))$ for both states. For all other points $1-g_Y<=C H^2\/Y^2$, and the chains differ by $D_+^Y-D_+ ls Y^(-2+2eta) Lambda$. #h(1fr) $square$

= Scope <sec:scope>

*Status.* The proof has not been reviewed by an expert. It rests on the facts (A) to (F) and on the three lemmas about waves from one cell that are quoted in the proof of @lem:line. They come from @one and @two, which have not been reviewed either. If one of them is wrong, the theorems may be wrong too.

*What is not shown.* This paper shows nothing about
- the value of the limit beyond the first order,
- the sum of the series, or anything at a fixed number $lambda>0$,
- other ways to switch on the interaction in the Unruh state,
- massive fields, collapse without spherical symmetry, and rotating holes,
- the reaction of the radiation on the geometry.
Near null infinity the state is given for every large radius $X$. A limit $X->infinity$ of the complete state does not exist order by order (@sec:alg).

*What a separate paper adds.* The short paper @value, in the folder `second-order-value` next to this one, treats two of these points in part. It calculates the late luminosity at order $lambda^2$. The number has no rigorous error bound, and no second calculation has confirmed it. It also argues that the late state of local detectors in @thm:fin is positive in the sense of formal power series, at every order. For far detectors this is @thm:alg (iii). Neither says anything about a fixed number $lambda>0$. No independent expert has checked @value either. Nothing in the present paper depends on it.

*What a reviewer should check first.*
- #emph[@prop:exp and @prop:out.] They are short and exact, and everything depends on them. The use of the equation of motion requires that no boundary terms arise.
- #emph[@lem:near.] This is the longest proof. It says that chains can be treated like lines also if their ends are close to each other. Step 1 uses (G) and @lem:cut to separate a chain from the rest of the graph. Step 4 uses that a line from an early group is smooth in the strip on the scale of the radius there, also if the two points belong to groups of different age.
- #emph[@lem:sep.] The property (L) of a dressed line is derived from the fact that the two positions of the later point give the same function. This is true only after the sum over all hidden points.
- #emph[@lem:line for large time differences, with @lem:margin.] It passes from round cells to long cells through the frequencies, and it has to cover all relative positions of the two cells.
- #emph[@lem:fam.] The axioms speak about smooth families with one parameter. The lemma reduces everything to such families, also in the limit $R->infinity$, in which $partial_t$ becomes a null direction.
- #emph[@prop:flat.] The existence of the inner integrals in flat space rests on power counting for each graph. The passage from Euclidean points to all orders of the operators is taken from @duch.
- #emph[@lem:order.] The sum over all graphs is rewritten with legs that are balanced, and then the inner factors cancel. This uses that $G$ depends only on the order of its ends, also if hidden points lie in the future of a detector.
- _The positive integral for far detectors._ They obey the same bound as a detector at a bounded radius. This uses the derivative in @eq:N. For the field without derivative it is false.

*The thermal character.* @sec:thermal and @sec:all are newer than the rest and have been checked less. An error there does not affect @thm:fin to @prop:other. The steps to check first are these.
- #emph[@thm:db.] The argument about slabs of time in @lem:conv, with the additional matrix $M$ in the lines between the branches, and the boundary value at $s=beta$ in step 1.
- #emph[@lem:shell and @lem:cap.] Near the sphere $r=1$ a self-energy is harmless only because of the field equation. The decomposition of the self-energy into a flat part with two derivatives and a small rest is used there to all orders. Numerically only the behavior of a single line near the sphere was tested.
- #emph[@prop:cut.] One rotation is used for all parameters at once, and @eq:sphere is used for ends far outside. The chain itself was tested at order $lambda^2$ only.
- #emph[@tab:mean.] The numbers have no rigorous error bounds. They depend on $r_"max"$, as they must, since $1-|r|^2$ includes losses far from the hole. We do not have a proof of the sign.
The growth like $log(1\/delta)$ in @sec:obst is derived, not tested: the script tests only the effect of a potential near the horizon. No theorem depends on it. @eq:db and @eq:bayes count single quanta. They need an interaction that disappears far away, because a quantum at infinity cannot be distinguished from a bundle of parallel quanta. We expect that they survive for counters that register only energies, but this is not shown.

#counter(heading).update(0)
#set heading(numbering: "A.1", supplement: [Appendix])

= Bounds for one line <app:line>

This appendix proves @lem:line. The explicit lines come first, then pairs of points for which the geometry is nearly flat, and then all other pairs.

For the proof of (i) at large time differences we need to know that round cells around two points are causally unrelated if the tube cells are. _Distances_ are measured in $(t,x,r Omega)$ at the radius in question.

#lemma("lem:margin", title: "margin")[
  Let no causal curve lead from $2alpha$ to $2beta$. Let $y' in alpha$ have the radius $r'$, let $beta$ have the radius $R$, and let $|sigma-sigma'|>=c_1 min(R,r')$ for these cells. There is a constant $c_*>0$ with the following properties.
  + Let $beta$ be a tube cell with $R>=R_5$ and $|sigma-sigma'|>=c' R$. Then no causal curve leads from $y'$ to a point with a distance of at most $c_* R$ from $beta$.
  + Let $r'<=c'R\/c_1$, or $|sigma-sigma'|>=c'R$ and $R<=C r'$. Then no causal curve leads to $beta$ from a point with a distance of at most $c_* r'$ from $y'$ (at most $c_*$, if $alpha$ is a near cell).
]
#proof[
  _Near cells $alpha$._ In (ii) the points in question belong to $2alpha$. In (i) such a curve would require $sigma-sigma'>=c'R$, since $sigma$ decreases at most by a constant along causal curves and $R_5$ is large. Now $2alpha$ contains a point $p$ with $r(p)>=1+c$, and by the choice of $C_0$ in @two causal curves lead from $p$ to all points with $r>=C_0 r(p)$, $sigma>=sigma(p)+C_0 r(p)$. This includes $beta$, a contradiction.

  _Outer cells $alpha$._ Let $z'$ be a point with a distance of at most $varrho'$ from $y'$, and let $z$ be one with a distance of at most $varrho$ from a point $y in beta$. In (i) $varrho'=0$, $varrho=c_* R$, and in (ii) $varrho'=c_* r'$, $varrho=0$. Suppose that a causal curve leads from $z'$ to $z$. If $beta$ is a near cell, we replace $z$ by the first point on the curve with the radius $r'\/2$, and $y$ by this point. Let $a>=0$ be the largest number for which $z_(-a)$ can still be reached from $z'$. There is a constant $C_*$ such that a point, moved into the future by $C_* varrho$, can be reached from all points with a distance of at most $varrho$. So if $a>=C_* (varrho+varrho')$, then $y$ can be reached from $y'$, a contradiction.

  Let $a<C_* (varrho+varrho')$. The points $z'$ and $z_(-a)$ are joined by a null geodesic, whose projection to space is a shortest curve for the optical metric $dif x^2+r^2 F^(-1) dif Omega^2$. Let $alpha_e$ be the angle at $z'$ between this curve and the outward radial direction, and let $Delta>=0$ be the difference of $u$ at $z_(-a)$ and $z'$.

  _First, $Delta<=C r'(1-cos alpha_e)$._ If $alpha_e<=pi\/2$, then $r$ increases along the geodesic. With $h(rho)=F(rho) r(z')^2\/(F(r(z')) rho^2)$
  $ Delta=integral ([1-h sin^2 alpha_e]^(-1\/2)-1) (dif rho)/F<=C sin^2 alpha_e integral_(r(z'))^infinity (h dif rho)/((1-h)^(1\/2))<=C r' sin^2 alpha_e , $
  because $1-h$ has a simple zero at $rho=r(z')$ and $h=O(rho^(-2))$. If $alpha_e>=pi\/2$, compare with a curve that consists of a radial part and of an arc at the smaller one of the two radii. Its length shows that $Delta<=C r'$.

  _Second, the corner can be cut._ Let $y'_-in 2alpha$ have the same $u$ and $Omega$ as $y'$, and an $x$ that is smaller by $c r'\/4$, and let $z'_-$ be obtained from $z'$ in the same way. An outgoing radial light ray leads from $z'_-$ to $z'$. Together with the geodesic it forms a curve with a corner of the angle $alpha_e$. The part after the corner has a length of at least $c_5 r'$: if $r'>=2R$ or if $beta$ is near, the radius changes by this amount, and otherwise twice the length is at least $Delta>=c c' r'$. The optical metric, divided by $r'^2$, is close to flat space on a ball of the size $c_5 r'$. In flat space a triangle with two sides $e$ and the exterior angle $alpha_e$ has a third side that is shorter than $2e$ by $2e(1-cos(alpha_e\/2))$, and this survives for nearly flat metrics with a smaller constant. So $z_(-a-delta)$ can be reached from $z'_-$ with $delta=c_3 r'(1-cos alpha_e)$. If $delta>=C_* (varrho+varrho')$, then $y$ can be reached from $y'_-$, a contradiction.

  By the first step this is the case if $Delta>=C(varrho+varrho')$. In (i) $Delta>=c'R\/2$. In (ii), if $r'>=2R$ or $beta$ is near, then $alpha_e>=pi\/2$, since otherwise the radius would increase, and $delta>=c_3 r'$. Otherwise $Delta>=c c' r'$. So a small $c_*$ is sufficient.
]

#proof(of: [@lem:line])[
  _(iii)._ We show two properties of $s$ in the coordinates of the cells, where derivatives are $partial_u$, $r partial_r$ and $r^(-1\/2) partial_Omega$.

  _(a) $s\/s_0$ has bounded derivatives in both points._ We have $partial_u s=-2(Delta u+Delta r)$ and $r partial_r s=r r' Q-2r Delta u$. The terms $r r' Q=M m Q$, $|Delta u|M$ and $Delta u^2$ are at most $s_0$. The angular derivative is at most $C r^(1\/2) r' Q^(1\/2)<=C M(m Q)^(1\/2)$ for $r=m$, and at most $C(M m)^(1\/2) (m Q)^(1\/2)$ for $r=M$. Applied twice it gives at most $C M$.

  _(b) Where $|s|<=c's_0$, the gradient of $s\/s_0$ in the coordinates of $beta$ is at least $c'$._ First let $Delta u=u-u'<=0$ for $y in beta$, $y' in alpha$. If $|Delta u|+m Q<=1$, then $|Delta r|>=c M$, since otherwise the cells would be in one cluster, and $|partial_u s|>=c M$. Let $|Delta u|+m Q>=1$. Then
  $ r partial_r s=r r' Q+2r|Delta u|>=0 , quad quad s=r r' Q-Delta u^2+2|Delta u|Delta r . $
  We claim that $s_0<=C r partial_r s$ if $|s|<=c' s_0$. Since $(m Q)^2<=4M m Q$ and $|Delta u| m Q<=Delta u^2+(m Q)^2$, it is enough to bound $M|Delta u|$ and $Delta u^2$. If $r=M$, then $M|Delta u|=r|Delta u|$, and $Delta u^2=r r' Q+2|Delta u|Delta r-s<=r partial_r s+c' s_0$. If $r=m$, then $Delta r=-|Delta r|$ and $Delta u^2+2|Delta u||Delta r|=r r' Q-s<=r partial_r s+c's_0$, and $M|Delta u|<=(r+|Delta r|)|Delta u|$. For small $c'$ this proves the claim.

  Now let $Delta u>0$. The cells $2beta$ and $2alpha$ are not causally related, because of the order, so that $s>=0$ for all pairs of their points. By the last paragraph with the two points exchanged, the gradient of $s\/s_0$ in the coordinates of $alpha$ is at least $c'$ where $|s|<=c' s_0$. So if $s\/s_0$ were very small at a point of $alpha$, it would be negative at a point of $2alpha$. Hence $s>=c'' s_0$ on the cells.

  In the metric $R^(-1)g_mk$ of the cell the square of the covector $dif s\/s_0$ is $4R s\/s_0^2$, which is at most $4c'$ in absolute value where $|s|<=c's_0$, because $R<=s_0$. So this covector is close to a causal one, and the prescription puts it into the interior of $cone$. Therefore $(r r'\/s_0)(s\/s_0)^(-1-j) log^i (s_0 dot s\/s_0)$ is $Lambda$ times powers of $log s_0$ times a bounded family of boundary values of analytic functions of $s\/s_0$, with singularities at $s=0$. Partial integration along the gradient proves the claim. Derivatives in $y'$ only raise the order of the singularity. For a point with $r<=R_5$ use the usual coordinates of flat space on unit cells. The proof is the same and shorter.

  _(ii), and (i) for $|Delta u|<=c_1 m$._ First let $m>=R_5$. We compare $s_B$ in (F) with $s$. Since $x-x'=Delta r+log((r-1)\/(r'-1))$ and $(t-t')^2-(x-x')^2=Delta u(Delta u+2(x-x'))$,
  #eqn("eq:sB", $ |s_B-s|<=C r r' Q\/m+C|Delta u|(1\/m+log(M\/m))<=C s_0/m , $)
  because $s_0>=M(1+|Delta u|)$ and $m log(M\/m)<=M$. The same holds for derivatives in the cells. So (a) and (b) hold for $s_B$ with other constants if $R_5$ is large, and $hat(W)_B$ is a function of the kind considered in (iii), up to the bounded coefficients $a$ and those of $cal(B)$, and up to $w$. This proves (i) and (ii) for $hat(W)_B$.

  By (F) $J$, its time derivatives and its rotations are bounded. For the derivative $r partial_r$ at fixed $u$ recall from @two that $J$ is the sum of a part with $dot(W)$, which is treated as in (T4) below, and of a sum over $l$ of terms $(2l+1)P_l$ times the real part of the Fourier transform of $n(k)k^(-1) psi_l^"up" (x) overline(psi_l^"up" (x'))$, where $n(k)=(e^(4pi k)-1)^(-1)$ and $psi_l^"up"$ is the wave from the horizon. Write $psi_l^"up"=e^(i k x) chi_l$. The wave equation with the potential $V_l$ gives $chi'_l (x)=-integral_x^infinity e^(2i k(y-x)) V_l (y) chi_l (y) dif y$, so that $|r chi'_l|<=C(l+1)^2 sup |psi_l^"up"|$. The convergence of the sum in @two has room for such factors. Higher derivatives are treated in the same way.

  If $m<R_5$, we treat the point with the smaller radius as a point of a near cell. This is included in what follows.

  _Pairs that are not flat: tools._ Let $B$ be a round cell of the size $c_* R_B$ at the radius $R_B$. The lemmas of @two hold for every sufficiently small size of the cells, with constants that depend on it. They use the coordinates $u\/R_B$, $R_B\/r$, $Omega$. We use $rho=r\/R_B$ in place of $R_B\/r$. This makes no difference, because the proofs need only that the coordinate lines of the second coordinate are null at every point of the cell. Let $e_Xi=tilde(theta) e^(-i Xi dot)$ in these coordinates, with a cutoff on $B$. For a point $z$ with radius $r_z$ let
  $ Phi_B (z)=(R_B r_z)/(d(d+r_z)) , quad quad d=R_B+|sigma_z-sigma_B| . $
  Move $B$ and $z$ back in time by the largest $b$ for which both are still after $S_0$, and write $hat(W)=W^0+J_1$, where $W^0$ is $hat(W)$ at the points that have been moved and $J_1=integral_0^b r r' dot(W) dif a$.
  - _(T1)_ Let $B$ reach $S_0$ first. Then $|W^0 (e_Xi,z)| ls (1+|Xi|)^p Phi_B (z)$, and $|W^0 (e_Xi,z)| ls (1+|Xi|)^(-N) Phi_B (z)$ for $Xi in.not cone$. This is the lemma on waves from one cell in @two. In this case its proof uses only the data on $S_0$ and (A), and not the order of the cells. A rotation of $z$ costs a factor $1+|Xi|$, because the state is invariant if both points are rotated. A time derivative in $z$ gains $d^(-1)$ and costs $1+|Xi|$, by (A) and because the state on $S_0$ is stationary.
  - _(T2)_ Let in addition $B$ be an outer cell, $|sigma_z-sigma|>=c'R_B$ on $B$, and let no causal curve lead from $z$ to $B$. Then the second bound in (T1) holds also for $Xi in cone without cone_B$, where $cone_B$ is the part of $cone$ on which $|Xi_rho|>=delta|Xi|$, with $Xi_rho$ the component of $Xi$ along $dif rho$. If the opening of $cone$ is chosen after $delta$, then $Xi_rho$ has one sign on $cone_B$ @two. This is a geometric mean of (T1) and of the lemma on outgoing wave packets @two. Here we use that $Phi_B>=c N^(-2)$, so that small powers of $Phi_B$ are free.
  - _(T3)_ Let $B$ reach $S_0$ first, and let no causal curve join $z$ and $B$ in either direction. Then $W^0 (e_Xi,z)=W^0 (z,e_Xi)$, and by complex conjugation the second bound in (T1) holds for all $Xi$ with $-Xi in.not cone$ as well, so for all $Xi$. This means that $W^0 (y,z)$ is, as a function of $y in B$, smooth on the scale $R_B$ with bound $Phi_B (z)$.
  - _(T4)_ $J_1$ is smooth in both points, in the coordinates of tube cells, with bound $Lambda$, if $|Delta|>=c_1 m$ for $Delta=sigma_z-sigma_B$. Indeed by (B)
    $ |J_1| ls integral (jb(s)^(-2) jb(s+Delta)^(-1)+jb(s)^(-1) jb(s+Delta)^(-2)) (R_B)/(jb(s)+R_B) (r_z)/(jb(s+Delta)+r_z) dif s ls 1/(1+|Delta|) M/(M+|Delta|) ls Lambda . $
    The factors matter only where $|s|<=|Delta|\/2$ or $|s+Delta|<=|Delta|\/2$, and there one of them is at most $2M\/(M+|Delta|)$. Rotations and time derivatives keep the bound. At bounded radii the lemma on radial derivatives in @two gives the others. At an outer point $y$ of radius $r$ with $|sigma|>=c''r$ a time derivative gains $1\/r$, and the wave equation, which is elliptic in the space variables, gives the derivatives $r partial_r$. If $|sigma|<c''r$, integrate the wave equation along the ingoing ray into the past until $sigma=-c''r$ @two. Then $r partial_r J_1$ at fixed $u$ is bounded by averages of $J_1$ and its rotations over a part of this ray of a length $<=C r$. Averages of the bound over $Delta$ on such an interval are again $ls (1+|Delta|)^(-1) M\/(M+|Delta|)$.
  Finally, $Phi_B (z)<=C Lambda$ if $|sigma_z-sigma_B|>=c_1 min(R_B,r_z)$, since $(R_B+|Delta|)(R_B+|Delta|+r_z)>=c(1+|Delta|)(M+|Delta|)$ and $m Q<=4m<=C|Delta|$.

  _Pairs that are not flat: tube cells $beta$._ Let $R>=R_5$ and $y' in alpha$, with $|sigma-sigma'|>=c_1 min(R,r')$. Divide $h_xi$ into finitely many pieces, each with support in a round cell $B$ of size $c_* R$. It is enough to treat $W^0$ for one piece.

  _Case 1: $|sigma-sigma'|>=c'R$, and $B$ reaches $S_0$ before $y'$._ By @lem:margin (i) no causal curve leads from $y'$ to $B$, so (T1) and (T2) apply. In the coordinates of $B$ the function $h_xi$ has the frequency $Xi_0=(R xi_u,xi_rho,R^(1\/2) xi_vartheta)$. Write
  $ mu(beta)^(-1) h_xi=integral g(Xi) thin e_Xi thin dif Xi , quad quad |g(Xi)|<=C_N (1+|xi(Xi)-xi|)^(-N) , quad quad xi(Xi)=(Xi_u/R,Xi_rho,Xi_Omega/R^(1\/2)) , $
  where the factor $R^2$ from $mu(beta)^(-1)$ has been cancelled by the volume of the tube cell in $B$. The function $g$ is spread over a volume $R^2$, and this would be too much if all frequencies contributed. But on $cone_B$ we have $|Xi|<=delta^(-1)|Xi_rho|$. There the integral of $(1+|Xi|)^p |g|$ is at most $C(1+|xi_rho|)^(p+4)$. Outside $cone_B$ the bound $(1+|Xi|)^(-N)$ makes the integral converge. This gives the first claim in (i). Now let $xi in.not cone$, where $cone$ belongs to the tube cell. For $Xi in cone_B$ the covector $xi(Xi)$ differs from its part along $dif rho$ by at most $C R^(-1\/2)|Xi_rho|$. The direction of $dif rho$, with the sign that belongs to $cone$, is a null direction of @eq:tube and lies in the interior of $cone$. So $|xi(Xi)-xi|>=c(|xi|+|xi(Xi)|)$, and $g$ is rapidly decreasing in both. For $Xi in.not cone_B$ we have $|Xi|>=|xi(Xi)|$, and the product of $(1+|Xi|)^(-2N)$ and $|g|$ is at most $C(1+|Xi|)^(-N) (1+|xi|)^(-N)$. This gives the second claim.

  _Smoothness in $y'$._ Time derivatives and rotations cost powers of $1+|Xi|$, which have just been shown to be harmless. They are the important ones. The radial derivatives follow from the wave equation. For near cells $alpha$ use the lemma on radial derivatives @two. If $r'<=C d$ with $d=R+|sigma-sigma'|$, then $r' partial_(t')$ is bounded by (T1), and the wave equation is elliptic in the space variables on the scale $r'$. Let $r'>=C d$, and put $w'=1\/r'$. We claim that at fixed $u'$
  $ |partial_(w') W^0 (e_Xi,y')| ls R(1+|Xi|)^p , quad "and" quad ls R (1+|Xi|)^(-N) "for" Xi in.not cone_B . $
  This is sufficient, since $r' partial_(r')=-w' partial_(w')$ and $R\/r'<=C Phi_B (y')$. For $sigma'<=sigma-c'R$ integrate the wave equation along the ingoing ray @two, which starts on $S_0$, has a length of at most $C r'$ and stays in this region. The derivative $partial_(w')$ at $y'$ is bounded by its value on $S_0$ and by the integral of $|W^0|$ and its rotations over the ray, hence by the integral of $Phi_B<=C R\/d$, which is $ls R$. For $sigma'>=sigma+c'R$ write $W^0 (e_Xi,y')=W^0 (y',e_Xi)+i e(y')$, where $e$ is the difference of the retarded and the advanced solution with source $e_Xi$. For $Xi in cone$ the first term is small on all rays from $S_0$, by (T1) for $-Xi$, and is treated as before. The solution $e$ is known explicitly for $c'R\/4<=sigma'-sigma<=c'R$, also at $w'=0$ (see the proof of the lemma on outgoing wave packets @two). Its derivatives with respect to $u'\/R$, $R w'$ and $Omega'$ are there at most $C(1+|Xi|)^p$, and $C_N (1+|Xi|)^(-N)$ for $Xi in cone without cone_B$. From there integrate along the ingoing ray as before. For $Xi in.not cone$ no decomposition is needed. Higher derivatives are treated in the same way.

  _Case 2: $|sigma-sigma'|>=c'R$, and $y'$ reaches $S_0$ before $B$._ Then $y'$ is lower than $B$ with respect to $S_0$, so that no causal curve leads from $B$ to $y'$. By @lem:margin none leads back. Let $C_6$ be a large constant.
  - _$R>=C_6 r'$._ From $2alpha$ causal curves lead to all points with $r>=2C_0 r'$, $sigma>=sigma'+2C_0 r'$. So $sigma<=sigma'-c'R$, and after the shift $sigma'<=C$. So both points are outside the future of the collapse, where $W$ is the vacuum of the static star. This is the second case in the proof of the lemma on waves from one cell in @two, with the bound $Phi_B$. As in (T3) it holds with the factor $(1+|Xi|)^(-N)$ for all $Xi$. Since $r'<=R$, the smoothness in $y'$ follows as in case 1.
  - _$R<=C_6 r'$._ Exchange the roles. Let $B'$ be the round cell of the size $c_* r'$ around $y'$. It reaches $S_0$ before $y in beta$. By @lem:margin (ii) no causal curve leads from $B'$ to $y$. None leads from $y$ to $B'$, because its length would be at least $c c' r'$ and its height above $S_0$ would increase accordingly, while $y'$ is lower than $y$. So (T3) holds with $B'$ and $z=y$. The bound is $Phi_(B')(y)<=C Lambda$. Time derivatives and rotations in $y$ act on $y'$ instead, because of the symmetry, and radial derivatives follow from the elliptic equation on the scale $R<=C_6 r'$.

  _Case 3: $|sigma-sigma'|<c'R$._ This range is not covered by the lemma on wave packets. Since the pair is not flat, $r'<=c'R\/c_1$ is much smaller than $R$. No causal curve leads from $beta$ to $alpha$, since $v$ would have to decrease, and none leads back. We use $y'$ as the source. Let $B'$ be the round cell of the size $c_* r'$ around $y'$, or a cell of the size $c_*$ if $alpha$ is near. It reaches $S_0$ first, since $y$ is higher by at least $R\/2$. By @lem:margin (ii) and (T3) $W^0$ is smooth in $y'$ on the scale $r'$ with the bound
  $ Phi_(B')(y) ls r'/(r'+|sigma-sigma'|)<=C Lambda . $
  Again time derivatives and rotations in $y$ act on $y'$. For the radial derivative follow the ingoing ray from $y$ into the past until $sigma'-sigma=c'R$. On this ray no causal curve leads from $B'$ to $y$ either. At its end a time derivative gains $1\/R$ by (T1), and the elliptic equation gives $|partial_w W^0| ls R Phi_(B') ls r'$, $w=1\/r$. Along the ray
  $ |partial_w W^0| ls r'+integral_0^(C R) r'/(r'+|sigma-sigma'-a|) dif a ls r' , $
  so that $|r partial_r W^0| ls r'\/R ls Lambda$. Higher derivatives $R^(-1) partial_w$ are treated in the same way.

  _Near cells $beta$._ If $beta$ reaches $S_0$ first, then (T1) with $R_B=1$ is claim (i) for $W^0$, and the smoothness in $y'$ follows as in case 1. For large $r'$ the ray starts where $sigma'-sigma$ is a constant, and there the solutions with source $e_Xi$ are smooth in the coordinates $u'$, $w'$, $Omega'$, up to $w'=0$. If $y'$ reaches $S_0$ first and is near, all points are in a compact set after the shift, and the wave front set of $W$ gives the claim. If it is an outer point, use $B'$ as in case 2.
]

= Points in one cluster and early points <app:fam>

This appendix contains the proofs for @sec:fam and @sec:early.

== The state

#proof(of: [@lem:state])[
  By Duhamel's formula $W''_eta (h,h')$ is a smooth function of $eta$, and its derivatives are bounded by $C^m$ norms of $h$ and $h'$. So as a distribution in $(eta,y,y')$ it has no covectors in its wave front set whose parts at $y$ and $y'$ vanish. The other covectors are given by propagation of singularities. This is the condition for an admissible family in @hw2. It also gives the decay for $W''_eta$, as in the proof of @lem:fam.

  $w_eta$ is symmetric, because both functions have the same commutator, which depends only on the metric in the cluster. If $W_eta$ has the decay that is claimed, then so has $w_eta$, and by symmetry $w_eta$ decays also away from $(-cone) times cone$. The two sets have only zero in common, so $w_eta$ decays in all directions, and this is the last claim. It remains to consider $W_eta$.

  For near cells $W$ is $W_U$ up to a smooth function with bounded derivatives by (B) and (C), and $W_U$ is one fixed stationary Hadamard distribution. The same is true of $W_A$ at bounded radii. For $W_B$ in the tube use (F). In the coordinates of the cluster it says that
  $ W_eta=R^(-1) hat(W)_B=(varrho varrho' a)/(4pi^2 S)+1/R (cal(B)(S)+w) , quad quad S=s_B/R , $
  where $S$, $a$ and $w$ are smooth with bounded derivatives, also at $eta=0$, and $cal(B)$ has a logarithmic singularity at $S=0$ with smooth coefficients. A derivative with respect to $eta$ at fixed $u$, $varrho$, $vartheta$ is $-R$ times a combination of $r partial_r$, $r'partial_(r')$ and rotations by small angles. By (F) these derivatives of $cal(B)$ and $w$ have the same form, so that $partial_eta (eta w)$ is bounded. For $eta=0$ $S$ is the square of the distance in flat space, $S=g_0 (Delta,Delta)$. Let $e$ be a constant vector in the interior of the forward cone of $g_0$ with $g_0 (e,e)=-1$. Then
  $ g_0 (Delta-i tau e,Delta-i tau e)=g_0 (Delta,Delta)+tau^2-2i tau g_0 (Delta,e) , quad quad |g_0 (Delta-i tau e,Delta-i tau e)|>=c tau(|Delta|+tau) . $
  In general continue $S$, the coefficients and the cutoffs almost analytically to the points $y-i tau e$, $0<tau<=1$. On the zero set of $S$ the derivative along $e$ is at least $c|Delta|$ in absolute value. So the lower bound $|S|>=c tau(|Delta|+tau)$ remains true for small $eta$. Stokes' theorem for the shift from $tau=0$ to $tau=1$ gives
  $ abs(integral h(y) e^(-i xi y) thin W_eta (y,y') dif y)<=C e^(-xi(e))+C_N integral_0^1 tau^N tau^(-4) e^(-tau xi(e)) dif tau<=C_N (1+xi(e))^(3-N) $
  whenever $xi(e)>=0$. Every $xi in.not cone$ has $xi(e)>=c|xi|$ for one of finitely many such vectors $e$. Derivatives in $y'$ only change the power of $tau$. This is the decay for $xi in.not cone$, and for $xi' in.not -cone$ exchange the points. The limit $tau->0$ is the one that belongs to $W_B$: for $R<infinity$ the vector $partial_t$ is in the interior of the forward cone, and it can be deformed into $e$ without a zero of $S$. Powers of $log S$ do no harm, so the same proof applies to the explicit lines of @lem:line (iii), divided by $R$. For $W_A$ and $W_B$ in cells of the size $c r$ at large radii the argument is the same, where the limit $1\/r=0$ is flat space with the usual time direction.
]

== Products of $n$ points

#proof(of: [@lem:fam])[
  _One factor $upright(T)$, unit length one._ The metrics $g_eta$ depend smoothly on $eta$, also at $eta=0$. Let $W''_eta$ be the two-point function that agrees with the Minkowski vacuum before the perturbation of the flat metric. It is an admissible family by @lem:state. The axiom of smooth dependence on the metric is stated in @hw2 for time-ordered products with any number $n$ of factors. It says that the coefficient functions $t(eta,x)$, $x=(x_1,...,x_n)$, are distributions in $(eta,x)$ jointly, and that every covector $(varsigma,zeta)$ in the wave front set has $zeta in cal(C)_T^((eta))$, where $cal(C)_T^((eta))$ is the allowed set of the metric $g_eta$ for $n$ points and does not contain $zeta=0$.

  Let $hat(t)(varsigma,zeta)$ be the Fourier transform of $t$ with a cutoff. Since $(varsigma,0)$ does not occur in the wave front set, there is a $C$ with $|hat(t)|<=C_N (1+|varsigma|+|zeta|)^(-N)$ for $|varsigma|>=C|zeta|$. For fixed $eta$ the transform in $x$ is $(2pi)^(-1) integral hat(t)(varsigma,zeta) e^(i varsigma eta) dif varsigma$. The part $|varsigma|<=C|zeta|$ is at most $C(1+|zeta|)^p$, and the rest is bounded. If $zeta$ lies in a closed cone that does not meet $cal(C)_T^((eta))$, both parts decrease rapidly. So for fixed $eta$ the distributions $t(eta,dot)$ are bounded with decay in this cone, uniformly in $eta$. A derivative in $eta$ gives a factor $varsigma$, which only raises $p$.

  _The unit of length._ In the rescaled metric the unit is $nu^(-1)$ with $nu=R^(1\/2)$. By the axiom of scaling the coefficient functions are $nu^a$ times a polynomial in $log nu$ whose degree $d$ is bounded in terms of $n$ and the powers. A polynomial of degree $d$ is a linear combination of its values at $d+1$ fixed numbers $nu in [1,2]$. The previous step applies to these values, with the metrics $nu^2 g_eta$.

  _The state._ By @lem:state $w_eta=W_eta-W''_eta$ is smooth with bounded derivatives, uniformly in $eta$. The coefficient functions for normal ordering in $W_eta$ are finite sums of those for $W''_eta$, multiplied by powers of $w_eta$. For $overline(upright(T))$ take complex conjugates.

  _Several factors._ By Wick's theorem the coefficient functions of the whole product are sums of products of coefficient functions of the single factors and of lines $W_eta (y,y')$, where $y$ stands in an earlier factor than $y'$. Such a line has covectors in $cone times (-cone)$. Products of bounded families are again bounded, with the decay that follows from the sums of covectors, if a sum of covectors of the factors vanishes only when all of them vanish @hormander. By compactness of the set of directions and of the configurations this is uniform. Let therefore a sum of covectors of the factors be given, with the value $xi_y$ at the point $y$, where $xi_y=0$ for all $y$, or $k=1$ and $(xi_y)$ lies in the cone of the lemma. A covector in $cal(C)_T$ is a sum of contributions of null geodesics between different points and of covectors at coinciding points with the sum zero.

  Go through the operator product from the left. In a factor $overline(upright(T))$ earlier points stand to the left. Let $P$ be the set of all its remaining points at one place, chosen such that no other remaining point of this factor lies in its causal past. In a factor $upright(T)$ later points stand to the left, and we take the causal future instead of the past. In both cases $P$ stands to the left of all remaining points to which it is joined by lines, also if these belong to later factors and lie at the same place. So the covectors of these lines at $P$ lie in $cone$, and their sum is $k_P in cone$, with $k_P=0$ only if each of them vanishes. The covectors inside $P$ add up to zero, so $k_P=sum_(y in P) xi_y$. If all $xi_y$ vanish, then $k_P=0$. Remove $P$ and repeat. In the end all covectors vanish. For $k=1$ and $(xi_y)$ in the cone of the lemma, the right side is in $-cone$ for $P subset I_1$, so again $k_P=0$, and then all $xi_y$ with $y in P$ vanish as well, because $cone$ contains no line. Once $I_1$ has been removed, use the same argument for $I'_1$ from the right: a set $P subset I'_1$ of points at one place without other remaining points in its causal past stands to the right of all others, its lines have covectors in $-cone$, and $xi_y in cone$. This also shows the claim in a small conic neighborhood.
]

== Early points <app:early>

#proof(of: [@lem:earlyn])[
  _The compact region._ Let $zeta_i$ be covectors at the $y_i$ that survive the integration over $G$. At each point of $G$ the covectors of the inner and outer lines add up to zero. The outer ones lie in $cone$ for points on the left and in $-cone$ for points on the right. So the inner ones lie in the cone of @lem:fam and vanish. Then the outer ones vanish, and all $zeta_i$. So the result is smooth. For large $r_i$ use the field equation as in @one.

  _The static region: groups of close points._ Let $m>=2$, and let $I$ be the set of points on the left. Put $l_z=1+r_z$, and let $d_(z z')$ be the distance of $z$ and $z'$ in $(t,bold(z))$, divided by $(l_z^2+l_(z')^2)^(1\/2)$. Take constants $kappa_1<<dots.c<<kappa_(n+1)<<1$. As above, for every configuration there is an $i<=n$ such that chains of points with $d<=kappa_i$ and with $d<=kappa_(i+1)$ give the same groups. On this set the points of one group have $d<=C n kappa_i$, and points of different groups have $d>kappa_(i+1)$. There is a partition of unity into smooth functions of the numbers $d_(z z')^2$ that is subordinate to slightly larger sets of this kind.

  Causal curves cannot lead from one group through others and back. Along a causal curve the time increases by at least $c$ times the distance, so at least by $c thin kappa_(i+1) (l+l')$ from one group to the next, and inside a group it changes by at most $C kappa_i l$. So by causal factorization $overline(upright(T))$ is the ordered product of the $overline(upright(T))$ of the groups, with the earlier groups to the left.

  _The rotation._ Choose a point $a(z)$ in the group of $z$, and for $0<=Theta<=1$ and a small $kappa_0>0$ put
  $ M_Theta: quad t_z->t_z+i Theta kappa_0 thin t_(a(z)) quad (z in I) , quad quad t_z->t_z-i Theta kappa_0 thin t_(a(z)) quad (z in.not I) . $
  A line $K(i(t_z-t_(z'))+0)$ of the static vacuum, with $z$ to the left of $z'$, is analytic where the argument has a positive real part. We have $t<=-c m$ in $G$. For a line from $z in I$ to a later point the real part is $Theta kappa_0|t_(a(z))|>=c Theta kappa_0 m$. For a line from $I$ to a point on the right it is $Theta kappa_0 (|t_(a(z))|+|t_(a(z'))|)$. For two different groups in $I$ it is $Theta kappa_0 (t_(a(z'))-t_(a(z)))$, which is positive if the group of $z$ is earlier. If the two times are close compared to the distance, then the points are spacelike to each other, and the kernel is analytic on both sides. Inside a group the differences of the times do not change. The state is static, so the renormalized products in the groups do not change either. Hence all lines are analytic along the deformation.

  _Bounds for fixed $Theta$._ By (D) outer lines are at most $C Theta^(-2)(m+r_i)^(-2)$, lines between left and right at most $C Theta^(-2)m^(-2)$, and lines between different groups at most $C Theta^(-2) cal(D)_(z z')^(-2)$ with $cal(D)_(z z')=l_z+l_(z')+|t_z-t_(z')|$. Derivatives on the scales $m$, $cal(D)$ and $l$ cost at most $Theta^(-1)$, in time by Cauchy's formula and in space by the elliptic equation. In a group of $j$ points with $q$ lines the renormalized product is by @lem:fam at most $C(1+log l)^p l^(-2q)$ times a bounded family on cells of the size $l$. Integrated with functions that are smooth on the scale $Theta l$ this is at most $C Theta^(-p)(1+log l)^p$ times the integral of $product cal(D)^(-2)$ over the same region. Loops are at most $C l_z^(-2)$. So the integral over $M_Theta$ is at most
  $ C Theta^(-p) (1+log m)^p product_i (m+r_i)^(-2) dot cal(I)_m , quad quad cal(I)_m=integral_(|t|+r<=C m) product_"inner lines" cal(D)_(z z')^(-2) product_"loops" l_z^(-2) product_z dif^4 z . $

  _The weights._ Continue the weights almost analytically. A weight in $t_z$ varies on the scale $m$. Its argument gets an imaginary part of at most $C Theta m$, and the velocity of the deformation is at most $C m$. A function of $d_(z z')$ depends on $t_z-t_(z')$ and varies only where this is at most $C l$. There $t_(a(z))-t_(a(z'))$ is at most $C l$ as well, so the imaginary part of $t_z-t_(z')$ is at most $C Theta l$ and its velocity at most $C l$. So the terms with $overline(partial)$ of the weights, multiplied by the velocity, are $O(Theta^N)$ for every $N$. All other factors are analytic. By Stokes' theorem the derivative of the integral over $M_Theta$ with respect to $Theta$ contains only these terms. For $N>p$ it is integrable down to $Theta=0$. So the integral at $Theta=0$ is bounded by the expression above with $Theta=1$.

  _The integral._ For a set $S subset G$ let $k_S=4|S|-2I(S)$ be the number of line ends that leave $S$. It is even, and it is not zero, because $G$ is connected and has outer lines. So $k_S>=2$. The function $cal(D)$ obeys the triangle inequality. Unite points and sets of points at the scales $varrho=1,2,4,...$, beginning with single points at the scale $l_z$, whenever they contain points with $cal(D)<=varrho$. Let $cal(I)_S (varrho)$ be the integral over the positions of the points of $S$ up to a common translation in time, if $S$ has been formed at the scale $varrho$. Then
  $ cal(I)_S (varrho)<=C(1+log varrho)^p varrho^(k_S-1) . $
  For one point with $e$ loops this is $integral_(l tilde varrho) l^(-2e) dif^3 z<=C varrho^(3-2e)$. Let $S$ be formed from $S_1,...,S_j$ with the scales $varrho_i<=varrho$. There are $j-1$ relative translations, each with a factor $C varrho$, and each of the $q$ lines between different $S_i$ gives $C varrho^(-2)$. Since $k_(S_i)-1>=1$, the sums over $varrho_i$ give $C varrho^(k_(S_i)-1)$. The exponents add up to $j-1-2q+sum_i (k_(S_i)-1)=k_S-1$. For $S=G$ the common translation in time gives a factor $C m$, and $cal(I)_m<=C(1+log m)^p m^k$.
]

== Explicit lines at early points <app:explicit>

We show that @lem:earlyn remains true if some of the lines are explicit functions as in @lem:line (iii), with the differential operators of @prop:exp. The proof of @lem:earlyn uses three properties of a line: it is analytic along the rotation, it has the bounds for fixed $Theta$, and derivatives cost at most $Theta^(-1)$. We check them. For $r>=R_0$ we have $tau=t-log(r-1)$, and for $r<=R_0$, where only flat space occurs, let $t$ be a function of $tau$ and $r$ that continues this one, with $|partial_r (t-tau)|<=C\/R_0$. The rotation shifts $t$ and $tau$ by the same imaginary number. Let $zeta=Delta tau-i epsilon$ be the difference of the flat times after the rotation, and $d$ the distance in flat space, so that

$ s=d^2-zeta^2=(d-zeta)(d+zeta) . $
For $epsilon!=0$ $s$ is never zero or negative, because $zeta^2>=d^2$ would make $zeta$ real. So $s^(-1) log^i s$ is analytic. For a line from $z$ in the group to a later point $y'$ we have $epsilon>=c Theta m$ and $|z|+|t_z|<=C m$. If $|sigma'|>=C'm$, then $|d-Delta tau|>=c|sigma'|$, and otherwise $|d-zeta|>=epsilon$. In the same way $|d+zeta|>=c Theta(m+|sigma'|+r')$, because $y'$ is late. So $|s|>=c Theta^2 (m+|sigma'|)(m+|sigma'|+r')$, and $|r r'\/s|<=C Theta^(-2) Lambda_m$. For two points of $G$ in different groups, or on different sides, the bound $C Theta^(-2) cal(D)^(-2)$ for $s^(-1)$ follows as for $K$: where the two times are close compared to the distance, $s>=c thin cal(D)^2$, and here one uses that $t-tau$ varies by at most $C|r-r'|\/R_0$; elsewhere $epsilon>=c Theta cal(D)$ and $|s|>=epsilon(d+|Delta tau|+epsilon)\/2$. Inside a group explicit lines join single points of a chain, and @lem:state and the argument in the proof of @lem:fam apply. The operators of @prop:exp have coefficients that are smooth on the scale of the group. In the integral at the end of the proof their points have only two lines. Without the hats the weight of such a point is at most $C m^(-2)$, so that its integral is at most $C varrho^(k_S+1) m^(-2)<=C varrho^(k_S-1)$. Or, for the operator $(theta^2-1)cal(P)_mk$ in @prop:exp, one of the lines is $cal(D)^(-4)<=cal(D)^(-2) l_z^(-2)$, as for a point with a loop. So the bound is the same.

= Chains with both ends in one cluster <app:near>

This is the longest proof of the paper. Steps 1 to 4 show (i), and step 5 shows (ii).

#proof(of: [@lem:near])[
  By @lem:chain2 all dressed lines have the property (L) with the bound $Lambda$ for ends in different clusters. So a dressed line needs no further treatment if its ends lie in different clusters. We remove the other ones step by step. The enlargement factors for the clusters are chosen with $K_(i+1)>=C n K_i$, where $n$ is the number of all points.

  _Step 1: one step._ Let $D$ be a dressed line with both ends in one cluster at the radius $R$, and first let there be no early points. Take $nu$ as in @lem:edge and insert $1=nu+(1-nu)$ at the first point $z$ of the chain. On the support of $1-nu$ we have $z!=y$. By @lem:cut the line from $y$ to $z$ can be separated. What remains is a graph in which the chain is attached only to $x$, by one line, and by (G) its coefficient function is a product. So the integral over the hidden points of this chain gives the coefficient function of $cal(S)$ without $D$, multiplied with $A(1-nu)Sigma_1 D'=E(y,x)$. By @lem:edge this factor is a smooth function $ls R$, the same for all positions. It can be treated as a weight. The dressed line has disappeared.

  In the term with $nu$ we make the points of the skeleton $overline(S)_1$ visible and add them to $cal(S)$. The result is a skeleton $cal(S)'$ with the weight $nu(z)$. In place of $D$ it has the ordinary line from $y$ to $z$, the lines of $overline(S)_1$, which may be dressed, and the line $D'$ from $z'$ to $x$, which is ordinary for $j=1$ and otherwise dressed. For $cal(S)'$ choose cells for the new points and new clusters.

  _Step 2: the end of the procedure._ Each step removes a dressed line or makes at least one hidden point visible. So after finitely many steps no dressed line has both ends in one cluster. The new clusters can contain ends of lines that were in different clusters before; then these lines are treated as well. The functions $E$ remain smooth weights. In the end the points in each cluster are joined by ordinary lines and smooth weights, and @lem:fam applies. Lines between clusters have the property (L). So we have a finite sum of composite graphs. A smooth weight $E$ counts like a line in the cluster, with $R$, and $Lambda_e$ is comparable to $R$ there.

  _Step 3: the integral over the new points._ We show that one step with $nu$ does not increase the bound. The new factors are
  $ Lambda(y,z) product_(e in overline(S)_1) Lambda_e thin Lambda(z',x) , quad quad Lambda(y,z)>=c R , quad r_z<=C R . $
  Let $e_0$ be a line of $overline(S)_1$ that ends at $z$, or the loop if $overline(S)_1$ is one point. Then $Lambda_(e_0)<=r_z<=C Lambda(y,z)$. By @lem:trees the other lines form two spanning trees $tau_1,tau_2$ of $overline(S)_1$. So the product is at most
  $ C Lambda(y,z)^2 product_(e in tau_1) Lambda_e product_(e in tau_2) Lambda_e Lambda(z',x)<=C/2 Lambda(y,z)^2 (product_(e in tau_1) Lambda_e^2+product_(e in tau_2) Lambda_e^2) Lambda(z',x) . $
  As in the proof of @lem:tame, the integral over the new points is $ls Lambda(y,x)$ by @eq:row and @lem:comp (a). Here the restriction to $z$ near $y$ is essential. Without it the integral is larger by a factor $R$. This proves (i) if there are no early points.

  _Step 4: early points._ Let $y$ be early, so that $t<=-c_0 r$. Let $psi$ be a smooth function of $t\/r$ (of $t$ near the star) that is one for $t<=-3c_0 r\/4$ and zero for $t>=-c_0 r\/2$, and use $psi$ in place of $nu$. The remainder is $E=A(1-psi)cal(P)D=A[cal(P),psi]D$. There are no boundary terms, because points $z$ outside the causal past of $y$ and $x$ cancel after the sum over their positions, and in this past $1-psi$ has compact support.

  In the term with $psi$ the point $z$ is early and becomes visible. All lines at $z$ are soft. In step 3 remove a line of $overline(S)_1$ at $z$. It is $ls 1$. What remains is $ls integral Lambda(y,z) K(z,z') Lambda(z',x) dif mu dif mu$ with a tame kernel, and by @lem:tame this is $ls sf(y,x)$.

  In $E$ the point $z$ lies in the strip $-3c_0 r\/4<=t<=-c_0 r\/2$. It becomes a visible late point with two lines. Its distance from $y$ is at least $c thin r_z$, and it does not lie in the causal past of $y$: there we would have $r_z>r_y$ and $t_y-t_z<=c_0 (r_z-r_y)$, which is less than the distance in space. The coefficients of $[cal(P),psi]$ are of the size of $r partial$ and $1$. Put the derivatives on the line $A(y,z)$. After the integration over the group of $y$ by @lem:earlyn this line is a smooth function of $z$ on the scale $r_z$, so they cost only a constant. The result is $ls integral Lambda(y,z) Lambda(z,x) dif mu(z) ls sf(y,x)$ by @lem:comp (c). Now the dressed line ends at the late point $z$ instead of $y$, which happens at most once at each end. If $x$ is early, do the same at the other end. After this only ordinary lines end at visible early points, so @lem:earlyn applies to them. The dressed lines join late points. Their hidden points can still be early, but this does not matter for lines with the property (L), and lines with both ends in one cluster are treated by steps 1 to 3. If these steps make early points visible, repeat step 4. The number of hidden points decreases, so this ends.

  _Step 5: the difference._ Apply steps 1 to 3 to both spacetimes, with the same cells and the same $nu$. The terms correspond to each other. For new points with $theta<1$ we do not compare. Such a point has at least one soft line, and we estimate both terms separately. For the others exchange the factors one after the other. In every cluster either the coefficient function belongs to $g$ or it belongs to $g_mk$, so the two metrics are never mixed in one renormalized product. Lines between clusters and weights are smooth functions, and they may belong to different metrics if causal relations are defined by the wider cones of $g_mk$.
  - _Coefficient functions of a cluster._ In the coordinates of a cell $R^(-1)g$ and $R^(-1)g_mk$ depend smoothly on $1\/R$ and agree for $1\/R=0$. The same holds for the flat and the true two-point functions divided by $R$, up to terms $ls R^(-1)$ that are smooth or have a logarithmic singularity. By @lem:fam the derivative with respect to the parameter is again a bounded family. So the difference has an additional factor $ls R^(-1)$. If no line joins points of the cluster, the coefficient function is one and there is no difference. Otherwise the factor turns one line $Lambda_f<=C R$ into a soft one.
  - _Lines between clusters._ The difference is soft by @lem:diff and @lem:chain2.
  - _Weights $E$._ In $A[cal(P),nu]D$ the difference of $A$ or $D$ is soft, and $[B,nu]$ is $ls R^(-1)$. So the difference of the two functions $E$ is $ls R dot R^(-2) dot R=1$.

  So for the graph that remains after all steps the difference is dominated by the sum over its lines $f$, with $Lambda_f$ replaced by $sf_f$. It remains to go back through the steps. If $f$ is one of the lines of the graph before the step, use step 3 for the others. If $f$ is new, there are three cases.
  - _$f$ is a line of $overline(S)_1$._ Remove $f$ in place of $e_0$. We obtain $Lambda(y,z)$, a tame kernel and $Lambda(z',x)$, and the integral is $ls sf(y,x)$ by @lem:tame.
  - _$f$ is the line from $z'$ to $x$._ By step 3 and @lem:comp (b) the integral is $ls sf(y,x)$.
  - _$f$ is the line from $y$ to $z$._ Remove $e_0$, which is $ls R$. The integral over the points of $overline(S)_1$ except $z$ is $ls Lambda(z,x)<=C R$. The points $z$ near $y$ have a measure of at most $C R^(-2)$. So the result is $ls 1$.
  In all cases the line $D$ of the graph before the step is replaced by a soft one. This proves (ii).
]

#pagebreak(weak: true)

= Numerical tests <app:tests>

The programs in the folder `tests` next to this paper test the elementary steps of the proof. The file `README.md` there says which program belongs to which statement. The programs do not test the facts in @sec:used or the theorems as a whole. The two rows of @tab:checks on @thm:lim are the only tests of a complete result about late times (@fig:log). They compare a consequence of @thm:lim at order $lambda^2$ with a separate calculation.

#show figure.where(kind: table): set block(breakable: true)
#figure(kind: table, placement: none, caption: [Tests. The integrals are Monte Carlo values with importance sampling, if nothing else is said.])[
  #set text(8.9pt)
  #set par(justify: false)
  #show table.cell: set block(breakable: false)
  #table(columns: (2.2fr, 2.6fr), align: left, stroke: none, inset: (x: 5pt, y: 3.4pt),
    table.hline(stroke: 0.8pt),
    table.header([Test], [Outcome]),
    table.hline(stroke: 0.4pt),
    [@lem:line (iii): scaled gradient of $s$ where $|s|<=0.1 s_0$, $Delta u<0$, for 4 million pairs with radii up to $10^7$ and $|Delta u|$ up to $10^8$], [At least $0.41 s_0$, with both null components of positive energy. No derivative exceeds $2 s_0$. For $Delta u>0$ all unrelated pairs have $s>=0.3 s_0$],
    [Explicit lines at early points: largest $Theta|r r'\/s|\/Lambda_m$ after the rotation of @lem:earlyn, $Theta=1,0.1,0.01$], [$m=300$: 145, 145, 145. $m=10^4$: 124, 44, 41. $m=10^6$: 86, 61, 48. $s$ is never zero or negative],
    [@prop:exp and @prop:out as identities for random matrices], [Largest error $1.3 times 10^(-14)$],
    [@lem:tri: largest value of the left side divided by $Lambda(y,x)$, 5 million triples, radii up to $10^6$], [4.00, and 3.99 in a second program with other samples. Without $kappa_y$ and $kappa_x$ the ratio reaches $10^6$],
    [@lem:comp: largest ratio of the two sides for 150 pairs, radii up to $10^2$, ..., $10^6$, divided by $log^3$ of the radius], [(a) and (b) 1.2, 0.6, 0.4, 0.3, 0.2; (c) 8.9, 5.8, 3.7, 1.8, 1.5. So the ratio grows more slowly than $log^3$],
    [@lem:comp (c) with $max(r_z,delta_(y z))>=H N_0$: ratio of the two sides times $H$, 150 pairs], [359, 335, 250 for $H=10,10^2,10^3$],
    [Step 3 of @lem:near for a sunset at $z,z'$: integral divided by $Lambda(y,x)$, largest of 40 pairs, $R=10^2$ to $10^5$], [$z$ near $y$: 1650, 1810, 2030, 1790. All $z$: $1 times 10^7$ to $3 times 10^9$, so the cut is necessary],
    [@lem:trees for all graphs up to order 5], [The two trees exist after the removal of any line],
    [The product of all lines with two spanning trees, all skeletons with 4 detectors and up to 4 points, and with 6 detectors and up to 3 points: largest exponent of a length $N$, by linear programs], [0, and $-1$ if a point has the distance $N$ (up to 3 points)],
    [@prop:tame in the same way, for the loop, the sunset and a set of three points, against $min(1,Lambda)$], [0 with one soft line. Without it $+1$],
    [@lem:mark for 1500 random clusters with 3 to 6 points], [No forbidden covector],
    [@prop:exp on Schwarzschild, spherical waves, one power of the logarithm: the formula against a direct solution of the wave equation], [Largest difference $5 times 10^(-3)$ of a line, and $5 times 10^(-4)$ with half the step size],
    [@lem:leg: the bound (i), and the error in (ii) divided by $N(z)D(z)\/X$, both divided by $log^(i+1)$, $i<=3$, $X=10^2$ to $10^6$], [(i) at most 1.0, (ii) at most 0.5, both decreasing with $X$],
    [@lem:Z for $f=e^(-u^2\/2)$, $i<=3$, 60 points, $X=10^3,10^5,10^7$], [Largest relative difference $1 times 10^(-2)$, $7 times 10^(-5)$, $5 times 10^(-7)$],
    [@thm:lim at order $lambda^2$, $l=0$, on Schwarzschild in the Unruh state: vacuum part of the number of quanta at the frequency $k$ and the radius $X=25,50,...,800$. Slope in $log X$ divided by $-2gamma N_0$; the claim is 1], [$k=0.1$: 1.054, 1.041, 1.033, 1.018, 1.008. $k=0.2$: 1.113, 1.047, 1.029, 1.016, 1.008],
    [The same for the part with one thermal line of degree 0, divided by $gamma N_0$; the claim is that it converges without a logarithm], [Response for $k=0.1$: 0.734, 0.751, 0.757, 0.758, 0.758, 0.758. Gain: 0.479, 0.568, 0.608, 0.622, 0.626, 0.626],
    [@lem:order: 60 random graphs with 2 to 4 detectors in every order, up to 3 earlier points at all places, arbitrary hermitian lines], [The sum changes by at most $9 times 10^(-15)$, and only the places to the left or right of all detectors contribute, up to $4 times 10^(-15)$],
    [@lem:order with exactly dressed lines and legs: 20 models with 5 points in time, all orders of 4 detectors], [Relative change at most $8 times 10^(-15)$. If the cancellation of the inner pairs is broken on purpose, the operators change by more than 40%],
    [The rewriting of the legs in the proof of @lem:order: all connected graphs of the orders 2 and 3 with four bare legs (14 and 252) against skeletons with dressed legs and lines], [Relative difference at most $1 times 10^(-14)$],
    [The operators and the region $cal(Q)$ in the same proof: 400 random models with a causal order], [Balanced, and equal at all places outside $cal(Q)$, up to $1 times 10^(-16)$],
    [@prop:vac for $P=log^i$, $i=0,...,3$: integral over both detectors against @eq:vX, $X=10^3,10^4,10^5$], [Largest relative difference $6 times 10^(-3)$, $3 times 10^(-4)$, $2 times 10^(-5)$],
    [@prop:vac, the factor $Y_X$ for 50 random series up to the order 4], [A real solution exists, error at most $5 times 10^(-14)$],
    table.hline(stroke: 0.8pt),
  )
] <tab:checks>

The last six rows belong to @sec:alg. Their programs are `check_algebra.py`, which was written independently of the proof, `check_balanced.py` and `check_places.py`. In the two rows on @thm:lim the waves are the exact ones of the hole. The product of three lines is the one of flat space at the same frequency, with one line replaced by the thermal one in the second of these rows. Its relative error is $O(1\/r)$, which changes the constants but not the logarithm. Terms with two or three thermal lines were not computed. By @lem:comp (c) they converge as well, without a logarithm: a thermal line is bounded, so with two of them the integral is at most $integral D Lambda D dif mu dif mu ls 1$.

@tab:tests lists the tests for the thermal part. They are in the programs `check_thermal.py`, `check_radii.py` and `check_gauss.py`.

#figure(kind: table, placement: none, caption: [Tests for @sec:thermal and @sec:all.])[
  #set text(8.9pt)
  #set par(justify: false)
  #show table.cell: set block(breakable: false)
  #table(columns: (2.3fr, 2fr), align: left, stroke: none, inset: (x: 5pt, y: 4pt),
    table.hline(stroke: 0.8pt),
    table.header([Test], [Outcome]),
    table.hline(stroke: 0.4pt),
    [@eq:db without perturbation theory, in a model with three frequencies, two channels and random quartic couplings that conserve energy, for each total energy up to 8 (up to 110 states)], [Relative difference at most $4 times 10^(-16)$. If time reversal is broken: up to $6 times 10^(-2)$. With 5% error in $beta$: up to $5 times 10^(-2)$],
    [@eq:db for the graph with four lines between the branches, with the $l=0$ waves of Schwarzschild and oscillating functions $zo$, $zi$], [Relative difference $3 times 10^(-9)$ and $1 times 10^(-9)$. With 5% error in $beta$: $6 times 10^(-2)$ and $5 times 10^(-3)$],
    [Unitarity and symmetry of $U(k)$ for the calculated waves], [up to $3 times 10^(-8)$],
    [@tab:mean with incoming radiation at the temperature of the hole], [zero up to $10^(-10)$],
    [Normalization: loss $sigma^(gt)$ in flat space, two independent methods], [agree within $1 times 10^(-3)$],

    table.hline(stroke: 0.4pt),
    [@lem:cond for five products of up to six operators], [Error at most $2 times 10^(-15)$. With 5% error in $nu$: at least $2 times 10^(-2)$],
    [@thm:all (i) at first order, for a static potential that does not vanish at the horizon: retarded formula in real time against the sum over graphs on $bb(E)$ ($l=0$, $r=3$)], [Relative difference $1 times 10^(-4)$. With 5% error in $beta$: $4 times 10^(-2)$],
    [Potential of unit strength at the depth $x=-5$ to $-160$: effect on the Unruh state at $r=3$], [$-0.113$ to $-0.118$, no decrease. Limit by @eq:bump: $-0.118$],
    [@lem:shell for $l=0$ and a detector at $r=3$: the line on the slice $t'=0$ at the depth $x=-60$, for $g=10,20,40$], [$0.097$ in all cases. $U partial_U$ of the line is at most $1 times 10^(-6)$ there, $V partial_V$ at most $1 times 10^(-6)$ for all $x<=-12$],
    [First order, cutoff $g_Y$ with $Y=10,20,...,320$. Unruh state with the potential $r^(-2)$], [Converges. The changes decrease by the factors 2.9, 3.2, 3.3, 3.4 when $Y$ is doubled],
    [The same for equilibrium with a constant potential], [Grows in proportion to $Y$, from $-6.3$ to $-206$],
    [@eq:psith for four networks with 60,000 random choices each and angles up to $plus.minus pi\/2$], [Agrees with the integral over the positions up to $2 times 10^(-11)$. $|Psi_vartheta|<=0.995$, all $c_j$ in $[0,1]$. Logarithmic derivatives at most $1.5 (1+(r^2+r'^2)\/Y^2)$],
    [Chain of order $lambda^2$ with $g_Y$ at three complex time differences: integral over the parameters, for two angles each, against a calculation with frequencies and momenta], [Relative difference at most $4 times 10^(-5)$],
    [The same chain near the light cone on both sides, $|s|\/Y^2=10^(-1)$ to $10^(-5)$], [Size divided by $(1+log^2 (|s|\/Y^2))\/(4pi^2|s|)$: decreases from 0.27 to 0.05],
    [@eq:shellint for 160 pairs at each $R=10^2,...,10^6$], [Largest ratio of the two sides: 7, 12, 16, 20, 24. It grows like $log R$],
    table.hline(stroke: 0.8pt))
] <tab:tests>

#v(0.6em)
#show bibliography: set text(8.6pt)
#show bibliography: set par(first-line-indent: 0pt, leading: 0.46em, spacing: 0.5em)
#set heading(numbering: none)
#bibliography("refs.yml", title: "References", style: "springer-mathphys")
