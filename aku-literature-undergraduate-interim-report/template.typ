#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:16pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:12pt,leading:12pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold",size:16pt))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold",font:zh-sans)
  let cent(c,s)=align(center,text(c,size:s,weight:"bold",font:zh-sans))
  set page(paper:"a4",margin:(x:27mm,y:25.4mm),numbering:none,header:none,footer:none)
  set text(size:12pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  align(center,text([安康学院本科毕业论文（设计）中期检查表],size:16pt,weight:"bold"))
  v(25pt)
  [二级学院：文学与传媒学院（盖章）　　专业班级：#field("class_name")]
  table(columns:(122pt,1fr,53pt,1fr),stroke:.6pt,inset:(x:5pt,y:8pt),align:center+horizon,
    [论文（设计）题目],table.cell(colspan:3,meta.title),
    [姓　名],names.join("、"),[学号],field("student_id"),
    [指导教师],field("mentor"),[职称],field("mentor_rank"),
    [计划完成时间],table.cell(colspan:3,if field("date")==""{[2027 年 5 月 18 日]}else{field("date")}),
  )
  set par(first-line-indent:(amount:2em,all:true))
  let sec(t,c)=block(width:100%,stroke:.6pt,inset:8pt,breakable:true,above:0pt,below:0pt,{
    block(sticky:true,text(t,weight:"bold"))
    c
    if c==[]{v(64pt)}
  })
  sec([按照进度安排应完成的任务：],slot("tasks"))
  sec([实际完成情况：],slots.body)
  sec([存在的问题与困难：],slot("problems"))
  if not blind{
    sec([指导教师意见：],{slot("mentor-opinion");v(49pt);align(right,[签字：　　　　　　  年　 月　 日])})
  }
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
}
