#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let val(k)={let v=meta.at(k,default:none);if v==none {""}else{v}}
 let pv(k)=if named {val(k)}else{""}
 let fonts=zh-strong
 let txt(x,sz:14pt,font:fonts)=text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,[#x])
 let fld(x,w:64pt,sz:14pt)=block(width:w,above:0pt,below:0pt,stroke:(bottom:.8pt),inset:(bottom:2pt),align(center,txt(x,sz:sz)))
 let lab(x)=txt(x)
 let two(k1,d1,k2,d2,w1:55pt,w2:63pt)=grid(columns:(w1,w2,70pt,1fr),align:left,lab(k1),d1,lab(k2),d2)
 let head(x)=align(center,block(width:100%,x))
 set document(title:meta.title,author:authors)
 set page(paper:"a4",margin:(left:85pt,right:85pt,top:43pt,bottom:17.5pt),header:none,footer:none,numbering:none)
 {
  set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
  v(83pt)
  head(txt([北京大学工学院课程报告专用纸],sz:22pt))
  v(23pt)
  head(txt([#(if val("year_start")=="" {[20　]}else {val("year_start")})–#(if val("year_end")=="" {[20　]}else {val("year_end")}) 学年第 #(if val("semester")=="" {[　]}else {val("semester")}) 学期],sz:15pt))
  v(27pt)
  let name-width=if authors.len()>1 {118pt}else{63pt}
  two([姓　名：],fld(authors.join("、"),w:name-width),[学　号：],txt(pv("student_id")),w2:name-width)
  v(17.5pt)
  two([课程名称：],fld(val("course_name"),w:63pt),[主讲教师：],txt(pv("teacher")),w1:70pt)
  v(79pt)
  grid(columns:(48pt,1fr),column-gutter:0pt,align:left,txt([题目：],sz:16pt),txt(meta.title,sz:16pt))
  v(123pt,weak:true)
  move(dx:-9pt,line(length:432pt,stroke:1.5pt))
  v(18pt)
  txt([教师评语：])
  grid(columns:(1fr,0pt),align:top,txt(pv("teacher_review")),box(width:0pt,height:89pt))
  v(17pt,weak:true)
  two([成　绩：],fld(pv("grade")),[教师签名：],[],w2:69pt)
  v(1fr)
  head(txt([工学院教务办公室（本科）制　2007.12],sz:9pt))
 }
 if slots.body!=[] or slots.bib_entries.len()>0 {
  pagebreak(weak:true)
  set page(margin:25.4mm)
  set text(font:(..latin-serif,..zh-serif).dedup(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:9pt,spacing:9pt)
  set heading(numbering:"1.1")
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set par(first-line-indent:0pt)
  show table:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  slots.body
  if slots.bibliography not in (none,[],[ ]) {
   block(sticky:true,above:8pt,below:5pt,text(font:zh-sans,weight:"bold")[参考文献])
   {slots.at("bib_manual",default:none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:7pt,entry-spacing:7pt)}}
  }
  if "appendix" in slots {slots.appendix}
 }
}
