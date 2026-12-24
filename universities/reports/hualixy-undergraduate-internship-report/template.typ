#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let vis=not meta.is_blind
 let people=if vis {meta.authors.map(a=>a.name)}else{()}
 let val(k,shared:false)={let x=meta.at(k,default:none);if x==none or (not shared and not vis) {""}else{str(x)}}
 let lab(x,s:12pt,b:false,c:black)=text(font:(..latin-serif,..zh-serif).dedup(),size:s,weight:if b {"bold"}else{"regular"},fill:c,top-edge:s,bottom-edge:0pt,[#x])
 let emph(x,s)=text(font:zh-sans,weight:"bold",size:s,top-edge:s,bottom-edge:0pt,x)
 let row(a,b,w:113pt,min:32pt)=grid(columns:(w,1fr,0pt),align:top,a,b,box(width:0pt,height:min))
 let cell(x,height:32pt)=grid(columns:(1fr,0pt),align:left+horizon,x,box(width:0pt,height:height))
 let review-panel(x,height:32pt)=grid(columns:(1fr,0pt),align:top+left,x,box(width:0pt,height:height))
 let check(on)=box(width:9pt,height:9pt,stroke:.6pt,baseline:1pt,if on {place(dx:1pt,dy:1pt,line(start:(0pt,4pt),end:(2.5pt,7pt),stroke:.8pt))+place(dx:1pt,dy:1pt,line(start:(2.5pt,7pt),end:(7.6pt,0pt),stroke:.8pt))})
 let red=rgb("#FF0000")
 set document(title:meta.title,author:people)
 set page(paper:"a4",margin:(left:56.7pt,right:35.5pt,top:56.7pt,bottom:59.7pt),header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:9.25pt,spacing:9.25pt)
 v(12pt)
 align(center,emph([附表 E 广州华立学院毕业实习报告书],26pt))
 v(72pt)
 pad(left:64pt,stack(spacing:0pt,
  row(lab([二级学院：],s:16pt),lab(val("college"),s:16pt),min:54pt),
  row(lab([专业班级：],s:16pt),lab(val("major_class"),s:16pt),min:54pt),
  row(lab([学　　号：],s:16pt),lab(val("student_id"),s:16pt),min:54pt),
  row(lab([姓　　名：],s:16pt),lab(people.join("、"),s:16pt),min:54pt),
  row(lab([学校指导教师：],s:14pt),lab(val("college_advisor"),s:16pt),min:54pt),
  row(lab([企业指导教师：],s:14pt),lab(val("unit_advisor"),s:16pt),min:54pt),
  row(lab([实习单位：],s:16pt),lab(val("unit"),s:16pt),min:30pt),
 ))
 v(7pt)
 align(center,lab(if val("report_date",shared:true)=="" {[20　年　月　日]}else{val("report_date",shared:true)},s:14pt))
 v(4pt)
 align(center,lab([广州华立学院教务处制],s:14pt))
 v(7pt)
 line(length:144pt,stroke:.5pt)
 block(above:4pt,below:0pt,lab([填写与提交说明],s:11pt,b:true))
 {
  set par(leading:8.5pt,spacing:8.5pt)
  lab([1. 实习报告书应如实、完整填写，不得抄袭。#linebreak()
   2. 实习结束前交企业指导教师批阅，完成评价与签章。#linebreak()
   3. 企业批阅签章后扫描成 PDF，或清晰拍照编入 Word，上传校友邦「实习报告」。文件名为「班级 - 姓名 - 学号 - 实习单位」。#linebreak()
   4. 学校指导教师在「报告批阅」内批阅；按实际反馈修改。#linebreak()
   5. 纸质报告按学院通知归档，电子版与纸质版应一致。],s:10.5pt)
 }
 pagebreak(weak:true)
 v(10pt)
 align(center,emph([广州华立学院毕业实习报告书],22pt))
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 let body={
  set par(leading:7pt,spacing:7pt)
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
   block(sticky:true,lab([参考文献],b:true))
   manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:5pt,entry-spacing:5pt)
  }
  if "appendix" in slots {slots.appendix}
 }
 let instruction=[学生实习情况汇报（内容包括：实习目的、要求、时间、地点、实习具体内容与安排、步骤、做法、成（效）果和实习收获体会等。）（可加附页）]
 let span(x)=table.cell(colspan:3,x)
 table(columns:(124.3pt,102.5pt,99.3pt,177pt),inset:(x:5.3pt,y:0pt),stroke:.43pt,align:left+horizon,
  cell(lab([实习单位],s:10.5pt),height:33.5pt),span(lab(val("unit"),s:10.5pt)),
  cell(lab([实习地址],s:10.5pt),height:33.5pt),span(lab(val("unit_address"),s:10.5pt)),
  cell(lab([单位联系人],s:10.5pt),height:33.5pt),lab(val("unit_contact"),s:10.5pt),align(center,lab([单位联系电话],s:10.5pt)),lab(val("unit_phone"),s:10.5pt),
  cell(lab([实习单位指导教师],s:10.5pt),height:39.1pt),lab(val("unit_advisor"),s:10.5pt),align(center,lab([实习单位指导教师#linebreak()联系电话],s:10.5pt)),lab(val("unit_advisor_phone"),s:10.5pt),
  cell(lab([学院指导教师],s:10.5pt),height:39.1pt),lab(val("college_advisor"),s:10.5pt),align(center,lab([学院指导教师联系#linebreak()电话],s:10.5pt)),lab(val("college_advisor_phone"),s:10.5pt),
  table.cell(colspan:4,breakable:true,align:top+left,inset:(x:5.3pt,y:4pt),block(breakable:true)[#lab(instruction,s:11pt)#parbreak()#body#v(1fr)]),
 )
 pagebreak(weak:true)
 let levels=("优秀","良好","中等","及格","不及格")
 let ratings=levels.map(x=>[#check(val("unit_rating")==x)#x]).join([　])
 table(columns:(32.3pt,1fr),stroke:.43pt,inset:(x:5.3pt,y:5pt),
  table.cell(colspan:2,inset:0pt,block(height:315.5pt,[])),
  table.cell(rowspan:2,align:left+top,pad(top:30pt,lab([实#linebreak()习#linebreak()单#linebreak()位#linebreak()评#linebreak()价]))),
  review-panel(stack(spacing:7pt,lab([（一）企业指导教师评语：],b:true),lab([（从出勤情况、工作态度、实操能力、任务完成质量、团队协作、专业素养、学习能力等方面综合评价，提出优缺点与发展建议）],s:11pt),lab(val("unit_review"))),height:155pt),
  review-panel(stack(spacing:17pt,lab([（二）实习单位评价等级],b:true),lab([评价等级：#ratings],s:14pt,b:true),v(25pt),align(right,lab([企业指导教师签名：#"__________"])),align(right,lab([实习单位（盖章）：　　　　　　　])),align(right,lab([评价日期：　　　年　　月　　日]))),height:226pt),
 )
 pagebreak(weak:true)
 table(columns:(35.2pt,1fr),stroke:.43pt,inset:(x:5.3pt,y:5pt),
  table.cell(rowspan:2,align:left+horizon,lab([学院#linebreak()指导#linebreak()教师#linebreak()评阅#linebreak()意见],c:red)),
  review-panel(stack(spacing:7pt,lab([（三）评阅评语：],c:red,b:true),lab([（对照实习报告内容，从实习过程的真实性、实习内容的专业性、成果的具体性、反思的深入性、行业认知的提升度等方面针对性评价，提出改进建议）],s:11pt,c:red),lab(val("college_review"),c:red)),height:394pt),
  review-panel(stack(spacing:13pt,lab([（四）评阅等级： #val("college_rating")],s:14pt,c:red,b:true),v(131pt),align(right,lab([学院指导教师签名：　　　　],c:red)),align(right,lab([年　　月　　日],c:red))),height:287pt),
 )
}
