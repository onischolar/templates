#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:6pt,below:9pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:6pt,p.captions)
    }
    if p.note!=none{block(above:3pt,align(left,p.note))}
    p.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:m("title",d:"RGC CRF Research Details"),author:())
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:12pt,bottom-edge:0pt)
  set par(leading:2pt,spacing:4pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:8pt,below:4pt)
  set figure(gap:12pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:2pt,spacing:4pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:2pt,spacing:3pt)
  let stage=m("stage",d:"full")
  let part=m("document_part",d:"working")
  let work=part=="working"
  let pre=stage=="preliminary"
  let section(label,c,lvl:1)={heading(level:lvl,label);if has(c){c}}
  let bib()={
    heading(level:1,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:4pt)}
  }
  if work or part=="objectives"{
    section([Project Objectives],s("objectives"))
  }
  if (work and not pre) or part=="impact"{
    if work{pagebreak(weak:true)}
    section([Pathways to Impact Statement],s("impact"))
  }
  if work or part=="research"{
    if work{pagebreak(weak:true)}
    if pre{
      heading(level:1,[Proposed Outline of Research Plan and Methodology])
      if has(s("background")){s("background")}
      if has(s("body")){s("body")}
      section([Collaboration Plan],s("collaboration"))
      if has(s("figures")){s("figures")}
      bib()
    }else{
      heading(level:1,[Background of Research, Research Plan and Methodology])
      section([(a) Background of research],s("background"),lvl:2)
      section([(b) Research plan and methodology],s("body"),lvl:2)
    }
  }
  if not pre or not work{
    if part=="timetable" or (work and has(s("timetable"))){
      if work{pagebreak(weak:true)}
      section([Gantt chart],s("timetable"))
    }
    if part=="figures" or (work and has(s("figures"))){
      if work{pagebreak(weak:true)}
      if has(s("figures")){s("figures")}else{heading(level:1,[Diagrams, photos, charts and tables])}
    }
    if part=="references" or (work and has(s("bibliography"))){
      if work{pagebreak(weak:true)}
      bib()
    }
  }else if work{
    pagebreak(weak:true)
    section([Pathways to Impact Statement],s("impact"))
  }
  if part=="transfer" or (pre and work and has(s("transfer"))){
    if work{pagebreak(weak:true)}
    section([Technology Transfer Plan],s("transfer"))
  }
}
