#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none {d} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)} else {()}
  let degree=m("degree",d:"Doctor of Philosophy (PhD)")
  let lead=if m("line_spacing",d:"1.5")=="2" {15.6pt} else {8.7pt}
  let gap=lead+4pt
  let flip()=pagebreak(weak:true)
  set document(title:if has(m("title")) {m("title")} else {"Aberystwyth University Thesis"},author:names)
  set page(paper:"a4",margin:25.4mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  align(center,{
    set par(leading:6pt,spacing:14pt)
    v(1fr)
    if has(m("title")) {block(width:100%,text(size:18pt,weight:"bold",m("title")))}
    v(1fr)
    if names.len()>0 {names.join(", ");parbreak()}
    if has(m("department")) {m("department");parbreak()}
    [Aberystwyth University]
    parbreak()
    [A thesis submitted for the degree of #degree]
    if has(m("submission_date")) {parbreak();m("submission_date")}
    v(2fr)
  })
  flip()
  set page(numbering:"i",number-align:right+bottom)
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,sticky:true,above:0pt,below:gap,text(size:14pt,weight:"bold",h.body))
    heading(t)
  }
  let part(t,c)=if has(c){
    flip()
    front-title(t)
    c
  }
  if named and (has(s("body")) or has(s("abstract")) or has(m("originality_statement")) or has(m("investigation_statement")) or has(m("access_statement"))) {
    flip()
    front-title([Mandatory Layout of Declaration/Statements])
    {
      set text(size:10.5pt)
      set par(leading:2pt,spacing:3pt,justify:false)
      let sig-date(active:true)=grid(
        columns:(43mm,1fr),
        stroke:.5pt,
        inset:4pt,
        align:left+top,
        rows:(10mm,7mm),
        [Signature:], [],
        [Date:], if active {m("signed_date")} else {[]},
      )
      let copy-text(k)=if has(m(k)) {m(k)} else {v(7mm)}
      grid(columns:(43mm,1fr),stroke:.5pt,inset:4pt,align:left+top,
        [Word Count of thesis:],m("word_count"),
        grid.cell(colspan:2,strong([DECLARATION])),
        grid.cell(colspan:2,copy-text("originality_statement")),
        [Candidate name:],names.join(", "),
        [Signature:],block(height:8mm,[]),
        [Date:],m("signed_date"),
      )
      v(6pt)
      block(width:100%,sticky:true,below:4pt,strong([STATEMENT 1]))
      copy-text("investigation_statement")
      sig-date()
      if has(m("correction_note")) {m("correction_note");parbreak()}
      v(6pt)
      block(width:100%,sticky:true,below:4pt,strong([STATEMENT 2]))
      copy-text("access_statement")
      sig-date(active:m("access_mode",d:"open")=="open")
      v(6pt)
      block(width:100%,sticky:true,below:4pt,[*NB:* Candidates on whose behalf a bar on access has been approved should use the following alternative Statement 2.])
      copy-text("embargo_statement")
      sig-date(active:m("access_mode",d:"open")=="embargo")
    }
  }
  if has(s("abstract")) {
    flip()
    front-title([Abstract])
    set par(leading:0pt,spacing:4pt)
    s("abstract")
  }
  if named {
    part([Acknowledgements],s("acknowledgements"))
    part([Dedication],s("dedication"))
  }
  context if query(heading.where(outlined:true)).len()>0 {
    flip()
    front-title([Table of Contents],listed:false)
    show outline.entry:e=>block(width:100%,above:if e.level==1 {6pt} else {0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((table,[List of Tables]),(image,[List of Figures])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none) {
      flip()
      front-title(t)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  part([List of Abbreviations],s("abbreviations"))
  part([Additional Material],s("additional_material"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    flip()
    set page(numbering:"1")
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:gap+3pt,below:gap)
    show heading:set text(size:12pt,weight:"bold")
    show heading.where(level:1):h=>{
      flip()
      block(width:100%,sticky:true,above:0pt,below:gap,text(size:16pt,weight:"bold",h))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
    show heading.where(level:6):set text(size:12pt,weight:"regular")
    set figure(gap:8pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:lead,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:2pt)
    show quote.where(block:true):set par(leading:0pt,spacing:3pt)
    if has(s("body")) {s("body")}
    if has(s("bibliography")) {
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:gap,hanging-indent:.5in)
    }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
