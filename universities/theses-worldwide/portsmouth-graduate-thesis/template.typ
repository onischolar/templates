#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let degree=m("degree",d:"phd")
  let award=if degree=="mphil"{"Master of Philosophy"}else if degree=="md"{"Doctor of Medicine"}else if degree=="professional"{m("degree_title",d:"Professional Doctorate")}else{"Doctor of Philosophy"}
  let style=m("thesis_type",d:"monograph")
  let font=if m("font_family",d:"arial")=="calibri"{("Calibri",)+latin-sans}else{("Arial",)+latin-sans}
  let lead=if m("spacing",d:"1.5")=="2"{15.6pt}else{8.7pt}
  let jump()=pagebreak(weak:true)
  show:oni-academic-defaults.with(repeat-caption:true,continued:(p,last)=>if p>0{block(width:100%,inset:(bottom:4pt),align(left,[(continued)]))})
  show:oni-figures
  set document(title:m("title"),author:names)
  set text(font:font,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:false)
  let front(title,content,listed:true)={
    jump()
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,above:0pt,below:lead,sticky:true,text(size:14pt,weight:"bold",it.body))
    heading(title)
    content
  }
  align(center,{
    v(1fr)
    if has(m("title")){text(size:18pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:16pt,m("subtitle"))}
    v(36pt)
    if names.len()>0{names.join(", ")}
    v(40pt)
    block(width:90%,[The thesis is submitted in partial fulfilment of the requirements for the award of the degree of #award of the University of Portsmouth.])
    if has(m("collaboration")){v(20pt);m("collaboration")}
    if has(m("submission_date")){v(24pt);m("submission_date")}
    v(1fr)
  })
  jump()
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom)
  if has(s("abstract")){front([Abstract],s("abstract"))}
  if has(s("covid-impact")){front([COVID-19 Impact Statement],s("covid-impact"))}
  if has(s("ai-disclosure")){front([Artificial Intelligence and Digital Tool Statement],s("ai-disclosure"))}
  context if query(heading.where(outlined:true)).len()>0{
    front([Contents],{
      set par(leading:lead,spacing:lead,first-line-indent:0pt)
      outline(title:none,target:heading.where(outlined:true),depth:3,indent:1.5em)
    },listed:false)
  }
  if named and (has(s("declaration")) or has(m("declaration")) or has(m("word_count"))){
    front([Declaration],{
      if has(s("declaration")){s("declaration")}else if has(m("declaration")){m("declaration")}
      if has(m("word_count")){parbreak();[Word count: #m("word_count")]}
    })
  }
  jump()
  counter(figure.where(kind:image)).update(0)
  context for (kind,title) in ((table,[List of Tables]),(image,[List of Figures])){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      front(title,{
        set par(leading:lead,spacing:lead,first-line-indent:0pt)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:1.5em)
      })
    }
  }
  if has(s("abbreviations")){front([Abbreviations],s("abbreviations"))}
  if named and has(s("acknowledgements")){front([Acknowledgements],s("acknowledgements"))}
  if named and has(s("dedication")){front([Dedication],s("dedication"))}
  if named and has(s("publications")){front([Dissemination],s("publications"))}
  if named and style not in ("compilation","publication") and has(s("contribution")) {block(width:100%,above:6pt,below:6pt,[The statement of outputs and contributions is included in compilation or publication-based theses. Select the applicable thesis type.])}
  if named and style in ("compilation","publication") and has(s("contribution")){front([Statement of Outputs and Contributions],s("contribution"))}
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    jump()
    set page(numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Chapter #ns.pos().first()]}else{numbering("1.1",..ns.pos())})
    show heading.where(level:1):set heading(supplement:[])
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(sticky:true,above:lead+6pt,below:lead)
    show heading.where(level:1):set text(size:14pt,weight:"bold")
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        jump()
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      block(width:100%,above:0pt,below:lead,sticky:true,it)
    }
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:4):set text(size:12pt,style:"italic")
    show figure.where(kind:image):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
    set figure(gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt)
    show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      jump()
      heading(numbering:none,if m("bib_heading",d:"references")=="bibliography"{[Bibliography]}else{[References]})
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)
    }
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
  }
}
