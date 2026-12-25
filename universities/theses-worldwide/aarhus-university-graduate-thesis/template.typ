#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k) = {
    let v = meta.at(k,default:"")
    if v == none { "" } else { v }
  }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(x => x != "") } else { () }
  let work = ("abstract","abstract-da","preface","publications","additional-publications","thesis-details","acknowledgements","body","bibliography","appendix").any(has)
  show: oni-academic-defaults
  show: oni-figures
  set document(title: if meta.title in (none,"",[]) { [Aarhus University PhD Dissertation] } else { meta.title },author:names)
  set text(font: ("Calibri",) + latin-sans,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(justify:true,leading:6pt,spacing:6pt)
  show link: set text(fill:black)
  if work and val("cover_mode") != "omit" {
    {
      set page(fill:rgb("#808285"),margin:(left:14mm,right:14mm,top:18mm,bottom:14mm))
      set text(fill:white)
      set par(justify:false,leading:6pt)
      v(1fr)
      line(length:50mm,stroke:4pt+white)
      v(6mm)
      text(size:15pt,weight:"bold",[PHD DISSERTATION])
      v(4mm)
      text(size:22pt,meta.title)
      if names.len()>0 { v(6mm); text(size:14pt,names.join(", ")) }
      v(1fr)
      text(size:13pt,[AARHUS UNIVERSITY])
      if val("department")!="" { linebreak(); text(size:10pt,val("department")) }
    }
    pagebreak(weak:true)
  }
  set page(numbering:if work { "i" } else { none },number-align:center+bottom)
  {
    set par(justify:false,leading:6pt)
    v(23mm)
    line(length:100%,stroke:6pt)
    v(3pt)
    line(length:100%,stroke:1.5pt)
    block(inset:7pt,text(size:24pt,weight:"bold",meta.title))
    line(length:100%,stroke:1.5pt)
    v(3pt)
    line(length:100%,stroke:6pt)
    v(15mm)
    align(center,{
      text(size:22pt,weight:"bold",[PhD Dissertation])
      if names.len()>0 { v(6mm); text(size:22pt,weight:"bold",names.join(", ")) }
      if val("submitted")!="" { v(5mm); text(size:14pt,weight:"bold",val("submitted")) }
    })
    v(1fr)
    if has("cover-logo") {
      {
        show figure: set figure(numbering:none)
        show figure: set align(left)
        show figure.caption: _ => none
        s("cover-logo")
      }
    } else { text(size:12pt,weight:"bold",[AARHUS UNIVERSITY]) }
    if val("department")!="" { block(text(size:9pt,val("department"))) }
    v(9mm)
    // A title-only manuscript has just the inner title page.
  }
  if work {
    pagebreak(weak:true)
    {
      set par(justify:false,leading:5pt,spacing:5pt)
      let rows = ()
      if val("submitted")!="" { rows += ([Thesis submitted:],val("submitted")) }
      if named and val("supervisor")!="" { rows += ([PhD Supervisor:],val("supervisor")) }
      if named and val("cosupervisor")!="" { rows += ([Co-PhD Supervisor:],val("cosupervisor")) }
      if named and val("committee")!="" {
        rows += ([Assessment Committee:],val("committee").split(regex(";\s*")).filter(x => x!="").join(linebreak()))
      }
      if val("series")!="" { rows += ([PhD Series:],val("series")) }
      if rows.len()>0 { grid(columns:(auto,1fr),column-gutter:4mm,row-gutter:12pt,align:left+top,..rows) }
      v(21mm)
      if named and names.len()>0 { block([© Copyright by #names.join(", ")]) }
    }
    pagebreak(weak:true)
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold")
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:1):set block(above:0pt,below:18pt)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    show heading.where(level:2):set text(size:12pt,weight:"regular")
    show heading.where(level:2):set block(above:18pt,below:12pt)
    show heading.where(level:3):set text(size:12pt)
    show heading.where(level:3):set block(above:15pt,below:12pt)
    let section(k,t)=if has(k) {
      heading(level:1,numbering:none,t)
      s(k)
    }
    if has("abstract") {
      heading(level:1,numbering:none,[Abstract])
      s("abstract")
      if meta.keywords_list.len()>0 { block([*Keywords:* #meta.keywords_list.join(", ")]) }
    }
    section("abstract-da",[Resumé])
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,[Contents])
      outline(title:none,depth:3)
    }
    if has("thesis-details") or has("publications") or has("additional-publications") {
      heading(level:1,numbering:none,[Thesis Details])
      let rows = ([Thesis Title:],meta.title)
      if names.len()>0 { rows += ([PhD Student:],names.join(", ")) }
      if named and val("supervisor")!="" { rows += ([Supervisors:],val("supervisor")) }
      if named and val("cosupervisor")!="" { rows += ([],val("cosupervisor")) }
      grid(columns:(35mm,1fr),column-gutter:4mm,row-gutter:5pt,align:left+top,..rows)
      if has("publications") { block([The main body of this thesis consists of the following papers.]); s("publications") }
      if has("additional-publications") { block([Additional publications]); s("additional-publications") }
      if has("thesis-details") { s("thesis-details") }
    }
    if named { section("preface",[Preface]); section("acknowledgements",[Acknowledgements]) }
    if has("body") or has("appendix") {
      set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
      show figure.where(kind:image):set figure(supplement:[Figure])
      show figure.where(kind:table):set figure(supplement:[Table])
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set text(size:10.5pt)
      show figure.caption:set par(justify:false,leading:4pt)
      show figure:set block(above:10pt,below:10pt)
      set table(inset:4pt,align:left+top)
      set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
      if has("body") {
        set par(spacing:16pt)
        show table.cell: set par(spacing:6pt)
        show figure.caption: set par(spacing:6pt)
        show footnote.entry: set par(spacing:6pt)
        s("body")
      }
      if has("appendix") {
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
        set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
        {
          set par(spacing:16pt)
          show table.cell: set par(spacing:6pt)
          show figure.caption: set par(spacing:6pt)
          show footnote.entry: set par(spacing:6pt)
          s("appendix")
        }
      }
    }
    if has("bibliography") {
      heading(level:1,numbering:none,[References])
      render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:5pt,hanging-indent:5mm)
    }
  }
}
