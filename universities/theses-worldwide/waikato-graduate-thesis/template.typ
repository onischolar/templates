#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("genai-acknowledgement": slots.at("genai-acknowledgement-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let selected=m("degree",d:"Doctor of Philosophy")
  let degree=if selected=="Other degree" and has(m("degree_title")){m("degree_title")}else{selected}
  let doctoral=selected=="Doctor of Philosophy" or (selected=="Other degree" and m("degree_level",d:"doctoral")=="doctoral")
  let publications=m("thesis_format",d:"monograph")=="publications"
  let named=not m("is_blind",d:false)
  let names=if named{m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)}else{()}
  let sz=int(m("body_size",d:"11"))*1pt
  let lead=sz*.5
  let body-font=if m("font_family",d:"serif")=="sans"{latin-sans}else{latin-serif}
  set document(title:m("title"),author:names)
  set text(font:body-font,size:sz,lang:"en",region:"NZ",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:none)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let fresh()=pagebreak(weak:true)
  let front-title(x,listed:true)={
    set heading(numbering:none,outlined:listed,bookmarked:true)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:lead,align(center,text(size:14pt,weight:"bold",it.body)))
    heading(x)
  }
  align(center,{
    set text(font:latin-sans,size:11pt)
    set par(leading:7pt,spacing:7pt,first-line-indent:0pt,justify:false)
    v(.22fr)
    if has(m("title")){text(size:14pt,weight:"bold",m("title"))}
    if has(m("subtitle")){parbreak();text(size:14pt,weight:"bold",m("subtitle"))}
    v(.9fr)
    [A thesis]
    parbreak()
    [submitted in #if m("fulfilment",d:"full")=="partial"{[partial ]}fulfilment]
    parbreak()
    [of the requirements for the degree]
    parbreak()
    [of]
    parbreak()
    [#strong([#degree#if has(m("subject")){[ in #m("subject")]}]) at]
    parbreak()
    strong([The University of Waikato])
    if names.len()>0{
      parbreak()
      [by]
      parbreak()
      strong(upper(names.join(", ")))
    }
    v(1fr)
    if m("cover_logo",d:"yes")=="yes" and has(s("cover-logo")){
      show image:set image(alt:"Authorized University of Waikato mark supplied by candidate")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("cover-logo")
    }
    v(.45fr)
    if has(m("submission_year")){[#m("submission_year")]}
    v(.15fr)
  })
  fresh()
  counter(figure.where(kind:image)).update(0)
  set page(numbering:"1",number-align:center+bottom)
  let front(x,body)=if has(body){fresh();front-title(x);body}
  if has(s("abstract")){
    fresh()
    front-title([Abstract])
    s("abstract")
    if has(m("keywords")){parbreak();[*Keywords:* #m("keywords")]}
  }
  if named{front([Preface],s("preface"));front([Acknowledgements],s("acknowledgements"))}
  if has(s("genai-acknowledgement")){front([Generative AI acknowledgement],s("genai-acknowledgement"))}
  context if query(heading.where(outlined:true)).len()>0{
    fresh()
    front-title([Table of Contents],listed:false)
    set par(leading:3pt,spacing:3pt)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  if doctoral and not publications{
    let target=figure.where(kind:table,outlined:true).or(figure.where(kind:image,outlined:true))
    context if query(target).any(f=>f.caption!=none){
      fresh()
      front-title([Table of Figures])
      set par(leading:3pt,spacing:3pt)
      outline(title:none,target:target,indent:0pt)
    }
  }else if not publications{
    context for (kind,label) in ((table,[List of Tables]),(image,[List of Figures])){
      if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
        fresh()
        front-title(label)
        set par(leading:3pt,spacing:3pt)
        outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
      }
    }
  }
  front([List of Abbreviations],s("abbreviations"))
  front([Glossary],s("glossary"))
  fresh()
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("index")){
    counter(heading).update(0)
    set par(spacing:lead+sz*.5)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:lead,below:lead)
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
    let flow(c)={for x in seq(c){if major(x){fresh()};x}}
    if has(s("body")){flow(s("body"))}
    if has(s("bibliography")){fresh();heading(numbering:none,[References]);render-bib(s("bibliography"),size:sz,leading:0pt,entry-spacing:lead,hanging-indent:.5in)}
    if has(s("appendix")){
      fresh()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1{"Appendix "+numbering("A",ns.pos().first())}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:[Appendix])
      flow(s("appendix"))
    }
    if has(s("index")){fresh();heading(numbering:none,[Index]);s("index")}
  }
}
