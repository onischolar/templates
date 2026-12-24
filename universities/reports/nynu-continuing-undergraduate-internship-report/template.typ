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

  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:28mm,right:28mm),header:none,footer:none,numbering:none)
  page(..sheet,{
    v(41pt);ce([南阳师范学院],n:36pt,f:hei,w:"bold",l:44pt);v(39pt)
    ce([高等学历继续教育学生实习报告],n:25pt,f:hei,w:"bold",l:34pt)
    v(97pt)
    let r=(([学生姓名：],nm.join("、")),([年级专业：],[#p("year") #g("major")]),([实习单位：],p("internship_org")),
       ([指导教师：],p("advisor")),([实习时间：],p("internship_date")))
    align(center,grid(columns:(32mm,91mm),column-gutter:2mm,row-gutter:18pt,align:left+bottom,
       ..r.map(((a,b))=>(paint(a,n:15pt,w:"bold",l:22pt),
          block(width:100%,stroke:(bottom:.55pt),inset:(bottom:4pt),paint(b,n:15pt,l:21pt)))).flatten()))
    v(48pt);ce([南阳师范学院继续教育学院],n:16pt,w:"bold",l:21pt);v(12pt);ce(p("date"),n:14pt,l:18pt)
  })
  set page(..sheet,footer:context ce(counter(page).display("1"),n:10.5pt,l:13pt),footer-descent:8mm)
  counter(page).update(1)
  ce([实习日志],n:16pt,f:hei,w:"bold",l:21pt);v(10pt)
  table(columns:(28mm,1fr),stroke:.55pt,inset:(x:7pt,y:5pt),align:(center+horizon,left+horizon),
    table.header(paint([日期],n:10.5pt,w:"bold"),paint([实习日记],n:10.5pt,w:"bold")))
  if q("diary")==[]{
    table(columns:(28mm,1fr),stroke:.55pt,inset:(x:7pt,y:5pt),align:center,
      ..range(15).map(i=>(paint([月　日],n:10.5pt),v(9pt))).flatten())
  }else{q("diary")}
  pagebreak(weak:true)
  ce([实习记录],n:16pt,f:hei,w:"bold",l:21pt);v(9pt)
  table(columns:(25mm,1fr,20mm,1fr),stroke:.55pt,inset:(x:7pt,y:6pt),align:left+horizon,
    [活动内容],table.cell(colspan:3,q("activity-outline")),[时 间],p("event_date"),[地 点],p("place"))
  block(width:100%,breakable:true,stroke:(x:.55pt,bottom:.55pt),inset:(x:8pt,y:8pt),above:0pt,below:0pt,{
    block(sticky:true,paint([活动记录],w:"bold"));slots.body
    v(15pt);block(sticky:true,ce([实习总结],n:16pt,w:"bold",l:20pt));v(7pt);q("internship-summary")
    if q("bibliography") not in ([],none){v(8pt);render-bib(q("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)}
  })
  if not blind{
    pagebreak(weak:true)
    ce([南阳师范学院高等学历继续教育学生实习成绩鉴定表],n:15pt,f:hei,w:"bold",l:21pt);v(11pt)
    table(columns:(27mm,1fr,26mm,1fr),stroke:.55pt,inset:(x:7pt,y:6pt),align:center+horizon,
      [学生姓名],nm.join("、"),[专业名称],g("major"),[指导教师],p("advisor"),[实习时间],p("internship_date"),
      [实习单位],table.cell(colspan:3,p("internship_org")))
    block(width:100%,breakable:true,stroke:(x:.55pt,bottom:.55pt),inset:(x:8pt,y:8pt),above:0pt,below:0pt,{
      paint([实习鉴定],w:"bold");q("advisor-opinion");v(28pt);align(right,[指导教师签名：　　　　　　　])
      v(13pt);[实习成绩：#p("grade")];v(19pt);align(right,[实习单位名称（盖章）　　　　　　]);v(9pt);align(right,[年　　　月　　　日])
    })
  }

}
