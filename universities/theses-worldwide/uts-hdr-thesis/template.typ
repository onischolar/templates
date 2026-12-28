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
  if degree in ("Other","Professional Doctorate") and has(m("other_degree")) {degree=m("other_degree")}

  let lead=if m("spacing",d:"2")=="2" {15.6pt}else{8.7pt}
  set document(title:m("title"),author:names)
  set text(font:latin-serif,size:12pt,lang:"en",region:"AU",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  {
    set text(font:("Arial",)+latin-sans,size:12pt)
    set par(leading:4.5pt,spacing:4.5pt,justify:false)
    if m("logo",d:"include")=="include" and has(s("cover-logo")) {
      show image:set image(alt:"University of Technology Sydney logo")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>align(left,it.body)
      align(left,s("cover-logo"))
    }
    v(1fr)
    pad(left:59.5mm,{
      if has(m("title")) {block(width:100%,text(size:18pt,weight:"bold",m("title")))}
      if names.len()>0 {v(9pt);text(weight:"bold",[by #names.join(", ")])}
      if has(degree) {
        v(10pt)
        [Thesis submitted in fulfilment of the requirements for the degree of]
        v(9pt)
        text(weight:"bold",degree)
      }
      if named and has(m("supervisors")) {v(10pt);[under the supervision of #m("supervisors")]}
    })
    v(1.2fr)
    pad(left:59.5mm,{
      [University of Technology Sydney]
      if has(m("faculty")) {parbreak();m("faculty")}
      if has(m("submission_date")) {v(8pt);m("submission_date")}
    })
    v(.5fr)
  }
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(margin:(left:40mm,right:20mm,top:30mm,bottom:20mm),numbering:"i",number-align:right+bottom)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  let front(x,body)=if has(body) {fresh();front-title(x);body}
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))) {
    fresh()
    front-title([CERTIFICATE OF ORIGINAL AUTHORSHIP])
    [I, #names.join(", ") declare that this thesis, is submitted in fulfilment of the requirements for the award of #degree, #if has(m("faculty")) {[in the #m("faculty") ]}at the University of Technology Sydney.]
    parbreak()
    [This thesis is wholly my own work unless otherwise referenced or acknowledged. In addition, I certify that all information sources and literature used are indicated in the thesis.]
    let ai=m("ai_use",d:"unset")
    if ai=="none" {
      parbreak()
      [I did not make substantive use of any generative artificial intelligence tools in the research, analysis, or writing of this thesis, beyond those unavoidably embedded in common software. I take full responsibility for the intellectual contribution, originality, accuracy and integrity of the work. All ideas, interpretations, and written expression are my own.]
    } else if ai in ("assistive","generative","analytical") or ai=="mixed" {
      let capacity=if ai=="mixed" and has(m("ai_capacity")) {m("ai_capacity")}else{ai}
      parbreak()
      [Generative artificial intelligence tools were used in this thesis in an #capacity capacity. I take full responsibility for the intellectual contribution, originality, accuracy and integrity of the work. I have listed the tools used and described how the outputs were generated and incorporated. All usage was conducted in accordance with UTS guidelines.]
      if has(s("ai-usage")) {
        parbreak()
        show table.cell:set text(size:11pt)
        show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
        set table(align:left+top)
        s("ai-usage")
      }
    }
    parbreak()
    if has(m("partner")) {
      [I certify that the work in this thesis has not previously been submitted for a degree nor has it been submitted as part of the requirements for a degree at any other academic institution except as fully acknowledged within the text. This thesis is the result of a Collaborative Doctoral Research Degree program with #m("partner").]
    } else {
      [This document has not been submitted for qualifications at any other academic institution.]
    }
    if has(m("icip")) {
      parbreak()
      [This thesis includes Indigenous Cultural and Intellectual Property (ICIP) belonging to #m("icip"), custodians or traditional owners. Where I have used ICIP, I have followed the relevant protocols and consulted with appropriate Indigenous people/communities about its inclusion in my thesis. ICIP rights are Indigenous heritage and will always remain with these groups. To use, adapt or reference the ICIP contained in this work, you will need to consult with the relevant Indigenous groups and follow cultural protocols.]
    }
    parbreak()
    [This research is supported by the Australian Government Research Training Program (RTP) doi.org/10.82133/C42F-K220.]
    v(1em)
    grid(columns:(auto,1fr),column-gutter:10pt,row-gutter:12pt,align:left+horizon,[Signature:],line(length:100%),[Date:],if has(m("signature_date")) {m("signature_date")}else{line(length:100%)})
  }
  if named {front([Acknowledgment],s("acknowledgements"))}
  if has(s("body")) or has(s("abstract")) {
    front([Statement of Thesis Format],m("thesis_format",d:"Conventional thesis"))
  }
  front([List of Publications],s("publications"))
  front([Statement of Contribution of Authors],s("contribution"))
  front([Preface],s("preface"))
  context if query(heading.where(outlined:true)).len()>0 {
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[List of Figures]),(table,[List of Tables])) {
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption != none) {
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([Abstract],s("abstract"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    fresh()
    set page(numbering:"1")
    counter(page).update(1)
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
    let emit-bib()={
      if has(s("bibliography")) {
        heading(numbering:none,[Bibliography])
        render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
      }
    }
    let emit-app()={
      if has(s("appendix")) {
        counter(heading).update(0)
        set heading(numbering:(..ns)=>if ns.pos().len()==1 {"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
        show heading.where(level:1):set heading(supplement:[Appendix])
        s("appendix")
      }
    }
    emit-app()
    emit-bib()
  }

  if (m("ai_use",d:"unset") in ("unset","none") or names.len()==0 or not (has(s("body")) or has(s("abstract")))) and not meta.is_blind and ("ai-usage",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text("The AI-usage details are not included in this certificate. Select the appropriate AI-use option and provide the author and thesis text."))
  }
}
