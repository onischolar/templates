#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let m(k,private:false)={
    let a=meta.at(k,default:none)
    if a==none or (private and meta.is_blind){""}else{str(a)}
  }
  let s(k)=slots.at(k,default:[])
  let preview=m("report_kind")=="preview"
  let by=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let f=(..zh-sans,..latin-serif).dedup()
  let tx(x,z:12pt,b:false)=text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:if b{"bold"}else{"regular"},x)
  let mid(x)=align(center,x)
  let value(x,at:1.8pt)=block(width:100%,inset:(bottom:at),stroke:(bottom:.6pt),if x in (none,"",[]){block(height:12pt)}else{tx(x)})
  let gap()=v(31.2pt)
  let form(cols,..cells)=block(width:100%,above:0pt,below:0pt,breakable:false,grid(columns:cols,align:left+top,..cells.pos()))
  set document(title:meta.title,author:by)
  set page(paper:"a4",margin:(x:89.85pt,y:68.05pt),header:none,footer:none,numbering:none)
  set text(font:f,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:19.2pt,spacing:19.2pt,justify:false)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  set heading(numbering:"1.1")
  set math.equation(numbering:"(1)")
  v(8.9pt)
  if preview{mid(tx([齐鲁工业大学（山东省科学院）实验预习报告],z:15pt,b:true))}
  else{form((66.2pt,1fr,24pt,32pt),[],tx([齐鲁工业大学（山东省科学院）实验报告],z:15pt,b:true),pad(top:4.5pt,tx([成绩],z:10.5pt)),[])}
  v(if preview{33.2pt}else{29.9pt})
  let date=m("experiment_date")
  let date-wide=date!=""
  form((54pt,if date-wide{80pt}else if preview{120pt}else{114pt},if preview{6pt}else{12pt},54pt,if date-wide{52pt}else{78pt},6pt,54pt,1fr),
    tx([课程名称]),value(m("course")),[],tx([指导教师]),value(m("instructor",private:true)),[],tx([实验日期]),tx(date))
  v(48.6pt)
  form((72pt,if preview{102pt}else{96pt},if preview{6pt}else{6pt},54pt,78pt,6pt,54pt,1fr),
    tx([学部（学院）]),value(m("college",private:true)),[],tx([专业班级]),value(m("class_name",private:true)),[],tx([实验地点]),tx(m("venue")))
  v(48.6pt)
  form((54pt,if preview{84pt}else{60pt},6pt,30pt,84pt,6pt,42pt,1fr),
    tx([学生姓名]),value(by.join("、")),[],tx([学号]),value(m("student_id",private:true)),[],tx([同组人]),tx(m("partners",private:true)))
  v(48.6pt)
  form((78pt,1fr),tx([实验项目名称]),if meta.title==""{line(length:12pt,start:(0pt,13.8pt),stroke:.6pt)}else{tx(meta.title)})
  v(48.6pt)
  let part(label,x)=pad(left:21pt,layout(size=>{
    let occupied=measure(block(width:size.width,x)).height > 0pt
    block(above:0pt,below:0pt,sticky:occupied,text(fill:rgb("#ff0000"),tx(label)))
    if occupied{v(8pt);x;v(12pt)}else{gap()}
  }))
  let record=if s("body")==[] and (slots.at("bibliography",default:none) in (none,[],[ ])){[]}else{
    s("body")
    if (slots.at("bibliography",default:none) not in (none,[],[ ])){
      block(sticky:true,tx([参考文献]))
      manual-and-structured-bib(slots,mode:"hanging",entries:s("bib_entries"),leading:7pt,entry-spacing:7pt)
    }
  }
  part([一、实验目的和要求],m("objective"))
  part([二、实验原理],m("principle"))
  if preview{
    part([三、实验方法与步骤],m("procedure"))
    part([四、实验数据记录表格],record)
    part([五、预习遇到的问题],m("reflection"))
  }else{
    part([三、主要仪器设备、试剂或材料],m("materials"))
    part([四、实验方法与步骤],m("procedure"))
    part([五、实验数据记录、处理及结果分析],record)
    part([六、讨论、心得],m("reflection"))
  }
  if s("appendix") not in ([],none){
    pagebreak(weak:true)
    mid(tx([齐鲁工业大学（山东省科学院）实验报告（附页）],z:15pt,b:true))
    v(21pt)
    s("appendix")
  }
}
