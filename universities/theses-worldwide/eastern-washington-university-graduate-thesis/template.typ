#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let phd = get("document_kind") == "dissertation"
  let kind = if phd { "Dissertation" } else { "Thesis" }
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let size = 12pt
  let gap = 12pt
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper: "us-letter", margin: (left: 1.5in, right: 1in, top: 1in, bottom: 1in))
  set text(font: latin-serif, size: size, lang: "en", top-edge: size, bottom-edge: 0pt)
  set par(leading: gap, spacing: gap, justify: false, first-line-indent: 0pt)
  set heading(numbering: none, outlined: false)
  show heading: set block(above: gap + 6pt, below: gap, sticky: true)
  show heading: set text(size: size, weight: "regular")
  show heading.where(level: 1): set align(center)
  {
    set align(center)
    upper(meta.title)
    v(15pt)
    line(length: 100%)
    v(12pt)
    [A #kind]
    parbreak()
    [Presented To]
    parbreak()
    [Eastern Washington University]
    parbreak()
    [Cheney, Washington]
    v(12pt)
    line(length: 100%)
    v(12pt)
    [In Partial Fulfillment of the Requirements]
    parbreak()
    [for the Degree]
    if has(get("degree")) or has(get("department")) {
      parbreak()
      [#get("degree") #if has(get("degree")) and has(get("department")) { [in ] }#get("department")]
    }
    v(12pt)
    line(length: 100%)
    v(6pt)
    if has(name) {
      [By]
      parbreak()
      name
    }
    if has(get("date")) {
      parbreak()
      get("date")
    }
  }
  pagebreak(weak: true)
  set page(numbering: "i", header: context align(right, counter(page).display("i")), footer: none, header-ascent: 18pt)
  {
    set par(leading: 3pt, spacing: 3pt)
    v(84pt)
    align(center)[#upper(kind) #if has(name) { [OF #name ] }APPROVED BY]
    v(48pt)
    let names = (get("advisor"),) + get("committee").split(";").filter(n => n != "")
    let required = if names.len() < 2 { names + ("",) } else { names }
    for (i, n) in required.enumerate() {
      v(36pt)
      grid(columns: (1fr, auto), column-gutter: 12pt,
        align: (left, right),
        line(length: 100%), [DATE #line(length: 0.65in)],
        [#if has(n) { [#n, ] }#if i == 0 { [Chair, Graduate Study Committee] } else { [Member, Graduate Study Committee] }],
        [],
      )
    }
  }
  let front(title, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed, title)
    body
  }
  set par(first-line-indent: (amount: .5in, all: true))
  if has(at("abstract")) {
    front([ABSTRACT], {
      align(center, {
        set par(first-line-indent: 0pt)
        upper(meta.title)
        if has(name) { parbreak(); [by #name] }
        if has(get("date")) { parbreak(); get("date") }
      })
      v(gap)
      at("abstract")
    })
  }
  if has(at("acknowledgements")) and not meta.is_blind {
    front([ACKNOWLEDGMENTS], at("acknowledgements"))
  }
  if get("contents", d: "yes") == "yes" {
    context {
      if query(heading.where(outlined: true)).len() > 0 {
        front([TABLE OF CONTENTS], {
          set par(first-line-indent: 0pt, leading: 4pt, spacing: 8pt)
          outline(title: none, depth: 2, indent: .5in)
        }, listed: false)
      }
    }
  }
  context {
    for (caption, fkind) in (([LIST OF TABLES], table), ([LIST OF FIGURES], image)) {
      let n = query(figure.where(kind: fkind)).len()
      if n > 2 or (n > 0 and get("lists", d: "auto") == "yes") {
        front(caption, {
          set par(first-line-indent: 0pt, leading: 4pt, spacing: 8pt)
          outline(title: none, target: figure.where(kind: fkind))
        })
      }
    }
  }
  pagebreak(weak: true)
  set page(numbering: "1", footer: none, header: context {
    if counter(page).get().first() > 1 { align(right, counter(page).display("1")) }
  })
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering: "I.1.1", outlined: true, supplement: [Section])
  show heading.where(level: 1): set heading(numbering: "I.", supplement: [Chapter])
  show heading.where(level: 1): set text(weight: "bold")
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(weight: "bold")
  show heading.where(level: 1): h => {
    pagebreak(weak: true)
    align(center, block(width: 100%, h))
  }
  show heading: set par(first-line-indent: 0pt)
  show footnote.entry: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show quote.where(block: true): set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: gap, below: gap)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set table(align: left + top)
  at("body")
  if has(at("bibliography")) {
    front([REFERENCES], {
      set par(first-line-indent: 0pt, leading: 3pt, spacing: gap)
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 3pt, entry-spacing: gap)
    })
  }
  if has(at("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [Appendix #numbering("A", n)], supplement: [Appendix])
    show heading.where(level: 2): set heading(numbering: "A.1", supplement: [Section])
    show heading.where(level: 3): set heading(numbering: "A.1.1", supplement: [Section])
    show heading.where(level: 4): set heading(numbering: "A.1.1.1", supplement: [Section])
    at("appendix")
  }
  if has(at("vita")) and not meta.is_blind {
    front([VITA], at("vita"))
  }
}
