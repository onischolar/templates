#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left, continued: (page, last) => if page > 0 {
    context {
      let previous = query(selector(figure.where(kind: table)).before(here()))
      if previous.len() > 0 {
        let f = previous.last()
        block(width: 100%, {
          align(left, [Table #numbering(f.numbering, ..counter(figure.where(kind: table)).at(f.location())), continued])
          v(4pt)
        })
      }
    }
  })
  // A single appendix is designated “Appendix” rather than “Appendix A”.
  show ref: r => context {
    if r.element != none and r.element.func() == heading and r.element.level == 1 and r.element.supplement == [Appendix] and query(heading.where(level: 1, supplement: [Appendix])).len() == 1 {
      link(r.target, [Appendix])
    } else { r }
  }
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let kind = if get("document_kind") == "dissertation" { "Dissertation" } else { "Thesis" }
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let size = if get("body_size") == "10" { 10pt } else if get("body_size") == "11" { 11pt } else { 12pt }
  let gap = if get("line_spacing", d: "1.5") == "2" {size*1.3} else {size*.725}
  let single = .18 * size
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper: "us-letter", margin: 1in, numbering: "i", footer: none, header: none)
  set text(font: latin-serif, size: size, lang: "en", top-edge: size, bottom-edge: 0pt)
  set par(leading: gap, spacing: gap, justify: false, first-line-indent: 0pt)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: size, weight: "regular")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: gap + 5pt, below: gap, sticky: true)
  {
    show heading: h => align(center, {
      set par(leading: size, spacing: size)
      meta.title
    })
    heading(outlined: true, [Title Page])
    set par(leading: size, spacing: size)
    v(26pt)
    align(center, {
      if has(name) {
        [By]
        parbreak()
        [#name#if has(get("prior_degree")) { [, #get("prior_degree")] }]
      }
      v(30pt)
      [A #kind Submitted in Partial Fulfillment of the Requirements]
      parbreak()
      [for the Degree of]
      if has(get("degree")) { parbreak(); upper(get("degree")) }
      if has(get("department")) { parbreak(); [in]; parbreak(); get("department") }
      v(12pt)
      [University of Alaska Anchorage]
      if has(get("date")) { parbreak(); get("date") }
      if has(get("copyright_year")) { parbreak(); [©#get("copyright_year") #name] }
    })
    if not meta.is_blind and (has(get("advisor")) or has(get("cochair")) or has(get("committee")) or has(get("department_head")) or has(get("college_dean")) or has(get("graduate_dean"))) {
      v(1fr)
      set par(leading: single, spacing: single)
      [APPROVED:]
      block(inset: (left: .5in), {
        let line(name, role) = if has(name) { [#name, #role]; parbreak() }
        line(get("advisor"), [Committee Chair])
        line(get("cochair"), [Committee Co-Chair])
        for member in get("committee").split(";").filter(x => x != "") { line(member, [Committee Member]) }
        line(get("department_head"), [Program Director])
        if has(get("college_dean")) {
          [#get("college_dean"), Dean]
          if has(get("college")) { linebreak(); get("college") }
          parbreak()
        }
        if has(get("graduate_dean")) { [#get("graduate_dean"), Dean]; linebreak(); [Graduate School] }
      })
      v(4pt)
    }
  }
  if ("abstract","acknowledgements","preface","dedication","body","bibliography","appendix").any(k => has(at(k))) {
  let folio = context align(center, counter(page).display("i"))
  let front(title, body, listed: true) = {
    pagebreak(to: "odd", weak: true)
    align(center, heading(numbering: none, outlined: listed, title))
    body
  }
  pagebreak(to: "odd", weak: true)
  set page(numbering: "i", footer: folio, footer-descent: 6pt)
  set par(first-line-indent: (amount: .5in, all: true))
  if has(at("abstract")) { front([Abstract], at("abstract")) }
  context {
    let all = query(heading.where(outlined: true))
    if all.len() > 1 {
      front([Table of Contents], {
        align(right)[Page]
        set par(first-line-indent: 0pt, leading: single, spacing: gap)
        show outline.entry: e => {
          if e.element.supplement == [Appendix] {
            let apps = query(heading.where(level: 1, supplement: [Appendix]))
            if apps.len() > 0 and e.element.location() == apps.first().location() {
              let title = if apps.len() == 1 { [Appendix] } else { [Appendices] }
              link(e.element.location(), e.indented(none, [#title #box(width: 1fr, repeat([.], gap: .08em)) #e.page()]))
            }
          } else { e }
        }
        outline(title: none, depth: 6, indent: .25in)
      })
    }
    for (title, kind) in (([List of Figures], image), ([List of Tables], table)) {
      if query(figure.where(kind: kind)).len() > 0 {
        front(title, {
          align(right)[Page]
          set par(first-line-indent: 0pt, leading: single, spacing: gap)
          outline(title: none, target: figure.where(kind: kind))
        })
      }
    }
    if query(heading.where(level: 1, supplement: [Appendix])).len() > 1 {
      front([List of Appendices], {
        align(right)[Page]
        set par(first-line-indent: 0pt, leading: single, spacing: gap)
        outline(title: none, target: heading.where(level: 1, supplement: [Appendix]))
      })
    }
  }
  if has(at("preface")) and not meta.is_blind { front([Preface], at("preface")) }
  if has(at("acknowledgements")) and not meta.is_blind { front([Acknowledgments], at("acknowledgements")) }
  if has(at("dedication")) and not meta.is_blind { front([Dedication], at("dedication")) }
  pagebreak(to: "odd", weak: true)
  counter(page).update(1)
  set page(numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 6pt)
  counter(heading).update(0)
  set heading(numbering: "1.1", outlined: true, supplement: [Section])
  show heading.where(level: 1): set heading(numbering: n => [Chapter #n], supplement: [Chapter])
  show heading.where(level: 1): h => {
    if h.numbering == none { align(center, h) } else if h.supplement == [Appendix] {
      pagebreak(to: "odd", weak: true)
      context {
        let apps = query(heading.where(level: 1, supplement: [Appendix]))
        align(center, block(width: 100%, {
          if apps.len() <= 1 { [Appendix] } else {
            [Appendix #counter(heading).display("A")]
            parbreak()
            h.body
          }
        }))
      }
    } else {
      pagebreak(to: "odd", weak: true)
      align(center, block(width: 100%, h))
    }
  }
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(weight: "bold")
  show heading.where(level: 4): set text(weight: "bold", style: "italic")
  show footnote.entry: set par(first-line-indent: 0pt, leading: single, spacing: single)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: single, spacing: single)
  set figure(numbering: "1", gap: gap + size)
  show figure: set block(above: 2 * (gap + size), below: 2 * (gap + size))
  show figure.caption: set par(first-line-indent: 0pt, leading: single, spacing: single)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: single, spacing: single)
  set table(align: left + top)
  at("body")
  if has(at("bibliography")) {
    front([References], {
      set par(first-line-indent: 0pt, leading: single, spacing: gap)
      render-bib(at("bibliography"), hanging-indent: .5in, leading: single, entry-spacing: gap)
    })
  }
  if has(at("appendix")) {
    pagebreak(to: "odd", weak: true)
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [Appendix #numbering("A", n)], supplement: [Appendix])
    show heading.where(level: 2): set heading(numbering: "A.1", supplement: [Appendix])
    show heading.where(level: 3): set heading(numbering: "A.1.1", supplement: [Appendix])
    at("appendix")
  }
  }
}
