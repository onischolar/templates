#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let cover=m("cover_type",d:"standard")
  let degree=if cover=="german"{[Master of Arts]}else if cover=="art"{[Master of Fine Arts]}else if m("degree",d:"Doctor of Philosophy")=="Other Degree" and has(m("degree_title")){m("degree_title")}else{m("degree",d:"Doctor of Philosophy")}
  let doctoral=cover=="standard" and str(degree).contains("Doctor")
  let discipline=if cover=="german"{[Intercultural German Studies]}else if cover=="art"{[Studio Art]}else{m("school")}
  let cos=m("authorship",d:"sole")=="coauthor"
  let sz=int(m("body_size",d:"12"))*1pt
  let lineheight=if m("spacing",d:"1.5")=="2"{sz*2}else{sz*1.5}
  let lead=lineheight - sz
  let sans=("Calibri",)+latin-sans
  let bodyfont=if m("font_family",d:"serif")=="sans"{sans}else{latin-serif}
  set document(title:m("title"),author:names)
  set text(font:bodyfont,size:sz,lang:"en",region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(font:sans,size:11pt,weight:"regular")
    set par(leading:11.5pt,spacing:11.5pt)
    v(.15fr)
    if has(m("title")){block(width:100%,m("title"))}
    if cover=="german" and has(m("german_title")){parbreak();text(lang:"de",m("german_title"))}
    if cover=="art" and has(m("exhibition_type")){parbreak();m("exhibition_type")}
    if names.len()>0{
      v(6pt)
      [by]
      v(6pt)
      names.join(", ")
    }
    v(.8fr)
    if cover=="art"{[A thesis exhibition]}else{[A thesis]}
    parbreak()
    if cover=="standard"{[presented to the University Of Waterloo]}else{[presented to the University of Waterloo]}
    if cover=="german"{parbreak();[and the Universitaet Mannheim]}
    parbreak()
    [in fulfilment of the]
    parbreak()
    [thesis requirement for the degree of]
    parbreak()
    degree
    if has(discipline){parbreak();[in];parbreak();discipline}
    v(1.6fr)
    if cover=="art" and has(m("gallery")){m("gallery");parbreak()}
    let location=if cover=="german"{[Waterloo, Ontario, Canada / Mannheim, Germany]}else{[Waterloo, Ontario, Canada]}
    location + if has(m("submission_date")){[, #m("submission_date")]}else{[]}
    if named and names.len()>0{
      v(6pt)
      [© #names.join(", ") #m("submission_date")]
    }
    v(.05fr)
  })
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it.body))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if named and names.len()>0 and (has(s("body")) or has(s("abstract"))){
    if doctoral{
      fresh()
      front-title([Examining Committee Membership])
      [The following served on the Examining Committee for this thesis. The decision of the Examining Committee is by majority vote.]
      let members=(("external",[External Examiner]),("supervisor",[Supervisor(s)]),("internal",[Internal Member]),("internal_external",[Internal-external Member]),("other_members",[Other Member(s)]))
      let cells=()
      for (k,label) in members{if has(m(k)){cells.push(label);cells.push(m(k))}}
      if cells.len()>0{v(12pt);grid(columns:(1fr,1fr),align:left+top,column-gutter:12mm,row-gutter:1em,..cells)}
    }
    fresh()
    front-title([Author's Declaration])
    if cos{[This thesis consists of material all of which I authored or co-authored: see Statement of Contributions included in the thesis. This is a true copy of the thesis, including any required final revisions, as accepted by my examiners.]}
    else{[I hereby declare that I am the sole author of this thesis. This is a true copy of the thesis, including any required final revisions, as accepted by my examiners.]}
    parbreak()
    [I understand that my thesis may be made electronically available to the public.]
    front([Statement of Contributions],s("contributions"))
  }
  front([Abstract],s("abstract"))
  if named{
    front([Acknowledgements],s("acknowledgements"))
    front([Land acknowledgement],s("land-acknowledgement"))
    front([Dedication],s("dedication"))
  }
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[List of Figures]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Illustrations],s("illustrations"))
  front([List of Abbreviations],s("abbreviations"))
  front([List of Symbols],s("symbols"))
  if named{front([Statement of Positionality],s("positionality"))}
  if has(s("opening")){fresh();s("opening")}
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:"1.1")
    set par(spacing: lead + lineheight / 2)
    show heading:set block(sticky:true,above: lead + (lineheight / 2),below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:16pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:2):set block(above:calc.max(0pt,lineheight - 14pt) + (lineheight / 2))
    show heading.where(level:3):set text(size:sz,weight:"bold")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("copyright-permission")){heading(numbering:none,[Letters of Copyright Permission]);s("copyright-permission")}
    if has(s("bibliography")){
      heading(numbering:none,m("reference_title",d:"References"))
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    if has(s("glossary")){heading(numbering:none,[Glossary]);s("glossary")}
    if has(s("index")){heading(numbering:none,[Index]);s("index")}
  }
}
