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
  set page(paper:"a4",margin:(left:31.75mm,right:20mm,y:25.4mm),numbering:none,header:none,footer:none)
  set text(size:10.5pt,font:zh-sans+latin-serif)
  set par(leading:8pt,spacing:8pt)
  v(16pt)
  align(center,text([宜宾学院实验报告],size:22pt,font:zh-sans))
  v(15pt)
  {
    set text(size:12pt)
    table(columns:(110.5pt,127.6pt,63.8pt,1fr),rows:auto,stroke:.5pt,align:center+horizon,inset:(x:5pt,y:9.85pt),
      [课程名称],get("course"),[课程号],get("course_code"),
      [专业],field("major"),[学号],field("student_id"),
      [年级班级],field("class_name"),[姓名],names.join("、"),
      [实验日期],field("date"),[实验室],field("lab"),
      [实验环境],table.cell(colspan:3,get("environment")),
    )
  }
  v(24pt)
  [#b([一、实验名称：])#meta.title]
  parbreak()
  block(sticky:true,b([二、实验目的和要求：]))
  if slot("purpose")==[]{v(75pt)}else{slot("purpose")}
  block(sticky:true,b([三、实验内容及步骤：]))
  slots.body
  if slots.body==[]{v(112pt)}
  block(sticky:true,b([四、实验总结和思考：]))
  slot("reflection")
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
}
