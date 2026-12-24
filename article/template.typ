#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let zh = meta.at("is_cjk", default: false)
  let serif = if zh { zh-serif } else { latin-serif }
  let sans = if zh { zh-sans } else { latin-sans }

  let title = meta.at("title", default: "")
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()).map(a => a.name) }
  let author = if authors.len() > 0 { authors.join("; ") } else { "" }
  let date = meta.at("date", default: "")
  let abstract = slots.at("abstract", default: meta.at("abstract", default: ""))
  let keywords = meta.at("keywords", default: "")
  let want-toc = meta.at("toc", default: false)

  let body-size = if zh { 10.5pt } else { 12pt }
  let small-size = if zh { 9pt } else { 10pt }
  let h3-size = if zh { 10.5pt } else { 12pt }
  let h2-size = if zh { 12pt } else { 14.4pt }
  let h1-size = if zh { 14pt } else { 17.28pt }
  let title-size = if zh { 16pt } else { 20.74pt }

  let pitch = if zh { 1.6 * body-size } else { 1.45 * body-size }
  let leading = pitch - 0.8 * body-size
  let par-spacing = if zh { leading } else { leading + 0.55 * body-size }

  set document(
    title: if title == "" { none } else { title },
    author: authors
  )
  set page(
    paper: "a4",
    margin: (x: 3.9cm, top: 2.8cm, bottom: 3.2cm),
    numbering: "1",
    number-align: center,
    footer: context {
      set align(center)
      set text(font: serif, size: small-size, fill: luma(60))
      counter(page).display()
    }
  )
  set text(
    font: serif,
    size: body-size,
    lang: meta.at("lang_code", default: "en"),
    top-edge: 0.8em,
    bottom-edge: 0pt,
    cjk-latin-spacing: auto
  )
  set par(
    justify: true,
    leading: leading,
    spacing: par-spacing,
    first-line-indent: if zh { (amount: 2em, all: true) } else { 0pt }
  )
  set heading(numbering: none)
  set math.equation(numbering: "(1)")
  show ref: it => {
    if it.element != none and it.element.func() == heading and it.element.numbering == none {
      link(it.target, it.element.body)
    } else { it }
  }
  set list(indent: if zh { 2em } else { 0pt }, body-indent: 0.5em)
  set enum(indent: if zh { 2em } else { 0pt }, body-indent: 0.5em)
  let entry-spacing = leading + 0.6 * body-size

  let heading-weight = if zh { "regular" } else { "bold" }
  show heading: set text(font: sans, weight: heading-weight)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 0.35em)
  show heading: set text(hyphenate: true)
  show heading.where(level: 1): set text(size: h1-size)
  show heading.where(level: 2): set text(size: h2-size)
  show heading.where(level: 3): set text(size: h3-size)
  show heading.where(level: 1): set block(above: 1.6 * pitch, below: 0.7 * pitch)
  show heading.where(level: 2): set block(above: 1.2 * pitch, below: 0.5 * pitch)
  show heading.where(level: 3): set block(above: 1.0 * pitch, below: 0.4 * pitch)

  show link: set text(fill: rgb("#1a4fa0"))
  show raw: set text(font: mono-stack, size: 0.88 * body-size)
  show raw.where(block: true): set par(justify: false, leading: 0.5em)
  show raw.where(block: true): set block(spacing: pitch)
  show raw.where(block: true): oni-raw-block

  show emph: set text(font: if zh { zh-kai } else { serif })
  show strong: set text(font: if zh { zh-strong } else { serif })

  show quote.where(block: true): it => block(
    width: 100%,
    inset: (x: 2em),
    spacing: pitch
  )[
    #set text(font: if zh { zh-kai } else { serif })
    #it.body
    #if it.attribution != none [
      #v(0.3 * pitch)
      #align(right)[#text(size: small-size)[— #it.attribution]]
    ]
  ]

  show figure.where(kind: image): set figure(supplement: if zh { [图] } else { [Figure] })
  show figure.where(kind: table): set figure(supplement: if zh { [表] } else { [Table] })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(spacing: pitch)
  set figure(gap: 0.6 * pitch)
  show figure.caption: set text(font: sans, size: small-size)
  show figure.caption: set par(leading: 0.4em)

  set table(
    stroke: (x, y) => (
      top: if y == 0 { 0.9pt + luma(20) },
      bottom: if y == 0 { 0.5pt + luma(20) },
      left: 0pt,
      right: 0pt
    ),
    inset: (x: 0.7em, y: 0.42em),
    align: (x, y) => if x == 0 { left + horizon } else { center + horizon }
  )
  let compact-inset = (x, y) => (x: 0.25em, y: 0.42em)
  show table: it => {
    // Dense tables keep normal text and line spacing but use narrower horizontal padding.
    if it.columns.len() > 6 and it.inset != compact-inset {
      let args = it.fields()
      let cells = args.remove("children")
      args.insert("inset", compact-inset)
      table(..args, ..cells)
    } else {
      align(center, block(stroke: (bottom: 0.9pt + luma(20)), inset: (bottom: 0pt), it))
    }
  }

  show math.equation.where(block: true): set block(spacing: pitch)

  set footnote.entry(
    separator: line(length: 33%, stroke: 0.5pt + luma(120)),
    clearance: 0.9 * pitch,
    gap: 0.45 * pitch,
    indent: 1.2em
  )
  show footnote.entry: set text(size: small-size)
  show footnote.entry: set par(leading: 0.4em, first-line-indent: 0pt)

  if title != "" or author != "" or date != "" {
    block(width: 100%, below: 1.8 * pitch)[
      #set par(first-line-indent: 0pt, justify: false, leading: 0.3em)
      #set text(hyphenate: true)
      #set align(center)
      #if title != "" [
        #text(font: sans, size: title-size, weight: heading-weight)[#title]
      ]
      #if author != "" [
        #v(0.75 * pitch)
        #text(size: body-size)[#author]
      ]
      #if date != "" [
        #v(0.3 * pitch)
        #text(size: small-size, fill: luma(60))[#date]
      ]
    ]
  }

  if abstract != "" or keywords != "" {
    block(width: 100%, inset: (x: if zh { 0pt } else { 2em }), below: 1.6 * pitch)[
      #set text(size: if zh { body-size } else { 0.95 * body-size })
      #set par(
        justify: true,
        first-line-indent: if zh { (amount: 2em, all: true) } else { 0pt },
        spacing: par-spacing
      )
      #if abstract != "" [
        #if zh [
          #text(font: zh-strong)[摘要：]#abstract
        ] else [
          #text(font: sans, size: small-size, weight: "bold")[Abstract]
          #parbreak()
          #abstract
        ]
      ]
      #if keywords != "" [
        #parbreak()
        #set par(first-line-indent: if zh { (amount: 2em, all: true) } else { 0pt })
        #if zh [
          #text(font: zh-strong)[关键词：]#keywords
        ] else [
          #text(font: sans, size: small-size, weight: "bold")[Keywords: ]#keywords
        ]
      ]
    ]
  }

  if want-toc {
    block(width: 100%, below: 1.6 * pitch)[
      #set par(first-line-indent: 0pt, justify: false, leading: leading, spacing: leading)
      #if zh [
        #align(center)[#text(font: sans, size: h1-size)[目录]]
      ] else [
        #text(font: sans, size: h1-size, weight: "bold")[Contents]
      ]
      #v(0.7 * pitch)
      #show outline.entry.where(level: 1): set text(font: sans, weight: heading-weight)
      #outline(title: none, depth: 3)
    ]
  }

  slots.at("body", default: [])
  if slots.at("bibliography", default: none) != none {
    heading(numbering: none, if zh { [参考文献] } else { [References] })
    render-bib(slots.bibliography, entry-spacing: entry-spacing)
  }
  if "appendix" in slots { slots.appendix }
  if "acknowledgements" in slots and not meta.at("is_blind", default: false) {
    heading(numbering: none, if zh { [致谢] } else { [Acknowledgements] })
    slots.acknowledgements
  }
}
