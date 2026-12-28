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
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt, first-line-indent: 0pt, justify: false)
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
  if work and get("approval") != "none" {
    align(center,block(width:100%, {
      meta.title
      if has(name) { v(12pt); [By #name] }
    }))
    v(40pt)
    [APPROVED BY:]
    let nursing = get("approval") == "nursing"
    let sig(s) = {
      v(24pt)
      if nursing { s; parbreak() } else {
        grid(columns:(3fr,1fr),gutter:18pt,line(length:100%,stroke:.5pt),line(length:100%,stroke:.5pt),s,[Date])
      }
    }
    sig(if has(get("advisor")){[#get("advisor"), Advisor/Chair]}else{[Advisor/Chair]})
    let members = get("committee").split(";").filter(s=>s!="")
    for i in range(calc.max(2,members.len())) {
      sig(if i < members.len(){members.at(i)}else{[Committee Member]})
    }
    if has(get("program_director")){sig([#get("program_director"), Graduate Program Director])}
    if nursing and has(get("approval_date")) {v(16pt);[APPROVAL DATE: #get("approval_date")]}
    pagebreak(weak:true)
  }
  counter(page).update(1)
  align(center,block(width:100%,{
    v(30pt)
    meta.title
    v(1fr)
    if has(name){[By];parbreak();name}
    v(1fr)
    [A #kind submitted to#if has(get("department")){[ the #get("department") of]} Salisbury University]
    parbreak()
    [in partial fulfillment of the requirements for the degree#if has(get("degree")){[ of #get("degree")]}]
    if has(get("date")){parbreak();get("date")}
    v(20pt)
  }))
  if work {
    if has(get("copyright_year")){
      pagebreak(weak:true)
      align(center+bottom,block(width:100%,{
        [Copyright]
        parbreak()
        [By]
        parbreak()
        name
        parbreak()
        get("copyright_year")
      }))
    }
    pagebreak(weak:true)
    set page(numbering:"i",footer:none,header:context align(right,counter(page).display("i")),header-ascent:50%)
    let front(t,b,listed:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if has(at("dedication")){
      {
        show heading: it => []
        heading(level: 1, numbering: none, [Dedication])
      }
      align(center + horizon, at("dedication"))
    }
    if has(at("acknowledgements")){front([Acknowledgements],at("acknowledgements"))}
    if has(at("abstract")){front([Abstract],at("abstract"))}
    front([Table of Contents],{
      align(right,[Page])
      set par(leading:0pt,spacing:12pt)
      show outline.entry: e => {
        if e.element.func() == heading and e.element.supplement == [Appendix] { pad(left: 12pt, e) } else { e }
      }
      outline(title:none,depth:2)
    },listed:false)
    context{
      for (t,k) in (([List of Tables],table),([List of Figures],image)){
        if query(figure.where(kind:k)).len() > 0 {front(t,{align(right,[Page]);set par(leading:0pt,spacing:12pt);outline(title:none,target:figure.where(kind:k))})}
      }
    }
    if has(at("abbreviations")){front([List of Abbreviations/Symbols],at("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:none,header:context align(right,counter(page).display("1")))
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      align(center,block(width:100%,h))
    }
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,if has(get("reference_title")){get("reference_title")}else{[References]})
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:12pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("endnotes")){heading(level:1,numbering:none,[Endnotes]);at("endnotes")}
    if has(at("appendix")){
      pagebreak(weak:true)
      {
        show heading: h => align(center + horizon, block(width: 100%, h.body))
        context { heading(level: 1, numbering: none, if query(heading.where(supplement: [Appendix], level: 1)).len() > 1 { [APPENDICES] } else { [APPENDIX] }) }
      }
      pagebreak(weak:true)
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:[Appendix])
      at("appendix")
    }
  }
}
