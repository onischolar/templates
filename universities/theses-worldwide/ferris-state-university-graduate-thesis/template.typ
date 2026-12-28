#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes","illustrations","index").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let doctoral = get("document_kind")=="dissertation"
  let kind = if doctoral{[dissertation]}else{[thesis]}
  let names = if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:1in)
  let font-choice=get("body_font",d:"serif")
  let body-size=if font-choice=="arial"{10pt}else{12pt}
  set text(font:if font-choice=="calibri"{("Calibri",)+latin-sans}else if font-choice=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif},size:body-size,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading: body-size, spacing: body-size, first-line-indent: 0pt, justify: false)
  show heading: set text(size: body-size, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width: 100%, above: 2 * body-size, below: body-size, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(size: body-size, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: body-size, weight: "regular")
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
  show figure.caption:c=>context{
    if c.kind in (table,image){
      block(width:100%,sticky:true,{
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
        align(left,[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}]#linebreak()#emph(c.body)])
      })
    }else{c}
  }
  align(center,block(width:100%,{
    v(1in)
    upper(meta.title)
    if names.len() > 0{v(20pt);[by];parbreak();names.join(linebreak())}
    v(1fr)
    [This #kind is submitted in partial fulfillment of the requirements for the degree of]
    if has(get("degree")){parbreak();get("degree")}
    v(1fr)
    [Ferris State University]
    if has(get("department")){parbreak();get("department")}
    if has(get("college")){parbreak();get("college")}
    if has(get("date")){parbreak();get("date")}
    v(40pt)
  }))
  if work{
    if has(get("copyright_year")){
      pagebreak(weak:true)
      align(center+bottom,block(width:100%,[© #get("copyright_year") #names.join(", ")#linebreak()All Rights Reserved]))
    }
    pagebreak(weak:true)
    align(center,block(width:100%,{
      v(1in)
      upper(meta.title)
      if names.len() > 0{v(12pt);[by];parbreak();names.join(linebreak())}
      v(12pt)
      [Has been approved]
      if has(get("date")){parbreak();get("date")}
    }))
    v(28pt)
    align(center,block(width:72%,{
      set align(left)
      [APPROVED:]
      v(12pt)
      if has(get("advisor")){get("advisor");parbreak()}
      [Committee Chair]
      for m in get("committee").split(";").filter(s=>s!=""){
        v(12pt)
        m
        parbreak()
        [Committee Member]
      }
      if has(get("program_director")){
        v(20pt)
        [ACCEPTED:]
        parbreak()
        get("program_director")
        if has(get("department")){parbreak();get("department")}
      }
    }))
    pagebreak(weak:true)
    counter(page).update(1)
    set page(margin:(left:1in,right:1in,top:1in,bottom:1.25in),numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:10%)
    let front(t,b,listed:true)={
      pagebreak(weak:true)
      v(1in)
      heading(level:1,numbering:none,outlined:listed,t)
      b
    }
    if has(at("abstract")){front([ABSTRACT],at("abstract"),listed:false)}
    if has(at("dedication")){front([DEDICATION],at("dedication"),listed:false)}
    if has(at("acknowledgements")){front([ACKNOWLEDGMENTS],at("acknowledgements"),listed:false)}
    front([TABLE OF CONTENTS],{
      set par(leading:0pt,spacing:12pt)
      align(right,[Page])
      show outline.entry:it=>{
        if it.element.func()==heading and it.element.level==1{
          link(it.element.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,it.fill) #it.page()]))
        }else{it}
      }
      outline(title:none,depth:3)
    },listed:false)
    context{
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len() > 0{front(t,outline(title:none,target:figure.where(kind:k)))}
      }
    }
    if has(at("illustrations")){front([LIST OF ILLUSTRATIONS],at("illustrations"))}
    if has(at("abbreviations")){front([LIST OF SYMBOLS],at("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",footer:context align(center,counter(page).display("1")))
    set par(first-line-indent:(amount:.5in,all:true))
    set heading(numbering:none,outlined:true)
    show heading.where(level:1):set heading(numbering:n=>[CHAPTER #n:],supplement:[Chapter])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      v(1in)
      align(center,block(width:100%,{
        if it.numbering!=none{context counter(heading).display(it.numbering);[ ]}
        upper(it.body)
      }))
    }
    at("body")
    if has(at("endnotes")){heading(level:1,numbering:none,[ENDNOTES]);at("endnotes")}
    if has(at("bibliography")) or has(at("bib_manual")){
      heading(level:1,numbering:none,[REFERENCES])
      if has(at("bibliography")){render-bib(at("bibliography"),hanging-indent:.5in,leading:if doctoral{0pt}else{body-size},entry-spacing:body-size)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>[APPENDIX #numbering("A",n):],supplement:[Appendix])
      show heading.where(level:1):it=>{
        pagebreak(weak:true)
        align(center+horizon,block(width:100%,{
          context [APPENDIX #counter(heading).display("A")]
          parbreak()
          upper(it.body)
        }))
        pagebreak(weak:true)
      }
      at("appendix")
    }
    if has(at("index")){heading(level:1,numbering:none,[INDEX]);at("index")}
  }
}
