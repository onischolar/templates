#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], [ ], "", ())
  let proof = meta.at("document_part", default: "summary") == "abstract-proof"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let note(t) = block(width: 100%, above: 5pt, below: 5pt, text(style: "italic", t))
  let nums(..args) = {
    let n = args.pos()
    numbering(("I.", "A.", "1)", "a)").at(calc.min(n.len(), 4) - 1), n.last())
  }
  let section(k, title) = {
    if has(s(k)) {
      heading(numbering: none, title)
      s(k)
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, lang: "en", top-edge: .85em, bottom-edge: -.15em)
  set page(paper: "us-letter", margin: (x: 46.8pt, top: 46.8pt, bottom: 46.8pt), columns: if proof { 1 } else { 2 }, numbering: "1", number-align: top + right)
  set columns(gutter: 13pt)
  set par(first-line-indent: (amount: 10pt, all: true), justify: true, leading: 2pt, spacing: 2pt)
  set heading(numbering: nums)
  show heading: set text(size: 10pt, weight: "regular")
  show heading: set block(width: 100%, above: 8pt, below: 3pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): h => align(center, smallcaps(h))
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic")
  set math.equation(numbering: "(1)")
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: image): set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure(supplement: [TABLE], numbering: "I")
  show figure.where(kind: table): set figure.caption(position: top, separator: linebreak())
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption.where(kind: table): set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set figure(gap: 5pt)
  show table: set text(size: 8pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set table(inset: (x: 3pt, y: 3pt))
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: (amount: 10pt, all: true), leading: 1.2pt, spacing: 1.2pt)
  let header() = {
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    if has(meta.title) {
      block(width: 100%, below: 10pt, align(center, text(size: 24pt, meta.title)))
    }
    if authors.len() > 0 {
      block(width: 100%, align(center, text(size: 11pt, authors.map(a => a.name).join(", ", last: " and "))))
    }
  }
  let abstract-text() = {
    if has(s("abstract")) {
      show table: t => pdf.artifact(note([Tables are not permitted in the publication abstract. Move this material to the review summary body.]))
      show figure: f => if f.kind in (table, image) {
        pdf.artifact(note([Figures and tables are not permitted in the publication abstract. Move this material to the review summary body.]))
      } else { f }
      show math.equation.where(block: true): e => note([Displayed equations are not permitted in the publication abstract. Move this equation to the review summary body.])
      show footnote: f => note([Footnotes are not permitted in the publication abstract. Move this note to the review summary body.])
      block(width: 100%, above: 4pt, below: 6pt, text(size: 9pt, weight: "bold", [#emph[Abstract]—#s("abstract")]))
    }
    if meta.keywords_list.len() > 0 {
      block(width: 100%, below: 6pt, text(size: 9pt, weight: "bold", [#emph[Index Terms]—#meta.keywords_list.sorted(key: lower).join(", ")]))
    }
  }
  if proof {
    set page(numbering: none)
    set par(first-line-indent: 0pt)
    note([Publication abstract proof. The conference submission portal generates the PDF to verify with IEEE PDF eXpress.])
    header()
    if authors.len() > 0 {
      for a in authors {
        let u = units(a)
        if u.len() > 0 {
          block(width: 100%, align(center, text(size: 10pt, [#a.name — #u.join("; ")])))
        }
      }
    }
    abstract-text()
    if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or has(s("figures")) or has(s("tables")) or (named and (has(s("funding")) or has(s("author-note")) or has(s("acknowledgements")))) {
      note([The full review summary, including its figures, tables, notes and references, is exported using Document output → Review summary.])
    }
    return
  }
  place(top, scope: "parent", float: true, clearance: 15pt, block(width: 100%, header()))
  if named and (authors.any(a => units(a).len() > 0 or has(a.at("email", default: ""))) or has(s("funding")) or has(s("author-note"))) {
    footnote(numbering: n => "", {
      if has(s("funding")) {
        s("funding")
        parbreak()
      }
      if has(s("author-note")) {
        s("author-note")
        parbreak()
      }
      for a in authors {
        let u = units(a)
        if u.len() > 0 or has(a.at("email", default: "")) {
          [#a.name#if u.len() > 0 { [ is with #u.join("; ")] }#if has(a.at("email", default: "")) { [ (e-mail: #a.email)] }.]
          parbreak()
        }
      }
    })
    counter(footnote).update(0)
  }
  abstract-text()
  s("body")
  if has(s("appendix")) {
    counter(heading).update(0)
    {
      set heading(numbering: "A.1", supplement: [Appendix])
      show heading.where(level: 1): h => context align(center, smallcaps([Appendix #numbering("A", counter(heading).at(h.location()).first()) — #h.body]))
      s("appendix")
    }
  }
  section("figures", [Figures])
  section("tables", [Tables])
  if named { section("acknowledgements", [Acknowledgment]) }
  section("ai-use", [AI Use Disclosure])
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 8pt, leading: 2pt, entry-spacing: 2pt)
  }
}
