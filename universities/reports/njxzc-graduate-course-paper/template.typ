#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let s(k)=slots.at(k,default:[])
 let m(k)=meta.at(k,default:"")
 let blind=meta.at("is_blind",default:false)
 let a=if blind{()}else{meta.at("authors",default:())}
 let names=if a.len()==0{""}else{a.map(x=>x.name).join("、")}
 let priv(k)=if blind{""}else{m(k)}
 let en=m("paper_language")=="en"
 let serif=latin-serif.slice(0,2)+zh-serif
 let hei=latin-serif.slice(0,2)+zh-sans
 let pitch=if en{27.6pt}else{24pt}
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(top:85pt,bottom:68pt,left:85pt,right:71pt),header:none,footer:none)
 set text(font:serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
 {
   v(16pt)
   block(above:0pt,below:0pt,width:100%,align(center,text(font:hei,weight:"bold",size:22pt)[南京晓庄学院]))
   v(38pt)
   block(above:0pt,below:0pt,width:100%,align(center,text(font:hei,weight:"bold",size:22pt)[研 究 生 课 程 论 文（报告）]))
   v(25pt)
   block(above:0pt,below:0pt,width:100%,align(center,text(weight:"bold",size:16pt)[(#if m("academic_year")==""{[20　-20　]}else{m("academic_year")} 学年 第 #m("term") 学期)]))
   v(119pt)
   let row(label,value)=grid(columns:(129pt,1fr),gutter:0pt,align:(left,left),text(size:18pt,label),context{
     let w=calc.min(145pt,calc.max(62pt,measure(text(size:18pt,value)).width+2pt))
     block(width:w,stroke:(bottom:.9pt),above:0pt,below:0pt,height:if value==""{18pt}else{auto},text(size:18pt,value))
   })
   pad(left:96pt,right:0pt,{
     set par(spacing:0pt,leading:0pt)
     row([课程名称：],m("course"))
     v(22pt)
     row([教师姓名：],priv("teacher"))
     v(22pt)
     row([研究生姓名：],names)
     v(22pt)
     row([研究生学号：],priv("student_id"))
     v(22pt)
     row([专业领域：],priv("discipline"))
   })
 }
 pagebreak()
 {
   set text(font:serif,size:14pt)
   set par(first-line-indent:(amount:21pt,all:true),leading:24.6pt,spacing:24.6pt,justify:true)
   v(25pt)
   block(width:100%,above:0pt,below:39.5pt,align(center,{set par(justify:false,first-line-indent:0pt);text(font:hei,size:18pt,weight:"bold")[说　明]}))
   "1．建议课程论文应有题目、作者姓名、摘要、关键词、正文及参考文献等。论文题目由研究生结合课程所学内容拟定；摘要字数控制在500字以下，关键词3～5个，参考文献不少于10篇。具体格式以任课老师所提要求为准。"
   parbreak()
   "2．课程论文（报告）要求自己动手撰写，如发现论文是从网上下载的，AI工具生成的，或者是抄袭剽窃别人文章的，按作弊处理，本门课程考核成绩计0分。"
   parbreak()
   [3．课程论文字体全部用#strong[宋体简体]，#strong[题目]要求用#strong[小二号字加粗]，#strong[标题行]要求用#strong[小四号字加粗]，#strong[正文内容]用小四号字；经#strong[任课教师同意]，课程论文可以用英文撰写，字体全部用Times New Roman，题目要求用18号字加粗；标题行要求用14号字加粗，正文内容要求用12号字；行距为2倍行距（方便教师批注）；其它格式请按照任课教师要求。]
   parbreak()
   "4．篇幅、内容等由任课教师提出具体要求。"
 }
 pagebreak()
 counter(page).update(1)
 set page(margin:(top:79pt,bottom:85pt,left:85pt,right:71pt),footer:context align(center,text(size:10.5pt,str(counter(page).get().first()))),footer-descent:35%)
 set text(font:serif,size:12pt,lang:if en{"en"}else{"zh"})
 set par(leading:pitch - 12pt,spacing:pitch - 12pt,first-line-indent:(amount:if en{14pt}else{24pt},all:true),justify:true)
 block(above:0pt,below:48pt,align(left,text(size:18pt,weight:"bold")[课程论文（报告）]))
 block(width:100%,above:0pt,below:46pt,align(center,{set par(justify:false,first-line-indent:0pt);text(size:18pt,weight:"bold",meta.title)}))
 if not blind and names!=""{block(width:100%,above:0pt,below:36pt,align(center,{set par(justify:false,first-line-indent:0pt);text(size:14pt,weight:"bold",names)}))}
 if s("abstract")!=[]{block(above:0pt,below:32pt,{set par(first-line-indent:0pt);[#strong[#if en{[Abstract:]}else{[摘要：]}] #s("abstract")]})}
 if meta.keywords_list.len()>0 {block(above:0pt,below:66pt,{set par(first-line-indent:0pt);[#strong[#if en{[Keywords:]}else{[关键词：]}] #meta.keywords_list.join(if en{"; "}else{"；"})]})}
 set heading(numbering:none)
 show heading:it=>block(above:pitch/2,below:pitch - 12pt,sticky:true,align(left,text(size:if en{14pt}else{12pt},weight:"bold",it.body)))
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
 slots.body
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){heading(if en{[References]}else{[参考文献]});render-bib(s("bibliography"),size:10.5pt,leading:pitch - 10.5pt,entry-spacing:pitch - 10.5pt)}
 if s("appendix")!=[]{heading(if en{[Appendix]}else{[附录]});s("appendix")}
}
