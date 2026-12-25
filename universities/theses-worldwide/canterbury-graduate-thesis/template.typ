#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let publications=m("thesis_structure",d:"monograph")=="publications"
  let lead=if m("spacing",d:"1.5")=="2"{12pt}else{6pt}
  let body-font=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let appendix-mode=state("uc-appendix-mode",false)
  let fig-num(n)={
    let ch=calc.max(1,counter(heading).get().first())
    if appendix-mode.get(){[#{numbering("A",ch)}.#n]}else{[#ch.#n]}
  }
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #fig-num(counter(figure.where(kind:table)).get().first()) (continued)]))
  })
  show: oni-figures
  set document(title:m("title"),author:names)
  set text(font:body-font,size:12pt,lang:"en",region:"NZ",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  align(center,{
    set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
    v(.7fr)
    if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
    v(.6fr)
    [A thesis submitted in #if m("fulfilment",d:"full")=="partial"{[partial ]}fulfilment of the requirements for the degree of]
    parbreak()
    text(weight:"bold",degree)
    parbreak()
    if has(m("department")){m("department");parbreak()}
    [at the University of Canterbury]
    v(.5fr)
    if names.len()>0{[by];parbreak();names.join(", ")}
    v(.7fr)
    if has(s("cover-logo")){
      show image:set image(alt:"Authorized University of Canterbury mark supplied by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    if has(m("submission_date")){parbreak();[#m("submission_date")]}
    v(.15fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if has(s("abstract")){
    fresh()
    front-title([Abstract])
    s("abstract")
    if has(m("keywords")){parbreak();[*Keywords:* #m("keywords")]}
  }
  if named and not publications{front([Acknowledgements],s("acknowledgements"))}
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
  front([Glossary],s("glossary"))
  if named{
    front([Statement of Original Ownership],s("declaration"))
    if publications{front([Acknowledgements],s("acknowledgements"))}
  }
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set par(spacing: lead + 12pt*0.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead + 12pt,below:lead)
    show heading.where(level:1):it=>{
      fresh()
      if it.numbering!=none{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
      }
      block(width:100%,sticky:true,above:0pt,below:lead,text(weight:"bold",size:14pt,it))
    }
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
    show figure.where(kind:table):set figure(numbering:fig-num)
    show figure.where(kind:image):set figure(numbering:fig-num)
    set figure(gap:6pt)
    show figure:set par(spacing:6pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(leading:3pt,justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set text(size:11pt)
    show table.cell:set par(leading:3pt,spacing:3pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){heading(numbering:none,[References]);render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:lead,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh()
      appendix-mode.update(true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      s("appendix")
    }
  }
}
