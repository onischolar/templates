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

  set page(paper:"a4",margin:(top:42mm,bottom:26mm,left:27.1mm,right:27.1mm),header:none,footer:none,numbering:none)
  v(38pt)
  ce([广州商学院高等学历继续教育本科毕业论文（设计）开题报告],n:13pt,w:"bold",l:20pt)
  v(19pt)
  let c(x)=paint(x,n:10.5pt,l:17pt)
  table(columns:(28mm,1fr,15mm,1fr,24mm,1fr),align:center+horizon,inset:(x:3pt,y:8pt),stroke:.5pt,
    c([学　院]),table.cell(colspan:2,c([继续教育学院])),c([专业年级]),table.cell(colspan:2,c([#g("major") #p("year")])),
    c([学生姓名]),c(nm.join("、")),c([学 号]),c(p("student_id")),c([指导教师]),c(p("advisor")),
    c([题　目]),table.cell(colspan:5,c(meta.title)))
  let group(label,x,blank:50pt)=block(width:100%,breakable:true,stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:6pt,y:7pt),above:0pt,below:0pt,{
    block(sticky:true,above:0pt,below:5pt,paint(label,n:11pt,w:"bold",l:16pt))
    x
    if x==[]{v(blank)}
  })
  group([本题目的意义及国内外研究状况：],slots.body)
  group([研究内容：],q("research-plan"))
  group([研究方法、手段及步骤：],q("method"),blank:75pt)
  group([参考文献：],if q("bibliography") not in ([],none){render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)},blank:35pt)
  if not blind{
    group([指导教师意见（80 字以上）：],{q("advisor-opinion");v(32pt);align(right,paint([指导教师签名：　　　　　　 ],n:10.5pt,l:16pt))})
  }
}
