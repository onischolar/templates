#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let slot(k) = slots.at(k, default: [])
  let has(k) = slot(k) != [] and slot(k) != none
  let val(k) = meta.at(k, default: "")
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: center + bottom)
  set text(font: latin-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set heading(numbering: none)
  show ref:it=>{
    let el=it.element
    if it.form=="normal" and el!=none and el.func()==heading and (el.numbering==none){link(it.target,el.body)}else{it}
  }
  show heading.where(level:1).or(heading.where(level:2)): set block(sticky: true, above: 21.6pt, below: 15.6pt)
  show heading.where(level:1).or(heading.where(level:2)): set par(first-line-indent:0pt)
  show heading.where(level: 1): it => align(center, text(size: 12pt, weight: "bold", it))
  show heading.where(level: 2): it => align(left, text(size: 12pt, style: "italic", weight: "regular", it))
  show heading.where(level: 3): it => text(size: 12pt, style: "italic", weight: "regular", it.body) + if it.body.func() == text and it.body.text.ends-with(".") {[ ]} else {[. ]}
  show figure.where(kind: table): set figure(numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): it => {
    set par(leading: 1.8pt, spacing: 1.8pt)
    show figure.caption: set block(sticky: true)
    it
  }
  show figure.where(kind: image): set figure(numbering: "1.", supplement: [Fig.])
  show figure.where(kind: image): set figure.caption(separator: [~])
  show figure.where(kind: image): set block(above: 12pt, below: 12pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  let enunit(u) = if u.at("name_en",default:"") in (none,"") {u.name} else {u.name_en}
  let units = authors.map(a => a.affiliation_list.map(enunit)).flatten().filter(x=>x!="").dedup()
  if val("document_type") == "supplement" {
    {
      show heading: set block(width:100%,sticky:true,above:0pt,below:12pt)
      show heading: it=>align(center,text(size:14pt,weight:"bold",it.body))
      heading(level:1,numbering:none,outlined:false)[Appendix #meta.at("appendix_number", default: 1)]
    }
    align(center, block(below: 12pt, text(size: 12pt, weight: "bold", meta.title)))
    if authors.len() > 0 { align(center, authors.map(a => a.name).join(", ")) }
    show figure.where(kind: table): set figure(numbering: n => "A" + str(n), supplement: [Appendix Table])
    show figure.where(kind: image): set figure(numbering: n => "A" + str(n), supplement: [Figure])
    if has("appendix") { oni-run-in-headings(slot("appendix"), levels: (3,)) }
    else { oni-run-in-headings(slot("body"), levels: (3,)) }
    if has("bibliography") { heading(level: 1)[References]; render-bib(slot("bibliography"), hanging-indent: 1em) }
    return
  }
  align(center, text(size: 16pt, weight: "bold", meta.title))
  let address-owner=val("present_address_author")
  let address-linked=val("present_address")!="" and address-owner!="" and authors.filter(a=>a.name==address-owner).len()==1
  if authors.len() > 0 {
    set footnote(numbering: n => "*")
    align(center, authors.map(a => [
      #a.name#super(a.affiliation_list.map(enunit).filter(x=>x!="").dedup().map(nm => str(units.position(x => x == nm) + 1)).join(","))
      #if address-linked and a.name==address-owner{footnote([#val("present_address")])}
    ]).join([, ]))
    for (i, unit) in units.enumerate() { align(center, [#super(str(i + 1))#unit]) }
    if val("correspondence") != "" { align(center, [Corresponding author: #val("correspondence")]) }
  }
  else if not blind and val("correspondence") != "" {
    align(center, [Corresponding author: #val("correspondence")])
  }
  if not blind and not address-linked and val("present_address")!="" { align(center,[Present address: #if address-owner!=""{[#address-owner — ]}#val("present_address")]) }
  pagebreak(weak: true)
  if has("abstract") { heading(level: 1)[Abstract]; slot("abstract") }
  if meta.keywords_list.len() > 0 { parbreak(); [*Keywords:* #meta.keywords_list.join("; ")]; parbreak() }
  {
    set par(spacing:21.6pt,first-line-indent:0pt)
    show figure.where(kind:image):set par(first-line-indent:0pt,spacing:15.6pt)
    show footnote.entry:set par(first-line-indent:0pt,spacing:15.6pt)
    oni-run-in-headings(slot("body"),levels:(3,))
  }
  if not blind and has("acknowledgements") { heading(level: 1)[Acknowledgments]; slot("acknowledgements") }
  if has("bibliography") { heading(level: 1)[References]; render-bib(slot("bibliography"), hanging-indent: 1em) }
  if has("figure_captions") { pagebreak(weak: true); heading(level: 1)[Figure Captions]; slot("figure_captions") }
  if has("tables") { pagebreak(weak: true); heading(level: 1)[Tables]; slot("tables") }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_type",default:"article")=="article" {
    if omitted-slot("appendix") {omission-notice("Appendix material is not included in this main export. Select Separate supplement (appendix) to view or export it.")}
  }
}
