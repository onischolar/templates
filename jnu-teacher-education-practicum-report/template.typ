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
  let sheet=(paper:"a4",margin:(x:25mm,y:25.4mm),numbering:none,header:none,footer:none)
  set text(size:15pt)
  page(..sheet,{
    text([附件2：],size:14pt)
    align(center,image("official-wordmark.jpeg",width:168.65pt))
    v(47pt);cent([文学院师范教育实习报告],26pt)
    v(43pt)
    let entries=(
      ([实 习 名 称：],underline([师范教育实习])),([实 习 性 质：],underline([教育实习])),
      ([实 习 时 间：],field("time")),([实 习 地 点：],field("location")),
      ([学 生 姓 名：],names.join("、")),([学　　　号：],field("student_id")),
      ([学　　　系：],field("department")),([专　　　业：],field("major")),
      ([校 内 导 师：],field("mentor")),
    )
    align(center,grid(columns:(108pt,220pt),row-gutter:29pt,align:left+horizon,
      ..entries.map(((a,b))=>(a,block(width:100%,b))).flatten()))
    v(24pt)
    align(center,[暨南大学教务处  #field("date")])
  })
  page(..sheet,{
    v(165pt)
    cent([填写说明],22pt)
    v(35pt)
    set text(size:14pt)
    enum(
     [暨南大学文学院师范教育实习报告适用于文学院本科师范教育实习。],
     [实习名称应严格按照本科实习教学计划、实习教学大纲填写。],
     [实习性质按教学安排填写。],
     [实习时间是指实习的起止日期。],
     [报告由实习学生本人填写，成绩与意见由对应的单位与教师填写。],
    )
  })
  set page(..sheet,footer:context align(center,text(size:9pt,counter(page).display("1"))))
  counter(page).update(3)
  v(20pt)
  block(stroke:.65pt,inset:10pt,breakable:true,{
    b([实习学生自我鉴定：要求对实习的主要内容、本人学习与工作的表现、收获与体会、以及存在的问题等方面进行总结。（不少于2000字）])
    parbreak()
    slots.body
    if slots.body==[]{v(40pt)}
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
  })
  if not blind{
    pagebreak(weak:true)
    let row(t,c,s)=(
      table.cell(breakable:true,align:center+top,v(14pt)+t),
      table.cell(breakable:true,{c;if c==[]{v(62pt)};text(size:12pt,s)}),
    )
    table(columns:(26pt,1fr),stroke:.65pt,inset:7pt,align:left+top,
      ..row([实 \ 习 \ 单 \ 位 \ 考 \ 核 \ 意 \ 见],slot("unit-review"),[负责人签字： \ 成绩评定（百分制）：#field("unit_grade")　　（单位盖章） \ 年　 月　 日]),
      ..row([校 \ 内 \ 导 \ 师 \ 考 \ 核 \ 意 \ 见],slot("mentor-review"),[成绩评定（百分制）：#field("mentor_grade")　　指导教师签字： \ 年　 月　 日]),
      ..row([学 \ 系 \ 意 \ 见],slot("department-review"),[负责人签字： \ （单位盖章） \ 年　 月　 日]),
      ..row([学 \ 院 \ 意 \ 见],slot("school-review"),[负责人签字： \ （单位盖章） \ 年　 月　 日]),
    )
  }
}
