#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("declaration","authorization","ai-declaration","body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })

  let named=not meta.is_blind
  let gap=if get("line_spacing")=="2"{15.6pt}else{8.7pt}
  let duplex=get("page_layout")=="duplex"
  let next()=pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let margins=if duplex{(inside:40mm,outside:15mm,top:15mm,bottom:20mm)}else{(left:40mm,right:15mm,top:15mm,bottom:20mm)}
  set page(paper:"a4",margin:margins,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:1.5em,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:gap+8pt,below:gap,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:5):set text(size:12pt,style:"italic",weight:"regular")
  show quote.where(block:true):set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
  set figure(numbering:"1",gap:6pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let folio(n)=context align(center,move(dx:if duplex and calc.even(here().page()){12.5mm}else{-12.5mm},counter(page).display(n)))
  let front(t,b,listed:true)={
    next()
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  let center-line(b)=align(center,block(width:100%,b))
  let sign()={
    v(22pt)
    grid(columns:(auto,1fr,auto,1fr),gutter:8pt,align:left+bottom,[Signature:],line(length:100%,stroke:.5pt),[Date:],if has(get("declaration_date")){get("declaration_date")}else{line(length:100%,stroke:.5pt)})
    v(12pt)
  }

  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt)
    v(70pt)
    text(size:18pt,weight:"bold",meta.title)
    if named and has(name){v(30pt);[#name#if has(get("qualifications")){[ #get("qualifications")]}]}
    v(1fr)
    [A thesis submitted for the degree of #get("degree",d:"Doctor of Philosophy")]
    parbreak()
    [Cardiff Metropolitan University]
    if has(get("department")){parbreak();get("department")}
    v(20pt)
    if named and has(get("advisor")){[Director of Studies: #get("advisor")];parbreak()}
    if named and has(get("supervisors")){[Second Supervisor(s): #get("supervisors")];parbreak()}
    if has(get("collaboration")){[Collaborating establishment: #get("collaboration")];parbreak()}
    [This research was undertaken under the auspices of Cardiff Metropolitan University.]
    if has(get("date")){v(20pt);get("date")}
    v(1fr)
  }))
  if work{
    next()
    set page(numbering:"1",footer:folio("1"),footer-descent:8pt)
    counter(page).update(2)
    if has(at("abstract")){
      heading(level:1,numbering:none,[Abstract])
      set par(leading:2pt,spacing:4pt,first-line-indent:0pt)
      at("abstract")
      if meta.keywords_list.len()>0{parbreak();[Keywords: #meta.keywords_list.join(", ")]}
    }
    if named and (has(name) or has(at("declaration")) or has(at("authorization"))){
      front([Declaration],{
        [Statement of original work]
        parbreak()
        if has(at("declaration")){at("declaration")}else{[I declare that the work presented in this thesis is the result of my own investigation, except where otherwise acknowledged.]}
        sign()
        [Declaration of non-submission]
        parbreak()
        [This work has not been accepted for any other degree and is not being submitted concurrently for another degree.]
        sign()
        [Availability]
        parbreak()
        if has(at("authorization")){at("authorization")}else if get("access")=="embargo"{
          [The thesis may be made available after the approved embargo expires#if has(get("embargo_date")){[ on #get("embargo_date")]}.]
        }else{
          [The thesis may be made available for inter-library loan and copying subject to copyright law, and its title and abstract may be made available to external organisations.]
        }
        sign()
      })
    }

    if named and has(at("dedication")){front([Dedication],at("dedication"))}
    if named and has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    context if query(heading.where(outlined:true)).len()>0{
      front([Table of Contents],{
        set par(first-line-indent:0pt,leading:4pt,spacing:5pt)
        outline(title:none,depth:3)
      },listed:false)
    }
    if has(at("abbreviations")){front([Abbreviations and Translations],at("abbreviations"))}
    for (t,k) in (([List of Figures],image),([List of Tables],table)){
      context if query(figure.where(kind:k)).len()>0{
        front(t,{set par(first-line-indent:0pt,leading:4pt,spacing:5pt);outline(title:none,target:figure.where(kind:k))})
      }
    }
    if has(at("body")){next()}
    
    {
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:1):h=>{next();h}
      show heading.where(level:2):set heading(supplement:[Section])
      show heading.where(level:3):set heading(supplement:[Section])
      show heading.where(level:4):set heading(supplement:[Section])
      show heading.where(level:5):set heading(supplement:[Section])
      at("body")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      front([Bibliography],{
        if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:1.5em,leading:gap,entry-spacing:gap)}else{at("bib_manual")}
      })
    }
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        next()
        block(width:100%,above:gap+8pt,below:gap,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body]))
      }
      if not nodes(at("appendix")).any(root){heading(level:1,[Supplementary material])}
      at("appendix")
    }
  }
}
