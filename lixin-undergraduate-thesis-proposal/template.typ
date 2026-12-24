#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let val(k)={let v=meta.at(k,default:none);if v==none {""}else{v}}
 let prose(k)=if val(k)!="" {val(k).split("\n").map(p=>[ #p ]).join(parbreak())}else{[]}
 let song=(..latin-serif,..zh-serif).dedup()
 let fmt(x,s:12pt,w:"regular")=text(font:song,size:s,top-edge:s,bottom-edge:0pt,weight:w,x)
 let title=if val("graduation_year")!="" {[#val("graduation_year") 届本科毕业论文（设计）开题报告]}else{[本科毕业论文（设计）开题报告]}
 let noindent=(amount:0pt,all:true)
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:20mm),header:none,footer:none,numbering:none)
 set text(font:song,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:12pt,spacing:12pt)
 show raw.where(block:true):oni-raw-block
 set heading(numbering:(..xs)=>{
  let a=xs.pos()
  numbering(("一、","（一）","1.","（1）","1）").at(calc.min(a.len()-1,4)),a.last())
 })
 show heading:it=>block(width:100%,sticky:true,above:8pt,below:4pt,{
  set par(first-line-indent:0pt)
  fmt(it,w:"bold")
 })
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show table:set text(size:10.5pt)
 set table(stroke:.5pt,inset:4pt)
 let fixed(k,x)=([
  #fmt(k,s:16pt,w:"bold")
 ],[
  #fmt(x,s:16pt,w:"bold")
 ])
 {
  set par(first-line-indent:noindent,justify:false,leading:8pt,spacing:8pt)
  v(33mm)
  align(center,fmt(title,s:22pt,w:"bold"))
  v(28mm)
  let data=(
   fixed([论文题目：],meta.title),
   fixed([学　　号：],if named {val("student_id")}else{[]}),
   fixed([学生姓名：],names.join("、")),
   fixed([所在学院：],if named {val("school")}else{[]}),
   fixed([专　　业：],if named {val("major")}else{[]}),
   fixed([班　　级：],if named {val("student_class")}else{[]}),
   fixed([指导老师：],if named {val("supervisor")}else{[]}),
  ).flatten()
  pad(x:15mm,grid(columns:(90pt,1fr),row-gutter:12pt,align:(right, left),..data))
  v(18mm)
  align(center,fmt(if named and val("cover_date")!="" {val("cover_date")}else{[　　　　年　　　月]},s:16pt))
 }
 pagebreak(weak:true)
 let panel(label,content)=block(width:100%,above:0pt,below:0pt,inset:8pt,stroke:(left:.55pt,right:.55pt,top:.55pt),{
  block(sticky:true,below:5pt,fmt(label,w:"bold"))
  content
  if content==[] {v(24pt)}
 })
 panel([（一）基本思路（含选题依据、意义、拟解决的问题、主要内容和方法，不少于300字）],slots.body)
 panel([（二）撰写提纲],prose("plan"))
 panel([（三）预计主要创新点],prose("innovation"))
 panel([（四）进程安排],prose("schedule"))
 panel([（五）参考文献],{
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
   slots.at("bib_manual", default: none)
   if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:12pt,entry-spacing:12pt)}
  }
 })
 let chk(x,choice,active)=[#x#h(2pt)#box(width:9pt,height:9pt,stroke:.6pt,baseline:-1pt,{
  if named and choice==active {
    place(top+left,line(start:(1.2pt,4.4pt),end:(3.4pt,6.6pt),stroke:.7pt))
    place(top+left,line(start:(3.4pt,6.6pt),end:(7.5pt,2.1pt),stroke:.7pt))
  }
 })]
 let area(title,choice,row,comment,label)=block(width:100%,above:0pt,below:0pt,inset:8pt,stroke:(left:.55pt,right:.55pt,top:.55pt),{
  set par(first-line-indent:0pt,justify:false,leading:12pt,spacing:12pt)
  fmt(title,w:"bold")
  linebreak()
  row.map(x=>chk(x,choice,x)).join(h(1.4em))
  if named and comment!="" {linebreak();comment}else{v(15pt)}
  align(right,[#label #h(80pt)])
  align(right,[　　　年　　月　　日])
 })
 v(1fr)
 block(width:100%,breakable:false,above:0pt,below:0pt,stroke:(bottom:.55pt),{
  area([（六）指导教师意见],val("supervisor_result"),("同意开题","不同意开题"),val("supervisor_comment"),[指导教师：])
  area([（七）开题答辩小组意见（需修改或重新开题时简要说明）],val("group_result"),("同意开题","开题需修改","重新开题"),val("group_comment"),[开题小组教师：])
 })
}
