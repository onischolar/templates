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
  set page(paper:"us-letter",margin:1in)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: 0pt, justify: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width: 100%, above: 24pt, below: 12pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 4pt)
  if work and get("edition") != "draft" {v(1pt,weak:false);pagebreak()}
  counter(page).update(1)
  align(center,block(width:100%,{
    v(1in)
    meta.title
    v(1fr)
    if has(name){name}
    v(1fr)
    [A thesis submitted in partial fulfillment of the requirements for the degree#if has(get("degree")){[ of #get("degree")]}]
    parbreak()
    [Northeastern State University]
    if has(get("date")){parbreak();get("date")}
    v(1in)
  }))
  if work{
    pagebreak(weak:true)
    set page(margin:(left:1in,right:1in,top:1in,bottom:1.4in),numbering:"i",footer:context align(center,[#h(18pt)#counter(page).display("i")]),footer-descent:14%)
    v(1in)
    align(center,block(width:100%,meta.title))
    v(24pt)
    let sig(s,t)={
      v(32pt)
      line(length:100%,stroke:.5pt)
      if has(s){s;parbreak()}
      t
    }
    sig(get("advisor"),[Thesis Advisor])
    let members=get("committee").split(";").filter(s=>s!="")
    for i in range(calc.max(2,members.len())){sig(if i < members.len(){members.at(i)}else{""},[Committee Member])}
    sig(get("graduate_dean"),[Dean of the Graduate College])
    let front(t,b,listed:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if has(at("abstract")){front([Abstract],at("abstract"),listed:false)}
    if has(at("acknowledgements")){front([Acknowledgments],at("acknowledgements"),listed:false)}
    front([Table of Contents],{set par(leading:6pt,spacing:12pt);outline(title:none,depth:3)},listed:false)
    context{
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        if query(figure.where(kind:k)).len() > 0{front(t,outline(title:none,target:figure.where(kind:k)))}
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(margin:(left:1.5in,right:1in,top:1.4in,bottom:1in),numbering:"1",footer:none,header:context{
      if counter(page).get().first() != 1{align(right,counter(page).display("1"))}
    },header-ascent:20%)
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):it=>{pagebreak(weak:true);align(center,block(width:100%,it))}
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,if has(get("reference_title")){get("reference_title")}else{[References]})
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:12pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:[Appendix])
      at("appendix")
    }
    if get("edition") != "draft" {
      set page(numbering:none,footer:none,header:none)
      pagebreak(weak:true)
      v(1pt,weak:false)
    }
  }
}
