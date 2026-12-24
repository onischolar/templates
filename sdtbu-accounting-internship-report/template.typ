#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let nm=authors.join("、")
 let val(k)={let v=meta.at(k,default:none);if v==none {""}else{v}}
 let pd(k)=if named {val(k)}else{""}
 let grad=val("practice_kind")=="graduate"
 let kind=if grad {[毕业实习报告]}else{[专业实习报告]}
 let song=(..latin-serif,..zh-serif).dedup()
 let fmt(x,font:song,sz:12pt,w:"regular")=text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,weight:w,x)
 let mid(x)=align(center,x)
 let br()=pagebreak(weak:true)
 set document(title:meta.title,author:authors)
 set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:26mm,right:26mm),header:none,footer:none,numbering:none)
 set text(font:song,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(justify:true,first-line-indent:(amount:24pt,all:true),leading:10pt,spacing:10pt)
 show raw.where(block:true):oni-raw-block
 set heading(numbering:(..n)=>{
  let a=n.pos()
  numbering(("一、","（一）","1.","（1）").at(calc.min(a.len()-1,3)),a.last())
 })
 show heading:it=>block(width:100%,sticky:true,above:if it.level==1 {21pt}else{10pt},below:if it.level==1 {21pt}else{10pt},{
  set par(first-line-indent:0pt)
  fmt(it,font:if it.level==1 {zh-sans}else{song},w:if it.level<=2 {"bold"}else{"regular"})
 })
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 set table(stroke:.5pt,inset:5pt)
 set math.equation(numbering:"(1)")
 {
  set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
  v(44pt)
  mid(fmt([山 东 工 商 学 院],font:zh-kai,sz:26.25pt))
  v(5pt)
  mid(fmt([SHANDONG INSTITUTE OF BUSINESS AND TECHNOLOGY],font:latin-serif,sz:14.25pt))
  v(36pt)
  mid(fmt(kind,font:zh-kai,sz:56.25pt))
  v(7pt)
  mid(fmt([PRACTICE REPORT],font:latin-serif,sz:15pt,w:"bold"))
  v(34pt)
  let cap(a,b)=mid([#fmt(a,sz:14.25pt)#linebreak()#fmt(b,font:latin-serif,sz:14.25pt)])
  let ruled(x,w:100%)=block(width:w,stroke:(bottom:.5pt),inset:(bottom:2pt),above:0pt,below:0pt,mid(fmt(x,sz:14.25pt)))
  let cv(k)=ruled(pd(k))
  mid(grid(columns:(118fr,128fr,85fr,128fr),rows:auto,row-gutter:14pt,align:center+horizon,column-gutter:0pt,
   grid.cell(colspan:2,cap([实习单位],[Company Name])),grid.cell(colspan:2,ruled(pd("company"),w:84%)),
   cap([分院（系别）],[Department]),ruled([会计学院]),cap([专　业],[Specialty]),cv("major"),
   cap([班　级],[Class]),cv("student_class"),cap([学　号],[Number]),cv("student_id"),
   cap([姓　名],[Name]),ruled(nm),cap([完成日期],[Date]),ruled(if pd("report_date")!="" {pd("report_date")}else{[　年　月　日]}),
   cap([指导教师],[Advisor]),cv("supervisor"),cap([教师职称],[Advisor’ Title]),cv("advisor_rank"),
  ))
 }
 br()
 let body-start=<sdtbu-practice-report-start>
 let folio=context {
  let found=query(body-start)
  if found.len()>0 {mid(move(dy:-10.5pt,fmt(str(here().page()-found.first().location().page()+1),font:latin-serif,sz:10.5pt)))}
 }
 set page(footer:folio,footer-descent:40%)
 [#metadata(none)#body-start]
 slots.body
 if (slots.bibliography not in (none,[])) {
  block(sticky:true,above:11pt,below:5pt,fmt([参考文献],font:zh-sans,w:"bold"))
  render-bib((slots.at("bib_manual", default: none)), leading: 10pt, entry-spacing: 10pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:10pt,entry-spacing:10pt)}
 }
 if "appendix" in slots {slots.appendix}
 br()
 set page(margin:(x:61.5pt,top:79pt,bottom:34pt),footer:none)
 set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
 let vertical(s)=s.clusters().map(x=>fmt(x,sz:14pt)).join(linebreak())
 let content(k)=fmt(pd(k),sz:14pt)
 let stamp(x)=align(right,[#fmt(x,sz:14pt)#h(24pt)])
 mid(fmt([山东工商学院学生实习鉴定表],sz:16pt,w:"bold"))
 v(11pt)
 grid(columns:(1.15fr,1fr,1fr,1fr),align:left,
  fmt([院（部）：会计学院],sz:14pt),fmt([专业：#pd("major")],sz:14pt),
  fmt([班级：#pd("student_class")],sz:14pt),fmt([实习成绩：#pd("practice_grade")],sz:14pt))
 v(9pt)
 table(columns:(54pt,58.5pt,112.5pt,112.5pt,134.5pt),rows:(31.7pt,31.7pt,187.7pt,111pt,34.9pt,143pt,20.3pt,37pt),
  align:center+horizon,stroke:.5pt,inset:5pt,
  table.cell(colspan:2,fmt([姓名],sz:14pt)),fmt(authors.at(0,default:""),sz:14pt),fmt([实习类别],sz:14pt),fmt(if grad {[毕业实习]}else{[专业实习]},sz:14pt),
  table.cell(colspan:2,fmt([实习单位],sz:14pt)),fmt(pd("company"),sz:14pt),fmt([实习时间],sz:14pt),fmt(pd("practice_dates"),sz:14pt),
  vertical("实习小结"),table.cell(colspan:4,align:top+left,content("summary")),
  table.cell(rowspan:2,vertical("实习单位评语")),table.cell(colspan:4,stroke:(bottom:none),align:top+left,content("company_review")),
  table.cell(colspan:4,stroke:(top:none),align:bottom+right,stamp([单位公章（签字）：])),
  table.cell(rowspan:2,vertical("院指导教师评语")),table.cell(colspan:4,stroke:(bottom:none),align:top+left,content("advisor_review")),
  table.cell(colspan:4,stroke:(top:none),align:bottom+right,stamp([指导教师（签字）：])),
  vertical("备注"),table.cell(colspan:4,align:top+left,content("form_note")),
 )
 block(above:2pt,inset:(left:18pt),fmt([注：院指导教师的评语应根据学生的实习报告、实习单位的评语以及学生在实习工作中的各种实际表现，综合填写],sz:10.5pt))
}
