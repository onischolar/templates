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

  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:30mm),header:none,footer:none,numbering:none)
  ce([复旦大学高等学历继续教育本科生毕业论文（设计）开题报告],n:15pt,f:hei,w:"bold",l:21pt)
  v(13pt)
  let field(c)=paint(c,n:10.5pt,l:15pt)
  table(columns:(37mm,39mm,33mm,41mm),stroke:.55pt,inset:(x:5pt,y:10pt),align:center+horizon,
    field([姓名]),field(nm.join("、")),field([性别]),field(p("sex")),
    field([学号/准考证号]),field(p("student_id")),field([联系电话]),field(p("phone")),
    field([专业]),field(g("major")),field([指导教师]),field(p("advisor")),
    field([研究方向]),table.cell(colspan:3,field(g("direction"))),
    field([论文（设计）题目]),table.cell(colspan:3,field(meta.title)))
  let in-frame(c)=block(width:100%,breakable:true,stroke:(x:.55pt,bottom:.55pt),inset:(x:7pt,y:8pt),above:0pt,below:0pt,c)
  in-frame({
    block(above:0pt,below:6pt,sticky:true,field([开题报告：]))
    slots.body
    if q("bibliography") not in ([],none){v(8pt);render-bib(q("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)}
  })
  in-frame({
    ce([研究进度及具体时间安排],n:11pt,w:"bold",l:16pt)
    v(7pt)
    table(columns:(1fr,2.3fr),stroke:.55pt,align:center+horizon,inset:(x:5pt,y:7pt),field([起止日期]),field([主要研究内容]))
    q("timeline");if q("timeline")==[]{v(25pt)}
  })
  if not blind{in-frame({field([指导教师对课题报告的意见：]);q("advisor-opinion");v(22pt);align(right,field([指导教师签名：　　　　　年　　月　　日]))})}

}
