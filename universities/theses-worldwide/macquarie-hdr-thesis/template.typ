#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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
  let degree=m("degree",d:"Doctor of Philosophy")
  let lead=if m("spacing",d:"1.5")=="2" {15.6pt}else{8.7pt}
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:6pt,spacing:10pt)
    v(1fr)
    if has(m("title")) {block(width:100%,text(size:18pt,weight:"bold",m("title")))}
    v(1fr)
    if names.len()>0 {text(size:14pt,names.join(", "));parbreak()}
    if named and has(m("qualifications")) {m("qualifications");parbreak()}
    if has(degree) {[A thesis submitted to Macquarie University for the degree of #degree];parbreak()}
    if has(m("school")) {m("school");parbreak()}
    if has(m("organisation")) {m("organisation");parbreak()}
    [Macquarie University]
    if has(m("submission_date")) {parbreak();m("submission_date")}
    v(1fr)
  })
  fresh()
  set page(numbering:"1",number-align:center+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  front([Summary],s("abstract"))
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    front-title([Statement of Originality])
    if has(m("partner")) {
      [This thesis is being submitted to Macquarie University and #m("partner") in accordance with the Cotutelle agreement#if has(m("agreement_date")) {[ dated #m("agreement_date")]}.]
      parbreak()
      [To the best of my knowledge and belief, the thesis contains no material previously published or written by another person except where due reference is made in the thesis itself.]
      parbreak()
      [Any contribution by other people, including co-authors of papers, has been clearly stated in the Authorship Contribution Statements.]
    } else {
      [This work has not previously been submitted for a degree or diploma in any university. To the best of my knowledge and belief, the thesis contains no material previously published or written by another person except where due reference is made in the thesis itself.]
      parbreak()
      [Any contribution by other people, including co-authors of papers, has been clearly stated in the Authorship Contribution Statements.]
    }
    if has(m("ethics")) {
      parbreak()
      [Ethics approval: #m("ethics").]
    }
    v(1em)
    grid(columns:(auto,1fr,auto,1fr),column-gutter:8pt,align:left+horizon,[Signed:],line(length:100%),[Date:],if has(m("signature_date")) {m("signature_date")}else{line(length:100%)})
    v(.5em)
    names.join(", ")
  }
  if named {
    if m("ai_use",d:"unset")=="none" {
      front([Declaration of generative AI use],[No generative artificial intelligence tools or services were used in conducting the research project or preparing this thesis.])
    } else if has(s("ai-usage")) {
      front([Declaration of generative AI use],s("ai-usage"))
    }
    front([Authorship Contribution Statement],s("contribution"))
    front([Impact of COVID-19 changes on the thesis],s("covid-impact"))
    if has(s("acknowledgements")) or m("rtp",d:"no")=="yes" {
      fresh()
      front-title([Acknowledgements])
      if has(s("acknowledgements")) {s("acknowledgements")}
      if m("rtp",d:"no")=="yes" {
        parbreak()
        [This research was supported by an Australian Government Research Training Program (RTP) Scholarship doi.org/10.82133/C42F-K220.]
      }
    }
  }
  context for (kind,label) in ((image,[List of Figures]),(table,[List of Tables])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set page(numbering:"1")
    counter(heading).update(0)
    set heading(numbering:"1.1")
    set par(spacing: lead + (lead + 12pt) / 2)
    show heading:set block(sticky:true,above: lead + ((lead + 12pt) / 2),below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:lead - 2pt + ((lead + 12pt) / 2))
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
