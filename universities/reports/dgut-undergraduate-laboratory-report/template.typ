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
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let value(k,private:false)={let x=meta.at(k,default:none);if x==none or (private and not named) {""}else{str(x)}}
 let font=(..latin-serif,..zh-serif).dedup()
 let tx(x,s:12pt,b:false)=text(font:(..latin-sans,..zh-sans).dedup(),size:s,weight:if b {"bold"}else{"regular"},top-edge:s,bottom-edge:0pt,[#x])
 let blank(x,w)=block(width:w,above:0pt,below:0pt,inset:(bottom:2.3pt),stroke:(bottom:.58pt),grid(columns:(1fr,0pt),align:top,tx(x,s:14pt),box(width:0pt,height:14pt)))
 let fields(pairs)=grid(columns:pairs.map(a=>a.at(0)).flatten(),align:top,..pairs.fold((),(acc,a)=>acc+a.at(1)).map(((label,x,w))=>if label {tx(x,s:14pt,b:true)}else {blank(x,w)}).flatten())
 let line-field(label,x,w)=((auto,w,8pt),((true,label,0pt),(false,x,w),(true,[],0pt)))
 let row(label,x,h)=block(above:0pt,below:0pt,grid(columns:(1fr,0pt),align:top+left,[#tx(label,b:true)#parbreak()#tx(x)],box(width:0pt,height:h)))
 let outline=(.5pt + black)
 set document(author:authors,title:meta.title)
 set page(paper:"a4",margin:(x:47.7pt,top:57pt,bottom:32.5pt),header:none,footer:none,numbering:none)
 set text(font:font,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:7.2pt,spacing:7.2pt)
 v(20pt)
 align(center,tx([东莞理工学院实验报告],s:26pt,b:true))
 v(18.2pt)
 pad(left:9.1pt,fields((
  line-field([所在学院],value("college",private:true),112pt),
  line-field([年级],value("cohort",private:true),37pt),
  line-field([专业班级],value("major_class",private:true),106pt),
 )))
 v(7.7pt)
 pad(left:9.1pt,fields((
  line-field([姓名],authors.join("、"),if authors.len()>0 {calc.min(87pt,calc.max(44pt,authors.join("").len()*14pt+3pt))}else{44pt}),
  line-field([学号],value("student_id",private:true),93pt),
  line-field([日期],value("report_date"),if value("report_date")!="" {110pt}else{56pt}),
  line-field([成绩],value("grade",private:true),56pt),
 )))
 v(29.9pt)
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 let field(label,x,cols:1)=table.cell(colspan:cols,align:left+horizon,grid(columns:(auto,1fr),column-gutter:12pt,align:left+horizon,tx(label,b:true),tx(x)))
 let stretch(label,key)=table.cell(colspan:2,align:top+left,pad(top:10.4pt,row(label,value(key),52.5pt)))
 let exp=if value("experiment")=="" {meta.title}else{value("experiment")}
 let user=slots.body
 table(columns:(241pt,1fr),rows:(62.9pt,31.7pt,31.7pt,auto,auto,auto,auto),stroke:outline,inset:(x:5.5pt,y:0pt),
  field([课程#linebreak()名称],value("course")),field([实验室#linebreak()名　称],value("laboratory",private:true)),
  field([实验名称],exp,cols:2),
  field([同组同学],value("group",private:true)),field([指导教师],value("advisor",private:true)),
  stretch([1. 实验目的],"purpose"),
  stretch([2. 实验设备],"equipment"),
  stretch([3. 实验原理],"principle"),
  table.cell(colspan:2,align:top+left,breakable:true,block(breakable:true)[#v(11pt)#tx([4. 实验内容和步骤],b:true)#parbreak()#user#v(1fr)]),
 )
 pagebreak(weak:true)
 table(columns:(1fr,),stroke:outline,inset:(x:5.5pt,y:0pt),
  table.cell(inset:0pt,block(height:530.9pt,[])),
  table.cell(align:top+left,breakable:true,block(breakable:true)[
   #v(11pt)#tx([5. 实验数据记录及（分析）讨论],b:true)#parbreak()
   #tx(value("data_discussion"))
   #if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    block(sticky:true,tx([参考文献],b:true))
    manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:5pt,entry-spacing:5pt)
   }
   #if "appendix" in slots {slots.appendix}
   #v(1fr)
  ]),
 )
}
