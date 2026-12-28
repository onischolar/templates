#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let campus=m("campus",d:"not-specified")
  let campus-label=if campus=="Other campus"{m("campus_name")}else if campus=="not-specified"{""}else{campus}
  let sz=int(m("body_size",d:"12"))*1pt
  let lead=if m("spacing",d:"2")=="1.5"{sz*.725}else{sz*1.3}
  let body-font=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  set document(title:m("title"),author:names)
  set text(font:body-font,size:sz,lang:"en",region:"NZ",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:25mm,bottom:25mm),numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(weight:"bold",size:14pt,it.body)))
    heading(x)
  }
  align(center,{
    set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
    if has(m("title")){m("title")}
    v(.45fr)
    [A #m("work_type",d:"thesis") presented in partial fulfilment of the requirements for the degree of]
    v(1fr)
    degree
    if has(m("subject")){parbreak();[in];parbreak();m("subject")}
    v(.65fr)
    [at Massey University#if has(campus-label){[, #campus-label]},]
    parbreak()
    [New Zealand.]
    v(1.3fr)
    if names.len()>0{names.join(", ")}
    if has(m("completion_year")){v(16pt);[#m("completion_year")]}
  })
  if named and has(s("copyright")){
    fresh()
    align(center,{v(1fr);s("copyright");v(1fr)})
  }
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(if named and has(s("copyright")){3}else{2})}
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if has(s("abstract")){
    fresh()
    front-title([Abstract])
    s("abstract")
    if has(m("keywords")){parbreak();[*Keywords:* #m("keywords")]}
  }
  if named{front([Preface],s("preface"));front([Acknowledgements],s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[List of Figures]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    fresh()
    counter(heading).update(0)
    set par(spacing:lead + (sz+lead)/2)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + (sz+lead),below:lead)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:lead,text(size:14pt,weight:"bold",it))
    show heading.where(level:2):set text(size:sz,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold",style:"italic")
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:sz)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:sz)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:sz - 1pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh();counter(footnote).update(0)};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,[Bibliography]);render-bib(s("bibliography"),size:sz,leading:0pt,entry-spacing:lead,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      flow(s("appendix"))
    }
  }
}
