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
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let serif=m("font_family",d:"serif")=="serif"
  let typ=if serif{latin-serif}else{("Arial",)+latin-sans}
  let large=if serif{24pt}else{15pt}
  let lead=5.5pt
  let numbered=m("chapter_numbering",d:"numbered")=="numbered"
  let document-type=m("document_type",d:"Thesis")
  set document(title:m("title"),author:names)
  set text(font:typ,size:11pt,lang:"en",region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.25in,right:1.25in,top:1in,bottom:1in),numbering:none,footer-descent:10%)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:if serif{.16in}else{0pt})
  let fresh()=pagebreak(weak:true)
  align(center,{
    set par(leading:5.5pt,spacing:5.5pt,first-line-indent:0pt)
    v(.5fr)
    if has(m("title")){block(width:100%,text(size:if serif{20pt}else{17pt},weight:"bold",m("title")))}
    v(.17fr)
    if names.len()>0{[by];parbreak();text(size:if serif{14pt}else{12pt},weight:"bold",names.join(", "))}
    if named and has(s("previous-degrees")){set par(leading:2pt,spacing:2pt);s("previous-degrees")}
    v(.7fr)
    [#document-type Submitted in Partial Fulfillment of the]
    parbreak()
    [Requirements for the Degree of]
    parbreak()
    degree
    if has(m("report_number")){parbreak();[Report No. #m("report_number")]}
    v(.17fr)
    [in the]
    if has(m("school")){parbreak();m("school")}
    if has(m("faculty")){parbreak();m("faculty")}
    v(.7fr)
    if named and names.len()>0{strong([© #names.join(", ")#if has(m("copyright_year")){[ #m("copyright_year")]}]);parbreak()}
    strong([SIMON FRASER UNIVERSITY])
    if has(m("submission_date")){parbreak();strong(m("submission_date"))}
    v(.7fr)
    text(size:9pt,[Copyright in this work is held by the author. Please ensure that any reproduction or re-use is done in accordance with the relevant national copyright legislation.])
    v(.45fr)
  })
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:if serif{42pt}else{lead},{
      set par(first-line-indent:0pt)
      if serif{v(.9in)}
      text(size:large,weight:"bold",it.body)
    })
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);set par(first-line-indent:0pt);body}
  if has(s("body")) or has(s("abstract")) or has(s("committee")){
    front-title([Declaration of Committee])
    let rows=()
    if named and names.len()>0{rows+=([*Name:*],strong(names.join(", ")))}
    rows+=([*Degree:*],strong(degree))
    if has(m("title")){rows+=([*Thesis title:*],strong(m("title")))}
    if named and has(s("committee")){rows+=([*Committee:*],s("committee"))}
    set par(first-line-indent:0pt,leading:2pt,spacing:3pt)
    grid(columns:(35%,1fr),column-gutter:9pt,row-gutter:10pt,align:left+top,..rows)
  }
  if named{front([Ethics Statement],s("ethics"))}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents])
    set par(first-line-indent:0pt,leading:2pt,spacing:lead)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Acronyms],s("abbreviations"))
  front([Glossary],s("glossary"))
  if has(s("abstract")){
    fresh()
    front-title([Abstract])
    set par(first-line-indent:0pt)
    s("abstract")
    let kws=m("keywords")
    if has(kws){parbreak();strong([Keywords:]);[ #kws]}
  }
  if named{front([Dedication],s("dedication"));front([Quotation],s("quotation"));front([Preface],s("preface"));front([Acknowledgements],s("acknowledgements"))}
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:if numbered{"1.1"}else{none})
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading:set block(sticky:true,above:lead,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:if serif{46pt}else{lead},{
        set par(first-line-indent:0pt)
        if serif{v(.9in)}else{v(.25in)}
        if it.numbering=="1.1" and serif{
          text(size:20pt,weight:"bold",[Chapter #counter(heading).display(it.numbering)])
          v(20pt)
          text(size:24pt,weight:"bold",it.body)
        }else if it.numbering=="1.1"{
          text(size:15pt,weight:"bold",[Chapter #counter(heading).display(it.numbering). #it.body])
        }else{text(size:large,weight:"bold",it)}
      })
    }
    show heading.where(level:2):set text(size:14pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:11pt,weight:"bold",style:"italic")
    show heading.where(level:5):set text(size:11pt,weight:"bold")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt,first-line-indent:0pt)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(leading:3pt,justify:false,first-line-indent:0pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){heading(numbering:none,[References]);render-bib(s("bibliography"),size:11pt,leading:0pt,entry-spacing:lead,hanging-indent:.5in)}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())+"."}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
