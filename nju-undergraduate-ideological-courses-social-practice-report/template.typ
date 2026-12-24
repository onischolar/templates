#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let authors=if blind{()}else{m("authors",d:()).filter(a=>a.at("name",default:"")!="")}
 let p(k)=if blind{""}else{m(k)}
 let song=(..zh-serif,..latin-serif).dedup()
 let hei=(..zh-sans,..latin-sans).dedup()
 let kai=(..zh-kai,..latin-serif).dedup()
 let fang=(..zh-fangsong,..latin-serif).dedup()
 let title=m("title")
 let get(a,k,i:none)={
  let own=a.at(k,default:"")
  if own=="" and i!=none and not blind{m(k+"_"+str(i))}else{own}
 }
 let pname(a,i)=if get(a,"for_grade",i:i)==true{[✓#get(a,"name")]}else{get(a,"name")}
 let dept(a,i)={
  let d=get(a,"department",i:i)
  if d==""{a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").join("、")}else{d}
 }
 let department(a,i)={
  let gr=get(a,"grade",i:i);let ds=dept(a,i)
  if gr!="" and ds!=""{[#ds#h(3pt)#gr]}else if ds!=""{ds}else{gr}
 }
 set document(title:title)
 set page(paper:"a4",margin:(left:31.75mm,right:31.75mm,top:25.4mm,bottom:25.4mm),header:counter(footnote).update(0),footer:align(center,context text(font:song,size:10.5pt,counter(page).display("1"))))
 set text(font:song,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
 set par(justify:true,leading:8pt,spacing:8pt,first-line-indent:(amount:24pt,all:true))
 show raw.where(block:true):oni-raw-block
 set footnote(numbering:"1")
 show footnote.entry:set text(font:fang,size:9pt,top-edge:9pt)
 let tx(z,b,f:song,w:"regular")=text(font:f,weight:w,size:z,top-edge:z,bottom-edge:0pt,b)
 {
  set page(header:none,footer:none)
  set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
  let cover(factor)={
  v(17pt*factor)
  align(center,tx(24pt,[南京大学思想政治理论课],f:hei))
  v(13pt*factor)
  align(center,text(tracking:3.75pt,tx(42pt,[社会实践报告],w:"bold")))
  v(36pt*factor)
  let underline-field(x)=block(width:100%,above:0pt,below:0pt,stroke:(bottom:0.6pt),inset:(bottom:3pt),tx(14pt,if x==""{[ ]}else{x}))
  grid(columns:(72pt,1fr),gutter:5pt,tx(14pt,[报告题目]),underline-field(title))
  v(22pt*factor)
  let lead=if authors.len() > 0{authors.first()}else{(:)}
  let fields=(
   ([学号],get(lead,"student_id",i:0)),
   ([负责学生姓名],pname(lead,0)),
   ([所在院系],department(lead,0)),
   ([专业],get(lead,"major",i:0)),
   ([手机号码],get(lead,"phone",i:0)),
   ([指导教师],p("advisor")),
  )
  for (lab,val) in fields{
   block(width:100%,above:0pt,below:4pt,inset:(left:69pt,right:38pt))[
    #grid(columns:(94pt,1fr),gutter:5pt,align:top+left,tx(14pt,lab),tx(14pt,val))
   ]
  }
  v(24pt*factor)
  set text(size:11pt,top-edge:11pt)
  let rest=if authors.len() > 1{authors.slice(1)}else{()}
  table(columns:(11%,15%,17%,20%,19%,18%),align:center+horizon,stroke:0.6pt,inset:(x:4pt,y:6pt),
   table.header(repeat:true,[序号],[学号],[成员姓名],[所在院系],[专业],[手机号码]),
   ..range(calc.max(4,rest.len())).map(i=>{
    let a=rest.at(i,default:(:))
    (str(i+1),get(a,"student_id",i:i+1),pname(a,i+1),department(a,i+1),get(a,"major",i:i+1),get(a,"phone",i:i+1))
   }).flatten()
  )
  v(20pt*factor)
  align(center,tx(14pt,if p("completion_date")==""{[年#h(20pt)月#h(20pt)日]}else{p("completion_date")}))
  v(21pt*factor)
  }
  context{
    let natural=measure(block(width:415.27pt,cover(1))).height
    let compact=measure(block(width:415.27pt,cover(0))).height
    let available=697.8pt
    let factor=if natural<=available{1}else if natural>compact{calc.max(.2,calc.min(1,(available - compact)/(natural - compact)))}else{1}
    cover(factor)
  }
 }
 counter(page).update(1)
 block(width:100%,above:0pt,below:12pt)[
  #set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  #align(center,tx(16pt,title,f:hei,w:"bold"))
 ]
 if authors.len() > 0{
  block(width:100%,above:0pt,below:10pt,align(center,tx(14pt,authors.map(a=>get(a,"name")).join("、"))))
 }
 {
  set text(font:kai)
  let a=s("abstract")
  if a!=[]{block(width:100%,above:0pt,below:8pt)[摘  要：#a]}
  let ks=m("keywords_list",d:())
  if ks.len() > 0{block(width:100%,above:0pt,below:10pt)[关键词：#ks.join("；")]}
 }
 set outline(indent:1.4em)
 show outline:set text(font:song,size:12pt,top-edge:12pt)
 outline(title:[目 录],depth:3)
 s("body")
 if not blind{s("contributions")}
 if slots.at("bibliography",default:none) not in (none,[],[ ]){
  heading(numbering:none,[参考文献])
  set text(font:fang,size:10.5pt,top-edge:10.5pt)
  (slots.at("bib_manual", default: none))
  if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:9.5pt,entry-spacing:9.5pt)}
 }
 let ap=s("appendix")
 let signed=if blind {[]}else{s("identity-evidence")}
 if ap!=[] or signed!=[]{
  heading(numbering:none,[调查过程证明材料])
  ap
  signed
 }
}
