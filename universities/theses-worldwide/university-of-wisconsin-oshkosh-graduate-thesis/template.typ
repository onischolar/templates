#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let phd=get("document_kind")=="dissertation"
  let kind=if phd {[Dissertation]}else{[Thesis]}
  let binding=get("edition")=="binding"
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1.5in,bottom:1.25in),numbering:none)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:.5in,all:true))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4):set text(style:"italic",weight:"bold")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  let front(t,b,listed:true)={
    pagebreak(weak:true)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  if has(at("abstract")){
    set page(header:context {
      let a=query(metadata.where(value:"uwosh-abstract-start"))
      let b=query(metadata.where(value:"uwosh-abstract-end"))
      if a.len()>0 and b.len()>0 and b.first().location().page()>a.first().location().page() {align(right,counter(page).display("1"))}
    },header-ascent:25%)
    metadata("uwosh-abstract-start")
    set par(leading:2pt,spacing:12pt,first-line-indent:(amount:.5in,all:true))
    align(center,block(width:100%,{
      if phd {upper(meta.title)}else{strong(upper(meta.title))}
      if has(name){parbreak();[By #name]}
    }))
    at("abstract")
    metadata("uwosh-abstract-end")
    pagebreak(weak:true)
  }
  counter(page).update(1)
  align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:2pt,spacing:8pt)
    upper(meta.title)
    v(10pt)
    if has(name){[by];parbreak();name}
    v(17pt)
    [A #kind Submitted]
    parbreak()
    [In Partial Fulfillment of the Requirements]
    parbreak()
    [For the Degree of]
    if has(get("degree")){parbreak();get("degree")}
    if has(get("department")){parbreak();get("department")}
    v(12pt)
    [at]
    parbreak()
    [The University of Wisconsin Oshkosh]
    parbreak()
    [Oshkosh, WI]
    if has(get("date")){parbreak();get("date")}
  }))
  if work and get("signature_page")!="separate"{
    v(22pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    let sign(t,n,dt)=block(width:100%,{
      v(16pt)
      line(length:100%,stroke:.5pt)
      [#n #t]
      v(8pt)
      line(length:60%,stroke:.5pt)
      [Date Approved #dt]
    })
    let committee=get("committee").split(";").filter(s=>s!="")
    grid(columns:(1fr,1fr),column-gutter:24pt,align:left+top,
      block(width:100%,{
        [COMMITTEE APPROVAL]
        sign([Advisor],get("advisor"),[])
        for n in committee{sign([Member],n,[])}
      }),
      block(width:100%,{
        v(45pt)
        sign([Associate Vice Chancellor for Research and Innovation and Dean of Graduate Studies],get("graduate_dean"),[])
      }))
  }
  if work{
    pagebreak(weak:true)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:3.5%)
    if has(at("dedication")){
      v(1fr)
      {set par(first-line-indent:0pt,leading:2pt,spacing:2pt);at("dedication")}
      v(1fr)
      pagebreak(weak:true)
    }
    if has(at("acknowledgements")){front([ACKNOWLEDGEMENTS],at("acknowledgements"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:2pt,spacing:10pt)
          show outline.entry:set block(above:8pt,below:8pt)
          outline(title:none,depth:5,indent:.35in)
        },listed:false)
      }
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{set par(first-line-indent:0pt,leading:2pt,spacing:10pt);outline(title:none,target:figure.where(kind:k))})
        }
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",margin:(left:if binding {1.5in}else{1in},right:1in,top:if binding {1.5in}else{1in},bottom:1in),footer:none,header:context align(right,counter(page).display("1")),header-ascent:if binding {25%}else{20%})
    counter(heading).update(0)
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):set heading(numbering:if get("chapter_numbering")=="plain"{none}else{n=>[Chapter #numbering("I",n)]},supplement:[Chapter])
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      block(width:100%,align(center,{
        if h.numbering!=none{context counter(heading).display(h.numbering);parbreak()}
        h.body
      }))
    }
    set figure(gap:6pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(align:left+top)
    show table:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    at("body")
    if has(at("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[APPENDIX #numbering("A",n)],supplement:[Appendix])
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        v(1fr)
        align(center,block(width:100%,{
          context counter(heading).display(h.numbering)
          parbreak()
          h.body
        }))
        v(1fr)
        pagebreak(weak:true)
      }
      at("appendix")
    }
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,if has(get("reference_title")){get("reference_title")}else{[References]})
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:12pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
  }
}
