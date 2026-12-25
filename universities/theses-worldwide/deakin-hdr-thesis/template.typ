#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none {d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=if m("degree",d:"Doctor of Philosophy")=="Doctor of Philosophy" or not has(m("degree_title")) {m("degree",d:"Doctor of Philosophy")}else{m("degree_title")}
  let lead=if m("spacing",d:"1.5")=="2"{12pt}else{6pt}
  let fontfamily=if m("font_family",d:"sans")=="serif"{latin-serif}else{latin-sans}
  set document(title:m("title"),author:names)
  set text(font:fontfamily,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(font:latin-sans,size:12pt)
    set par(leading:2pt,spacing:2pt)
    v(1.35fr)
    if has(m("title")){block(width:100%,text(size:14pt,weight:"bold",m("title")))}
    v(.95fr)
    if names.len()>0 {
      [by]
      v(.4fr)
      names.join(", ")
      if has(m("qualifications")){parbreak();m("qualifications")}
    }
    v(1.2fr)
    [Submitted in fulfilment of the requirements for the degree of]
    v(15pt)
    degree
    v(1.65fr)
    [Deakin University]
    if has(m("submission_date")){v(15pt);m("submission_date")}
    v(.55fr)
  })
  fresh()
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:16pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body,listed:true)=if has(body){fresh();front-title(x,listed:listed);body}
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) and m("declaration_mode",d:"preview")=="preview" {
    fresh()
    set text(font:latin-sans,size:11pt)
    set par(leading:4pt,spacing:4pt)
    align(center,block(width:100%,text(size:15pt,weight:"bold",[DEAKIN UNIVERSITY \
    CANDIDATE DECLARATION])))
    v(28pt)
    [I certify the following about the thesis entitled]
    parbreak()
    if has(m("title")){m("title")}else{line(length:100%,stroke:.5pt)}
    v(12pt)
    [submitted for the degree of #degree]
    v(16pt)
    grid(columns:(25pt,1fr),row-gutter:12pt,align:(left+top,left+top),
      [a.],[I am the creator of all or part of the whole work(s) (including content and layout) and that where reference is made to the work of others, due acknowledgment is given.],
      [b.],[The work(s) are not in any way a violation or infringement of any copyright, trademark, patent, or other rights whatsoever of any person.],
      [c.],[That if the work(s) have been commissioned, sponsored or supported by any organisation, I have fulfilled all of the obligations required by such contract or agreement.],
      [d.],[That any material in the thesis which has been accepted for a degree or diploma by any university or institution is identified in the text.],
      [e.],[All research integrity requirements have been complied with.])
    v(20pt)
    emph(['I certify that I am the student named below and that the information provided in the form is correct'])
    v(14pt)
    [*Full Name:* #names.join(", ")]
    v(12pt)
    [*Signed:* #line(length:70mm,stroke:.5pt)]
    v(12pt)
    [*Date:* #if has(m("signature_date")){m("signature_date")}else{line(length:65mm,stroke:.5pt)}]
    v(1fr)
    text(size:8pt,[Unsigned layout preview — insert the current official signed Deakin candidate declaration for submission.])
  }
  if named and (m("rtp",d:"no")=="yes" or has(s("funding"))) {
    fresh()
    align(center,{
      if m("rtp",d:"no")=="yes" {[This research was supported by an Australian Government Research Training Program (RTP) Scholarship.]}
      if has(s("funding")){parbreak();s("funding")}
    })
  }
  if named {front([Acknowledgements],s("acknowledgements"),listed:false);front([List of Publications],s("publications"),listed:false)}
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("abstract")) or has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    counter(page).update(1)
    front([Abstract],s("abstract"))
    front([COVID-19 Impact Statement],s("covid-impact"))
  }
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[List of Figures]),(table,[List of Tables])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none) {
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing: lead + 12pt*0.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + 12pt,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:lead - 2pt + 12pt)
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:12pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")) {s("body")}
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
