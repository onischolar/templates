#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let song=(..zh-serif,..latin-serif).dedup()
  let fang=(..zh-fangsong,..latin-serif).dedup()
  let kai=(..zh-kai,..latin-serif).dedup()
  let body-size=16pt
  let line=19pt
  let gap=line - body-size
  let slot(k)=slots.at(k,default:[])
  let val(k)=meta.at(k,default:"")
  let blind=val("is_blind")==true
  let authors=if blind {()}else{meta.at("authors",default:())}
  let person(a)=a.at("name",default:"")
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(s=>s!="").dedup()
  let groups=authors.map(units).flatten().dedup()
  let title=val("title")
  set document(title:title,author:authors.map(person).filter(s=>s!=""))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:fang,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:32pt,all:true),leading:gap,spacing:gap,justify:true)
  show raw.where(block:true):oni-raw-block
  set footnote(numbering:"1")
  show footnote.entry:set text(font:song,size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):set block(above:line,below:line)
  show figure.where(kind:image):set place(clearance:line)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set text(font:song,size:12pt,top-edge:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show table:set text(font:song,size:12pt,top-edge:12pt)
  show table:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  set heading(numbering:(..nums)=>{
    let ns=nums.pos()
    let patterns=("一、","（一）","1.","（1）")
    numbering(patterns.at(calc.min(ns.len(),4) - 1),ns.last())
  })
  show heading:it=>context {
    let n=if it.numbering==none {[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    block(width:100%,sticky:true,above:gap,below:gap,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      text(font:fang,size:body-size,top-edge:body-size,bottom-edge:0pt,weight:"bold",stroke:.23pt,[#n#it.body])
    })
  }
  let center-line(s,f,v,weight:"regular")=block(width:100%,sticky:true,below:5pt,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    align(center,text(size:s,font:f,top-edge:s,weight:weight,v))
  })
  if title!="" {center-line(22pt,song,title,weight:"bold")}
  for g in groups {
    let names=authors.filter(a=>g in units(a)).map(person).filter(n=>n!="").dedup().join("、")
    if names!="" {center-line(16pt,fang,[#g　#names])}
  }
  let others=authors.filter(a=>units(a).len()==0).map(person).filter(n=>n!="").dedup()
  if others.len()>0 {center-line(16pt,fang,others.join("、"))}
  if slot("abstract")!=[] {text(font:kai,[内容提要：#slot("abstract")]);parbreak()}
  let kw=meta.at("keywords_list",default:())
  if kw.len()>0 {text(font:kai,[关键词：#kw.join("；")]);parbreak()}
  slot("body")
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    block(width:100%,above:6pt,below:6pt,sticky:true,text(font:song,size:12pt,top-edge:12pt,weight:"bold",[参考文献]))
    set text(font:song,size:12pt,top-edge:12pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    {set par(first-line-indent:0pt,hanging-indent:2em,leading:7pt,spacing:7pt); slots.at("bib_manual",default:none)}
    if refs.len()>0 {oni-bib-default(mode:"hanging",entries:refs,leading:7pt,entry-spacing:7pt)}
  }
  if not blind and val("author-bio")!="" {
    block(width:100%,above:6pt,{
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      text(font:song,size:12pt,top-edge:12pt,[作者简介：#val("author-bio")])
    })
  }
  if slot("appendix")!=[] {
    block(width:100%,sticky:true,above:line,below:10pt,text(weight:"bold",stroke:.23pt,[附件]))
    slot("appendix")
  }
}
