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
  let named = not meta.is_blind
  let member-list = get("committee").split(";").filter(s => s != "")
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let size = if get("font_size") == "10" { 10pt } else { 12pt }
  set page(paper: "us-letter", margin: (left: 1.5in, right: 1in, top: 1in, bottom: 1in))
  set text(font: latin-serif, size: size, lang: "en", top-edge: size, bottom-edge: 0pt)
  set par(leading:size*1.3,spacing:size*1.3, justify: false, first-line-indent: 0pt)
  if phd and named and has(get("copyright_year")) {
    align(center + horizon, {
      [Copyright by]
      parbreak()
      if has(name) { name; parbreak() }
      get("copyright_year")
      parbreak()
      [All Rights Reserved]
    })
    pagebreak()
  }
  {
    set align(center)
    upper(meta.title)
    if phd {
      v(70pt)
      [A Dissertation by]
      if has(name) { parbreak(); name }
      v(82pt)
      [Submitted to the School of Graduate Studies]
      parbreak()
      [Western Illinois University]
      parbreak()
      [in partial fulfillment of the requirements for the degree of]
      v(45pt)
      if has(get("degree")) { upper(get("degree")) }
      v(47pt)
      if has(get("date")) { get("date") }
      if has(get("major_subject")) { v(47pt); [Major Subject: #get("major_subject")] }
    } else {
      v(106pt)
      [A Thesis]
      parbreak()
      [Presented to the]
      if has(get("department")) { parbreak(); [Department of #get("department")] }
      parbreak()
      [Western Illinois University]
      v(76pt)
      [In Partial Fulfillment]
      parbreak()
      [of the Requirements for the Degree]
      if has(get("degree")) { parbreak(); get("degree") }
      v(56pt)
      if has(name) { [By]; v(24pt); upper(name) }
      if has(get("date")) { v(24pt); get("date") }
    }
    v(30pt)
  }
  pagebreak()
  {
    set par(leading: 3pt, spacing: 3pt)
    v(if phd { 80pt } else { 46pt })
    [This #lower(kind)#if has(name) { [ by #name] } is accepted in its present form by #if has(get("department")) { [the Department of #get("department") of] } Western Illinois University as satisfying the #lower(kind) requirement#if has(get("degree")) { [ for the degree #get("degree")] }.]
    v(80pt)
    align(center, {
      set par(leading: 18pt, spacing: 18pt)
      [Approved by:]
      if named and has(get("advisor")) { parbreak(); [#get("advisor"), Chair] }
      if named { for member in member-list { parbreak(); member } }
    })
  }
  pagebreak(weak: true)
  counter(page).update(3)
  set page(numbering: "i", footer: none)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: size, weight: "regular")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: size, below: size, sticky: true)
  let front(t, b, listed: false) = {
    pagebreak(weak: true)
    align(center, block(width: 100%, heading(numbering: none, outlined: listed, t)))
    b
  }
  if has(at("abstract")) {
    front([ABSTRACT], {
      if phd {
        align(center, {
          meta.title
          if has(get("date")) { parbreak(); get("date") }
          if has(name) { parbreak(); name; if has(get("prior_degree")) { [, #get("prior_degree")] } }
          if named and has(get("advisor")) { parbreak(); [Dissertation Chair: #get("advisor")] }
        })
      }
      v(size)
      set par(first-line-indent: (amount: .5in, all: true))
      at("abstract")
    }, listed: phd)
    pagebreak(weak: true)
  }
  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 8pt)
  if phd and named and has(at("dedication")) { front([DEDICATION], at("dedication"), listed: true) }
  if named and has(at("acknowledgements")) {
    front([ACKNOWLEDGMENTS], {
      set par(first-line-indent: (amount: .5in, all: true))
      at("acknowledgements")
    }, listed: true)
  }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([TABLE OF CONTENTS], {
        show outline.entry.where(level: 1): e => {
          if e.element.supplement == [Chapter] and e.element.numbering != none {
            link(e.element.location(), e.indented(e.prefix(), [– #e.body() #box(width: 1fr, e.fill) #e.page()]))
          } else { e }
        }
        outline(title: none, depth: 3, indent: .5in)
      })
    }
    for (title, k) in (([LIST OF TABLES], table), ([LIST OF FIGURES], image)) {
      if query(figure.where(kind: k)).len() > 0 {
        front(title, {
          align(right, [Page])
          outline(title: none, target: figure.where(kind: k))
        }, listed: true)
      }
    }
  }
  pagebreak(weak: true)
  counter(page).update(1)
  let chapter-page() = query(metadata.where(value: "wiu-chapter-start")).any(m => m.location().page() == here().page())
  set page(numbering: "1", header: context {
    if not chapter-page() { align(right, counter(page).display("1")) }
  }, footer: context {
    if chapter-page() { align(center, counter(page).display("1")) }
  }, header-ascent: 50%, footer-descent: 8pt)
  set par(first-line-indent: (amount: .5in, all: true))
  set heading(outlined: true, numbering: none)
  show heading.where(level: 1): set heading(numbering: n => [Chapter #n], supplement: [Chapter])
  show heading.where(level: 1): h => {
    pagebreak(weak: true)
    metadata("wiu-chapter-start")
    align(center, block(width: 100%, {
      if h.numbering != none { context counter(heading).display(h.numbering); if h.supplement == [Appendix] { [#sym.space] } else { [ – ] } }
      h.body
    }))
  }
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(weight: "bold", style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set figure(gap: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set table(align: left + top)
  at("body")

  if has(at("bibliography")) or has(at("bib_manual")) {
    heading(level: 1, numbering: none, [REFERENCES])
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 12pt)
    if has(at("bibliography")) {
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 4pt, entry-spacing: 12pt)
    } else if has(at("bib_manual")) { at("bib_manual") }
  }
  if has(at("appendix")) {
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [APPENDIX #numbering("A", n)], supplement: [Appendix])
    at("appendix")
  }
  if phd and named and has(at("vita")) {
    heading(level: 1, numbering: none, [VITA])
    at("vita")
  }

  if (not phd) and not meta.is_blind and ("dedication", "vita",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text("Dedication and vita are listed for the dissertation format, not the thesis format. Choose Dissertation to review these sections."))
  }
}
