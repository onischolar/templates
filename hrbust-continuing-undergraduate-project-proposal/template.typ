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

  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm),header:none,footer:none,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  show cite: it=>super(it)
  let major(c)=block(above:14pt,below:7pt,sticky:true,paint(c,n:16pt,w:"bold",l:21pt))
  let minor(c)=block(above:9pt,below:5pt,sticky:true,paint(c,n:14pt,l:19pt))
  ce([本科毕业论文任务书+开题报告（二合一版）],n:18pt,w:"bold",l:25pt)
  major([一、基础信息区])
  let data=(([论文题目],meta.title),([姓　名],nm.join("、")),([学　号],p("student_id")),([专　业],g("major")),([指导教师],p("advisor")),([时　间],p("date")))
  align(center,table(columns:(40mm,88mm),inset:(x:8pt,y:5pt),align:center+horizon,stroke:.6pt,
    table.header(paint([项　目],w:"bold"),paint([内　容],w:"bold")),..data.map(((a,b))=>(paint(a),paint(b))).flatten()))
  major([二、任务书核心模块])
  minor([（一）研究目标]);q("research-goals")
  minor([（二）任务要求]);q("assignment")
  minor([（三）进度安排]);q("timeline")
  minor([（四）说明])
  major([三、开题报告核心模块])
  minor([（一）选题背景与意义]);slots.body
  minor([（二）国内外研究现状综述]);q("literature-review")
  minor([（三）研究内容与章节结构]);q("study-content")
  minor([（四）研究方法]);q("method")
  minor([（五）参考文献])
  if q("bibliography") not in ([],none){render-bib(slots.bibliography,size:12pt,leading:4pt,entry-spacing:4pt)}

}
