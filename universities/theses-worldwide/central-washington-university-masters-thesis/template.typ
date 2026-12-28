#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let work = ("body","abstract","acknowledgements","appendix","bibliography","bib_manual").any(k=>has(at(k)))
  let upper-page = get("pagination") == "upper"
  let left-margin = if get("binding") == "bound" { 1.5in } else { 1in }
  set page(paper:"us-letter", margin:(left:left-margin,right:1in,top:1in,bottom:1.05in))
  set text(font: latin-serif, size:12pt, lang:"en", top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  show heading: set text(size:12pt,weight:"regular")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(width:100%,above:24pt,below:12pt,sticky:true)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show heading.where(level:3): set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.caption: set text(size:12pt)
  show figure.caption: set block(width:100%,sticky:true)
  show figure.caption: set par(first-line-indent:0pt,leading:0pt,spacing:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  set table(align:left+top)
  show table: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:0pt,spacing:4pt)
  align(center, block(width:100%,{
    upper(meta.title)
    v(1fr)
    line(length:48%,stroke:.5pt)
    [A Thesis]
    parbreak()
    [Presented to]
    parbreak()
    [The Graduate Faculty]
    parbreak()
    [Central Washington University]
    v(1fr)
    line(length:48%,stroke:.5pt)
    [In Partial Fulfillment]
    parbreak()
    [of the Requirements for the Degree]
    if has(get("degree")) { parbreak();get("degree") }
    if has(get("department")) { parbreak();get("department") }
    v(1fr)
    line(length:48%,stroke:.5pt)
    if has(name) { [by];parbreak();name }
    if has(get("date")) { parbreak();get("date") }
  }))
  if work {
    pagebreak(weak:true)
    set page(margin:(left:left-margin,right:1in,top:1in,bottom:1.45in),numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:0%)
    align(center,block(width:100%,{
      [CENTRAL WASHINGTON UNIVERSITY]
      parbreak()
      [Graduate Studies]
      v(24pt)
      [We hereby approve the thesis#if has(name){[ of #name]}]
      if has(get("degree")) { parbreak(); [Candidate for the degree of #get("degree")] }
      v(20pt)
      [APPROVED FOR THE GRADUATE FACULTY]
    }))
    let sig(s)={
      v(30pt)
      grid(columns: (1fr, 4fr), gutter: 18pt, line(length: 100%, stroke: .5pt), line(length: 100%, stroke: .5pt), [Date], align(right,s))
    }
    if has(get("advisor")) { sig([#get("advisor"), Committee Chair]) }
    for m in get("committee").split(";").filter(s=>s!=""){sig(m)}
    sig(if has(get("dean")) { get("dean") } else { [Dean of Graduate Studies] })
    let front(t,b,listed:false)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if has(at("abstract")) {
      front([ABSTRACT], {
        align(center,block(width:100%,{
          upper(meta.title)
          if has(name){parbreak();[by];parbreak();name}
          if has(get("date")){parbreak();get("date")}
        }))
        v(12pt)
        set par(first-line-indent:(amount:.5in,all:true))
        at("abstract")
      })
    }
    if has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"))}
    front([TABLE OF CONTENTS],{set par(leading:6pt,spacing:6pt);outline(title:none,depth:2)})
    context {
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len()>2{front(t,outline(title:none,target:figure.where(kind:k)))}
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(margin:(left:left-margin,right:1in,top:if upper-page{1.45in}else{1in},bottom:if upper-page{1in}else{1.45in}),numbering:"1",header:context {if upper-page{align(right,counter(page).display("1"))}},footer:context{if not upper-page{align(center,counter(page).display("1"))}},header-ascent:0%)
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):set heading(numbering:"I",supplement:[Chapter])
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      align(center,block(width:100%,{
        if h.numbering!=none{context [CHAPTER #counter(heading).display(h.numbering)];linebreak()}
        upper(h.body)
      }))
    }
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,[REFERENCES])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:0pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:"A",supplement:[Appendix])
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        align(center,block(width:100%,[Appendix #context counter(heading).display("A") — #h.body]))
      }
      at("appendix")
    }
  }
}
