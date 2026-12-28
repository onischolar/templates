#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let orgs = authors.map(a => a.affiliation_list).flatten().filter(u => has(u.name)).dedup(key: u => u.name)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 25mm, numbering: none)
  set text(font: latin-serif, lang: meta.lang_code, size: 11pt, top-edge: 0.85em, bottom-edge: 0.15em)
  set par(leading: 3pt, spacing: 6pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  set figure(gap: 5pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(justify: false, leading: 2pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show table: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 2pt)
  set table(inset: (x: 3pt, y: 3pt))
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 2pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  if has(meta.title) {
    block(width: 100%, below: 6pt, text(size: 14pt, weight: "bold", meta.title))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 3pt, {
      authors.map(a => {
        let marks = a.affiliation_list.filter(u => has(u.name)).map(u => str(orgs.position(z => z.name == u.name) + 1)).join(",")
        [#a.name#if has(marks) { super(marks) }]
      }).join([, ])
    })
  }
  if orgs.len() > 0 {
    block(width: 100%, below: 8pt, text(size: 10pt, {
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1))#u.name]).join([; ])
    }))
  }
  if not meta.is_blind {
    let research-group = meta.at("research_group", default: "")
    if has(research-group) {
      block(width: 100%, below: 6pt, [*Group or team name:* #research-group])
    }
  }
  if has(s("abstract")) {
    s("abstract")
  }
  let sections = (("abstract-background", [Background]), ("abstract-methods", [Methods]), ("abstract-results", [Results]), ("abstract-conclusions", [Conclusion]))
  for (key, title) in sections {
    if has(s(key)) {
      heading(numbering: none, outlined: false, title)
      s(key)
    }
  }
  if has(s("body")) {
    s("body")
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, above: 6pt, [*Keywords:* #meta.keywords_list.join(", ")])
  }
  if not meta.is_blind {
    let preprint-accession = meta.at("preprint_accession", default: "")
    if has(preprint-accession) {
      block(width: 100%, above: 6pt, [*Preprint accession / DOI:* #preprint-accession])
    }
    if has(s("funding")) {
      block(width: 100%, above: 6pt, [*Funding sources / commercial support:* #s("funding")])
    }
  }
  if has(s("figures")) {
    s("figures")
  }
  if slots.at("bibliography", default: none) not in (none, [], [ ]) or slots.at("bib_manual", default: none) not in (none, [], [ ]) or slots.at("bib_entries", default: ()).len() > 0 {
    if meta.at("reference_export",default:"review-copy") == "review-copy" {
      block(width: 100%, above: 9pt, [*Complete review copy — reference list for checking, not for submission.*])
      heading(numbering: none, outlined: false)[References]
      if slots.at("bibliography",default:none) not in (none,[],[ ]) {
        render-bib(slots.bibliography,size:10pt,leading:3pt,entry-spacing:3pt)
      } else {
        slots.at("bib_manual",default:none)
      }
    } else {
      block(width: 100%, above: 9pt, inset: 5pt, stroke: 0.5pt, [*Reference note (not part of submission text).* The meeting has no separate reference-list field. Include essential citations in the abstract text only where permitted. Select Complete review copy under Export file to view the full list.])
    }
  }

}
