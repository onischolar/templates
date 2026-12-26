#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "en" { "abstract-en" } else { none }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  show: oni-academic-defaults
  show: oni-figures
  let m(k, d: "") = {
    let x = meta.at(k, default: d)
    if x == none { d } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none,"",[],[ ],())
  let named = not m("is_blind",d:false)
  let names = if named { m("authors",d:()).map(a=>a.at("name",default:"")).filter(has) } else { () }
  let degree = m("degree",d:"Doctor of Philosophy")
  if degree == "Other" { degree = m("other_degree") }
  let lead = if m("spacing",d:"1.5") == "2" { 12pt } else { 6pt }
  let roman = m("front_numbering",d:"roman") == "roman"
  set document(title:m("title"),author:names)
  set text(font:latin-sans,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:40mm,right:25mm,top:20mm,bottom:40mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh() = pagebreak(weak:true)
  align(center,{
    set par(leading:6pt,spacing:6pt)
    v(1fr)
    if has(m("title")) { block(width:100%,text(size:20pt,weight:"bold",m("title"))) }
    v(.7fr)
    if names.len()>0 { text(weight:"bold",names.join(", ")); parbreak() }
    if has(m("department")) { m("department"); parbreak() }
    if has(m("faculty")) { m("faculty"); parbreak() }
    [University of Strathclyde]
    v(.6fr)
    [A thesis submitted in partial fulfilment of the requirements for the degree of]
    parbreak()
    if has(degree) { degree }
    v(.5fr)
    if has(m("submission_date")) { m("submission_date") }
    v(1fr)
  })
  fresh()
  set page(numbering:if roman {"i"}else{"1"},number-align:right+bottom)
  let front-title(x,listed:true) = {
    set heading(numbering:none,outlined:listed)
    show heading: it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body) = if has(body) {
    fresh()
    front-title(x)
    body
  }
  if named and names.len()>0 and (has(s("body")) or has(s("abstract")) or has(m("declaration_date"))) {
    fresh()
    front-title([Declaration of Authenticity and Author's Rights])
    if m("declaration_type") == "previous" {
      [This thesis is the result of the author's original research. It has been composed by the author and contains material that has been previously submitted for examination leading to the award of a degree#if has(m("previous_institution")) { [ at #m("previous_institution")] }#if has(m("previous_year")) { [ in #m("previous_year")] }.]
    } else {
      [This thesis is the result of the author's original research. It has been composed by the author and has not been previously submitted for examination which has led to the award of a degree.]
    }
    parbreak()
    [The copyright of this thesis belongs to the author under the terms of the United Kingdom Copyright Acts as qualified by University of Strathclyde Regulation 3.50. Due acknowledgement must always be made of the use of any material contained in, or derived from, this thesis.]
    v(2em)
    [Signed: #h(55mm)]
    parbreak()
    [Date: #m("declaration_date")]
  }
  if named {
    front([Dedication],s("dedication"))
    front([Acknowledgements],s("acknowledgements"))
    front([Statement of Contribution],s("contribution"))
  }
  front([Abstract],s("abstract"))
  front([Abstract in English],s("abstract-en"))
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,title) in ((table,[List of Tables]),(image,[List of Figures])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      fresh()
      front-title(title)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set page(numbering:"1")
    if roman { counter(page).update(1) }
    counter(heading).update(0)
    set par(spacing:lead + 12pt*0.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + 12pt,below:lead)
    show heading.where(level:1): it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:lead - 2pt + 12pt)
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:11pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
