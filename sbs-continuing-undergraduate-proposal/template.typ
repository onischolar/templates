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

  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm),header:none,footer:none,numbering:none)
  page(..sheet,{
    v(65pt);align(center,image("school-emblem.jpg",width:78pt));v(6pt)
    align(center,image("school-wordmark.jpg",width:184pt));v(23pt)
    ce([高等学历继续教育],n:26pt,f:hei,l:33pt);v(10pt)
    ce([本科毕业论文开题报告],n:26pt,f:hei,l:33pt)
    v(50pt)
    let row(k,c)=block(above:4pt,below:7pt,sticky:true,{
      paint(k,n:14pt,w:"bold",l:19pt)
      block(width:100%,above:3pt,stroke:(bottom:.55pt),inset:(bottom:4pt),paint(c,n:14pt,l:19pt))
    })
    row([论文题目:],meta.title)
    row([专业班级:],p("class_name"))
    row([学生学号:],p("student_id"))
    row([学生姓名:],nm.join("、"))
    row([指导教师:],p("advisor"))
    if p("date")!=""{v(21pt);ce(p("date"),n:14pt,l:19pt)}
  })
  set page(..sheet)
  set text(size:10.5pt)
  set par(first-line-indent:(amount:2em,all:true),leading:14pt,spacing:14pt)
  let main(c)=block(above:12pt,below:8pt,sticky:true,paint(c,n:14pt,f:hei,l:20pt))
  let sub(c)=block(above:8pt,below:6pt,sticky:true,paint(c,n:10.5pt,l:18pt))
  main([引言]);slots.body
  main([一、课题背景]);q("background")
  main([二、课题意义]);q("significance")
  main([三、研究目的]);q("research-purpose")
  if g("degree_category")=="学位论文" or q("literature-review")!=[]{main([四、国内外研究现状暨文献综述]);q("literature-review")}
  main([五、研究的主要内容]);q("study-content")
  if q("outline")!=[]{sub([研究提纲]);q("outline")}
  main([六、拟解决的主要问题]);q("problems")
  main([七、研究过程中可能遇到的问题及解决办法]);q("solutions")
  main([八、毕业论文进度安排]);q("timeline")
  main([九、主要参考文献])
  if q("bibliography") not in ([],none){render-bib(q("bibliography"),size:10.5pt,leading:14pt,entry-spacing:14pt)}
  if not blind{main([十、指导教师意见]);[同意开题□　继续修改□];q("advisor-opinion");v(17pt)
   align(right,[指导教师签名：　　　　　　　　]);v(10pt);align(right,[年　　月　　日])}

}
