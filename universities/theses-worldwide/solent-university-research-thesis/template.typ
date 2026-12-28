#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let named = not meta.is_blind
  let name = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })

  let leading = if get("line_spacing") == "2" { 15.6pt } else { 8.7pt }
  set page(paper: "a4", margin: (left: 40mm, right: 15mm, top: 15mm, bottom: 15mm))
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: leading, spacing: 12pt, first-line-indent: 0pt, justify: false)

  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width: 100%, above: 18pt, below: 10pt, sticky: true)
  show heading: set text(weight: "bold", size: 12pt)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 4): set text(size: 12pt, style: "italic")

  set figure(gap: 8pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set table(align: left + top)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)

  {
    set align(center)
    v(1fr)
    text(size: 18pt, weight: "bold", meta.title)
    v(1fr)
    if has(name) { name }
    v(1fr)
    [A thesis submitted in partial fulfilment of the requirements of Solent University#if has(get("degree")) { [ for the degree of #get("degree")] }]
    if has(get("collaboration")) {
      parbreak()
      [This research programme was carried out in collaboration with #get("collaboration")]
    }
    v(1fr)
    if has(get("date")) { get("date") }
    v(1fr)
  }
  pagebreak(weak: true)
  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 50%)
  set heading(numbering: none, outlined: true)
  let front(t, b, listed: true) = {
    pagebreak(weak: true)
    heading(level: 1, numbering: none, outlined: listed, t)
    b
  }
  if named and (has(at("copyright")) or has(name)) {
    front([Copyright], {
      if has(at("copyright")) { at("copyright") }
      else {
        [This work is the intellectual property of #name#if has(get("ip_owner")) { [ and #get("ip_owner")] }.]
        parbreak()
        [Up to five per cent may be copied for private study or non-commercial research. Please cite the author, thesis title, awarding institution, qualification and relevant page numbers when reusing information. For any other use or reproduction beyond this amount, seek permission from the intellectual property rights holder(s).]
      }
    })
  }
  if has(at("abstract")) { front([Abstract], at("abstract")) }
  if named and has(at("acknowledgements")) { front([Acknowledgements], at("acknowledgements")) }
  if named and has(at("declaration")) { front([Declaration], at("declaration")) }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([Contents], {
        set par(leading: 5pt, spacing: 6pt)
        outline(title: none, depth: 4, indent: 12pt)
      }, listed: false)
    }
    for (t, k) in (([List of tables], table), ([List of figures], image)) {
      if query(figure.where(kind: k)).len() > 0 {
        front(t, {
          set par(leading: 5pt, spacing: 6pt)
          outline(title: none, target: figure.where(kind: k))
        })
      }
    }
  }
  pagebreak(weak: true)
  counter(page).update(1)
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  set heading(numbering: "1.1", outlined: true)
  show heading.where(level: 1): set heading(numbering: n => [Chapter #n:], supplement: [Chapter])
  show heading.where(level: 1): h => { pagebreak(weak: true); h }
  at("body")
  if has(at("bibliography")) or has(at("bib_manual")) {
    heading(level: 1, numbering: none, [References])

  if has(at("bibliography")) {
    render-bib(at("bibliography"), hanging-indent: .5in, leading: 4pt, entry-spacing: 12pt)
  } else if has(at("bib_manual")) {
    at("bib_manual")
  }
  }
  if has(at("appendix")) {
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [Appendix #numbering("A", n)], supplement: [Appendix])
    show heading.where(level: 2): set heading(numbering: "A.1")
    show heading.where(level: 3): set heading(numbering: "A.1.1")
    at("appendix")
  }
}
