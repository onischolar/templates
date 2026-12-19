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

  set page(paper:"a4",margin:(top:26mm,bottom:22mm,left:23mm,right:23mm),header:none,
    footer:context ce([第 #counter(page).display("1") 页 共 #(counter(page).final().first()) 页],n:9pt,l:13pt),footer-descent:11mm)
  ce([湖南工商大学高等学历继续教育本科毕业生学士学位论文开题报告],n:16pt,w:"bold",l:21pt)
  v(14pt)
  let c(x)=paint(x,n:10.5pt,l:16pt)
  table(columns:(17mm,32mm,17mm,41mm,19mm,1fr),align:(center+horizon,left+horizon,center+horizon,left+horizon,center+horizon,left+horizon),inset:(x:3pt,y:9pt),
    stroke:.5pt,table.cell(rowspan:1,c([姓名])),c(nm.join("、")),c([专业]),c(g("major")),c([学号（考籍号）]),c(p("student_id")),
    c([题目]),table.cell(colspan:3,c(meta.title)),c([研究方向]),c(g("direction")))
  let row(title,x,gap:20pt,vertical:false)=block(width:100%,breakable:true,stroke:(left:.5pt,right:.5pt,bottom:.5pt),above:0pt,below:0pt,{
    let label=block(width:42pt,inset:(x:5pt,y:7pt),align(center,if vertical{stack(dir:ttb,spacing:2pt,..title.clusters().map(g=>paint(g,n:10.5pt,l:13pt)))}else{paint(title,n:10.5pt,l:16pt)}))
    place(top+left,label)
    pad(left:42pt,block(width:100%,breakable:true,stroke:(left:.5pt),inset:(x:7pt,y:8pt),above:0pt,below:0pt,{
      set text(size:10.5pt);set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt)
      x
      if x==[]{v(gap+17pt)}else if vertical{v(calc.max(0pt,(title.clusters().len()-2)*12pt))}
    }))
  })
  row("研究价值",slots.body,vertical:true)
  row("理论依据文献综述",{
    q("literature-review")
    if q("bibliography") not in ([],none){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
  },gap:103pt,vertical:true)
  row([研究方法与技术路线],q("method"),gap:35pt)
  row("研究内容",q("research-plan"),gap:44pt,vertical:true)
  if not blind{
    row([指导教师意见],q("advisor-opinion"),gap:32pt)
    table(columns:(17mm,1fr,18mm,29mm,18mm,36mm),inset:6pt,stroke:.5pt,
      c([成绩]),c(p("grade")),c([签名]),[],c([时间]),c(if p("date")==""{[年　月　日]}else{p("date")}))
  }
}
