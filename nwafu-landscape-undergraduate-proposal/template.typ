#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:8pt,leading:8pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold"))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold")
  set page(paper:"a4",margin:(top:30mm,bottom:20mm,left:23.1mm,right:26.9mm),numbering:none,header:none,footer:none)
  let cen(c,n:18pt,w:"regular")=align(center,text(c,font:zh-sans+latin-serif,size:n,weight:w))
  v(34pt)
  align(right,pad(right:63pt,text([学号：#field("student_id")],size:14pt,weight:"bold")))
  v(80pt)
  align(center,grid(columns:(48pt,247pt),align:bottom,
    image("official-emblem.png",width:48pt),image("official-wordmark.png",width:247pt)))
  v(11pt)
  cen([#text(underline(get("cohort")),size:22pt) 届本科生毕业论文（设计）开题报告],w:"bold")
  v(49pt)
  cen([题目(中文)：#meta.title],n:16pt)
  v(98pt)
  align(center,block(width:58%,{
    set text(size:14pt)
    set par(justify:false)
    let labels=(
      ([学　　　院：],underline([风景园林艺术学院])),
      ([专　　　业：],field("major")),
      ([年 级 班 级：],field("student_class")),
      ([学 生 姓 名：],names.join("、")),
      ([指 导 教 师：],field("advisor")),
      ([协助指导教师：],block(width:57pt,stroke:(bottom:.45pt),field("coadvisor"))),
      ([开题论证日期：],block(width:57pt,stroke:(bottom:.45pt),field("date"))),
    )
    grid(columns:(102pt,1fr),row-gutter:17pt,..labels.flatten())
  }))
  pagebreak()
  v(11pt)
  cen([风景园林艺术学院本科生毕业论文开题报告],w:"bold")
  v(24pt)
  block(below:0pt,table(columns:(81pt,70pt,75pt,76pt,75pt,1fr),inset:(x:5pt,y:8pt),stroke:.5pt,align:left+horizon,
    table.cell(colspan:2,[论文（设计）题目]),table.cell(colspan:4,meta.title),
    [学生姓名],block({set par(justify:false);names.join("、")}),[专业班级],field("student_class"),[学号],field("student_id"),
    [指导教师姓名],field("advisor"),[职称],field("advisor_title"),[研究领域],field("field"),
  ))
  let cell(t,c,fill)=block(width:100%,breakable:true,above:0pt,below:0pt,stroke:.5pt,{
    block(width:100%,stroke:(bottom:.5pt),inset:(x:5pt,y:6pt),sticky:true,t)
    block(inset:(x:5pt,y:8pt),{c;if c==[]{v(fill)}})
  })
  cell([1.选题的目的和意义],slot("purpose"),152pt)
  cell([2.国内外研究现状以及参考文献],{
    slot("literature-review")
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)}
  },152pt)
  cell([3.研究（设计）内容],slots.body,78pt)
  cell([4.研究方法(思路)及技术路线],slot("methods"),126pt)
  cell([5.预期结果或初步框架],slot("outputs"),126pt)
  cell([6.进度安排],slot("schedule"),162pt)
  if not blind{
    cell([7.指导教师对论文(设计)的完成要求（任务）],slot("supervisor-tasks"),120pt)
    cell([8.指导教师意见：],{
      slot("advisor-opinion")
      v(100pt)
      align(center,[签名：　　　　　　 \ 年　　月　　日])
    },0pt)
  }
  v(8pt)
  text([说明：],size:14pt)
  text(size:10.5pt)[
    1. 填写开题报告前，请先与指导教师联系沟通，各项内容逐条认真填写，表达明确、严谨，符合科技论文规范。 \
    2. 打印成 A4 双面打印，于左侧装订成册。一式三份，指导教师签字后，一份自己保存、一份指导教师保存、一份开题结束后以班为单位交教学办。
  ]
}
