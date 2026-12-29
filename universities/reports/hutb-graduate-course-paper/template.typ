#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let blind=meta.at("is_blind",default:false)
 let s(k)=slots.at(k,default:[])
 let m(k)=meta.at(k,default:"")
 let priv(k)=if blind{""}else{m(k)}
 let a=if blind{()}else{meta.at("authors",default:())}
 let name=if a.len()==0{""}else{a.map(x=>x.name).join("、")}
 let song=latin-serif.slice(0,2)+zh-serif
 let hei=latin-serif.slice(0,2)+zh-sans
 let fs=latin-serif.slice(0,2)+zh-fangsong
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(left:30mm,right:20mm,top:25mm,bottom:25mm),header:none,footer:none)
 set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
 set par(leading:14pt,spacing:14pt,first-line-indent:0pt)
 let centered(c)=block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt,justify:false);c}))
 v(1pt)
 centered(grid(columns:(79.6pt,240.7pt),gutter:0pt,align:bottom,image("emblem.png",width:79.6pt, alt: "湖南工商大学校徽"),image("wordmark.jpeg",width:240.7pt, alt: "湖南工商大学中英文校名")))
 v(48pt)
 centered(text(font:hei,size:42pt,weight:"bold")[研究生课程论文])
 v(54pt)
 let field(label,value)=grid(columns:(92pt,205pt),gutter:0pt,align:(left,left+top),
   text(font:hei,size:12pt,weight:"bold",label),
   block(width:205pt,height:if value==""{12pt}else{auto},above:0pt,below:0pt,stroke:(bottom:.75pt),text(size:12pt,value)))
 pad(left:70pt,{
   set par(leading:4pt,spacing:4pt)
   field([课　程：],m("course"))
   v(14pt)
   field([编　号：],priv("number"))
   v(14pt)
   field([题　目：],meta.title)
   v(14pt)
   field([学　院：],priv("school"))
   v(14pt)
   field([专　业：],priv("major"))
   v(14pt)
   field([姓　名：],name)
   v(14pt)
   field([学　号：],priv("student_id"))
   v(14pt)
   field([任课教师：],priv("teacher"))
   v(14pt)
   field([提交日期：],if priv("submission_date")==""{[　　年　　月　　日]}else{priv("submission_date")})
 })
 v(1fr)
 centered(text(font:fs,size:18pt,weight:"bold")[湖南工商大学研究生院制])
 v(25pt)
 pagebreak()
 {
   v(34pt)
   centered(text(size:18pt,weight:"bold")[说 明])
   v(28pt)
   set par(leading:12pt,spacing:12pt,first-line-indent:(amount:24pt,all:true),justify:true)
   "1．课程论文要有题目、作者姓名、摘要、关键词、正文及参考文献。论文题目由任课老师提出具体要求，研究生结合课程所学内容选定。"
   parbreak()
   "2．论文要求自己动手撰写，如发现论文是从网上下载的，或者是抄袭剽窃别人文章的，按作弊处理，本门课程考核成绩计0分。论文须附查重报告，查重报告与论文一并提交并存档。"
   parbreak()
   "3．课程论文用A4纸双面打印，封面放最前，评定页附最后装订。字体全部用宋体简体，题目要求用小二号字加粗，标题行要求用小四号字加粗，正文内容要求用小四号字；行距为2倍行距（方便教师批注）；页边距左为3cm、右为2cm、上为2.5cm、下为2.5cm；其它格式请参照学位论文要求。"
   parbreak()
   "4．篇幅、内容、论文查重及查重比率等由任课教师提出具体要求。"
 }
 pagebreak()
 set par(leading:14pt,spacing:14pt,first-line-indent:(amount:24pt,all:true),justify:true)
 block(above:0pt,below:8pt,align(left,{set par(first-line-indent:0pt,justify:false);text(font:hei,size:16pt,weight:"bold")[硕士课程论文]}))
 centered(text(size:18pt,weight:"bold",meta.title))
 v(8pt)
 if name!=""{centered(text(size:14pt,weight:"bold",name));v(8pt)}
 if s("abstract")!=[]{block(above:8pt,below:0pt,{set par(first-line-indent:0pt);[#strong[摘要：]#s("abstract")]})}
 if meta.keywords_list.len()>0{block(above:8pt,below:24pt,{set par(first-line-indent:0pt);[#strong[关键词：]#meta.keywords_list.join("；")]})}
 set heading(numbering:none)
 show heading:it=>block(above:12pt,below:8pt,sticky:true,align(left,text(size:12pt,weight:"bold",it.body)))
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
 slots.body
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){heading([参考文献]);render-bib(s("bibliography"),size:10.5pt,leading:15.5pt,entry-spacing:15.5pt)}
 if not blind {
   pagebreak()
   centered(text(size:12pt,weight:"bold")[研究生课程论文评定])
   v(16pt)
   {
     set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
     show table:set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
     let desc(c)=table.cell(align:left+top,c)
     let score(k)=table.cell(align:center+horizon,priv(k))
     table(columns:(46pt,179pt,44pt,44pt,44pt,40pt,35pt),stroke:.5pt,inset:(x:3pt,y:4pt),align:center+horizon,
     table.header(table.cell(rowspan:2)[指标],table.cell(rowspan:2)[评价内容],table.cell(colspan:4)[评价等级（分值）],table.cell(rowspan:2)[得分],[A],[B],[C],[D]),
     [选题],desc([选题是否新颖；是否有意义；是否符合课程内容范围要求。]),[20-16],[15-11],[10-6],[5-0],score("score_topic"),
     [内容\ 论证],desc([结构是否合理、严谨；思路是否清晰；逻辑是否严密；论证是否充分；基本概念和基本原理是否正确，研究方法是否得当。]),[40-32],[31-24],[23-12],[11-0],score("score_content"),
     [文献],desc([文献资料是否翔实；是否具有代表性。]),[10-8],[7-6],[5-3],[2-0],score("score_lit"),
     [规范],desc([书写、格式、体例是否规范；文字表达是否准确、流畅；是否符合学术道德规范。]),[10-8],[7-6],[5-3],[2-0],score("score_standard"),
     [能力],desc([是否能独立运用本门课程的有关理论知识分析和解决问题；是否有较强的科学研究能力。]),[20-16],[15-11],[10-6],[5-0],score("score_ability"),
     table.cell(colspan:7,align:left+top,breakable:true,[评阅教师评语：\ #s("teacher-comment")#if s("teacher-comment")==[] {v(94pt)}]),
     table.cell(colspan:7,align:left+top,[成绩：#priv("score_total") #h(45pt)评阅教师签名：　　　　　　\ 评阅时间：#if priv("review_date")==""{[　　年　月　日]}else{priv("review_date")}]))
   }
 }
}
