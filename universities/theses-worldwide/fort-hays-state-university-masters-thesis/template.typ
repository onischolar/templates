#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes","author-agreement").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let left-margin = if get("binding") == "bound" {1.5in} else {1in}
  set page(paper:"us-letter",margin:(left:1in,right:1in,top:1.5in,bottom:1.5in))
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
  show heading.where(level:1):set text(weight:"regular")
  align(center,block(width:100%,{
    upper(meta.title)
    v(42pt)
    [A Thesis Presented to the Graduate Faculty]
    parbreak()
    [of Fort Hays State University in]
    parbreak()
    [Partial Fulfillment of the Requirements for]
    parbreak()
    [the Degree#if has(get("degree")){[ of #get("degree")]}]
    v(42pt)
    if has(name){[by];parbreak();name}
    if has(get("prior_degree")){parbreak();get("prior_degree")}
  }))
  if work and (has(get("advisor")) or has(get("graduate_dean")) or has(get("date"))){
    v(24pt)
    grid(columns:(1fr,1fr),gutter:20pt,
      {
        [Date]
        v(22pt)
        line(length:100%,stroke:.5pt)
        if has(get("date")){get("date")}
      },{
        [Approved]
        v(22pt)
        line(length:100%,stroke:.5pt)
        if has(get("advisor")){get("advisor");parbreak()}
        [Major Professor]
        v(22pt)
        line(length:100%,stroke:.5pt)
        if has(get("graduate_dean")){get("graduate_dean");parbreak()}
        [Dean of the Graduate School]
      })
  }
  if work{
    if has(get("committee")){
      pagebreak(weak:true)
      align(center,block(width:100%,upper(meta.title)))
      v(24pt)
      for m in get("committee").split(";").filter(s=>s!=""){
        v(26pt)
        line(length:100%,stroke:.5pt)
        m
        parbreak()
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(margin:(left:left-margin,right:1in,top:1in,bottom:1in),numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:50%)
    let front(t,b,listed:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if has(at("abstract")){front([ABSTRACT],{set par(first-line-indent:(amount:.5in,all:true));at("abstract")})}
    if has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"))}
    front([TABLE OF CONTENTS],{
      align(right,[Page])
      set par(leading:6pt,spacing:6pt)
      show outline.entry:it=>{
        if it.element.func()==heading and it.element.level==1 and it.element.supplement != [Appendix]{
          link(it.element.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,it.fill) #it.page()]))
        }else{it}
      }
      outline(title:none,depth:3)
    })
    context{
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len() > 0{front(t,outline(title:none,target:figure.where(kind:k)))}
      }
    }
    if has(at("appendix")){
      front([LIST OF APPENDICES],outline(title:none,target:heading.where(level:1,supplement:[Appendix])))
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      align(center,block(width:100%,upper(it.body)))
    }
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,[REFERENCES])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:12pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[APPENDIX #numbering("A",n):],supplement:[Appendix])
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        align(center,block(width:100%,[APPENDIX #context counter(heading).display("A"): #it.body]))
      }
      at("appendix")
    }
    if has(at("author-agreement")){
      pagebreak(weak:true)
      at("author-agreement")
    }
  }
}
