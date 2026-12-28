#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(u => u != "").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sec(k, title, lev: 1) = {
    if has(s(k)) {
      heading(level: lev, numbering: none, outlined: false, title)
      s(k)
    }
  }
  let bib(size: 10pt, lead: 3pt) = {
    if has(s("bibliography")) {
      heading(level: 1, numbering: none, outlined: false)[References]
      render-bib(s("bibliography"), size: size, leading: lead, entry-spacing: lead, hanging-indent: 12pt)
    }
  }

  let mode = g("export_mode", d: "draft")
  let keys = range(1, 8).map(i => "figure-pane-" + str(i))
  let extras = range(1, 4).map(i => "supplement-pane-" + str(i))
  set document(title: if has(meta.title) { meta.title } else { "ISSCC draft manuscript" }, author: ())
  set page(paper: "us-letter", margin: (left: 83.1pt, right: 58.2pt, top: 63.2pt, bottom: 63.2pt), numbering: none)
  set text(font: ("Arial Narrow",) + latin-sans, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 15.5pt, spacing: 15.5pt, justify: true)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(leading: 15.5pt, first-line-indent: 0pt, justify: false)
  show heading: set block(above: 16pt, below: 8pt, sticky: true)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure(gap: 5pt)
  set figure.caption(separator: [: ])
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption.where(position: top): set block(sticky: true)
  show table: set text(size: 9pt)
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set table(inset: (x: 3pt, y: 4pt))
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)

  let filled(k) = has(s(k))
  let panel(k, h) = layout(size => {
    let v = s(k)
    let measured = measure(v, width: size.width).height
    block(width: 100%, height: calc.max(h, measured), breakable: false, align(top + left, v))
  })
  let panel-grid(keys, h) = {
    grid(
      columns: (1fr, 1fr),
      rows: auto,
      stroke: 0.5pt,
      inset: 4pt,
      align: left + top,
      ..keys.map(k => panel(k, h)),
    )
  }

  if mode == "abstract" {
    set page(paper: "us-letter", margin: 1in, numbering: none)
    set text(font: ("Arial",) + latin-sans, size: 12pt)
    set par(leading: 4pt, spacing: 8pt, justify: false)
    if has(s("abstract")) {
      block(below: 8pt, text(weight: "bold")[Abstract:])
      s("abstract")
    }
  }
  if mode in ("draft", "text") {
    if has(meta.title) {
      block(width: 100%, below: 15.5pt, text(weight: "bold", meta.title))
      block(below: 15.5pt, [\[Placeholder for Author List\]])
      block(below: 15.5pt, [\[Placeholder for Affiliations\]])
    }
    if mode == "draft" { sec("abstract", [Abstract]) }
    s("body")
    if mode == "draft" { bib(size: 12pt, lead: 15.5pt); s("appendix") }
    if mode == "text" { block(above: 15.5pt, [\[Placeholder for Acknowledgments\]]) }
    if mode=="text" {
      if has(s("appendix")) {
        block(above:6pt,text(style:"italic")[Appendix not included in the anonymous text PDF. Select Combined draft to inspect it.])
      }
      if has(s("bibliography")) or has(s("bib_manual")) {
        block(above:6pt,text(style:"italic")[References not included in the anonymous text PDF. Select Combined draft to inspect them.])
      }
      if has(s("abstract")){block(above:6pt,text(style:"italic")[Abstract not included in this text PDF. Select Separate abstract to export it.])}
      if keys.any(k=>filled(k)) or extras.any(k=>filled(k)){block(above:6pt,text(style:"italic")[Figure panels are not included in the text PDF. Select Separate figure PDF to export them.])}
    }
  }
  if mode in ("draft", "figures") and (keys.any(k => filled(k)) or extras.any(k => filled(k))) {
    if mode == "draft" { pagebreak(weak: true) }
    set page(paper: "us-letter", margin: (x: 20pt, top: 12pt, bottom: 24pt), numbering: none)
    set text(font: ("Arial",) + latin-sans, size: 9pt)
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
    panel-grid(keys.slice(0, 6), 242pt)
    pagebreak()
    grid(columns: (1fr, 1fr), rows: auto, stroke: .5pt, inset: 4pt, align: left + top,
      panel(keys.at(6), 242pt),
      {
        counter(figure.where(kind: image)).update(0)
        show figure.where(kind: image): set figure(numbering: "S1")
        panel(extras.at(0), 242pt)
      },
      {
        show figure.where(kind: image): set figure(numbering: "S1")
        panel(extras.at(1), 242pt)
      },
      {
        show figure.where(kind: image): set figure(numbering: "S1")
        panel(extras.at(2), 242pt)
      },
    )
  }
}
