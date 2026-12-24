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
  let gridtitle(t)=block(sticky:true,below:6pt,b(t))
  let framed(title,content,min-height)=block(width:100%,breakable:true,stroke:.5pt,inset:(x:5pt,y:6pt),above:0pt,below:0pt,{
    gridtitle(title)
    block(height:auto,{content; if content==[]{v(min-height)}})
  })
  set page(paper:"a4",margin:(x:25mm,y:25mm),header:none,footer:none,numbering:none)
  text([附件 5],size:10.5pt)
  v(19pt)
  align(center,text([海南热带海洋学院毕业设计（论文）中期报告],size:16pt,weight:"bold",font:zh-sans))
  v(13pt)
  pad(left:24pt,grid(columns:(44%,56%),[二级学院：#field("school")],[专业：#field("major")]))
  v(4pt)
  block(below:0pt,table(columns:(46pt,66pt,60pt,91pt,32pt,53pt,59pt,1fr),stroke:.75pt,inset:(x:5pt,y:9pt),
    [班级],field("student_class"),[学生姓名],block({set par(justify:false);names.join("、")}),box([学号],width:24pt),field("student_id"),[指导教师],field("advisor"),
  ))
  block(width:100%,stroke:.75pt,inset:5pt,above:0pt,below:0pt,[设计（论文）名称：#meta.title])
  framed([课题的主要任务：],slot("tasks"),49pt)
  framed([1、简述开题以来所做的具体工作和取得的进展或成果],{slots.body; if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)}},81pt)
  framed([2、下一步的主要研究任务，具体设想与安排],slot("future-plan"),70pt)
  framed([3、存在的具体问题],slot("problems"),71pt)
  if not blind{
    framed([4、指导教师对该生前期研究工作的评价],{
      slot("advisor-opinion")
      v(68pt)
      align(right,[指导教师签名：　　　　　　 \ 日　期：　　　年　月　日])
    },0pt)
  }
}
