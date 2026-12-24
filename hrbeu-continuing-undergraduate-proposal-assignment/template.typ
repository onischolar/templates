#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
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

  set page(paper:"a4",margin:(top:25.4mm,bottom:24mm,left:23mm,right:23mm),header:none,footer:none,numbering:none)
  let font(c)=paint(c,n:10.5pt,l:16pt)
  let framed(label,c,empty:44pt)=block(width:100%,stroke:(x:.65pt,bottom:.65pt),inset:(x:5pt,y:9pt),above:0pt,below:0pt,breakable:true,{
    block(sticky:true,above:0pt,below:5pt,font(label))
    if c in ([],none){v(empty)}else{c}
  })
  let title(a,b)={ce(a,n:17pt,f:hei,w:"bold",l:22pt);v(13pt);ce(b,n:17pt,f:hei,w:"bold",l:22pt);v(8pt)}
  title([哈尔滨工程大学高等学历继续教育本科生],[毕业论文（设计）开题报告])
  table(columns:(16mm,30mm,21mm,32mm,21mm,1fr),stroke:.65pt,inset:(x:5pt,y:6pt),align:center+horizon,
    font([姓 名]),font(nm.join("、")),font([准考证号\/学号]),font(p("student_id")),font([报告日期]),font(p("date")),
    table.cell(colspan:2,font([题　　目])),table.cell(colspan:4,font(meta.title)),
    table.cell(colspan:2,font([指 导 教 师])),table.cell(colspan:4,font(p("advisor"))),
    table.cell(colspan:2,font([起 止 时 间])),table.cell(colspan:4,font([#p("start_date")　至　#p("finish_date")])))
  framed([1、背景说明],slots.body)
  framed([2、主要内容],q("study-content"))
  framed([3、工作方案],q("method"))
  framed([4、进度安排],q("timeline"))
  framed([5、主要参考资料],if q("bibliography") not in ([],none){render-bib(q("bibliography"),size:11pt,leading:4pt,entry-spacing:4pt)})
  if not blind{
    framed([6、指导教师审阅意见],{
       q("advisor-opinion");v(28pt);align(right,font([指导教师（签字）：　　　　　　　]));v(7pt);align(right,font([年　月　日]))
    })
  }
  pagebreak(weak:true)
  title([哈尔滨工程大学高等学历继续教育],[本科生毕业论文（设计）任务书])
  table(columns:(23mm,68mm,23mm,1fr),stroke:.65pt,inset:(x:5pt,y:7pt),align:center+horizon,
    font([题　目]),table.cell(colspan:3,font(meta.title)),
    font([指导教师]),font(p("advisor")),font([职　称]),font(p("teacher_title")))
  framed([一、工作目的],q("assignment-aim"),empty:36pt)
  framed([二、工作内容及具体要求],q("assignment"),empty:36pt)
  framed([三、工作进度分配],q("assignment-timeline"),empty:36pt)
  framed([四、主要参考资料],q("assignment-materials"),empty:36pt)
  framed([五、指导答疑方式],q("office-hours"),empty:36pt)

}
