#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let get(k,default:"") = {
    let value = meta.at(k,default:default)
    if value in (none,"") { default } else { value }
  }
  let part(k) = slots.at(k,default:[])
  let has(x) = x not in (none,"",[],[ ])
  let present(k) = has(part(k))
  let authors = if meta.is_blind { () } else { meta.authors.map(a=>a.name) }
  let owner = authors.join(", ")
  let mode = get("degree_type",default:"phd")
  let doctoral = mode in ("phd","edd","professional")
  let school = upper(get("school"))
  let program = upper(get("program"))
  let degree = if mode=="phd" { "DOCTOR OF PHILOSOPHY" } else if mode=="edd" { "DOCTOR OF EDUCATION" } else if mode=="ma" { "MASTER OF ARTS" } else if mode=="ms" { "MASTER OF SCIENCE" } else {
    let prefix = if doctoral {"DOCTOR OF"} else {"MASTER OF"}
    if has(program) { prefix+" "+program } else { prefix }
  }
  let faculty = if mode=="phd" {"GRADUATE SCHOOL"} else if mode=="edd" {"ROSSIER SCHOOL OF EDUCATION"} else {school}
  let month = if get("month") in ("","unspecified") {""} else {get("month")}
  let size = if get("body_size")=="11" {11pt} else {12pt}
  let lead = size*1.3
  let line = 2*size
  let single = 1.5pt
  let page-align = bottom + if get("folio_align")=="right" {right} else {center}
  let has-bib = present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let significant = ("epigraph","dedication","acknowledgements","abbreviations","abstract","preface","introduction","body","glossary","appendix").any(present) or has-bib
  let compact(c) = {
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    c
  }
  let leaf() = pagebreak(weak:true)
  set document(title:meta.title,author:authors,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,lang:"en",region:"US",size:size,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,{
    set text(size:12pt,weight:"regular")
    set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:false)
    align(center,{
      v(62pt)
      meta.title
      if has(get("subtitle")) {
        v(12pt)
        get("subtitle")
      }
      v(27pt)
      [by]
      if has(owner) {
        v(27pt)
        owner
      }
      v(95pt)
      [A #if doctoral { [Dissertation] } else { [Thesis] } Presented to the]
      linebreak()
      [FACULTY OF THE USC#if has(faculty) {[ #faculty]}]
      linebreak()
      [UNIVERSITY OF SOUTHERN CALIFORNIA]
      linebreak()
      [In Partial Fulfillment of the]
      linebreak()
      [Requirements for the Degree]
      linebreak()
      degree
      if mode in ("phd","ma","ms") and has(program) {
        linebreak()
        [(#program)]
      }
      if has(month) or has(get("year")) {
        v(79pt)
        [#month #get("year")]
      }
    })
    if has(owner) {
      v(1fr)
      grid(columns:(1fr,1fr),gutter:12pt,align:(left+bottom,right+bottom),[Copyright#if has(get("year")){[ #get("year")]}],owner)
      v(16pt)
    }
  })
  let major(t,listed:true) = heading(level:1,numbering:none,outlined:listed,t)
  show heading: it=>block(width:100%,sticky:true,above:lead,below:lead,{
    set text(size:size,weight:if it.level==1 {"bold"} else {"regular"})
    set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
    align(if it.level==1 {center}else{left},it)
  })
  let preliminary(k,heading-name) = if present(k) {
    major(heading-name)
    part(k)
    leaf()
  }
  let contents(t,selector,listed:true) = context {
    if query(selector).len()>0 {
      major(t,listed:listed)
      compact(outline(title:none,target:selector,depth:5,indent:18pt))
      leaf()
    }
  }
  if significant {
    set page(numbering:"i",footer:auto,number-align:page-align,footer-descent:24pt)
    counter(page).update(2)
    preliminary("epigraph",[Epigraph])
    preliminary("dedication",[Dedication])
    preliminary("acknowledgements",[Acknowledgements])
    {
      major([TABLE OF CONTENTS],listed:false)
      set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
      show outline.entry.where(level:1): it=>block(above:size,below:single,it)
      outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt)
      leaf()
    }
    contents([List of Tables],figure.where(kind:table,outlined:true))
    contents([List of Figures],figure.where(kind:image,outlined:true))
    preliminary("abbreviations",[Abbreviations])
    preliminary("abstract",[Abstract])
    preliminary("preface",[Preface])
    if present("introduction") or present("body") or present("glossary") or has-bib or present("appendix") {
      set page(numbering:"1",footer:auto,number-align:page-align,footer-descent:24pt)
      counter(page).update(1)
      set heading(numbering:"1.1",supplement:[Chapter])
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show footnote.entry: it=>compact(it)
      set figure(gap:7pt)
      show figure:set block(above:line,below:line)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption: it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table {left}else{center},compact(it)))
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set table(align:left+top)
      let sequence(c)=if c.has("children"){c.children}else{(c,)}
      let is-major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
      let chapters(c)={
        for x in sequence(c){
          if is-major(x){leaf()}
          x
        }
      }
      if present("introduction"){
        set heading(numbering:none)
        if not sequence(part("introduction")).any(is-major){major([Introduction])}
        part("introduction")
        leaf()
      }
      if present("body"){
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let ns=n.pos()
          if ns.len()==1 {[Chapter #ns.first():]} else {numbering("1.1",..ns)}
        },supplement:[Chapter])
        chapters(part("body"))
      }
      if present("glossary"){
        leaf()
        major([Glossary])
        part("glossary")
      }
      if has-bib{
        leaf()
        major(if get("bib_title")=="bibliography" {[Bibliography]} else {[References]})
        render-bib(part("bibliography"),size:size,leading:single,entry-spacing:lead,hanging-indent:36pt)
      }
      if present("appendix"){
        leaf()
        major([Appendices])
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let ns=n.pos()
          if ns.len()==1 {[Appendix #numbering("A",ns.first()):]}else{numbering("A.1",..ns)}
        },supplement:[Appendix])
        // The section group is followed directly by the first appendix.
        for x in sequence(part("appendix")){
          x
        }
      }
    }
  }
}
