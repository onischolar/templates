#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let pr(k)=if blind{""}else{m(k)}
 let authors=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let sans=(..zh-sans,..latin-sans).dedup()
 let serif=(..zh-serif,..latin-serif).dedup()
 let title=[硕士研究生实践教育总结报告]
 set document(title:m("title",d:title))
 set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:29.8mm,right:29.8mm),header:none,footer:none)
 set text(font:serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
 set par(justify:true,leading:8pt,spacing:8pt,first-line-indent:(amount:24pt,all:true))
 show raw.where(block:true):oni-raw-block
 {
  set page(margin:(top:87pt,bottom:55pt,left:90pt,right:90pt))
  set text(font:sans,size:14pt,top-edge:14pt)
  set par(justify:false,leading:6pt,spacing:6pt,first-line-indent:0pt)
  v(1fr)
  align(center,text(size:36pt,top-edge:36pt)[中国农业大学])
  v(77pt)
  align(center,text(size:22pt,top-edge:22pt,title))
  v(1.3fr)
  let vals=(
   ([学#h(37pt)号],pr("student_id")),
   ([姓#h(37pt)名],authors.join("、")),
   ([学#h(37pt)院],pr("college")),
   ([专业 / 领域],pr("major")),
   ([校内导师（含兼职一导）],pr("internal_supervisor")),
   ([校外合作导师],pr("external_supervisor")),
  )
  for (i,r) in vals.enumerate(){
   grid(columns:(195pt,1fr),inset:0pt,align:top+left,[#h(30pt)#r.first()],r.last())
   if i < 5{v(21pt)}
  }
  v(0.6fr)
  align(center,[中国农业大学研究生院制])
  v(14pt)
  align(center,if pr("report_date")==""{[年#h(25pt)月#h(25pt)日]}else{pr("report_date")})
 }
 let band(label,body,empty:0pt,last:false)={
  block(width:100%,above:0pt,below:0pt,inset:(x:5.4pt,y:10pt),stroke:(left:0.5pt,right:0.5pt,top:0.5pt,bottom:if last{0.5pt}else{0pt}),breakable:true)[
   #block(width:100%,sticky:true,above:0pt,below:10pt)[
    #set text(font:sans)
    #set par(justify:false,first-line-indent:0pt,leading:19pt,spacing:19pt)
    #label
   ]
   #context if measure(body,width:410pt).height < 1pt {rect(width:1pt,height:empty,stroke:none)}else{body}
  ]
 }
 band([1、基本情况介绍],s("practice-background"),empty:122pt)
 band([2、实践教育总结（包括了解本专业相关行业现状、解决实际问题的能力、综合素质提升等方面的收获和体会，不少于 1500 字）],s("body"),empty:247pt)
 band([3、本人在实践教育中取得的标志性成果],s("practice-outcomes"),empty:133pt,last:true)
 block(width:100%,inset:(left:5.4pt),above:6pt,below:0pt)[
  #set text(size:10.5pt,top-edge:10.5pt)
  #set par(first-line-indent:0pt)
  （可加页）
 ]
 if slots.at("bibliography",default:none) not in (none,[]){
  block(sticky:true,text(font:sans,weight:"bold")[参考文献])
  { {set par(first-line-indent:0pt,leading:8pt,spacing:8pt);(slots.at("bib_manual", default: none))};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:8pt,entry-spacing:8pt)}}
 }
 s("appendix")
}
