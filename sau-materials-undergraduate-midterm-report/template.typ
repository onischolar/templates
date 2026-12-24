
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let val(k)={let x=meta.at(k,default:none);if x==none {""}else{x}}
 let pv(k)=if named {val(k)}else{""}
 let fnt=(..latin-serif,..zh-serif).dedup()
 let tx(x,sz:12pt,w:"regular")=text(font:fnt,size:sz,top-edge:sz,bottom-edge:0pt,weight:w,x)
 let htitle(x)=align(center,block(width:100%,sticky:true,below:12pt,x))
 set page(paper:"a4",margin:(x:25mm,y:20mm),header:none,footer:none,numbering:none)
 set document(title:meta.title,author:authors)
 set text(font:fnt,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:9.3pt,spacing:9.3pt)
 show raw.where(block:true):oni-raw-block
 set heading(numbering:(..xs)=>{
   let n=xs.pos()
   numbering(("一、","（一）","1.","（1）").at(calc.min(n.len()-1,3)),n.last())
 })
 show heading:it=>block(width:100%,sticky:true,above:9.3pt,below:9.3pt,{
  set par(first-line-indent:0pt)
  tx(it,sz:if it.level==1 {14pt}else{12pt})
 })
 {
  set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:10pt)
  v(79pt)
  htitle(tx([毕业论文（设计）中期进展报告],sz:26pt))
  v(80pt)
  for (k,x) in (
    ([学院：],[材料科学与工程学院]),([专业：],pv("major")),
    ([学生姓名：],authors.join("、")),([指导教师：],pv("supervisor")),
  ) {htitle(tx([#k #x],sz:16pt))}
  v(12pt)
  htitle(tx(if pv("report_date")=="" {[　　　年　　月　　日]}else{pv("report_date")},sz:16pt))
 }
 pagebreak(weak:true)
 {
  set par(first-line-indent:0pt,justify:false,leading:12pt,spacing:12pt)
  htitle(tx(meta.title,sz:16pt))
 }
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 set math.equation(numbering:"(1)")
 slots.body
 if slots.bibliography not in (none,[],[ ]) {
  block(sticky:true,above:9.3pt,below:9.3pt,tx([参考文献],sz:14pt))
  {
    slots.at("bib_manual", default: none)
    if slots.bib_entries.len()>0 {
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:9.3pt,entry-spacing:9.3pt)
    }
  }
 }
 if "appendix" in slots {slots.appendix}
 {
  set par(first-line-indent:0pt,justify:false,leading:9.3pt,spacing:9.3pt)
  block(sticky:true,above:10pt,below:5pt,tx([指导教师评阅意见：],sz:14pt))
  if pv("advisor_review")!="" {pv("advisor_review").split("\n").map(p=>[ #p ]).join(parbreak())}
  else {v(25pt,weak:true)}
  block(width:100%,breakable:false,above:14pt,align(right,[指导教师签字：#h(86pt)]))
 }
}
