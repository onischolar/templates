#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let value=meta.at(k,default:d);if value==none{d}else{value}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let pr(k)=if blind{""}else{m(k)}
 let ss(k)=if blind{[]}else{s(k)}
 let title=[南京林业大学硕士专业学位研究生专业实践计划及考核登记表]
 let sans=(..zh-sans,..latin-sans).dedup()
 let serif=(..zh-serif,..latin-serif).dedup()
 set document(title:title)
 set text(font:sans,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
 set par(justify:false,leading:7pt,spacing:7pt)
 set page(paper:"a4",margin:(top:71pt,bottom:63pt,left:71pt,right:71pt),header:none,footer-descent:0pt,footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display())))
 show raw.where(block:true):oni-raw-block
 let tx(n,b,bold:false)=text(b,size:n,top-edge:n,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"})
 let cb(b)=block(width:100%,above:0pt,below:0pt,align(center,b))
 let pi(l,v)=grid(columns:(114pt,1fr),gutter:6pt,align:left+top,l,v)
 block(width:100%,above:0pt,below:0pt,align(right,tx(10.5pt,[学号：#pr("student_id")#h(42pt)])))
 v(107.3pt)
 cb(tx(15pt,[南京林业大学硕士专业学位研究生]))
 v(16.2pt)
 cb(tx(15pt,[专业实践计划及考核登记表]))
 v(1.20fr)
 block(width:100%,above:0pt,below:0pt,inset:(left:0pt,right:51pt))[
  #set text(size:14pt,top-edge:14pt)
  #block(inset:(left:49.9pt),above:0pt,below:0pt,pi([学　院：],pr("college")))
  #v(31pt)
  #block(inset:(left:81.6pt),above:0pt,below:0pt,grid(columns:(70pt,1fr),[学位类别：],block(width:165pt,above:0pt,below:0pt,[#if pr("degree_kind") == ""{v(14pt)}else{pr("degree_kind")}#line(length:66pt,stroke:.5pt)])))
  #v(31pt)
  #block(inset:(left:2pt),above:0pt,below:0pt,pi([研究生姓名：],names.join("、")))
  #v(31pt)
  #block(inset:(left:13.9pt),above:0pt,below:0pt,pi([校内导师：],pr("supervisor")))
  #v(31pt)
  #block(inset:(left:12.6pt),above:0pt,below:0pt,pi([校外兼职导师：],pr("external_supervisor")))
 ]
 v(.80fr)
 cb(tx(14pt,[填表日期：#if pr("fill_date") == ""{[　年　月　日]}else{pr("fill_date")}]))
 v(58pt)
 pagebreak()
 v(63pt)
 cb(tx(18pt,[填 表 说 明],bold:true))
 v(50pt)
 block(width:100%,above:0pt,below:0pt)[
  #set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:13pt,spacing:13pt)
  #text("1.")专业实践是专业学位研究生培养过程中重要的教学和科研训练环节，充分的、高质量的专业实践是专业学位教育质量的重要保证。专业学位研究生的培养过程采取学位论文与专业实践相结合的原则。

  #text("2.")专业实践总结报告字数一般不少于 3000 字。

  #text("3.")研究生所在学院应组织由校内外专家、现场实践单位负责人参加的专业实践专题报告会，由学生本人汇报本人的专业实践工作，指导教师根据研究生的现场实践工作量、综合表现及现场实践单位的反馈意见等，按“优秀、良好、及格或不及格”四个等级综合评定成绩。研究生必须在申请学位答辩前二个月交学院，由学院统一交研究生院备案。
 ]
 pagebreak()
 let mid(b)=align(center+horizon,b)
 let tall(h)=box(width:0pt,height:h,baseline:0pt)
 let hf(h,b)=[#tall(h)#b]
 let ids=table(columns:(45pt,77.4pt,39.6pt,63pt,72pt,149pt),stroke:.5pt,inset:4pt,align:center+horizon,
   hf(22.5pt,[姓 名]),names.join("、"),[性别],pr("sex"),[学 号],pr("student_id"))
 let adv=table(columns:(86.4pt,108pt,66.6pt,185pt),stroke:.5pt,inset:4pt,align:center+horizon,
   hf(32.5pt,[校内导师]),pr("supervisor"),[#set par(leading:3pt,spacing:3pt); 校外兼职#linebreak()指导教师],pr("external_supervisor"))
 let org=table(columns:(86.4pt,359.6pt),stroke:.5pt,inset:4pt,align:center+horizon,
   [#set par(leading:3pt,spacing:3pt); 实践单位#linebreak()（加盖公章）],hf(33pt,pr("practice_organization")))
 let hs=(31.9,31.9,31.9,31.9,38.5,31.9,31.9,31.9,31.9,38.7,37.9,42.5,42.5,42.5)
 let two(i)=if i < 10{"0"+str(i)}else{str(i)}
 block(width:100%,above:0pt,below:0pt,inset:(left:3.7pt))[
   #show table: set block(above:0pt,below:0pt)
   #ids#adv#org#table(columns:(86.4pt,97.4pt,262.2pt),stroke:.5pt,inset:4pt,align:center+horizon,
     table.cell(rowspan:15,[专业实践计划]),
     hf(24.6pt,[时间安排]),[主要内容],
     ..range(1,15).map(i=>(
       hf((hs.at(i - 1) - 8)*1pt,pr("plan_time_"+two(i))),
       table.cell(align:left+top,s("plan-"+two(i))),
     )).flatten(),
     hf(29.9pt,[共计]), table.cell(align:right+horizon,[#pr("weeks") 周]), table.cell(align:left+horizon,[指导老师(签名): #box(width:35pt,line(length:35pt,stroke:.5pt))、]),
   )
 ]
 pagebreak()
 let report=[
  #block(width:100%,above:0pt,below:10pt,sticky:true)[专业实践总结报告：（主要包括具体的工作任务、采用的方法和手段、取得的成果、学习体会，实践期间的工作态度和实际表现等）]
  #set par(justify:true,leading:13pt,spacing:13pt,first-line-indent:(amount:24pt,all:true))
  #s("body")
  #s("appendix")
  #if slots.at("bibliography",default:none) not in (none,[]){
    block(sticky:true)[参考文献]
    { {set par(first-line-indent:0pt,leading:13pt,spacing:13pt);(slots.at("bib_manual", default: none))};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:13pt,entry-spacing:13pt)}}
  }
 ]
 block(width:100%,above:0pt,below:0pt,inset:(left:3.7pt))[
   #table(columns:(446pt,),stroke:.5pt,inset:5.4pt,table.cell(align:left+top,breakable:true,[
      #layout(size=>context{
       let used=measure(report,width:size.width).height
       report
       if used < 663pt {v(663pt - used)}
      })
   ]))
 ]
 tx(10.5pt,[如页面不够，可自行附页])
 pagebreak()
 v(8.1pt)
 let review(label,value,min-height,x)=block(above:0pt,below:0pt,width:100%)[
   #label
   #parbreak()
   #layout(size=>context{
     let used=measure(value,width:size.width).height
     value
     if used < min-height {v(min-height - used)}
   })
   #block(inset:(left:x),above:0pt,below:0pt)[签 名： #h(83pt) 年　月　日]
 ]
 let linefield(b)=block(width:100%,above:0pt,below:0pt,b)
 table(columns:(86.4pt,138.6pt,86.4pt,138.6pt),stroke:.5pt,inset:(top:6pt,bottom:6pt,left:5.4pt,right:5.4pt),
   table.cell(colspan:4,align:left+top,review([校外兼职指导教师意见：],ss("outside-opinion"),83pt,174pt)),
   table.cell(colspan:4,align:left+top,review([校内指导教师意见：],ss("inside-opinion"),58pt,0pt)),
   table.cell(colspan:4,hf(19.2pt,[专业实践总结报告会时间：#if pr("meeting_date") == ""{[　年　月　日]}else{pr("meeting_date")}，地点：#pr("meeting_place")])),
   mid([考核组成员#linebreak()（签名）]),mid([单 位]),mid([考核组成员#linebreak()（签名）]),mid([单 位]),
   ..range(3).map(i=>(hf(13.5pt,[]),[],[],[])).flatten(),
   table.cell(colspan:4,align:left+top,[
    #linefield([考核组评语：])
    #ss("panel-opinion")
    #v(9pt)
    #linefield([成绩（按优秀、良好、合格、不合格计）：])
    #v(26pt)
    #linefield([考核组组长（签名）： #h(106pt) 年　月　日])
    #v(25pt)
    #linefield([学院名称（公章）：])
    #v(174pt)
   ])
 )
}
