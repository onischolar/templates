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
  let pos = get("folio", d: "br")
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper: "us-letter", margin: 1in)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 12pt, spacing: 12pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none, outlined: false)
  show heading: set block(above: 18pt, below: 12pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading: set text(size: 12pt, weight: "regular")
  if not meta.is_blind {
    align(center)[Photocopy and Use Authorization]
    v(12pt)
    if has(at("authorization")) { at("authorization") } else {
      [In presenting this #lower(kind) in partial fulfillment of the requirements for an advanced degree at Idaho State University, I agree that the Library shall make it freely available for inspection, I further state that permission for extensive copying of my #lower(kind) for scholarly purposes may be granted by the Dean of the Graduate School, Dean of my academic division, or by the University Librarian. It is understood that any copying or publication of this #lower(kind) for financial gain shall not be allowed without my written permission.]
      v(30pt)
      [Signature #line(length: 2.4in)]
      parbreak()
      [Date #line(length: 2.7in)]
    }
    pagebreak(weak: true)
  }
  {
    set align(center)
    v(.7in)
    meta.title
    v(1fr)
    if has(name) { [by]; parbreak(); name }
    v(1fr)
    [A #kind]
    parbreak()
    [Submitted in partial fulfillment]
    parbreak()
    [of the requirements for the degree of]
    if has(get("degree")) or has(get("department")) {
      parbreak()
      [#get("degree") #if has(get("degree")) and has(get("department")) { [in the ] }#if has(get("department")) { [Department of #get("department")] }]
    }
    parbreak()
    [Idaho State University]
    if has(get("date")) { parbreak(); get("date") }
    v(.6in)
  }
  pagebreak(weak: true)
  counter(page).update(2)
  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 18pt)
  if has(get("copyright_year")) {
    align(center + horizon)[Copyright #name #get("copyright_year")]
    pagebreak(weak: true)
  }
  if not meta.is_blind {
    [To the Graduate Faculty]
    parbreak()
    [The members of the committee appointed to examine the #lower(kind) #if has(name) { [of #name ] }find it satisfactory and recommend its acceptance.]
    v(18pt)
    let sign(n, role) = {
      v(30pt)
      align(right, block(width: 3.35in, {
        line(length: 100%)
        if has(n) { n; linebreak() }
        role
      }))
    }
    sign(get("advisor"), [Major Advisor])
    let members = get("committee").split(";").filter(x => x != "")
    for member in if members.len() > 0 { members } else { ("",) } { sign(member, [Committee Member]) }
    sign(get("gfr"), [Graduate Faculty Representative])
  }
  let front(title, body, listed: true) = {
    pagebreak(weak: true)
    if has(title) { align(center, heading(numbering: none, outlined: listed, title)) }
    body
  }
  for k in ("human-subjects", "animal-subjects", "radiation-safety", "hazardous-materials", "biosafety") {
    if has(at(k)) { front("", at(k)) }
  }
  set par(first-line-indent: (amount: .5in, all: true))
  if not meta.is_blind and has(at("dedication")) { front([Dedication], at("dedication")) }
  if not meta.is_blind and has(at("acknowledgements")) { front([Acknowledgements], at("acknowledgements")) }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([Table of Contents], {
        set par(first-line-indent: 0pt, leading: 3pt, spacing: 8pt)
        show outline.entry: set text(weight: "regular")
        outline(title: none, depth: 3, indent: .5in)
      }, listed: false)
    }
    for (title, kind) in (([List of Figures], image), ([List of Tables], table)) {
      if query(figure.where(kind: kind)).len() > 0 {
        front(title, {
          set par(first-line-indent: 0pt, leading: 3pt, spacing: 8pt)
          outline(title: none, target: figure.where(kind: kind))
        })
      }
    }
  }
  if has(at("abbreviations")) { front([List of Abbreviations], at("abbreviations")) }
  if has(at("symbols")) { front([List of Symbols], at("symbols")) }
  if has(at("abstract")) {
    front("", {
      {
        show heading: h => align(center, meta.title)
        heading(numbering: none, outlined: true, [Abstract])
      }
      align(center)[#kind Abstract- Idaho State University #if has(get("date")) { [(#get("date"))] }]
      v(12pt)
      at("abstract")
      if meta.keywords_list.len() > 0 {
        parbreak()
        [Keywords: #meta.keywords_list.join(", ")]
      }
    })
  }
  pagebreak(weak: true)
  counter(page).update(1)
  let folio(where) = context {
    if counter(page).get().first() > 1 { align(where, counter(page).display("1")) }
  }
  set page(numbering: "1", header: if pos == "tr" { folio(right) } else if pos == "tc" { folio(center) } else { none },
    footer: if pos == "br" { folio(right) } else if pos == "bc" { folio(center) } else { none }, header-ascent: 18pt, footer-descent: 18pt)
  counter(heading).update(0)
  set heading(numbering: "1.1", outlined: true, supplement: [Section])
  show heading.where(level: 1): set heading(numbering: "1.", supplement: [Chapter])
  show heading: set text(weight: "bold")
  show heading: set block(above: 18pt, below: 12pt, sticky: true)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set table(align: left + top)
  at("body")
  if has(at("bibliography")) {
    front([References], {
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 12pt)
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 3pt, entry-spacing: 12pt)
    })
  }
  if has(at("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [Appendix #numbering("A", n)], supplement: [Appendix])
    show heading.where(level: 1): h => { pagebreak(weak: true); align(center, block(width: 100%, h)) }
    show heading.where(level: 2): set heading(numbering: "A.1", supplement: [Section])
    show heading.where(level: 3): set heading(numbering: "A.1.1", supplement: [Section])
    at("appendix")
  }
}
