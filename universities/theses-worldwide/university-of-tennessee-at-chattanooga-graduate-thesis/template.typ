#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes","vita","symbols").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let phd=get("document_kind")=="dissertation"
  let kind=if phd {[Dissertation]} else {[Thesis]}
  let title=meta.title
  let degree=get("degree")
  let print-size=if get("font_size")=="11" {11pt}else{12pt}
  let face=if get("font_family")=="calibri" {("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set text(font:face,lang:"en",size:print-size,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(x:1in,top:1in,bottom:1.25in),numbering:none)
  set par(leading:print-size,spacing:print-size,first-line-indent:(amount:.5in,all:true),justify:get("alignment")=="justify")
  show heading:set text(size:print-size,weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:3*print-size,below:print-size,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(weight:"regular")
  show heading.where(level:5):set align(center)
  let front(t,b,listed:true)={
    pagebreak(weak:true)
    v(1in)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  let pirate(c)=align(center,block(width:100%,c))
  if work {
    v(1in)
    pirate({
      upper(title)
      v(65pt)
      if has(name){[By];parbreak();name}
    })
    v(36pt)
    let members=(get("advisor"),)+get("committee").split(";").filter(s=>s!="")
    if members.any(has) or has(get("representative")){[Approved:]}
    grid(columns:(1fr,1fr),row-gutter:26pt,column-gutter:20pt,..members.enumerate().map(((i,n))=>{
      block(width:100%,{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        if has(n){n;parbreak();if i==0 {get("advisor_rank");parbreak();[ (Chair)]}else{[(Committee Member)]}}
      })
    }))
    if has(get("representative")){v(16pt);get("representative");[ (University Representative)]}
    pagebreak(weak:true)
  }
  set page(numbering:if work {"i"}else{none},footer:context if work {align(center,counter(page).display("i"))},footer-descent:3.5%)
  pirate({
    set par(first-line-indent:0pt,leading:print-size,spacing:print-size)
    v(1in)
    upper(title)
    v(1fr)
    if has(name){[By];parbreak();name}
    v(1fr)
    [A #kind Submitted to the Faculty of the University of]
    parbreak()
    [Tennessee at Chattanooga in Partial]
    parbreak()
    [Fulfillment of the Requirements of the Degree]
    if has(degree){parbreak();[of #degree]}
    v(30pt)
    [The University of Tennessee at Chattanooga]
    parbreak()
    [Chattanooga, Tennessee]
    if has(get("date")){parbreak();get("date")}
    v(1fr)
  })
  if work {
    if has(get("copyright_year")){
      pagebreak(weak:true)
      v(1fr)
      pirate([Copyright © #get("copyright_year")

By #name

All Rights Reserved])
      v(1fr)
    }
    if has(at("abstract")){front([ABSTRACT],at("abstract"))}
    if has(at("dedication")){front([DEDICATION],at("dedication"))}
    if has(at("acknowledgements")){front([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:2pt,spacing:12pt)
          show outline.entry:set block(above:8pt,below:8pt)
          show outline.entry.where(level:1): e => if e.element.numbering!=none {
            link(e.element.location(),e.indented(none,[#e.prefix() #upper(e.body()) #box(width:1fr,e.fill) #e.page()]))
          }else{e}
          outline(title:none,depth:10,indent:.35in)
        },listed:false)
      }
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{
            set par(first-line-indent:0pt,leading:2pt,spacing:10pt)
            outline(title:none,target:figure.where(kind:k))
          })
        }
      }
    }
    if has(at("abbreviations")){front([LIST OF ABBREVIATIONS],at("abbreviations"))}
    if has(at("symbols")){front([LIST OF SYMBOLS],at("symbols"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:3.5%)
    counter(heading).update(0)
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):set heading(numbering:n=>[CHAPTER #numbering("I",n)],supplement:[Chapter])
    show heading.where(level:1): h=>{
      pagebreak(weak:true)
      block(width:100%,align(center,{
        v(1in)
        if h.numbering!=none { context counter(heading).display(h.numbering);parbreak() }
        upper(h.body)
      }))
    }
    set figure(gap:6pt)
    show figure:set block(above:3*print-size,below:3*print-size)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(align:left+top)
    show table:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show footnote.entry:set text(size:print-size)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:print-size)
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,[REFERENCES])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:2pt,entry-spacing:print-size)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[APPENDIX #numbering("A",n)],supplement:[Appendix])
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        v(1fr)
        pirate({
          context counter(heading).display(h.numbering)
          parbreak()
          upper(h.body)
        })
        v(1fr)
        pagebreak(weak:true)
      }
      at("appendix")
    }
    if has(at("vita")){heading(level:1,numbering:none,[VITA]);at("vita")}
  }
}
