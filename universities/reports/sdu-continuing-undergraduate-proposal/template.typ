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

  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:31.75mm,right:16mm),header:none,footer:none,numbering:none)
  let line(c,n)=block(width:n,stroke:(bottom:.5pt),inset:(bottom:2pt),paint(c,n:14pt,l:19pt))
  page(..sheet,{
    v(48pt);align(center,image("school-emblem.png",width:57.7mm));v(31pt)
    ce([高等学历继续教育本科毕业论文],n:26pt,f:fa,w:"bold",l:34pt)
    v(9pt);ce([开题报告],n:26pt,f:fa,w:"bold",l:34pt)
    v(68pt)
    let rows=(([题　　目],meta.title),([姓　　名],[#nm.join("、") #h(8pt) 学　号 #p("student_id")]),
      ([年　　级],p("year")),([专　　业],g("major")),([学习中心],p("campus")),([指导教师],p("advisor")),([提交日期],p("date")))
    align(center,grid(columns:(27mm,106mm),column-gutter:3mm,row-gutter:21pt,align:left+bottom,
      ..rows.map(((k,v))=>(paint(k,n:14pt,l:19pt),line(v,106mm))).flatten()))
    v(34pt);ce([山东大学继续教育学院],n:14pt,f:hei,w:"bold",l:20pt)
  })
  set page(..sheet,footer:context ce(counter(page).display("1"),n:10.5pt,l:14pt),footer-descent:10mm)
  counter(page).update(1)
  block(width:100%,stroke:.65pt,inset:(x:12pt,y:11pt),breakable:true,{
    ce([毕业论文开题报告],n:16pt,f:hei,w:"bold",l:22pt);v(12pt)
    let k(c)=block(above:19pt,below:8pt,sticky:true,paint(c,n:14pt,f:hei,w:"bold",l:20pt))
    k([一、选题背景与意义])
    slots.body
    k([二、研究内容])
    q("research-plan")
    if q("research-plan")==[]{v(15pt)}
    k([三、时间进度安排])
    q("timeline")
    if q("timeline")==[]{v(15pt)}
    k([四、主要参考文献])
    if q("bibliography") not in ([],none){render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)}
  })
}
