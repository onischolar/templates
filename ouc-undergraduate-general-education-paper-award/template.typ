#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let song=(..zh-serif,..latin-serif).dedup()
 let hi(z,b,w:"regular")=text(font:song,size:z,top-edge:z,bottom-edge:0pt,weight:w,b)
 let title=m("title")
 let authors=if blind{()}else{m("authors",d:()).filter(a=>a.at("name",default:"")!="")}
 set document(title:title)
 set page(paper:"a4",margin:25.4mm,header:none,footer:none)
 set text(font:song,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
 set par(justify:true,leading:12pt,spacing:12pt,first-line-indent:(amount:24pt,all:true))
 show raw.where(block:true):oni-raw-block
 show heading:it=>context{
  block(width:100%,above:12pt,below:12pt,sticky:true)[
   #set par(justify:false,first-line-indent:0pt)
   #hi(12pt,[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(4pt)}#it.body],w:"bold")
  ]
 }
 block(width:100%,above:0pt,below:12pt)[
  #set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
  #align(center,hi(16pt,title))
 ]
 if not blind{
  block(width:100%,above:0pt,below:12pt)[
   #set par(justify:false,first-line-indent:0pt)
   #if authors.len() > 0{
    let list=authors.map(a=>{
     let units=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="").dedup().join("、")
     let n=a.at("name")
     if units not in ("",none){[#n（#units）]}else{n}
    })
    align(center,list.join("；"))
   }
   #if m("advisor")!=""{
    let who=m("advisor")
    let unit=m("advisor_unit")
    align(center,[指导教师：#who#if unit!=""{[（#unit）]}])
   }
  ]
 }
 let a=s("abstract")
 if a!=[]{block(width:100%,above:0pt,below:12pt)[摘要：#a]}
 let kw=m("keywords_list",d:())
 if kw.len() > 0{block(width:100%,above:0pt,below:12pt)[关键词：#kw.join("；")]}
 s("body")
 if s("bibliography") not in (none,[]){
  heading(numbering:none,[参考文献])
  render-bib(slots.at("bib_manual", default: none),leading:12pt,entry-spacing:12pt)
  if s("bib_entries").len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:12pt,entry-spacing:12pt)}
 }
 let ap=s("appendix")
 if ap!=[]{heading(numbering:none,[附录]);ap}
}
