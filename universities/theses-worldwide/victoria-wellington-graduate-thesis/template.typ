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
  let body-font=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  set document(title:m("title"),author:names)
  set text(font:body-font,size:12pt,lang:"en",region:"NZ",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:6pt,align(center,text(weight:"bold",size:14pt,it.body)))
    heading(x)
  }
  align(center,{
    set par(leading:10pt,spacing:10pt,first-line-indent:0pt,justify:false)
    v(.92fr)
    if has(m("title")){upper(m("title"))}
    v(.47fr)
    if names.len()>0{[BY]}
    v(.40fr)
    if names.len()>0{upper(names.join(", "))}
    v(.76fr)
    [A thesis]
    parbreak()
    [submitted to the Victoria University of Wellington]
    parbreak()
    [in partial fulfilment of the requirements for the]
    parbreak()
    [degree of #degree]
    v(.85fr)
    [Te Herenga Waka — Victoria University of Wellington]
    if has(m("deposit_year")){parbreak();[#m("deposit_year")]}
    v(.46fr)
  })
  fresh()
  set page(numbering:"i",number-align:center+bottom)
  if has(s("body")) or has(s("abstract")) or has(s("bibliography")) or has(s("appendix")){counter(page).update(2)}
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if has(s("abstract")){
    fresh()
    front-title([Abstract])
    s("abstract")
    if has(m("keywords")){parbreak();[*Keywords:* #m("keywords")]}
  }
  if named{
    front([Dedication],s("dedication"))
    front([Acknowledgements],s("acknowledgements"))
    front([Preface],s("preface"))
  }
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
    set par(spacing:12pt)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:18pt,below:6pt)
    show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:6pt,text(size:14pt,weight:"bold",it))
    show heading.where(level:2):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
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
    let seq(c)=if c.has("children"){c.children}else{(c,)}
    let major(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
    let flow(c)={for x in seq(c){if major(x){fresh()};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,[References]);render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:6pt,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      flow(s("appendix"))
    }
  }
}
