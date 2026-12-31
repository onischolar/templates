#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let get(k, d: "") = meta.at(k, default: d)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let kind = if get("document_kind", d: "thesis") == "dissertation" { "Dissertation" } else { "Thesis" }
  let full = (
    has(slot("body")) or has(slot("abstract")) or has(slot("appendix")) or has(slot("bibliography"))
    or has(slot("ai-disclosure"))
    or has(slot("abbreviations"))
    or has(slot("symbols"))
    or has(slot("glossary"))
    or has(slot("publications"))
    or (not meta.is_blind and (has(slot("dedication")) or has(slot("acknowledgements")) or has(slot("biography"))))
  )
  let lead = 8.7pt
  let single = 2pt
  let indent = if get("paragraph_style",d:"indent")=="spacing" { 0pt } else { (amount: .5in, all: true) }
  let para-space = if get("paragraph_style",d:"indent")=="spacing" { 18pt+lead } else { lead }
  let folio = context align(center, counter(page).display("1"))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper: "us-letter", margin: (top: 1.5in, bottom: 1in, left: 1in, right: 1in), header: none, footer: none)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 8.7pt, spacing: 8.7pt, first-line-indent: 0pt, justify: false)
  {
    set align(center)
    text(size: 14pt, weight: "bold", upper(meta.title))
    if has(name) {
      linebreak()
      [by]
      linebreak()
      strong(name)
    }
    v(18pt)
    strong[A #kind]
    linebreak()
    emph[Submitted to the Faculty of Purdue University]
    linebreak()
    [In Partial Fulfillment of the Requirements for the degree of]
    if has(get("degree_name")) {
      v(18pt)
      strong(get("degree_name"))
    }
    v(24pt)
    if has(slot("seal")) {
      slot("seal")
    } else {
      // Reserve the position of the official title-page seal without adding the mark.
      v(2.4in)
    }
    v(18pt)
    if has(get("department")) { get("department"); linebreak() }
    if has(get("campus")) { get("campus"); linebreak() }
    if has(get("graduation")) { get("graduation") }
  }
  if full {
    set page(footer: folio, footer-descent: 30pt)
    {
      set align(center)
      text(size: 14pt, weight: "bold")[THE PURDUE UNIVERSITY GRADUATE SCHOOL]
      linebreak()
      strong[STATEMENT OF COMMITTEE APPROVAL]
      v(36pt)
      if not meta.is_blind {
        for item in get("committee").split("\n").filter(x => x != "") {
          let fields = item.split("|")
          strong(fields.first())
          if fields.len() > 1 {
            linebreak()
            fields.at(1)
          }
          parbreak()
          v(12pt)
        }
        if has(get("approved_by")) {
          v(30pt)
          strong[Approved by:]
          linebreak()
          get("approved_by")
        }
      }
    }
    set page(margin: 1in, footer: folio, footer-descent: 30pt)
    set par(leading: lead, spacing: para-space, first-line-indent: indent, justify: true)
    let major(n, c, outlined: true) = {
      pagebreak(weak: true)
      {
        show heading: set text(weight: "bold", size: 14pt)
        show heading: set par(first-line-indent: 0pt, leading: single)
        show heading: set block(width: 100%, above: 0pt, below: 36pt, sticky: true)
        show heading: set align(center)
        heading(level: 1, numbering: none, outlined: outlined, n)
      }
      c
    }
    if not meta.is_blind and has(slot("dedication")) {
      align(center + horizon, emph(slot("dedication")))
      pagebreak(weak: true)
    }
    if not meta.is_blind and has(slot("acknowledgements")) { major([ACKNOWLEDGMENTS], slot("acknowledgements")) }
    if has(slot("ai-disclosure")) { major([ARTIFICIAL INTELLIGENCE (AI) DISCLOSURE], slot("ai-disclosure")) }
    major([TABLE OF CONTENTS], {
      set par(first-line-indent: 0pt, leading: 8.7pt, spacing: 8.7pt, justify: false)
      show outline.entry: it => block(above: if it.level == 1 { 8.7pt } else { 4pt }, below: 4pt, link(it.element.location(),
        it.indented(it.prefix(), [#if it.level == 1 { upper(it.body()) } else { it.body() } #box(width: 1fr, repeat([.], gap: .07em)) #it.page()])
      ))
      outline(title: none, depth: 5, indent: 12pt)
    })
    for (kind, label) in ((table, [LIST OF TABLES]), (image, [LIST OF FIGURES])) {
      context {
        let target = figure.where(kind: kind, outlined: true)
        if query(target).len() > 0 {
          major(label, {
            set par(first-line-indent: 0pt, leading: single, spacing: 12pt, justify: false)
            outline(title: none, target: target)
          })
        }
      }
    }
    for (k, label) in (("abbreviations", [LIST OF ABBREVIATIONS]), ("symbols", [LIST OF SYMBOLS]), ("glossary", [GLOSSARY])) {
      if has(slot(k)) { major(label, slot(k)) }
    }
    if has(slot("abstract")) {
      major([ABSTRACT], {
        slot("abstract")
        if meta.keywords_list.len()>0 {
          parbreak()
          [#[Keywords:] #meta.keywords_list.join(", ")]
        }
      })
    }
    show: oni-academic-defaults.with(continued: (p,last) => if p==0 { none } else {
      context {
        let app = query(<purdue-appendix-start>).any(loc=>loc.location().page() <= here().page())
        let n = counter(heading).get().first()
        let prefix = if app {numbering("A",n)}else{str(n)}
        pad(bottom:4pt, align(left, [Table #prefix.#counter(figure.where(kind: table)).display("1"). continued]))
      }
    })
    set par(leading: lead, spacing: para-space, first-line-indent: indent, justify: true)
    set heading(numbering: (..nums) => if nums.pos().len() <= 3 { numbering(if nums.pos().len() == 1 {"1."} else {"1.1"}, ..nums.pos()) } else { [] })
    let tables = figure.where(kind: table)
    let images = figure.where(kind: image)
    let equations = math.equation
    let chapter-reset() = {
      counter(tables).update(0)
      counter(images).update(0)
      counter(equations).update(0)
    }
    show heading: set par(first-line-indent: 0pt, leading: single, spacing: single)
    show heading: set text(size: 12pt)
    show heading: set block(width: 100%, above: 24pt, below: 12pt, sticky: true)
    show heading.where(level: 1): it => {
      block(width: 100%, above: 0pt, below: 36pt, sticky: true, align(center, text(size: 14pt, weight: "bold", upper(it))))
    }
    show heading.where(level: 2): it => align(center, underline(strong(it)))
    show heading.where(level: 3): set text(weight: "bold")
    show heading.where(level: 4): set heading(numbering:none)
    show heading.where(level: 4): set text(weight: "bold", style: "italic")
    show heading.where(level: 5): set heading(numbering:none)
    show heading.where(level: 5): set text(style: "italic")
    set figure(numbering: n => [#calc.max(1,counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#calc.max(1,counter(heading).get().first()).#n)])
    set figure.caption(separator: [. ])
    set figure(gap: 7pt)
    show figure: set block(above: 24pt, below: 24pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: it => block(width: 100%, below: if it.kind == table { 4pt } else { 0pt }, sticky: it.kind == table, {
      set par(first-line-indent: 0pt, leading: single, spacing: single)
      context { let w = measure(it).width; if w <= 6.5in {align(center,it)} else {set par(justify:true);it} }
    })
    show table: set par(first-line-indent: 0pt, leading: single, spacing: single)
    show table.cell: set text(size: 10pt)
    set table(inset: (x: 3pt, y: 3pt), align: left + top)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, justify: true, leading: single, spacing: 3pt)
    show quote.where(block: true): set block(inset: (left: .5in))
    show link: set text(fill: black)
    counter(heading).update(0)
    let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
    let top(c)=c.func()==heading and { let l=c.fields().at("level", default:auto); if l==auto{c.fields().at("depth", default:1)==1}else{l==1} }
    if has(slot("body")) { pagebreak(weak: true) }
    for node in seq(slot("body")) {
      if top(node) {
        pagebreak(weak:true)
        chapter-reset()
      }
      node
    }
    if has(slot("appendix")) {
      pagebreak(weak:true)
      [#metadata(none)<purdue-appendix-start>]
      counter(heading).update(0)
      set heading(numbering: (..nums) => if nums.pos().len() <= 3 { numbering(if nums.pos().len() == 1 {"A."} else {"A.1"}, ..nums.pos()) } else { [] }, supplement: [Appendix])
      show figure: set figure(outlined: false)
      set figure(numbering: n => [#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering: n => [(#numbering("A",counter(heading).get().first()).#n)])
      show heading.where(level: 1): it => {
        block(width: 100%, above: 0pt, below: 36pt, sticky: true, align(center, text(size: 14pt, weight: "bold", upper(it))))
      }
      if not seq(slot("appendix")).any(top) {
        counter(tables).update(0)
        counter(images).update(0)
        counter(equations).update(0)
        heading(level:1,[Appendix])
      }
      for node in seq(slot("appendix")) {
        if top(node) {
          pagebreak(weak:true)
          counter(tables).update(0)
          counter(images).update(0)
          counter(equations).update(0)
        }
        node
      }
    }
    if has(slot("bibliography")) {
      major([REFERENCES], {
        set par(first-line-indent: 0pt, leading: 2pt, spacing: 14pt, justify: true)
        render-bib(slot("bibliography"), hanging-indent: .5in, leading: 2pt, entry-spacing: 14pt)
      })
    }
    if has(slot("publications")) { major([PUBLICATIONS], slot("publications")) }
    if has(slot("biography")) { major([VITA], slot("biography")) }
  }
}
