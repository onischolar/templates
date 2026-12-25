#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let filled(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let guide = if named { value("supervisor") } else { "" }
  let co-guide = if named { value("joint_supervisor") } else { "" }
  let school = [School of Language, Literature and Culture Studies]
  let university = [Jawaharlal Nehru University]
  set document(title: if filled(meta.title) { meta.title } else { [Thesis] }, author: if filled(candidate) { (candidate,) } else { () })
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 1.5in, right: 1in, top: 1in, bottom: 1in), header: none, footer: none, numbering: none, header-ascent: 26pt, footer-descent: 20pt)
  set par(first-line-indent: 0pt, leading: 6pt, spacing: 18pt, justify: true)
  let centre-text(body, size: 14pt, bold: true) = align(center, text(size: size, weight: if bold { "bold" } else { "regular" }, body))
  let emblem(width) = {
    if value("emblem", default: "no") == "yes" and filled(slot("emblem")) {
      show figure: it => it.body
      block(width: width, slot("emblem"))
    }
  }
  {
    set par(leading: 4pt, spacing: 5pt, first-line-indent: 0pt, justify: false)
    centre-text(upper(meta.title), size: 15pt)
    v(2fr)
    centre-text([Thesis submitted to the Jawaharlal Nehru University in partial fulfilment of the requirements for the award of the degree of], size: 14pt, bold: false)
    v(9mm)
    centre-text([DOCTOR OF PHILOSOPHY], size: 15pt)
    v(2fr)
    if filled(candidate) { centre-text(candidate, size: 15pt) }
    if filled(guide) or filled(co-guide) {
      v(7mm)
      centre-text([under the supervision of], size: 14pt, bold: false)
      if filled(guide) { centre-text(guide, size: 15pt) }
      if filled(co-guide) {
        centre-text([&], size: 14pt, bold: false)
        centre-text(co-guide, size: 15pt)
      }
    }
    v(1fr)
    if filled(slot("emblem")) { align(center, emblem(24mm)) }
    v(1fr)
    if filled(value("centre")) { centre-text(upper(value("centre")), size: 15pt) }
    centre-text(upper(school), size: 15pt)
    centre-text(upper(university), size: 15pt)
    centre-text([NEW DELHI – 110067], size: 15pt)
    if filled(value("year")) { centre-text(value("year"), size: 15pt) }
    v(10mm)
  }
  pagebreak(weak: true, to: "odd")
  counter(page).update(1)
  let blank-page() = query(metadata.where(value: "jnu-optional-duplex-blank")).any(m => m.location().page() == here().page()) and not query(metadata.where(value: "jnu-body-start")).any(m => m.location().page() == here().page()) and not query(heading).any(h => h.location().page() == here().page())
  set page(numbering: "i", header: none, footer: context { if not blank-page() { align(center, move(dx: -.25in, counter(page).display("i"))) } })
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 3): set text(style: "italic", weight: "bold")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  let front(title, content, start: true, outlined: false) = {
    if start { pagebreak(weak: true) }
    heading(numbering: none, outlined: outlined, title)
    content
  }
  if named {
    front([DECLARATION BY THE CANDIDATE], {
      if filled(slot("declaration")) { slot("declaration") } else {
        [I declare that this thesis, entitled #strong(meta.title), is my original work and has not been submitted elsewhere, in whole or in part, for another degree or diploma.]
      }
      v(19mm)
      align(right, block(width: 65mm, [#line(length: 55mm, stroke: .5pt) #linebreak() #candidate #linebreak() Ph.D. student]))
      if filled(value("centre")) { align(right, value("centre")) }
      if filled(value("date")) { [Dated: #value("date")] }
    }, start: false)
    pagebreak(weak: true)
    {
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
      if value("emblem", default: "no") == "yes" and filled(slot("emblem")) {
        grid(columns: (19mm, 1fr), column-gutter: 6mm, align: center + top, emblem(19mm), [#value("centre") #linebreak() #school #linebreak() #university #linebreak() New Delhi – 110067, India])
      } else {
        centre-text([#value("centre") #linebreak() #school #linebreak() #university #linebreak() New Delhi – 110067, India], bold: false)
      }
    }
    if filled(value("date")) { align(right, [Dated: #value("date")]) }
    v(10mm)
    heading(numbering: none, outlined: false, [CERTIFICATE])
    if filled(slot("certificate")) {
      slot("certificate")
    } else {
      [This is to certify that #candidate has completed the thesis entitled #strong(meta.title) at the Jawaharlal Nehru University. The thesis is original and is recommended for examination for the award of the degree of Doctor of Philosophy.]
    }
    let signature(person, label) = {
      align(center, line(length: 48mm, stroke: .5pt))
      parbreak()
      centre-text(person, size: 12pt)
      centre-text(label, size: 12pt, bold: false)
    }
    v(20mm)
    if filled(co-guide) {
      grid(columns: (1fr, 1fr), column-gutter: 8mm, align: top, signature(guide, [SUPERVISOR]), signature(co-guide, [JOINT SUPERVISOR]))
    } else { signature(guide, [SUPERVISOR]) }
    v(18mm)
    signature(value("chairperson"), [CHAIRPERSON])
  }
  context {
    if filled(slot("body")) and query(heading.where(outlined: true)).len() > 0 {
      front([Table of Contents], {
        set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
        outline(title: none, target: heading.where(outlined: true), depth: 4, indent: 1.5em)
      })
    }
  }
  if filled(slot("abstract")) { front([Abstract], { slot("abstract"); if filled(meta.keywords) { parbreak(); [*Keywords:* #meta.keywords] } }, outlined: true) }
  if filled(slot("abbreviations")) or filled(slot("symbols")) {
    front([List of Abbreviations], {
      if filled(slot("abbreviations")) { slot("abbreviations") }
      if filled(slot("symbols")) { parbreak(); slot("symbols") }
    }, outlined: true)
  }
  context {
    if query(figure.where(kind: table)).len() > 0 { front([List of Tables], { set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false); outline(title: none, target: figure.where(kind: table)) }, outlined: true) }
    if query(figure.where(kind: image)).len() > 0 { front([List of Figures], { set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false); outline(title: none, target: figure.where(kind: image)) }, outlined: true) }
  }
  if named and filled(slot("dedication")) { pagebreak(weak: true); align(center + horizon, emph(slot("dedication"))) }
  if named and filled(slot("acknowledgements")) { front([Acknowledgements], slot("acknowledgements"), outlined: true) }
  if filled(slot("body")) or filled(slot("bibliography")) or filled(slot("appendix")) {
    pagebreak(weak: true)
    metadata("jnu-optional-duplex-blank")
    pagebreak(weak: true, to: "odd")
    counter(page).update(1)
  }
  set page(numbering: "1", header: context { if not blank-page() { align(right, counter(page).display("1")) } }, footer: none)
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 8pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 3pt, justify: false)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table: set text(size: 11pt)
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
  let start-chapter(it) = {
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    counter(footnote).update(0)
    it
  }
  if filled(slot("body")) {
    metadata("jnu-body-start")
    counter(heading).update(0)
    set heading(numbering: "1.1.1.1")
    show heading.where(level: 1): it => start-chapter(it)
    slot("body")
  }
  if filled(slot("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    set heading(numbering: "A.1.1", supplement: [Appendix])
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    show heading.where(level: 1): it => start-chapter(it)
    slot("appendix")
  }
  if filled(slot("bibliography")) {
    front([References], {
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
      render-bib(slot("bibliography"), hanging-indent: 0.5in)
    }, outlined: true)
  }
}
