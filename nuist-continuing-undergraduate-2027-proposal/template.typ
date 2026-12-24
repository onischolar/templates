#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let nm=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let q(k)=slots.at(k,default:[])
  let face=latin-serif+zh-serif
  let hei=zh-strong
  let fa=zh-fangsong
  let paint(c,n:12pt,f:face,w:"regular",l:18pt,i:0pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:i,leading:l - n,spacing:l - n,justify:false);c
  }
  let ce(c,..a)=align(center,paint(c,..a))
  set document(title:meta.title,author:nm)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:it=>block(above:6pt,below:5pt,sticky:true,paint(it,n:12pt,f:hei,w:"bold",l:18pt))
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)

  set page(paper:"a4",margin:(top:24mm,bottom:24mm,left:25mm,right:25mm),header:none,footer:none,numbering:none)
  ce([南京信息工程大学高等学历继续教育本科毕业论文（设计）],n:16pt,f:hei,w:"bold",l:22pt)
  v(8pt);ce([开题报告],n:20pt,f:hei,w:"bold",l:25pt);v(14pt)
  let field(c)=paint(c,n:11pt,l:15pt)
  let project=g("study_type")
  table(columns:(23mm,57mm,23mm,57mm),stroke:.65pt,inset:(x:5pt,y:8pt),align:center+horizon,
    field([教学点]),field(p("campus")),field([专　业]),field(g("major")),
    field([学生姓名]),field(nm.join("、")),field([学　号]),field(p("student_id")),
    field([班　级]),field(p("class_name")),field([论文性质]),field([#if project=="毕业论文"{[☑]}else{[□]}毕业论文　#if project=="毕业设计"{[☑]}else{[□]}毕业设计]),
    field([指导教师]),field(p("advisor")),field([职　称]),field(p("teacher_title")),
    field([论文题目]),table.cell(colspan:3,field(meta.title)))
  let box(label,c,min:22pt)=block(width:100%,stroke:(x:.65pt,bottom:.65pt),above:0pt,below:0pt,breakable:true,inset:(x:7pt,y:9pt),{
    block(sticky:true,above:0pt,below:8pt,paint(label,n:12pt,w:"bold",l:17pt))
    c
    if c==[]{v(min)}
  })
  box([1．选题的目的和意义（不少于 500 字）],slots.body)
  box([2．国内外研究现状（不少于 500 字）],q("literature-review"))
  box([3．研究内容（不少于 1000 字）],q("study-content"))
  box([4．实施方案、进度安排及预期效果],q("timeline"))
  box([5、已查阅文献],if q("bibliography") not in ([],none){render-bib(q("bibliography"),size:11pt,leading:5pt,entry-spacing:5pt)})
  if not blind{
    box([指导教师意见],{q("advisor-opinion");block(width:100%,above:0pt,below:0pt,breakable:false,{v(22pt);align(right,[指导教师签名：　　　　　]);v(8pt);align(right,[年　　月　　日])})})
    box([继续教育学院审查意见],{q("college-opinion");block(width:100%,above:0pt,below:0pt,breakable:false,{v(17pt);[□同意　□不同意　该生开题。];v(14pt);align(right,[学院负责人签名（公章）：　　　　　]);align(right,[年　　月　　日])})})
  }

}
