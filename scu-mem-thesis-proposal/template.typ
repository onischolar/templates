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
  let sheet=(paper:"a4",margin:(left:26mm,right:17mm,y:25.4mm),numbering:none,header:none,footer:none)
  let footer=context align(right,text(counter(page).display("1"),size:10.5pt))
  set text(size:12pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
  page(..sheet,footer:footer,{
    v(101pt);cent([四 川 大 学],36pt)
    v(45pt);cent([博（硕）士研究生学位论文开题报告],25pt)
    v(121pt)
    let rows=(([姓　名],names.join("、")),([学　号],field("student_id")),([学　院],field("school")),([专　业],get("major")),([研究方向],get("research")),([指导教师],field("mentor")),([入学时间],field("admission")))
    align(center,grid(columns:(115pt,195pt),row-gutter:17pt,align:center+horizon,
      ..rows.map(((a,c))=>(text(a,size:16pt,weight:"bold"),block(width:100%,align(center,text(c,size:16pt))))).flatten()))

  })
  set page(..sheet,footer:footer)
  let section(t,c,min:38pt)=block(width:100%,stroke:.6pt,inset:8pt,breakable:true,above:0pt,below:0pt,{
    block(sticky:true,text(t,weight:"bold",font:zh-serif))
    c
    if c in (none,[]){v(min)}
  })
  v(12pt);align(center,if field("date")==""{[年　月　日]}else{field("date")});v(25pt)
  section([论文题目],align(center,text(meta.title,size:16pt)))
  if slot("basis")!=[]{pagebreak(weak:true);section([选题依据（简述课题的研究意义、国内外研究现状及发展趋势）],slot("basis"));pagebreak(weak:true)}
  else{section([选题依据（简述课题的研究意义、国内外研究现状及发展趋势）],[],min:67pt)}
  section([研究方案],slots.body)
  section([研究进度及时间安排],slot("schedule"),min:68pt)
  if slots.bibliography not in (none,[]){
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt))
  }
  let check(k,i)=if str(get(k))==str(i){[√]}else{[]}
  table(columns:(76pt,1fr,1fr,1fr,1fr,1fr,1fr,1fr),stroke:.6pt,inset:5pt,align:center+horizon,
    table.cell(rowspan:2,[]),table.cell(colspan:5,[论文选题来源]),table.cell(colspan:2,[论文选题分类]),
    [国家级科研项目],[省部级科研项目],[地方政府科研项目],[横向课题],[自选课题],[基础研究],[应用研究],
    [博（硕）士论文],..range(1,6).map(i=>check("subject_source",i)),..range(1,3).map(i=>check("subject_class",i)),
  )
  if not blind{
    section([指导教师意见：],{slot("mentor-review");v(55pt);align(right,[指导教师签名：  年　月　日])})
    section([教研室（研究组）意见：],{slot("group-review");v(55pt);align(right,[教研室（研究组）主任签名：  年　月　日])})
    section([学院意见：],{slot("school-review");v(55pt);align(right,[主管院长签名：  学院盖章：  年　月　日])})
  }
}
