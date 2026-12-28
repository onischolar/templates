#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let appendix-mode=state("otago-appendix-mode",false)
  let fig-num(n)={
    let ch=calc.max(1,counter(heading).get().first())
    if appendix-mode.get(){[#{numbering("A",ch)}.#n]}else{[#ch.#n]}
  }
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(center,[Table #fig-num(counter(figure.where(kind:table)).get().first()) (continued)]))
  })
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let lead=8.7pt
  let body-font=(m("body_font",d:"Times New Roman"),)+latin-serif
  let heading-font=(m("heading_font",d:"Arial"),)+latin-sans
  set document(title:m("title"),author:names)
  set text(font:body-font,size:12pt,lang:"en",region:"NZ",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:30mm,numbering:none)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:10mm)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:36pt,align(center,text(font:heading-font,size:20pt,weight:"bold",upper(it.body))))
    heading(x)
  }
  align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    v(.45fr)
    if has(m("title")){text(font:heading-font,size:24pt,weight:"bold",smallcaps(m("title")))}
    v(.3fr)
    if names.len()>0{text(size:16pt,names.join(", "))}
    v(.7fr)
    [Submitted in #if m("fulfilment",d:"full")=="partial"{[partial ]}fulfilment of the requirements for the degree of]
    parbreak()
    degree
    v(.3fr)
    if has(m("department")){m("department");parbreak()}
    [University of Otago]
    if has(m("submission_date")){parbreak();[#m("submission_date")]}
    v(.2fr)
    if has(s("cover-logo")){
      show image:set image(alt:"Authorized University of Otago mark supplied by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(.25fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:"i",number-align:center+bottom)
  if has(s("abstract")) or has(s("body")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if has(s("abstract")){
    fresh()
    front-title([Abstract])
    s("abstract")
    if has(m("keywords")){parbreak();[*Keywords:* #m("keywords")]}
  }
  if named{
    front([Preface],s("preface"))
    front([Acknowledgements],s("acknowledgements"))
    front([Dedication],s("dedication"))
    front([Publications],s("publications"))
  }
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents])
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,label) in ((image,[List of Figures]),(table,[List of Tables])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      fresh()
      front-title(label)
      set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  fresh()
  set page(numbering:"1")
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{"Chapter "+str(ns.pos().first())+":"}else{numbering("1.1",..ns.pos())})
    let sections-numbered=m("section_numbering",d:"numbered")=="numbered"
    show heading.where(level:2):set heading(numbering:if sections-numbered{"1.1"}else{none})
    show heading.where(level:3):set heading(numbering:if sections-numbered{"1.1"}else{none})
    show heading.where(level:4):set heading(numbering:if sections-numbered{"1.1"}else{none})
    show heading.where(level:5):set heading(numbering:if sections-numbered{"1.1"}else{none})
    show heading:set block(sticky:true,above:lead,below:lead)
    show heading:set text(font:heading-font,weight:"bold",size:12pt)
    show heading.where(level:1):it=>{
      fresh()
      if it.numbering!=none{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
      }
      block(width:100%,sticky:true,above:0pt,below:36pt,align(center,text(size:if sections-numbered{20pt}else{22pt},it)))
    }
    show heading.where(level:2):set text(weight:"bold")
    show heading.where(level:3):set text(weight:"bold")
    set figure(gap:6pt)
    show figure.caption:set par(leading:6pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show figure.caption:it=>block(width:100%,align(center,it))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set figure(numbering:fig-num)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:image):set figure(numbering:fig-num)
    show figure.where(kind:table):set figure(supplement:[Table])
    show figure.where(kind:image):set figure(supplement:[Figure])
    show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
    show quote.where(block:true):set par(leading:0pt,spacing:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      fresh()
      heading(numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:lead,hanging-indent:.5in)
    }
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
