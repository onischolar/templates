#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let song=(..zh-serif,..latin-serif).dedup()
 let hei=(..zh-sans,..latin-sans).dedup()
 let authors=if blind{()}else{m("authors",d:()).filter(a=>a.at("name",default:"")!="")}
 let title=m("title")
 let nominal=20.12pt
 let field(a,k,i)={
  let v=a.at(k,default:"")
  if v==""{m(k+"_"+str(i))}else{v}
 }
 set document(title:title)
 set page(paper:"a4",margin:25.4mm,header:none,footer:none)
 set text(font:song,lang:"zh",size:14pt,top-edge:14pt,bottom-edge:0pt,overhang:false)
 set par(justify:true,first-line-indent:(amount:28pt,all:true),leading:nominal - 14pt,spacing:nominal - 14pt)
 // The graphic and its caption remain one native Typst figure.
 show figure.where(kind:image):set block(above:nominal,below:nominal)
 show raw.where(block:true):oni-raw-block
 show heading:it=>context{
  block(width:100%,above:6.12pt,below:6.12pt,sticky:true)[
   #set par(justify:false,first-line-indent:0pt)
   #text(font:song,size:14pt,top-edge:14pt)[#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(4pt)}#it.body]
  ]
 }
 show footnote.entry:set text(font:song,size:14pt,top-edge:14pt)
 block(width:100%,above:0pt,below:6.12pt)[
  #set par(justify:false,first-line-indent:0pt,leading:7pt,spacing:7pt)
  #align(center,text(font:hei,size:16pt,top-edge:16pt,title))
 ]
 if not blind and (authors.len() > 0 or m("advisor")!=""){
  block(width:100%,above:0pt,below:6.12pt)[
   #set par(justify:false,first-line-indent:0pt)
   #for (j,a) in authors.slice(0,calc.min(6,authors.len())).enumerate(){
    let c=field(a,"class",j+1)
    let p=field(a,"phone",j+1)
    let line=(a.at("name"),c,p).filter(z=>z!="").join("　")
    align(center,line)
   }
   #if m("advisor")!=""{
    align(center,[指导教师：#m("advisor")#if m("advisor_unit")!=""{[（#m("advisor_unit")）]}])
   }
  ]
 }
 let abs=s("abstract")
 if abs!=[]{block(width:100%,above:0pt,below:6.12pt)[摘  要：#abs]}
 let kws=m("keywords_list",d:())
 if kws.len() > 0{block(width:100%,above:0pt,below:6.12pt)[关键词：#kws.join("；")]}
 s("body")
 if s("bibliography") not in (none,[]){
  heading(numbering:none,[参考文献])
  render-bib(slots.at("bib_manual",default:none),leading:6.12pt,entry-spacing:6.12pt)
  if s("bib_entries").len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:6.12pt,entry-spacing:6.12pt)}
 }
 let ap=s("appendix")
 let protected=if blind{[]}else{s("identity-materials")}
 if ap!=[] or protected!=[]{heading(numbering:none,[附录]);ap;protected}
}
