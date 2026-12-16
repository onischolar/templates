#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let apa-run-in(body) = {
  let pending = false
  for piece in (if body.func() == [].func() { body.children } else { (body,) }) {
    if pending and piece.func() == parbreak {
      [ ]
    } else { piece }
    pending = piece.func() == heading and piece.at("depth", default: 1) in (4, 5)
  }
}

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let head = meta.at("running_head", default: "")
  let run = upper(if head == "" { meta.title } else { head }).clusters()
  let short = run.slice(0, calc.min(50, run.len())).join("")
  set document(title: meta.title, author: meta.authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, header-ascent: 0.5in, header: context {
    set text(font: latin-serif, size: 12pt)
    grid(columns: (1fr, auto), column-gutter: 1em, short, counter(page).display())
  })
  set text(font: latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, leading: 12pt, spacing: 12pt, first-line-indent: (amount: 0.5in, all: true))
  set heading(numbering: none)
  show heading.where(level: 1): set block(above: 12pt, below: 12pt, sticky: true)
  show heading.where(level: 2): set block(above: 12pt, below: 12pt, sticky: true)
  show heading.where(level: 3): set block(above: 12pt, below: 12pt, sticky: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt)
  show heading.where(level: 2): set par(first-line-indent: 0pt)
  show heading.where(level: 3): set par(first-line-indent: 0pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): it => [#strong[#it.body.]#h(0.3em)]
  show heading.where(level: 5): it => [#strong[#emph[#it.body.]]#h(0.3em)]
  show quote.where(block: true): it => block(inset: (left: 0.5in), above: 12pt, below: 12pt, {
    set par(first-line-indent: (amount: 0.5in, all: false))
    it.body
    if it.attribution != none { [ — #it.attribution] }
  })
  show figure: set align(left)
  show figure: item => {
    show block.where(above: 0.35em): note => {
      set par(first-line-indent: 0pt, leading: 12pt, spacing: 12pt)
      show text: set text(size: 12pt)
      show regex("^Note\\."): emph
      note
    }
    item
  }
  show figure.caption: set par(first-line-indent: 0pt, leading: 12pt)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => context {
    if it.kind == table or it.kind == image {
      align(left)[
        #strong[#it.supplement #it.counter.display(it.numbering)]
        #linebreak()
        #emph(it.body)
      ]
    } else { it }
  }

  v(3 * 24pt)
  let title-content = align(center)[
    #set par(first-line-indent: 0pt, spacing: 12pt, leading: 12pt)
    *#meta.title*
    #if not meta.is_blind and meta.authors.len() > 0 {
      v(24pt)
      let affs(a) = a.affiliation.split("; ").filter(s => s != "")
      let affiliations = meta.authors.map(affs).flatten().dedup()
      let byline = meta.authors.map(a => {
        if affiliations.len() > 1 and affs(a).len() > 0 {
          let ns = affs(a).map(s => str(affiliations.position(it => it == s) + 1))
          [#a.name#super(ns.join(","))]
        } else { a.name }
      })
      byline.join([, ], last: if byline.len() > 2 { [, and ] } else { [ and ] })
      for (i, aff) in affiliations.enumerate() {
        parbreak()
        if affiliations.len() > 1 { super(str(i + 1)) }
        aff
      }
    }
  ]
  title-content
  if not meta.is_blind and ("author-note" in slots or "acknowledgements" in slots) {
    context v(calc.max(24pt, 4.5in - 72pt - measure(title-content, width: 6.5in).height))
    align(center, strong[Author Note])
    if "author-note" in slots { slots.at("author-note") }
    if "acknowledgements" in slots { slots.acknowledgements }
  }
  pagebreak()
  if "abstract" in slots {
    align(center, strong[Abstract])
    block({
      set par(first-line-indent: 0pt)
      slots.abstract
    })
    if meta.keywords_list.len() > 0 [#emph[Keywords:] #meta.keywords_list.join(", ")]
    pagebreak()
  }
  align(center, strong(meta.title))
  apa-run-in(slots.body)
  if slots.bibliography != none and slots.bibliography != [] {
    pagebreak()
    heading[References]
    render-bib(slots.bibliography, leading: 12pt, entry-spacing: 12pt, hanging-indent: 0.5in)
  }
  if "appendix" in slots {
    let material = slots.appendix
    let pieces = if material.func() == [].func() { material.children } else { (material,) }
    let numbered = pieces.filter(x => x.func() == heading and x.depth == 1).len()
    pagebreak(weak: true)
    if numbered > 0 {
      let i = 0
      for piece in pieces {
        if piece.func() == heading and piece.depth == 1 {
          i += 1
          pagebreak(weak: true)
          heading[Appendix#if numbered > 1 { [ #numbering("A", i)] }]
          align(center, strong(piece.body))
        } else { piece }
      }
    } else {
      heading[Appendix]
      material
    }
  }
}
