#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let get(k)={let z=meta.at(k,default:none);if z==none {""}else{z}}
 let pv(k)=if named {get(k)}else{""}
 let f=(..latin-serif,..zh-serif).dedup()
 let t(x,size:10.5pt,weight:"regular")=text(font:f,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x)
 let b(x)=t(x,weight:"bold")
 let notes(x)=if x!="" {x.split("\n").map(z=>[ #z ]).join(parbreak())}
 let tick(flag) = box(width:7.4pt,height:7.4pt,baseline:-.7pt,stroke:.55pt,{
  if flag {
   place(top+left,line(start:(.8pt,3.6pt),end:(2.9pt,5.5pt),stroke:.65pt))
   place(top+left,line(start:(2.9pt,5.5pt),end:(6.6pt,1.65pt),stroke:.65pt))
  }
 })
 let check(label,v,key)=[#tick(v==key)#h(2pt)#label]
 let yesno(show-label,k)=[#show-label#h(6pt)#check([有],get(k),"yes")#h(13pt)#check([无],get(k),"no")]
 let fill(x,min)=grid(columns:(1fr,0pt),align:top,x,box(width:0pt,height:min))
 let appending=get("draft_attached")=="separate"
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(left:74pt,right:57pt,top:79pt,bottom:47pt),header:none,footer:none,numbering:none)
 set text(font:f,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 t([附件 5],size:15pt)
 v(31pt)
 align(center,block(width:100%,t([本科生毕业论文（设计）中期检查报告],size:16pt,weight:"bold")))
 v(19pt)
 let kind=get("thesis_type")
 let progress=if get("progress")!="" {notes(get("progress"))}else {[
  1. 论文撰写情况（已完成内容占总内容百分比）。#linebreak()
  2. 已完成的实验、取得的结果及所占进度。#linebreak()
  3. 文献阅读情况，包括中英文文献篇数。
 ]}
 let plan=if get("next_plan")!="" {notes(get("next_plan"))}else {[1. 论文完成时间和篇幅。 2. 存在问题及解决办法。]}
 let review=if pv("advisor_review")!="" {notes(pv("advisor_review"))}else {[请指导教师核实填写情况，并评估论文完成、检测与答辩准备。]}
 set table(stroke:.5pt,inset:5pt)
 table(columns:(32.5pt,81pt,45pt,72pt,54pt,63pt,45pt,72pt),
  rows:auto,
  align:left+horizon,
  b([姓名]),fill(t(names.join("、")),21.5pt),b([学号]),t(pv("student_id")),b([指导教师]),t(pv("supervisor")),b([班级]),t(pv("student_class")),
  table.cell(rowspan:2,b([最终#linebreak()论文#linebreak()题目])),table.cell(colspan:7,fill([中文：#meta.title],18pt)),
  table.cell(colspan:7,fill([英文：#get("title_en")],18pt)),
  table.cell(colspan:2,b([论文撰写形式])),table.cell(colspan:6,fill({
   check([实验型论文],kind,"experiment");h(22pt)
   check([文献综述型论文],kind,"review");h(22pt)
   check([调研报告类论文],kind,"survey");linebreak()
   check([其他类型（请详细说明）],kind,"other")
   if kind=="other" and get("type_detail")!="" {[ #get("type_detail")]}
  },22pt)),
  table.cell(colspan:2,align:center+horizon,b([档案材料])),table.cell(colspan:6,fill({
   yesno([任务书（新）：], "task_file");h(17pt)
   check([签字齐全],get("task_signed"),"yes");h(16pt)
   check([签字不齐全],get("task_signed"),"no");linebreak()
   yesno([开题报告：], "proposal_file");linebreak();yesno([文献翻译：], "translation_file")
  },46pt)),
  table.cell(colspan:2,align:center+horizon,b([论文进展情况])),table.cell(colspan:6,align:top+left,fill(progress,100pt)),
  table.cell(colspan:2,align:center+horizon,b([下一步计划])),table.cell(colspan:6,align:top+left,fill(plan,40pt)),
  table.cell(colspan:2,rowspan:2,align:center+horizon,b([指导教师意见])),table.cell(colspan:6,stroke:(bottom:none),align:top+left,fill(review,95pt)),
  table.cell(colspan:6,stroke:(top:none),fill(align(center,[指导教师签名：#h(48pt)#linebreak()日期：#h(86pt)]),25pt)),
  table.cell(colspan:8,align:top+left,fill({
   t([#b[请在下一页补充现阶段论文撰写内容]，包括文献综述、研究方法及阶段结果。],size:11.5pt)
   linebreak()
   t([已完成论文初稿的，可直接附在报告之后，无须在此重复。],size:11.5pt)
  },50pt)),
 )
 block(width:100%,above:2pt,below:0pt,t([备注：题目改动时应同步更换并签署任务书和开题报告；定题后原则上不再更改。表中各项必须真实准确，毕业论文正文不少于一万字。指导教师据实判断，以便学院及时提供帮助。],size:10pt))
 if not appending or slots.body!=[] or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
  pagebreak(weak:true)
  show heading:it=>block(sticky:true,above:7pt,below:5pt,b(it))
  set heading(numbering:"1.1")
  set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:9pt,spacing:9pt)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {block(sticky:true,b([参考文献]));manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)}
  if "appendix" in slots {slots.appendix}
 }
}
