#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes","declaration","preface","glossary").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let degree = if has(get("degree")){get("degree")}else{""}
  let lead = if get("line_spacing") == "1.5" {8.7pt} else {15.6pt}
  set page(paper:"a4",margin:(left:35mm,right:15mm,top:15mm,bottom:15mm))
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+12pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:6pt,spacing:12pt)
    v(20mm)
    text(size:18pt,weight:"bold",meta.title)
    v(1fr)
    [Submitted for the Degree of]
    parbreak()
    if has(degree){strong(degree);parbreak()}
    [at the University of Northampton]
    if has(get("date")){parbreak();strong(get("date"))}
    v(1fr)
    if has(name){strong(name)}
    v(12pt)
    if has(name) and has(get("copyright_year")){[© #name #get("copyright_year")]}
    if has(at("copyright")){parbreak();at("copyright")}
    v(15mm)
  }))
  if work{
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:35%)
    let front(t,b,listed:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if has(at("declaration")){front([Declaration],at("declaration"))}
    if has(at("abstract")){front([Abstract],at("abstract"))}
    if has(at("dedication")){front([Dedication],at("dedication"))}
    if has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([Table of Contents],{
          set par(first-line-indent:0pt,leading:4pt,spacing:lead)
          outline(title:none,depth:3,indent:.35in)
        },listed:false)
      }
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{
            set par(first-line-indent:0pt,leading:4pt,spacing:lead)
            outline(title:none,target:figure.where(kind:k))
          })
        }
      }
    }
    if has(at("abbreviations")){front([List of Abbreviations],at("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:35%)
    counter(heading).update(0)
    set heading(numbering:"1.1",outlined:true)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      block(width:100%,align(center,h))
    }
    set figure(gap:6pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(align:left+top)
    show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,if has(get("reference_title")){get("reference_title")}else{[References]})
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:4pt,entry-spacing:lead)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:[Appendix])
      at("appendix")
    }
  }
}
