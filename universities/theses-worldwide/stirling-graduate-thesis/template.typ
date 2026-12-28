#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"") = {
    let x = meta.at(k, default:d)
    if x == none { d } else { x }
  }
  let s(k) = slots.at(k, default:none)
  let has(x) = x not in (none, [], [ ], "", ())
  let names = if m("is_blind",d:false) { () } else {
    m("authors",d:()).map(a => a.at("name",default:"")).filter(has)
  }
  let degree = m("degree",d:"Doctor of Philosophy")
  if degree == "Other" { degree = m("other_degree") }
  let sz = if m("body_size",d:"12") == "11" { 11pt } else { 12pt }
  let font = if m("font_family",d:"serif") == "sans" { ("Arial",) + latin-sans } else { latin-serif }
  let lead = sz*.725
  let gap = lead + 4pt
  let flip() = pagebreak(weak:true)
  set document(title:if has(m("title")) { m("title") } else { "University of Stirling Thesis" },author:names)
  set page(paper:"a4",margin:(inside:35mm,outside:20mm,top:20mm,bottom:20mm),numbering:"1",number-align:center+bottom)
  set text(font:font,size:sz,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  align(center,{
    set par(leading:lead,spacing:12pt)
    v(1fr)
    if has(m("title")) { block(width:100%, text(size:sz+4pt,weight:"bold",m("title"))) }
    v(1fr)
    if names.len() > 0 { names.join(", "); parbreak() }
    v(1fr)
    [A thesis submitted for the degree of #degree]
    parbreak()
    [University of Stirling]
    parbreak()
    if has(m("faculty")) { m("faculty"); parbreak() }
    if has(m("submission_date")) { m("submission_date") }
    v(2fr)
  })
  let front-title(t,listed:true) = {
    set heading(numbering:none,outlined:listed)
    show heading: it => block(width:100%,sticky:true,above:0pt,below:gap,text(size:sz+3pt,weight:"bold",it.body))
    heading(t)
  }
  let part(t,c) = if has(c) {
    flip()
    front-title(t)
    c
  }
  part([Abstract],s("abstract"))
  if not m("is_blind",d:false) {
    let declarations = (([Ethical Approval],s("ethical_approval")),([Declaration of Generative AI Use],s("ai_declaration")),([Consent to Plagiarism Detection],s("similarity_consent")),([Statement of Contribution],s("contribution")),([Declaration],s("declaration"))).filter(item=>has(item.at(1)))
    if declarations.len()>0 {
      flip()
      for (i,(t,c)) in declarations.enumerate() {
        if i>0 { v(gap) }
        front-title(t)
        c
      }
    }
    part([Acknowledgements],s("acknowledgements"))
  }
  context if query(heading.where(outlined:true)).len() > 0 {
    flip()
    front-title([Table of Contents],listed:false)
    show outline.entry: e => block(width:100%,above:if e.level==1 { 6pt } else { 0pt },below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((table,[List of Tables]),(image,[List of Figures])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      flip()
      front-title(t)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  part([List of Abbreviations],s("abbreviations"))
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    flip()
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading: set block(sticky:true,above:gap+3pt,below:gap)
    show heading.where(level:1): it => {
      flip()
      block(width:100%,sticky:true,above:0pt,below:gap,text(size:sz+4pt,weight:"bold",it))
    }
    show heading.where(level:2): set text(size:sz+2pt,weight:"bold")
    show heading.where(level:3): set text(size:sz,weight:"bold")
    show heading.where(level:4): set text(size:sz,weight:"bold",style:"italic")
    set figure(gap:8pt)
    show figure.caption: set text(size:sz)
    show figure.caption: set par(leading:lead,justify:false)
    show figure.where(kind:table): set figure.caption(position:top)
    show figure.where(kind:image): set figure.caption(position:bottom)
    show table.cell: set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry: set text(size:11pt)
    show footnote.entry: set par(leading:0pt,spacing:2pt)
    show quote.where(block:true): set par(leading:0pt,spacing:3pt)
    if has(s("body")) { s("body") }
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:gap,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1): set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
