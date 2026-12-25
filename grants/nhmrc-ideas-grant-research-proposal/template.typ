#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let title = meta.at("title", default: "")
  let id = meta.at("application_id", default: "")
  let surname = meta.at("cia_surname", default: "")
  let visible = has(title) or ("abstract","body","appendix","bibliography","innovation-creativity","significance","capability").any(k=>has(s(k)))
  set document(title: if has(title) { title } else { "" }, author: ())
  set page(
    paper: "a4",
    margin: 2cm,
    header-ascent: 20%,
    footer-descent: 30%,
    header: if visible {
      {set text(font: ("Times New Roman",) + latin-serif, size: 10pt); set par(leading:1pt,spacing:0pt); align(center,strong([GRANT PROPOSAL – IDEAS GRANTS])); align(right, [
        #if has(id){[Application ID: #id]}
        #if has(id) and has(surname){linebreak()}
        #if has(surname){[CIA Surname: #surname]}
      ])}
    },
    footer: if visible {
      align(right, context text(font: ("Times New Roman",) + latin-serif, size: 10pt, [Page #counter(page).display("1")]))
    },
  )
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: none)
  let narrative(c) = {
    set par(first-line-indent: 1.2em)
    show heading: set par(first-line-indent: 0pt)
    c
  }
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 13.8pt, below: 1.8pt)
  show heading.where(level: 2): set text(style: "italic")
  set figure(gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [Figure], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "1")
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, justify: false)
  set math.equation(numbering: "(1)")
  let started = false
  if has(title) or has(s("body")) or has(s("abstract")) or has(s("appendix")) {
    heading(numbering: none, [A. Research Proposal])
    if has(title){block(width:100%,below:13.8pt,sticky:true,strong(title))}
    if has(s("abstract")){s("abstract");parbreak()}
    if has(s("body")){narrative(s("body"))}
    if has(s("appendix")){narrative(s("appendix"))}
    started=true
  }
  if has(s("bibliography")){
    if started{pagebreak(weak:true)}
    heading(numbering:none,[B. References])
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt)
    started=true
  }
  for (key,label) in (("innovation-creativity",[C. Innovation and Creativity statement]),("significance",[D. Significance statement]),("capability",[E. Capability statement])){
    if has(s(key)){
      if started{pagebreak(weak:true)}
      heading(numbering:none,label)
      narrative(s(key))
      started=true
    }
  }
}
