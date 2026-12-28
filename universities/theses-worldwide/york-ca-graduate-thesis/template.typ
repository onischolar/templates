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
  let doctoral=selected=="Doctor of Philosophy" or (selected=="Other degree" and m("degree_level",d:"doctoral")=="doctoral")
  let sz=int(m("body_size",d:"11"))*1pt
  let lineheight=if m("spacing",d:"1.5")=="2"{sz*2.3}else{sz*1.725}
  let lead=lineheight - sz
  let sans=("Arial",)+latin-sans
  let bodyfont=if m("font_family",d:"sans")=="serif"{latin-serif}else{sans}
  set document(title:m("title"),author:names)
  set text(font:bodyfont,size:sz,lang:"en",region:"CA",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1in,right:1in,top:1in,bottom:1.25in),numbering:none,footer-descent:3pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  align(center,{
    set text(size:14pt,weight:"regular")
    set par(leading:2pt,spacing:2pt)
    v(.4fr)
    if has(m("title")){block(width:100%,upper(m("title")))}
    v(.5fr)
    if names.len()>0{names.join(", ")}
    v(.5fr)
    if doctoral{[A DISSERTATION SUBMITTED TO]}else{[A THESIS SUBMITTED TO]}
    parbreak()
    [THE FACULTY OF GRADUATE STUDIES]
    parbreak()
    [IN PARTIAL FULFILLMENT OF THE REQUIREMENTS]
    parbreak()
    [FOR THE DEGREE OF]
    parbreak()
    upper(degree)
    v(.6fr)
    if has(m("school")){[GRADUATE PROGRAM IN #upper(m("school"))];parbreak()}
    [YORK UNIVERSITY]
    parbreak()
    [TORONTO, ONTARIO]
    v(.4fr)
    if has(m("submission_date")){m("submission_date")}
    v(.4fr)
    if named and names.len()>0{[© #names.join(", ")#if has(m("copyright_year")){[, #m("copyright_year")]}]}
    v(.3fr)
  })
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:sz,weight:"bold",upper(it.body))))
    heading(x)
  }
  let front(x,body)=if has(body){fresh();front-title(x);body}
  front([Abstract],s("abstract"))
  if named{front([Dedication],s("dedication"));front([Acknowledgments],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents])
    set par(leading:2pt,spacing:2pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Illustrations],s("illustrations"))
  if named{front([Preface],s("preface"))}
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    let words=("One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten","Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen","Twenty")
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{"Chapter "+words.at(n.first()-1,default:str(n.first()))+":"}else{numbering("1.1",..n)}
    })
    set par(spacing: lead + lineheight / 2)
    show heading:set block(sticky:true,above: lead + (lineheight / 2),below:lead)
    show heading.where(level:1):it=>{
      fresh()
      block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it))
    }
    show heading.where(level:2):set text(size:sz,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:10pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      heading(numbering:none,[Bibliography])
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())+":"}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
    if has(s("glossary")){heading(numbering:none,[Glossary]);s("glossary")}
    if has(s("index")){heading(numbering:none,[Index]);s("index")}
  }
}
