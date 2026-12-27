#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let blue=rgb("#0070c0")
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,
    footer:context pad(left:140pt,text(font:latin-serif,size:14pt,counter(page).display("1"))),footer-descent:14.8pt)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  set par(leading:19pt,spacing:19pt,first-line-indent:(amount:24pt,all:true),justify:true)
  set table(align:left+top)
  show table.cell: set par(first-line-indent:0pt,justify:false)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): it=>context{if it.placement==none{block(above:19pt,below:19pt,it)}else{it}}
  let topic(c,ink:black,sticky:true)=block(width:100%,above:16pt,below:16pt,sticky:sticky,{
    set text(font:zh-kai+latin-serif,size:15pt,fill:ink,top-edge:15pt,bottom-edge:0pt)
    set par(leading:16pt,spacing:16pt,first-line-indent:0pt,justify:false)
    h(30pt);c
  })
  let item(label,suffix:[])=topic([#strong(label)#suffix],ink:blue)
  let write(k,blank:false)=context { if measure(block(width:415pt,s(k))).height > .1pt {s(k)} else if blank {v(31pt)} }
  v(2.8pt)
  block(width:100%,above:0pt,below:40pt,sticky:true,{
    set text(font:zh-serif+latin-serif,size:18pt,weight:"bold")
    set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
    align(center,[申报书正文（适用于青年学生基础研究项目）])
  })
  topic([从以下四方面进行阐述，建议不超过4000字。#text(fill:blue,weight:"bold",[请勿删除或改动下述提纲标题及括号中的文字。])])
  item([一、研究初衷],suffix:[（为什么选择该研究课题？）；]);write("body",blank:true)
  item([二、前期工作],suffix:[（前期做了哪些思考和准备？包括但不限于查阅文献、理论分析、实验验证等）；]);write("prior-work",blank:true)
  item([三、研究内容],suffix:[（包括研究目标和拟解决的关键问题，以及拟采取的研究方法、技术路线等）。]);write("research-content",blank:true)
  if (slots.at("bibliography", default: none) not in (none, [], [ ])){
    render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:4pt,hanging-indent:24pt)
  }
  item([四、申请人简历])
  topic([#strong[1.教育经历（]从高中开始;大学期间教育经历需写明所在院系#strong[）；]],ink:blue)
  if not blind{write("education")}
  item([2.曾参与的科技活动或项目；]);if not blind{write("science-activities")}
  topic([#strong[3.本科学业成绩和获得奖励情况（]如论文、专利、奖项等，高中期间获得全国性学科竞赛奖项也可列出#strong[）。]],ink:blue,sticky:false)
  if not blind{write("academic-achievements")}
}
