#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let authors = if meta.is_blind { () } else { meta.authors }
  let copyright-kind = meta.at("copyright_kind", default: "custom")
  let custom-notice = meta.at("copyright_notice", default: "")
  let notices = (
    us-government: "U.S. Government work not protected by U.S. copyright",
    crown-2027: "979-8-3195-1048-8/27/$31.00 ©2027 Crown",
    eu-2027: "979-8-3195-1048-8/27/$31.00 ©2027 European Union",
    ieee-2027: "979-8-3195-1048-8/27/$31.00 ©2027 IEEE",
  )
  let copyright = if copyright-kind == "custom" { custom-notice } else { notices.at(copyright-kind, default: "") }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: .75in, columns: 2, footer: context {
    set text(size: 8pt)
    align(center, counter(page).display("1"))
    if counter(page).get().first() == 1 and not meta.is_blind {
      place(left, text(size: 8pt, if copyright != "" { copyright } else { [Copyright required: fill manuscript settings.] }))
    }
  })
  set columns(gutter: .25in)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, top-edge: .8em, bottom-edge: -.2em)
  set par(justify: true, first-line-indent: 0pt, leading: 2pt, spacing: 10pt)
  set heading(numbering: "1.")
  show heading.where(level: 2): set heading(numbering: none)
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 6): set heading(numbering: none)
  let heading-text(h) = context {
    if h.numbering != none {
      [#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body]
    } else { h.body }
  }
  show heading.where(level: 1): h => block(width: 100%, above: 24pt, below: 18pt, sticky: true, align(center, text(size: 12pt, weight: "bold", smallcaps(heading-text(h)))))
  show heading.where(level: 2): h => block(width: 100%, above: 24pt, below: 18pt, sticky: true, emph(h.body))
  show heading.where(level: 3): h => [#emph(h.body)—]
  show heading.where(level: 4): h => [#emph(h.body)—]
  show heading.where(level: 5): h => [#emph(h.body)—]
  show heading.where(level: 6): h => [#emph(h.body)—]
  let front-author(a) = align(center, {
    strong(a.name)
    for v in a.affiliation_list.map(u => u.name) + (a.at("address", default: ""), a.at("location", default: ""), a.at("phone", default: ""), a.at("email", default: "")) {
      if v not in ("", none) { linebreak(); v }
    }
  })
  set math.equation(numbering: "(1)", number-align: end)
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 10pt, weight: "bold")
  show figure.caption: set par(justify: false, leading: 2pt, spacing: 2pt)
  show figure.caption: set align(center)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(leading: 2pt, spacing: 2pt)
  let abstract-block(in-float: false) = {
    set text(size: 9pt, weight: "bold")
    set par(leading: 1.8pt, spacing: 3pt)
    if "abstract" in slots {
      if in-float {
        show footnote: n => [ (#n.body)]
        [Abstract—#slots.abstract]
      } else { [Abstract—#slots.abstract] }
    }
    if meta.keywords_list.len() > 0 {
      parbreak()
      [Keywords—#meta.keywords_list.join(", ")]
    }
  }
  let toc-block = {
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    align(center, text(size: 12pt, weight: "bold", smallcaps([Table of Contents])))
    v(6pt)
    outline(title: none, depth: 1)
  }
  let front = {
    set par(justify: false, leading: 2pt, spacing: 2pt)
    align(center, text(size: 20pt, weight: "bold", meta.title))
    if authors.len() > 0 {
      v(12pt)
      grid(columns: range(calc.min(authors.len(), 3)).map(_ => 1fr), gutter: 12pt, ..authors.map(front-author))
    }
    v(12pt)
  }
  context {
    let pair = grid(columns: (1fr, 1fr), gutter: 18pt, abstract-block(in-float: true), toc-block)
    let full = block(width: 504pt, { front; pair })
    if measure(full).height <= 620pt {
      place(top, scope: "parent", float: true, full)
    } else {
      place(top, scope: "parent", float: true, block(width: 100%, front))
      block(abstract-block())
      block(toc-block)
    }
  }
  oni-run-in-headings(slots.body, levels: (3, 4, 5, 6))
  if "appendix" in slots {
    let apps = slots.appendix.at("children", default: (slots.appendix,)).filter(c => c.func() == heading and c.depth == 1)
    if apps.len() > 1 { heading(numbering: none)[Appendices] }
    else if apps.len() == 0 { heading(numbering: none)[Appendix] }
    counter(heading).update(0)
    set heading(numbering: if apps.len() > 1 { "A.1" } else { none }, supplement: [Appendix])
    show heading.where(level: 1): h => block(width: 100%, sticky: true, above: 24pt, below: 18pt, align(center, text(size: 12pt, weight: "bold", smallcaps(if h.numbering == none { [Appendix: #h.body] } else { heading-text(h) }))))
    slots.appendix
  }
  let ai = slots.at("ai-use", default: none)
  let ack = slots.at("acknowledgements", default: none)
  if (not meta.is_blind and ack != none) or ai != none {
    heading(numbering: none)[Acknowledgements]
    if not meta.is_blind and ack != none { ack }
    if ai != none { parbreak(); ai }
  }
  if slots.bibliography != none or slots.at("bib_manual", default: none) != none {
    heading(numbering: none)[References]
    if slots.bibliography != none { render-bib(slots.bibliography, size: 10pt, leading: 2pt, entry-spacing: 2pt) }
    else { slots.bib_manual }
  }
  let bio = slots.at("biography", default: none)
  let author-bio = slots.at("author-bio", default: none)
  if (bio != none or author-bio != none) and not meta.is_blind {
    heading(numbering: none)[Biography]
    set text(size: 10pt, style: "italic")
    show image: set image(width: 1.25in, height: 1.5in, fit: "contain")
    show figure: set figure(numbering: none, outlined: false)
    if bio != none { bio }
    if author-bio != none and author-bio != bio {
      if bio != none { parbreak() }
      author-bio
    }
  }
}
