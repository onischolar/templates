#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let chinese = meta.is_cjk
  let primary(z, e) = if chinese { z } else { e }
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let p = g("programme")
  let degree = g("degree")
  let date = g("submission_date")
  let show-names = names.len() > 0
  let english = slots.at("abstract-en", default: if not chinese { slots.at("abstract", default: none) })
  let zh = slots.at("abstract-zh", default: if chinese { slots.at("abstract", default: none) })
  set document(title: meta.title, author: names)
  let print = meta.at("print_binding", default: false)
  set page(paper: "a4", binding: left, numbering: none, number-align: center + bottom,
    margin: if print { (inside: 1.5in, outside: 1in, y: 1in) } else { (x: 1.25in, y: 1in) })
  set text(font: primary(zh-serif, latin-serif + zh-serif), lang: meta.lang_code,
    size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  let lead = if meta.at("double_spacing", default: false) { 12pt } else { 6pt }
  set par(leading: lead, spacing: lead)
  show quote.where(block: true): set par(leading: 0pt)
  show figure.caption: set par(leading: 0pt)
  show footnote.entry: set par(leading: 0pt)
  let sect(label, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed)[#label]
    body
  }
  align(center, [
    #v(0.65fr)
    #block(meta.title)
    #v(0.85fr)
    #if show-names { block(names.join(primary("、", ", "))) }
    #v(0.8fr)
    #if chinese [
      #if p != "" { block(p); v(14pt) }
      #if degree != "" [#degree#text[論文]]
    ] else [
      A Thesis Submitted in Partial Fulfilment \
      of the Requirements for the Degree
      #if degree != "" [ of \ #degree]
      #if p != "" [\ in \ #p]
    ]
    #v(0.7fr)
    #primary([香港中文大學], [The Chinese University of Hong Kong])
    #if date != "" { linebreak(); date }
    #v(1fr)
  ])
  pagebreak(weak: true)
  set page(numbering: "i")
  counter(page).update(1)
  let abstract(english, body) = {
    set text(font: if english { latin-serif + zh-serif } else { zh-serif }, lang: if english {"en"} else {"zh"})
    if english [
      Abstract of thesis entitled: \
      #meta.title
      #if show-names { v(lead); [Submitted by #names.join(", ")] }
      #if degree != "" { v(lead); [for the degree of #degree] }
      #v(lead)
      at The Chinese University of Hong Kong#if date != "" [ in #date]
    ] else [
      論文摘要：\ #meta.title
      #if show-names { v(lead); [作者：#names.join("、")] }
      #if degree != "" { v(lead); [申請學位：#degree] }
      #v(lead)
      香港中文大學#if date != "" [　#date]
    ]
    v(lead)
    body
  }
  if chinese {
    if zh != none { abstract(false, zh); pagebreak(weak: true) }
    if english != none { abstract(true, english); pagebreak(weak: true) }
  } else {
    if english != none { abstract(true, english); pagebreak(weak: true) }
    if zh != none { abstract(false, zh); pagebreak(weak: true) }
  }
  if not meta.is_blind and "acknowledgements" in slots {
    sect(primary("致謝", "Acknowledgements"), slots.acknowledgements)
  }
  pagebreak(weak: true)
  outline(title: primary([目錄], [Table of Contents]))
  if meta.at("list_tables", default: false) {
    pagebreak(weak: true)
    outline(title: primary([表格目錄], [List of Tables]), target: figure.where(kind: table))
  }
  if meta.at("list_figures", default: false) {
    pagebreak(weak: true)
    outline(title: primary([插圖目錄], [List of Figures]), target: figure.where(kind: image))
  }
  if "symbols" in slots { sect(primary("符號表", "List of Symbols"), slots.symbols) }
  if "abbreviations" in slots { sect(primary("縮略語表", "List of Abbreviations"), slots.abbreviations) }
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  {
    set par(spacing:lead + (lead + 12pt) / 2)
    slots.body
  }
  if "appendix" in slots { sect(primary("附錄", "Appendices"), slots.appendix) }
  if slots.at("bibliography",default:none) not in (none,[]) and "bibliography" in slots { sect(primary("參考文獻", "Bibliography"), {
    set par(leading: 0pt)
    render-bib(slots.bibliography)
  }) }
}
