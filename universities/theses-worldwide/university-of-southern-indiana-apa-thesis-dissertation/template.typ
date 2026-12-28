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
  let doctoral = get("document_kind") == "dissertation"
  let kind = if doctoral { [dissertation] } else { [thesis] }
  let degree = if doctoral { [Doctor of Education in Educational Leadership] } else { get("degree") }
  set page(paper:"us-letter",margin:1in)
  set text(font:("Calibri",)+latin-sans,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading: 11pt, spacing: 11pt, first-line-indent: 0pt, justify: false)
  show heading: set text(size: 11pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt)
  show heading.where(level: 1): set block(width: 100%, above: 22pt, below: 11pt, sticky: true)
  show heading.where(level: 2): set par(first-line-indent: 0pt)
  show heading.where(level: 2): set block(width: 100%, above: 22pt, below: 11pt, sticky: true)
  show heading.where(level: 3): set par(first-line-indent: 0pt)
  show heading.where(level: 3): set block(width: 100%, above: 22pt, below: 11pt, sticky: true)
  show heading.where(level: 4): set par(first-line-indent: 0pt)
  show heading.where(level: 4): set block(width: 100%, above: 22pt, below: 11pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 11pt, weight: "regular")
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 4pt)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption: c => context {
    if c.kind in (table,image) {
      block(width:100%,sticky:true,{
        set par(first-line-indent:0pt,leading:2pt,spacing:6pt)
        align(left,[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}]#linebreak()#emph(c.body)])
      })
    } else {c}
  }
  align(center,block(width:100%,{
    text(weight:"bold",meta.title)
    v(1fr)
    [A #kind presented to]
    parbreak()
    [the Graduate Faculty of]
    parbreak()
    [the University of Southern Indiana]
    v(1fr)
    [In partial fulfillment]
    parbreak()
    [of the requirements for the degree]
    if has(degree){parbreak();degree}
    v(1fr)
    if has(name){name}
    if has(get("date")){parbreak();get("date")}
  }))
  if work{
    pagebreak(weak:true)
    align(center,block(width:100%,{
      [This #kind titled]
      parbreak()
      strong(meta.title)
      if has(name){parbreak();[by];parbreak();name}
      parbreak()
      [has been approved by]
    }))
    let sig(s,t)={
      v(24pt)
      align(center,block(width:80%,{
        line(length:100%,stroke:.5pt)
        if has(s){s;parbreak()}
        t
      }))
    }
    sig(get("advisor"),[Committee Chair])
    let members=get("committee").split(";").filter(s=>s!="")
    for i in range(calc.max(2,members.len())){sig(if i < members.len(){members.at(i)}else{""},[Committee Member])}
    sig(get("program_director"),if doctoral{[Director of Graduate Program in Education]}else{[Director of Graduate Program#if has(get("department")){[ in #get("department")]}]})
    sig(get("graduate_director"),if doctoral{[Director of Graduate Studies]}else{[Dean, School of Graduate Studies]})
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",footer:none,header:context align(right,counter(page).display("i")),header-ascent:0%)
    let front(t,b,listed:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    front([Table of Contents],{
      set par(leading:6pt,spacing:6pt)
      outline(title:none,depth:5)
    })
    context{
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        if query(figure.where(kind:k)).len() > 0{front(t,outline(title:none,target:figure.where(kind:k)))}
      }
    }
    if has(at("abstract")){front([Abstract],{set par(first-line-indent:(amount:.5in,all:true));at("abstract")})}
    if has(at("dedication")){front([Dedication],at("dedication"))}
    if has(at("acknowledgements")){front([Acknowledgments],at("acknowledgements"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:none,header:context align(right,counter(page).display("1")))
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):set heading(numbering:n=>[Chapter #n:],supplement:[Chapter])
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      align(center,block(width:100%,h))
    }
    show heading.where(level:2):set align(center)
    show heading.where(level:3):set text(weight:"bold",style:"normal")
    show heading.where(level:4):set text(weight:"bold",style:"italic")
    show heading.where(level:5):it=> [#strong(it.body).#h(.3em)]
    show heading.where(level:6):it=> [#strong(emph(it.body)).#h(.3em)]
    oni-run-in-headings(at("body"),levels:(5,6))
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,[References])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:11pt,entry-spacing:11pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:[Appendix])
      at("appendix")
    }
  }
}
