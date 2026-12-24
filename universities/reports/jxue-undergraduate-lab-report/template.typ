#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let p(k)=if named {get(k)} else {""}
  let s(k)=slots.at(k,default:[])
  let song=zh-serif+latin-serif
  let rule=1pt
  let span(n,t)=table.cell(colspan:n,t)
  let section(t,k)=if k in slots {
    block(sticky:true,text(weight:"bold",t))
    s(k)
  }
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:19mm,y:20mm),header:none,footer:none)
  set text(font:song,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  show heading:set text(font:song,weight:"bold")
  show heading:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  table(columns:(.84fr,.88fr,.74fr,1.16fr,.87fr,.44fr,.87fr,.67fr),stroke:rule,align:center+horizon,inset:5.4pt,
    [姓名],block(inset:(top:4pt,bottom:4pt),align(center+horizon,[#names.join("、")])),[学号],p("student_code"),[实验日期],span(3,p("lab_date")),
    [院系],span(2,block(height:17pt,align(center+horizon,p("department")))),[班级],span(4,p("class_name")),
    text(size:8pt,[实验出勤#linebreak()操作得分]),span(2,p("operation_score")),[实验报告得分],span(2,p("report_score")),[实验总分],p("total_score"),
    span(8,align(left,[实验名称：#meta.title])))
  block(width:100%,stroke:rule,breakable:true,inset:7pt,above:0pt,{
    section([实验目的], "experiment-objective")
    section([实验原理], "experiment-principle")
    section([实验器材], "experiment-equipment")
    slots.body
    if slots.bibliography!=none {render-bib(slots.bibliography)}
    if "appendix" in slots {slots.appendix}
    section([实验总结], "experiment-summary")
  })
  if named {
    v(12pt)
    block(breakable:false,width:100%,{
      [评语：]
      s("teacher-review")
      if "teacher-review" not in slots {v(22pt)}
      align(right,[教师：　　　　　　　年　　月　　日])
    })
  }
}
