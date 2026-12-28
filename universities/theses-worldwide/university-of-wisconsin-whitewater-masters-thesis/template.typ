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
  let title=meta.title
  let work=("body","abstract","acknowledgements","appendix","bibliography","bib_manual","dedication").any(k=>has(at(k)))
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1.5in,bottom:1.25in),numbering:none)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  let centered(x)=align(center,block(width:100%,x))
  let front(t,b,listed:true)={
    pagebreak(weak:true)
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  centered({
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    v(.5in)
    title
    if has(name){parbreak();[By];parbreak();name}
    v(1fr)
    [A Thesis Submitted in]
    parbreak()
    [Partial Fulfillment of the]
    parbreak()
    [Requirements for the Degree of]
    v(16pt)
    if has(get("degree")){get("degree");parbreak()}
    if has(get("department")){get("department")}
    v(1fr)
    [At]
    parbreak()
    [The University of Wisconsin-Whitewater]
    if has(get("date")){parbreak();get("date")}
    v(1fr)
  })
  if work{
    pagebreak(weak:true)
    centered({
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      v(.5in)
      [Graduate Studies]
      parbreak()
      [The members of the Committee approve the thesis of]
      if has(name){parbreak();name}
      if has(get("defense_date")){parbreak();[presented on #get("defense_date")]}
    })
    let members=(get("advisor"),)+get("committee").split(";").filter(s=>s!="")
    for (i,n) in members.enumerate(){
      align(center,block(width:70%,{
        v(30pt)
        line(length:100%,stroke:.5pt)
        if has(n){n;if i==0{[, Chair]}}
      }))
    }
    pagebreak(weak:true)
    counter(page).update(3)
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:3.5%)
    if has(at("abstract")){
      pagebreak(weak:true)
      v(.5in)
      show heading.where(level:1):h=>centered(title)
      heading(level:1,numbering:none,[Abstract])
      centered({
        if has(name){parbreak();[By];parbreak();name}
        parbreak()
        [The University of Wisconsin-Whitewater]
        if has(get("date")){[, #get("date")]}
        if has(get("advisor")){parbreak();[Under the Supervision of #get("advisor")]}
      })
      at("abstract")
    }
    if has(at("dedication")){front([Dedication],at("dedication"))}
    if has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([Table of Contents],{
          set par(first-line-indent:0pt,leading:2pt,spacing:10pt)
          show outline.entry:set block(above:8pt,below:8pt)
          outline(title:none,depth:5,indent:.35in)
        },listed:false)
      }
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{set par(first-line-indent:0pt,leading:2pt,spacing:10pt);outline(title:none,target:figure.where(kind:k))})
        }
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",margin:(left:1.5in,right:1in,top:1.5in,bottom:1in),footer:none,header:context align(right,counter(page).display("1")),header-ascent:25%)
    set heading(numbering:none,outlined:true)
    set figure(gap:6pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:top)
    show figure.caption:it=>context if it.kind in (table,image){
      block(width:100%,sticky:true,{
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
        align(left,[#strong[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering)]}]#linebreak()#emph(it.body)])
      })
    }else{it}
    set table(align:left+top)
    show table:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    oni-run-in-headings(at("body"))
    if has(at("bibliography")) or has(at("bib_manual")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,[References])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:2pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>if query(heading.where(level:1,supplement:[Appendix])).len()==1 {[Appendix]}else{[Appendix #numbering("A",n)]},supplement:[Appendix])
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first())#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())#n)])
      at("appendix")
    }
  }
}
