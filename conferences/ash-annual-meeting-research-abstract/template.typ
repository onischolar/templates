#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let complete=meta.at("document_mode",default:"complete-draft")=="complete-draft"
  let authors = if meta.is_blind { () } else { meta.authors }
  let degrees = if meta.is_blind { () } else { meta.at("author_degrees", default: "").split(";") }
  let orgs = authors.map(a => a.affiliation_list).flatten().filter(u => has(u.name)).dedup(key: u => u.name)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 25mm, numbering: none)
  set text(font: latin-serif, lang: meta.lang_code, size: 11pt, top-edge: 0.85em, bottom-edge: 0.15em)
  set par(leading: 3pt, spacing: 6pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "regular")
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
  show table: t=>if complete{t}else{pdf.artifact(block(width:100%,inset:5pt,stroke:.5pt)[*Not accepted by ASH — this table cannot be submitted in the abstract.* Select Complete draft to review it.])}
  show figure: it => if complete or it.kind not in (image,table){it}else{context {
    let parts = oni-parts(it)
    let cap = if parts != none { parts.title } else if it.caption != none { it.caption.body } else { none }
    block(width: 100%, inset: 5pt, stroke: 0.5pt, [
      *Not accepted by ASH — remove this figure or table before submission.* Select Complete draft to review the original.
      #if has(cap) { parbreak(); cap }
    ])
  }}
  if has(meta.title) {
    block(width: 100%, below: 6pt, text(size: 14pt, weight: "bold", meta.title))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 3pt, {
      authors.enumerate().map(((i, a)) => {
        let degree = degrees.at(i, default: "")
        let marks = a.affiliation_list.filter(u => has(u.name)).map(u => str(orgs.position(z => z.name == u.name) + 1)).join(",")
        [#a.name#if has(degree) [, #degree]#if has(marks) { super(marks) }]
      }).join([, ])
    })
  }
  if orgs.len() > 0 {
    block(width: 100%, below: 8pt, text(size: 10pt, {
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1))#u.name]).join([; ])
    }))
  }
  if has(s("abstract")) {
    s("abstract")
  }
  let sections = (("abstract-background", [Introduction]), ("abstract-methods", [Methods]), ("abstract-results", [Results]), ("abstract-conclusions", [Conclusions]))
  for (key, title) in sections {
    if has(s(key)) {
      heading(numbering: none, outlined: false, title)
      s(key)
    }
  }
  if has(s("body")) {
    s("body")
  }
  for (k,lab) in (("figures",[Figures]),("tables",[Tables]),("appendix",[Appendix]),("supplementary",[Additional material])){
    if has(s(k)){
      if complete{heading(numbering:none,lab);s(k);parbreak()}
      else{block(above:5pt,[#lab is not accepted in the submitted abstract. Select Complete draft to review this content.])}
    }
  }
  if has(s("ai-use")){s("ai-use")}
  if complete and not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[Acknowledgements];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    if complete{
      heading(numbering:none)[References (complete checking copy)]
      if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt)}else{s("bib_manual")}
    }else{block(width:100%,above:9pt,inset:5pt,stroke:.5pt)[Reference note (not part of submission text). Select Complete draft to review the reference list.]}
  }
}
