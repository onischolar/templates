#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
 let s(k)=slots.at(k,default:[])
 let blind=m("is_blind",d:false)==true
 let song=(..zh-serif,..latin-serif).dedup()
 let hei=(..zh-sans,..latin-sans).dedup()
 let kai=(..zh-kai,..latin-serif).dedup()
 let fang=(..zh-fangsong,..latin-serif).dedup()
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let title=m("title")
 set document(title:title)
 set page(paper:"a4",margin:25.4mm,header:none,footer:none)
 set text(font:fang,size:16pt,lang:"zh",top-edge:16pt,bottom-edge:0pt,overhang:false)
 set par(justify:true,leading:12pt,spacing:12pt,first-line-indent:(amount:32pt,all:true))
 show raw.where(block:true):oni-raw-block
 let tx(f,z,b)=text(font:f,size:z,top-edge:z,bottom-edge:0pt,b)
 show heading:it=>context{
  let z=if it.level <= 2 {16pt}else{14pt}
  let f=if it.level==1{hei}else{kai}
  block(width:100%,above:10pt,below:10pt,sticky:true)[
   #set par(justify:false,first-line-indent:0pt,leading:28pt - z,spacing:28pt - z)
   #tx(f,z,it.body)
  ]
 }
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 block(width:100%,above:0pt,below:14pt)[
  #set par(justify:false,first-line-indent:0pt,leading:6pt,spacing:6pt)
  #align(center,tx(song,22pt,title))
 ]
 if not blind{
  let credits=(m("college"),m("team_name"),names.join("、")).filter(x=>x!="")
  if credits.len() > 0{
   block(width:100%,above:0pt,below:12pt)[
    #set par(justify:false,first-line-indent:0pt)
    #align(center,tx(fang,16pt,credits.join("　")))
   ]
  }
 }
 for (k,label) in (
  ("practice-background",[实践背景]),("practice-place",[实践地点]),("service-record",[服务纪实]),
  ("professional-contribution",[专业赋能]),("local-survey",[基层问题调研]),("reflection",[反思感悟]),("next-service-plan",[后续服务计划]),
 ){
  let part=s(k)
  if part!=[]{heading(numbering:none,label);part}
 }
 s("body")
 if slots.at("bibliography",default:none) not in (none,[],[ ]){
  heading(numbering:none,[参考文献])
  slots.at("bib_manual", default: none)
  if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:s("bib_entries"),leading:12pt,entry-spacing:12pt)}
 }
 let ap=s("appendix")
 let private-material=if blind{[]}else{s("identity-materials")}
 if ap!=[] or private-material!=[]{heading(numbering:none,[附录]);ap;private-material}
}
