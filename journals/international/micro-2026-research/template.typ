#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let val(k, default: "") = meta.at(k, default: default)
  let has(x) = x != none and x != "" and x != [] and x != ()
  let year = val("conference_year")
  let title = if has(year) { [MICRO #year] } else { [MICRO] }
  let reading = val("export_file", default: "submission") == "complete"
  let paper-id = val("paper_id")
  let head = if has(val("meeting_line")) { val("meeting_line") } else { title }
  let serif = ("Times New Roman",) + latin-serif
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: .75in, y: 1in), columns: 2,
    header: context if here().page() > 1 { text(size: 8pt, head) },
    footer: context align(center, text(size: 9pt, counter(page).display("1"))),
    header-ascent: 10pt, footer-descent: 10pt, numbering: none)
  set columns(gutter: .25in)
  set text(font: serif, size: 9pt, lang: "en", hyphenate: true,
    top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: 9pt, leading: 2pt, spacing: 2pt)
  let front = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false)
    v(6pt)
    align(center, text(size: 17.2pt, font: latin-sans, weight: "bold", meta.title))
    if blind {
      v(9pt)
      align(center, text(font: latin-sans, size: 9pt, [
        #title Submission \##if has(paper-id) { strong(paper-id) } else { [NaN] }
        #strong[– Confidential Draft – Do NOT Distribute!!]
      ]))
    } else if authors.len() > 0 {
      v(8pt)
      let card(a) = align(center, block({
        text(size: 11pt, a.name)
        let units = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has)
        if has(a.at("department", default: "")) { linebreak(); a.department }
        if units.len() > 0 { linebreak(); units.join(", ") }
        if has(a.at("location", default: "")) { linebreak(); a.location }
        if has(a.at("email", default: "")) { linebreak(); a.email }
        if has(a.at("orcid", default: "")) { linebreak(); a.orcid }
      }))
      for row in authors.chunks(3) {
        grid(columns: row.map(_ => 1fr), gutter: 6pt, ..row.map(card))
        v(4pt)
      }
    }
    v(10pt)
  })
  context {
    if measure(front, width: 7in).height > 8.5in {
      set page(columns: 1)
      front
    } else {
      place(top + left, scope: "parent", float: true, clearance: 6pt, front)
    }
  }
  if not blind and has(val("funding")) {
    footnote(numbering: n => none, val("funding"))
    counter(footnote).update(0)
  }
  set par.line(numbering: if blind { n => text(size: 6pt, fill: red, str(n)) } else { none }, number-clearance: 16pt, numbering-scope: "document")
  show table: set par.line(numbering: none)
  show figure.caption: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  show footnote.entry: set text(size: 8pt)
  set heading(numbering: "1.1")
  show heading: hd => block(width: 100%, sticky: true, above: 7pt, below: 3pt, {
    set par(first-line-indent: 0pt, justify: false)
    text(weight: "bold", size: if hd.level == 1 { 12pt } else { 10pt }, {
      if hd.numbering != none { counter(heading).display(hd.numbering); h(1em) }
      hd.body
    })
  })
  // Headings and their content are separate semantic blocks.
  let part(label, content) = {
    heading(numbering: none, outlined: false, label)
    block({ set par(first-line-indent: 0pt); content })
  }
  if "abstract" in slots { part([Abstract], slots.abstract) }
  if meta.keywords_list.len() > 0 { part([Keywords], meta.keywords_list.join(", ")) }
  if blind or has(val("publication_footer")) {
    place(bottom + left, scope: "column", float: true, clearance: 4pt, block(width: 100%, {
      set text(size: 7pt)
      set par.line(numbering: none)
      line(length: 36pt, stroke: .4pt)
      if blind {
        emph(title)
        linebreak()
        [ACM ISBN 978-X-XXXX-XXXX-X/XX/XX]
        linebreak()
        [https://doi.org/XXXXXXX.XXXXXXX]
      } else { val("publication_footer") }
    }))
  }
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  set math.equation(numbering: "(1)")
  slots.body
  let anon-ack = slots.at("anonymous-acknowledgements", default: none)
  if (not blind and has(slots.at("acknowledgements", default: none))) or has(anon-ack) {
    part([Acknowledgments], {
      if not blind and has(slots.at("acknowledgements", default: none)) { slots.acknowledgements; parbreak() }
      if has(anon-ack) { anon-ack }
    })
  }
  if has(slots.at("bib_manual", default: none)) or has(slots.bibliography) {
    heading(numbering: none, outlined: false)[References]
    if has(slots.bibliography) { render-bib(slots.bibliography, size: 8pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: 12pt) }
    else if has(slots.at("bib_manual", default: none)) { text(size: 8pt, slots.at("bib_manual")) }
  }
  if has(slots.at("appendix", default: none)) {
    if reading {
      pagebreak(weak: true)
      set heading(numbering: "A.1", supplement: [Appendix])
      counter(heading).update(0)
      slots.appendix
    } else {
      block(width: 100%, above: 6pt, text(size: 9pt, style: "italic")[Appendix not included: MICRO does not accept appendices in the submission paper. Select Complete reading copy to view the appendix.])
    }
  }
}
