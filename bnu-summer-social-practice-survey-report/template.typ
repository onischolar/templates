#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let authors=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let team=if blind{""}else{m("team_name")}
 let song=(..zh-serif,..latin-serif).dedup()
 let hei=zh-strong
 let kai=(..zh-kai,..latin-serif).dedup()
 set document(title:m("title",d:""))
 set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm),header:counter(footnote).update(0),footer:none)
 set text(font:song,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
 set par(justify:true,leading:8pt,spacing:8pt,first-line-indent:(amount:24pt,all:true))
 set footnote(numbering:"1")
 show footnote.entry:set text(font:song,size:10.5pt,top-edge:10.5pt)
 set footnote.entry(indent:0pt)
 show raw.where(block:true):oni-raw-block
 let ht(n,b)=text(font:hei,size:n,top-edge:n,weight:"bold",b)
 let hd(..ns)={
  let ns=ns.pos();let n=ns.last()
  (numbering("一、",n),numbering("（一）",n),numbering("1.",n),numbering("（1）",n)).at(calc.min(ns.len(),4)-1)
 }
 set heading(numbering:hd)
 show heading:it=>context{
  let z=(16pt,15pt,14pt,12pt).at(calc.min(it.level,4)-1)
  block(width:100%,above:10pt,below:10pt,sticky:true)[
   #set par(first-line-indent:0pt,leading:20pt - z,spacing:20pt - z)
   #if it.numbering!=none{h(2*z)}#ht(z,[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}#it.body])
  ]
 }
 show figure.caption:set text(font:song,size:12pt,top-edge:12pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
 show figure.caption:it=>align(center,it)
 show table:set text(font:song,size:12pt,top-edge:12pt)
 {
  set par(justify:false,first-line-indent:0pt,leading:11pt,spacing:11pt)
  block(width:100%,above:0pt,below:12pt,align(center,ht(22pt,m("title",d:""))))
 }
 if team!=""{
  block(width:100%,above:0pt,below:15pt)[
   #set par(first-line-indent:0pt,justify:false)
   #align(center,text(font:kai,size:12pt,top-edge:12pt,team))
  ]
 }
 let intro=s("team-intro")
 if not blind and (intro!=[] or authors.len()>0){
  block(width:100%,above:0pt,below:12pt)[
   #h(28.1pt)#ht(14pt,[调研队伍简介：])#if authors.len()>0{[成员：#authors.join("、")#if intro!=[]{[。]}]}
   #intro
  ]
 }
 let abs=s("abstract")
 if abs!=[] {
  block(width:100%,above:0pt,below:10pt)[
   #set text(size:14pt,top-edge:14pt)
   #set par(leading:6pt,spacing:6pt)
   #h(28.1pt)#ht(14pt,[摘  要：])#abs
  ]
 }
 let kws=m("keywords_list",d:())
 if kws.len()>0{
  block(width:100%,above:0pt,below:10pt)[
   #set text(size:14pt,top-edge:14pt)
   #set par(leading:6pt,spacing:6pt)
   #h(28.1pt)#ht(14pt,[关键词：])#kws.join("；")
  ]
 }
 s("body")
 if s("bibliography") not in (none,[]){
  heading(numbering:none,[参考文献])
  render-bib(slots.at("bib_manual", default: none),leading:8pt,entry-spacing:8pt)
  if s("bib_entries").len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:8pt,entry-spacing:8pt)}
 }
 let ap=s("appendix")
 if ap!=[]{
  heading(level:2,numbering:none,[附录])
  ap
 }
}
