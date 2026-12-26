#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k, default: "") = {
    let x = meta.at(k, default: default)
    if x == none { default } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(x => x != "") } else { () }
  let dk = meta.at("lang_code", default: "da") == "da"
  let tr(da, en) = if dk { da } else { en }
  let phd = val("degree", default: "phd") == "phd"
  let duplex = val("print_mode", default: "digital") == "duplex"
  let univ = tr([KØBENHAVNS UNIVERSITET], [UNIVERSITY OF COPENHAGEN])
  let degree = if phd { tr([Ph.d.-afhandling], [PhD Thesis]) } else { tr([Kandidatspeciale], [Master Thesis]) }
  let red = rgb("#a31d20")
  show: oni-academic-defaults
  show: oni-figures
  set document(title: if meta.title in (none, "", []) { [#degree – #univ] } else { meta.title }, author: names)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: tr("da", "en"), top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 20mm, right: 20mm, top: 30mm, bottom: 30mm), numbering: none)
  set par(first-line-indent: 0pt, justify: false, leading: 8.7pt, spacing: 8.7pt)
  show link: set text(fill: black)
  {
    set page(margin: (top: 15mm, bottom: 18mm, left: 18mm, right: 18mm))
    set text(size: 11pt)
    set par(leading: 4pt, spacing: 4pt)
    show figure: set figure(numbering: none)
    show figure.caption: _ => none
    grid(columns: (1fr, 25mm), align: (left + top, right + top),
      {
        text(font: ("Adobe Garamond Pro",) + latin-serif, tracking: 1.2pt, univ)
        if val("faculty") != "" { linebreak(); text(font: ("Adobe Garamond Pro",) + latin-serif, size: 10pt, tracking: .9pt, upper(val("faculty"))) }
        else if val("department") != "" { linebreak(); text(font: ("Adobe Garamond Pro",) + latin-serif, size: 10pt, tracking: .9pt, upper(val("department"))) }
      },
      if has("cover-logo") { block(width: 24mm, s("cover-logo")) } else { [] },
    )
    v(32mm)
    line(length: 100%, stroke: .55pt + red)
    v(16mm)
    if has("cover-photo") { align(left, s("cover-photo")); v(10mm) } else { v(1fr) }
    set text(font: ("Arial",) + latin-sans)
    block(text(size: 20pt, weight: "bold", degree))
    if names.len() > 0 { text(size: 14pt, names.join(", ")) }
    v(9mm)
    block({set par(leading: 8pt); text(size: 20pt, weight: "bold", meta.title)})
    if val("subtitle") != "" { text(size: 14pt, val("subtitle")) }
    v(1fr)
    if named and val("supervisor") != "" { block([#tr([Vejleder:], [Supervisor:]) #val("supervisor")]) }
    if val("submitted") != "" { block([#tr([Afleveret den:], [Date:]) #val("submitted")]) }
  }
  let meaningful = ("body","abstract","abstract-en","acknowledgements","colophon","publications","abbreviations","bibliography","appendix").any(has)
  if meaningful {
    pagebreak(weak: true)
    let before-main = state("ku-before-main", 0)
    let main-start = state("ku-main-start", 0)
    set page(numbering: "1", number-align: right + bottom)
    set page(footer: context {
      let n = here().page()
      if not duplex or n <= before-main.final() or n >= main-start.final() {
        align(if duplex { center } else { right }, counter(page).display("1"))
      }
    })
    let cover-row(label, value) = if value != "" {
      grid(columns: (42mm, 1fr), gutter: 4mm, align: left + top, label, value)
      v(3mm)
    }
    {
      set text(font: ("Arial",) + latin-sans, size: 11pt)
      set par(leading: 4pt, spacing: 4pt)
      cover-row(tr([Institutnavn:], [Department:]), val("department"))
      if names.len() > 0 { cover-row(tr([Forfatter(e):], [Author(s):]), names.join(", ")) }
      block(text(size: 20pt, weight: "bold", degree))
      block({ set par(leading: 6pt); text(size: 20pt, weight: "bold", meta.title) })
      if val("subtitle") != "" { text(size: 14pt, val("subtitle")) }
      v(8mm)
      cover-row(tr([Title / Subtitle:], [Translated title:]), val("title_translation"))
      if named { cover-row(tr([Vejleder:], [Supervisor:]), val("supervisor")) }
      cover-row(tr([Afleveret den:], [Submission date:]), val("submitted"))
      cover-row(tr([Antal studieenheder:], [Credits:]), val("credits"))
      cover-row(tr([Antal tegn:], [Character count:]), val("character_count"))
      if phd and val("faculty") != "" {
        v(4mm)
        tr([Denne ph.d.-afhandling er indleveret til ph.d.-skolen ved #val("faculty"), Københavns Universitet.], [This PhD thesis has been submitted to the PhD School of #val("faculty"), University of Copenhagen.])
      }
      if has("colophon") { v(4mm); s("colophon") }
    }
    pagebreak(weak: true)
    set heading(numbering: if val("heading_numbers", default: "none") == "decimal" { "1.1" } else { none })
    show heading: set text(font: ("Arial",) + latin-sans, weight: "bold")
    show heading.where(level: 1): set text(size: 18pt)
    show heading.where(level: 1): set block(above: 26.4pt, below: 25.35pt)
    show heading.where(level: 2): set text(size: 12pt)
    show heading.where(level: 2): set block(above: 26.75pt, below: 11.65pt)
    show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 10pt)
    show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set block(above: 20.9pt, below: 10.05pt)
    let sec(k, t) = if has(k) {
      heading(level: 1, numbering: none, t)
      s(k)
      pagebreak(weak: true)
    }
    sec("abstract", tr([Resumé], [Abstract]))
    sec("abstract-en", tr([Abstract], [Resumé]))
    if named { sec("acknowledgements", tr([Tak], [Acknowledgements])) }
    sec("publications", tr([Publikationer], [Publications]))
    sec("abbreviations", tr([Forkortelser], [Abbreviations]))
    context if query(heading.where(outlined: true)).len() > 0 {
      show outline.entry.where(level: 1): set text(size: 12pt, weight: "bold", font: ("Arial",) + latin-sans)
      show outline.entry.where(level: 2): set text(size: 10pt, weight: "bold")
      show outline.entry.where(level: 3): set text(size: 10pt)
      outline(title: tr([Indholdsfortegnelse], [Table of contents]), depth: 3)
    }
    context before-main.update(here().page())
    if duplex { pagebreak(to: "odd") } else { pagebreak(weak: true) }
    context main-start.update(here().page())
    set figure(numbering: "1", gap: 5pt)
    show figure: set block(above: 11pt, below: 11pt)
    show raw.where(block: true): set block(above: 11pt, below: 11pt)
    show figure.where(kind: image): set figure(supplement: tr([Figur], [Figure]))
    show figure.where(kind: table): set figure(supplement: tr([Tabel], [Table]))
    show figure.caption: set text(size: 9pt, weight: "bold", fill: red)
    show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    set table(inset: 4pt, align: left + top)
    set math.equation(numbering: "(1)", number-align: right)
    show footnote.entry: set text(size: 10pt)
    if has("body") {
      set par(spacing:14.7pt)
      show table.cell: set par(spacing:8.7pt)
      show figure.caption: set par(spacing:8.7pt)
      show footnote.entry: set par(spacing:8.7pt)
      s("body")
    }
    if has("bibliography") {
      pagebreak(weak: true)
      heading(level: 1, numbering: none, tr([Litteraturliste], [References]))
      render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt, hanging-indent: 5mm)
    }
    if has("appendix") {
      pagebreak(weak: true)
      heading(level: 1, numbering: none, tr([Bilag], [Appendices]))
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Bilag], [Appendix]))
      {
        set par(spacing:14.7pt)
        show table.cell: set par(spacing:8.7pt)
        show figure.caption: set par(spacing:8.7pt)
        show footnote.entry: set par(spacing:8.7pt)
        s("appendix")
      }
    }
  }
}
