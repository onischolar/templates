#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let value=meta.at(k,default:d);if value==none{d}else{value}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let pr(k)=if blind{""}else{m(k)}
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let title=[专业实践总结报告]
 let sans=(..zh-sans,..latin-sans).dedup()
 let serif=(..zh-serif,..latin-serif).dedup()
 set document(title:m("title",d:title))
 set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:27mm,right:27mm),header:none,footer:none)
 set text(font:serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
 set par(justify:true,first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt)
 show raw.where(block:true):oni-raw-block
 let bt(n,b)=text(font:sans,b,size:n,top-edge:n,bottom-edge:0pt,weight:"bold")
 let cap(b)=block(width:100%,above:0pt,below:0pt,align(center,bt(42pt,b)))
 {
  set page(margin:(top:92pt,bottom:41pt,left:90pt,right:90pt))
  set text(font:sans,size:15pt,top-edge:15pt)
  set par(justify:false,leading:5pt,spacing:5pt,first-line-indent:0pt)
  cap([北京化工大学])
  v(47.5pt)
  cap([专业学位研究生])
  v(116.5pt)
  cap(title)
  v(1fr)
  let field(k,value)=grid(columns:(90pt,1fr),gutter:0pt,align:left+top,k,value)
  let check=if m("degree")=="doctor"{[☑博士研究生　□硕士研究生]}else if m("degree")=="master"{[□博士研究生　☑硕士研究生]}else{[□博士研究生　□硕士研究生]}
  let rows=(
   ([姓#h(33pt)名：],names.join("、")),
   ([学#h(33pt)号：],pr("student_id")),
   ([培养层次：],check),
   ([学#h(33pt)院：],pr("college")),
   ([专#h(33pt)业：],pr("major")),
   ([校内导师：],pr("internal_supervisor")),
   ([校外导师：],pr("external_supervisor")),
   ([填表日期：],pr("report_date")),
  )
  block(width:100%,above:0pt,below:0pt,inset:(left:90pt,right:8pt))[
   #for (i,r) in rows.enumerate() {
    block(width:100%,above:0pt,below:0pt,field(..r))
    if i < 7 {v(18pt)}
   }
  ]
  v(27pt)
  block(width:100%,above:0pt,below:0pt)[
    #text(size:12pt,top-edge:12pt)[\* 该总结报告是专业实践答辩考核的必备资料，请根据本专业领域培养方案的具体要求认真填写。]
  ]
 }
 let section(n,name,content,empty-space:0pt)={
   block(width:100%,above:14pt,below:10pt,sticky:true)[
    #set par(first-line-indent:0pt,justify:false)
    #bt(14pt,name)
   ]
   counter(figure.where(kind:image)).update(0)
   counter(figure.where(kind:table)).update(0)
   counter(math.equation).update(0)
   let num(i)=numbering("1-1",n,i)
   show figure.where(kind:image):set figure(supplement:[图],numbering:num)
   show figure.where(kind:table):set figure(supplement:[表],numbering:num)
   show figure:set text(font:serif,size:10.5pt,top-edge:10.5pt)
   show figure.caption:set text(font:serif,size:10.5pt,top-edge:10.5pt)
   show figure.caption:set par(first-line-indent:0pt,justify:false)
   show table:set text(font:serif,size:10.5pt,top-edge:10.5pt)
   set math.equation(numbering:i=>[(#num(i))],supplement:[式])
   show math.equation.where(block:true):it=>context{
     let fig=math.equation(block:false,it.body)
     let nn=counter(math.equation).at(it.location()).first()
     block(width:100%,above:6pt,below:6pt)[
       #set par(first-line-indent:0pt,justify:false)
       #grid(columns:(1fr,auto,1fr),column-gutter:5pt,align:horizon,
        [],fig,[#box(width:1fr,repeat([…],gap:1pt)) (#num(nn))])
     ]
   }
   if content == [] {v(empty-space)}else{content}
 }
 section(1,[一、本次实践的目的及意义],s("practice-purpose"),empty-space:253pt)
 section(2,[二、实践计划的执行情况],s("practice-progress"),empty-space:111pt)
 section(3,[三、实践的主要成果],s("practice-outcomes"),empty-space:78pt)
 pagebreak()
 section(4,[四、专业实践总结报告],[
  #block(above:0pt,below:8pt)[
   #set par(first-line-indent:0pt,justify:false)
   要求请参照本专业领域培养方案，可另附页。
  ]
  #s("body")
  #if slots.at("bibliography",default:none) not in (none,[]){
   block(sticky:true,bt(14pt,[参考文献]))
   set text(size:10.5pt,top-edge:10.5pt)
   { {set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:9.5pt,entry-spacing:9.5pt)}}
  }
  #s("appendix")
 ])
}
