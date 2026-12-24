#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let value(k,private:false)={
  let x=meta.at(k,default:none)
  if x==none or (private and not named) {""}else{x}
 }
 let prose(k,private:false)=value(k,private:private).split("\n").map(s=>[#s]).join(parbreak())
 let song=(..latin-serif,..zh-serif).dedup()
 let txt(x,s:10.5pt,w:"regular",face:song)=text(x,font:face,size:s,weight:w,top-edge:s,bottom-edge:0pt)
 let title(x,s:10.5pt)=txt(x,s:s,w:"bold")
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(top:67pt,bottom:67pt,left:76pt,right:76pt),header:none,footer:none,numbering:none)
 set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:21pt,all:true),justify:true)
 set heading(numbering:"1.1")
 show heading:it=>block(sticky:true,above:7pt,below:7pt,{
  set par(first-line-indent:0pt)
  title(it)
 })
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show table:set par(first-line-indent:0pt)
 show figure.caption:set par(first-line-indent:0pt)
 set table(stroke:.55pt,inset:4pt)
 set math.equation(numbering:"(1)")
 align(center,title([南通大学杏林学院本科生毕业设计（论文）开题报告],s:17pt))
 v(14pt)
 let cell=table.cell
 table(columns:(66pt,1fr,54pt,1fr,54pt,1fr),inset:6pt,align:center+horizon,
  [学生姓名],names.join("、"),[学 号],value("student_id",private:true),[专业],value("major",private:true),
  [课题名称],cell(colspan:5,meta.title),
  cell(rowspan:2,[阅读文献\情　　况]),cell(colspan:2,[国内文献 #value("domestic_refs") 篇]),
  [开题日期],cell(colspan:2,if value("proposal_date",private:true)!="" {value("proposal_date",private:true)}else{[年　月　日]}),
  cell(colspan:2,[国外文献 #value("foreign_refs") 篇]),[开题地点],cell(colspan:2,value("proposal_location",private:true)))
 let current-pane(t,minimum,content)=context {
  let body={
   block(sticky:true,width:100%,below:7pt,{
    set par(first-line-indent:0pt)
    title(t)
   })
   content
  }
  let used=measure(body,width:433pt).height
  block(width:100%,above:0pt,below:0pt,inset:5pt,stroke:(top:.55pt,left:.55pt,right:.55pt),{
   body
   if used < minimum {v(minimum - used)}
  })
 }
 current-pane([1. 文献综述与调研报告（阐述课题研究的现状及发展趋势、本课题研究的意义和价值、参考文献）],500pt,{
  slots.body
  if slots.bibliography not in (none,[],[ ]) {
   v(10pt)
   block(sticky:true,title([参考文献]))
   {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:7.5pt,entry-spacing:7.5pt)}}
  }
 })
 current-pane([2. 本课题的基本内容，预计解决的难题],236pt,prose("scope"))
 current-pane([3. 课题的研究方法、技术路线],194pt,prose("methods"))
 current-pane([4. 研究工作条件和基础],191pt,prose("basis"))
 let fill(x)=if x=="" {box(height:12pt)}else{x}
 let pairs=range(1,9).map(i=>(fill(value("when"+str(i))),fill(value("work"+str(i))))).flatten()
 table(columns:(66pt,1fr),align:center+horizon,
  cell(colspan:2,align:left,title([五、进度计划])),
  table.header([起讫日期],[工作内容]),
  ..pairs)
 block(breakable:false,table(columns:(66pt,1.45fr,1fr,1.45fr,1fr),align:center+horizon,inset:6pt,
  cell(rowspan:2,[论文阶段\完成日期]),[文献调研完成日期],value("literature_done"),[论文实验完成日期],value("study_done"),
  [撰写论文完成日期],value("writing_done"),[评议答辩完成日期],value("defence_done")))
 let review(label,key,sign,min-h,extra:[])=context {
  let prose-content=prose(key,private:true)
  let used=measure(prose-content,width:377pt).height
  block(breakable:used > 500pt,table(columns:(57pt,1fr),align:(center+horizon,left+top),inset:5pt,
   label,{
    set par(first-line-indent:0pt,justify:false)
    prose-content
    if used < min-h {v(min-h - used)}
    extra
    align(right,[#sign　　年　　月　　日])
   }))
 }
 review(stack(dir:ttb,spacing:4pt,[指],[导],[教],[师],[评],[语]),"advisor_opinion",[导师签名：],120pt)
 review([专业负责\人意见],"program_opinion",[专业负责人签名：],31pt)
 let result=value("department_result",private:true)
 review([学系意见],"department_opinion",[学系主任签名：],31pt,
   extra:[通过开题（#if result=="pass" {[√]}）\ 开题不通过（#if result=="fail" {[√]}）])
}
