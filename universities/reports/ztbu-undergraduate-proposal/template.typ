#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k,default:"")
  let p(k) = if named { g(k) } else { "" }
  let design = g("proposal_type") == "design"
  let face = zh-serif + latin-serif
  let lead = 5.5pt
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:30mm,top:24mm,bottom:29mm),numbering:"1",
    number-align:center+bottom, footer-descent:9pt)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:2em,all:true))
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.caption: set text(size:10.5pt)
  show heading.where(level:1): set text(font:zh-sans,size:12pt)
  show heading.where(level:2): set text(font:face,size:12pt,weight:"bold")
  show heading: set block(above:5.5pt,below:5.5pt)
  show heading: set par(first-line-indent:(amount:2em,all:true))
  align(center,text(size:16pt,weight:"bold",[郑州工商学院]))
  v(3pt)
  align(center,text(size:16pt,weight:"bold",
    if design {[本科毕业设计开题报告]} else {[本科毕业论文开题报告]}))
  v(4pt)
  {
    set par(first-line-indent:0pt)
    table(columns:(21mm,1fr,21mm,1fr,20mm,1fr),stroke:.55pt,
      inset:4.5pt,align:center+horizon,
      [学　院],p("college"),[指导教师],p("instructor"),[职　称],p("instructor_rank"),
      [学　号],p("student_code"),[学生姓名],names.join("、"),[专业班级],p("major_class"),
      table.cell(colspan:2,if design {[毕业设计题目]} else {[毕业论文题目]}),
      table.cell(colspan:4,meta.title))
  }
  block(width:100%,stroke:.55pt,inset:7pt,breakable:true,{
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1 { numbering("一、",a.first()) }
      else if a.len()==2 { numbering("（一）",a.last()) }
      else { numbering("1.1",..a) }
    })
    slots.body
    if slots.bibliography!=none {
      heading(numbering:none)[主要参考文献]
      render-bib(slots.bibliography)
    }
    if "appendix" in slots { slots.appendix }
    v(1fr)
  })
  if named {
    pagebreak(weak:true)
    block(width:100%,stroke:.55pt,inset:7pt,{
      v(142mm)
      line(length:100%,stroke:.5pt)
      v(3pt)
      block[指导教师意见：]
      if "instructor-opinion" in slots { slots.at("instructor-opinion") }
      else { v(30mm) }
      align(right,[指导教师签名：　　　　　　　　　])
      align(right,[年　　　 月　　　 日])
    })
  }
}
