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
  let position = get("pagination",d:"upper-right")
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in))
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading: 12pt, spacing: 12pt, first-line-indent: 0pt, justify: false)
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
    v(1.5in)
    upper(meta.title)
    v(1fr)
    {
      set par(leading:0pt,spacing:0pt)
      [A Thesis Submitted to the Graduate School]
      linebreak()
      [in Partial Fulfillment of the Requirements]
      linebreak()
      [for the Degree of]
      if has(get("degree")){linebreak();get("degree")}
    }
    v(1fr)
    if has(name){name}
    v(1fr)
    [Pittsburg State University]
    parbreak()
    [Pittsburg, Kansas]
    if has(get("date")){parbreak();get("date")}
  }))
  if work{
    pagebreak(weak:true)
    align(center,block(width:100%,{
      v(1.5in)
      upper(meta.title)
      v(36pt)
      if has(name){name}
    }))
    v(60pt)
    [APPROVED:]
    let sig(t,s)={
      v(26pt)
      grid(columns:(1.5in,1fr),gutter:8pt,t,line(length:100%,stroke:.5pt),[],s)
    }
    sig([Thesis Advisor],get("advisor"))
    let members=get("committee").split(";").filter(s=>s!="")
    for i in range(calc.max(2,members.len())){sig([Committee Member],if i < members.len(){members.at(i)}else{""})}
    pagebreak(weak:true)
    set page(margin:(left:1.5in,right:1in,top:1in,bottom:1.4in),numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:14%)
    let front(t,b,listed:true)={
      pagebreak(weak:true)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if has(at("acknowledgements")){front([ACKNOWLEDGEMENTS],at("acknowledgements"),listed:false)}
    if has(at("abstract")){
      pagebreak(weak:true)
      align(center,block(width:100%,{
        upper(meta.title)
        v(24pt)
        [An Abstract of the Thesis by]
        if has(name){parbreak();name}
      }))
      v(24pt)
      set par(first-line-indent:(amount:.5in,all:true))
      at("abstract")
    }
    front([TABLE OF CONTENTS],{
      grid(columns:(1fr,auto),[CHAPTER],[PAGE])
      set par(leading:2pt,spacing:4pt)
      show outline.entry:it=>{
        if it.element.func()==heading and it.element.level==1 and it.element.supplement != [Appendix]{
          link(it.element.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,it.fill) #it.page()]))
        }else{it}
      }
      outline(title:none,depth:3)
    },listed:false)
    context{
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len() > 0{front(t,outline(title:none,target:figure.where(kind:k)),listed:false)}
      }
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(margin:(left:1.5in,right:1in,top:if position=="lower-center"{1in}else{1.4in},bottom:if position=="lower-center"{1.4in}else{1in}),numbering:"1",header:context{
      if position != "lower-center" and not query(metadata.where(value:"pitt-appendix-separator")).any(m=>m.location().page()==here().page()){
        align(if position=="upper-center"{center}else{right},counter(page).display("1"))
      }
    },footer:context{
      if position=="lower-center" and not query(metadata.where(value:"pitt-appendix-separator")).any(m=>m.location().page()==here().page()){
        align(center,counter(page).display("1"))
      }
    },header-ascent:20%)
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):set heading(numbering:"I.",supplement:[Chapter])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      v(24pt)
      align(center,block(width:100%,{
        if it.numbering!=none{context [CHAPTER #counter(heading).display("I")];v(24pt)}
        upper(it.body)
      }))
      v(24pt)
    }
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,if has(get("reference_title")){get("reference_title")}else{[REFERENCES]})
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:12pt,entry-spacing:12pt)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      metadata("pitt-appendix-separator")
      {
        show heading:it=>align(center+horizon,block(width:100%,it.body))
        heading(level:1,numbering:none,[APPENDIX])
      }
      pagebreak(weak:true)
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[Appendix #numbering("A",n):],supplement:[Appendix])
      show heading.where(level:1):it=>{pagebreak(weak:true);align(center,block(width:100%,[Appendix #context counter(heading).display("A"): #it.body]))}
      at("appendix")
    }
  }
}
