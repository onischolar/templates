#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
 let field(k,private:false)={
  let v=meta.at(k,default:none)
  if v==none or (private and meta.is_blind) {[]}else{str(v).split("\n").map(x=>[#x]).join(parbreak())}
 }
 let f=zh-strong
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(left:91.3pt,right:64.5pt,top:86pt,bottom:70pt),header:none,footer:none,numbering:none)
 set text(font:f,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,justify:false,leading:9pt,spacing:9pt)
 set heading(numbering:"1.1")
 show heading:set block(above:5pt,below:3pt)
 set math.equation(numbering:"(1)")
 let middle(x)=align(center+horizon,x)
 let cell(x,h)=block(width:100%,height:h,middle(x))
 let span(n,x)=table.cell(colspan:n,x)
 let values(k)=field(k,private:true)
 let notes(x)=block(width:100%,above:0pt,below:0pt,text(font:f,size:10.5pt,top-edge:10.5pt,x))
 block(width:100%,above:0pt,below:0pt,align(center,text(size:15pt,weight:"bold",
  [安阳学院毕业论文（设计）指导教师指导记录表（#field("sequence")）])))
 v(54pt)
 let entry=block(width:100%,above:0pt,below:0pt,{
  set par(first-line-indent:(amount:24pt,all:true),leading:9pt,spacing:9pt)
  show table:set par(first-line-indent:0pt)
  show figure.caption:set par(first-line-indent:0pt)
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
   block(sticky:true,above:5pt,below:3pt,[参考文献])
   manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)
  }
  if "appendix" in slots {slots.appendix}
 })
 let report=context {
  let h=measure(block(width:334pt,above:0pt,below:0pt,entry)).height
  entry
  if h < 284pt {v(284pt - h)}
 }
 table(columns:(95.2pt,139.2pt,80.8pt,1fr),rows:(auto,auto,auto,auto,auto,auto,auto),stroke:.55pt,inset:(x:6pt,y:5pt),
  align:center+horizon,
  cell([学生姓名],27.5pt),names.join("、"),[学生学号],values("student_id"),
  cell([学生班级],28.1pt),span(3,values("student_class")),
  table.cell(inset:(x:1pt,y:5pt),cell(text(tracking:-.45pt,[论文（设计）题目]),25.2pt)),span(3,meta.title),
  cell([指导方式],28.4pt),values("guidance_method"),[指导日期],values("guidance_date"),
  cell([指导项目],29.3pt),span(3,values("guidance_project")),
  [指导内容],table.cell(colspan:3,align:top+left,breakable:true,report),
  table.cell(colspan:4,align:top+left,block(width:100%,height:54pt,inset:(left:6pt,top:9pt),[指导教师签字：])))
 v(28pt)
 notes([注：1.指导方式主要包括：当面指导、网络指导、电话指导等，如有其他指导方式，请注明；])
 v(4pt)
 notes([　　2.指导项目主要包括：开题报告、设计过程、作品、设计说明书、实验方案、实验过程、实验数据处理、调研方案、调研过程、调研数据处理、论文等。])
}
