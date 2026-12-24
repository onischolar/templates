
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let f=(..latin-serif,..zh-serif).dedup()
 let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(x:3cm,top:2.5cm,bottom:2.5cm),header:none,numbering:"1",number-align:center+bottom)
 set text(font:f,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:11.5pt,spacing:11.5pt)
 let numbered(..xs)={
  let arr=xs.pos()
  let n=arr.last()
  if arr.len()==1 {[#numbering("一",n)、]}
  else if arr.len()==2 {[#("（" + numbering("一",n) + "）")]}
  else if arr.len()==3 {[#n、]}
  else if arr.len()==4 {[#("（" + str(n) + "）")]}
  else {arr.map(str).join(".")}
 }
 set heading(numbering:numbered)
 show heading:set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
 show heading:set block(sticky:true,above:9pt,below:5pt)
 show heading.where(level:1):set text(font:f,size:16pt,weight:"bold")
 show heading.where(level:2):set text(font:f,size:14pt,weight:"bold")
 show heading.where(level:3):set text(font:f,size:12pt,weight:"regular")
 show heading.where(level:4):set text(font:f,size:12pt,weight:"regular")
 show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 set table(inset:5pt,stroke:.5pt)
 set math.equation(numbering:"(1)")
 {
  set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
  align(center,block(width:100%,sticky:true,above:0pt,below:8pt,text(size:16pt,weight:"bold",meta.title)))
  if names.len()>0 {align(center,block(width:100%,above:0pt,below:12pt,text(size:12pt,[#(names.join("、"))])))}
 }
 slots.body
 if (slots.bibliography not in (none,[])) {
  block(sticky:true,above:9pt,below:5pt,text(size:14pt,weight:"bold",[参考文献]))
  render-bib(slots.at("bib_manual", default: none), leading: 11.5pt, entry-spacing: 11.5pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:11.5pt,entry-spacing:11.5pt)}
 }
 if "appendix" in slots {slots.appendix}
}
