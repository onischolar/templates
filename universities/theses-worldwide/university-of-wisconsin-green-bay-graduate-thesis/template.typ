#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes","plates").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let doctoral = get("document_kind") != "thesis"
  let kind = if doctoral { [dissertation] } else { [thesis] }
  let degree = if not doctoral { [MASTER OF SCIENCE] } else { [DOCTOR OF EDUCATION] }
  let program = if get("document_kind") == "first-nations" { [First Nations Education] } else if doctoral { [Applied Leadership] } else { [Environmental Science & Policy] }
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:6):it=>[#emph[#it.body.]#h(.3em)]
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>context{
    if c.kind in (table,image) {
      block(width:100%,sticky:true,{
        set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
        align(left,[#strong[#c.supplement#if c.numbering != none{[ #c.counter.display(c.numbering)]}]#linebreak()#emph(c.body)])
      })
    }else{c}
  }
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
  if work{v(1pt,weak:false);pagebreak()}
  counter(page).update(1)
  align(center,block(width:100%,{
    meta.title
    v(16pt)
    if has(name){[by];parbreak();name}
    v(24pt)
    [A #kind submitted in partial fulfillment of]
    parbreak()
    [the requirements for the Degree of]
    parbreak()
    degree
    parbreak()
    [in]
    parbreak()
    program
    parbreak()
    [University of Wisconsin-Green Bay]
    if has(get("date")){parbreak();get("date")}
  }))
  if work and (has(get("advisor")) or has(get("committee")) or has(get("vice_chancellor"))){
    v(16pt)
    [Approved:]
    v(24pt)
    line(length:75%,stroke:.5pt)
    [#if has(get("advisor")){[#get("advisor"), ]}Major Professor]
    v(24pt)
    line(length:75%,stroke:.5pt)
    [#if has(get("vice_chancellor")){[#get("vice_chancellor"), ]}Associate Vice Chancellor for Graduate Studies & Research]
    if has(get("committee")){
      parbreak()
      [#if doctoral{[Dissertation]}else{[Thesis]} Committee Members:]
      for m in get("committee").split(";").filter(s=>s!=""){parbreak();m}
    }
  }
  if work{
    pagebreak(weak:true)
    set page(numbering:"i",footer:none,header:context align(right,counter(page).display("i")),header-ascent:50%)
    let front(t,b,listed:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if has(at("dedication")){
      {
        show heading:it=>[]
        heading(level:1,numbering:none,[Dedication])
      }
      {
        set par(leading:0pt,spacing:0pt)
        align(left+horizon,at("dedication"))
      }
      pagebreak(weak:true)
    }
    if has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    if has(at("abstract")){front([Abstract],{
      align(center,block(width:100%,{
        meta.title
        if has(name){parbreak();[by];parbreak();name}
      }))
      v(12pt)
      set par(leading:0pt,spacing:6pt,first-line-indent:(amount:.5in,all:true))
      at("abstract")
    })}
    front([Table of Contents],{set par(leading:6pt,spacing:6pt);outline(title:none,depth:3)})
    context{
      let app = query(heading.where(supplement:[Appendix],level:1))
      let lim = if app.len() > 0{app.first().location().page()}else{100000}
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        if query(figure.where(kind:k)).any(f=>f.location().page() < lim){
          front(t,{
            show outline.entry:e=>if e.element.location().page() < lim{e}else{[]}
            outline(title:none,target:figure.where(kind:k))
          })
        }
      }
    }
    if has(at("plates")){front([List of Plates],at("plates"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:none,header:context align(right,counter(page).display("1")))
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      align(center,block(width:100%,it))
    }
    oni-run-in-headings(at("body"))
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,[References])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:15.6pt,entry-spacing:15.6pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:[Appendix])
      oni-run-in-headings(at("appendix"))
    }
  }
}
