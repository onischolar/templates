#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none {d}else{v}}
  let s(k,d:[])={let v=slots.at(k,default:d);if v==none {d}else{v}}
  let has(x)=x!=[] and x!=[ ] and x!=""
  let blind=m("is_blind",d:false)
  let authors=if blind {()}else{m("authors",d:())}
  let names=authors.map(x=>x.at("name",default:"")).filter(has)
  let id=m("student-id")
  let unit=m("training-unit")
  let lead=11.4pt
  let title=m("title")
  let keywords=m("keywords_list",d:())
  let abs=s("abstract")
  let bib=s("bibliography")
  let cn=zh-serif
  let flat(x,f:cn,z:12pt,b:false)={
    set text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:if b {"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    x
  }
  let heading-label(x)=flat(x,z:12pt,b:true)
  set document(title:title,author:names)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:cn,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:24pt,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1 {numbering("1.",a.first())} else {a.map(str).join(".")}
  })
  show heading: h=>{
    let n=if h.numbering==none {[]}else{counter(heading).display(h.numbering)}
    block(width:100%,sticky:true,above:lead,below:lead,heading-label([#n #h.body]))
  }
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell: set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table.cell: set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {let gap=text.size+par.leading; if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  show figure.caption:set block(sticky:true)
  show figure.caption:set text(font:cn,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  block(width:100%,sticky:true,below:12pt,align(center,flat(title,z:16pt)))
  if not blind {
    let byline=(id,names.join("、"),unit).filter(has)
    if byline.len()>0 {block(width:100%,sticky:true,below:10pt,align(center,flat(byline.join(" - "))))}
  }
  if has(abs) {
    block(width:100%,above:4pt,below:4pt,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
      [#strong[摘要：]#abs]
    })
  }
  if keywords.len()>0 {
    block(width:100%,sticky:true,below:6pt,flat([#strong[关键词：]#keywords.join("；")]))
  }
  s("body")
  if has(bib) {
    heading(numbering:none,outlined:false,[参考文献])
    render-bib(bib,size:12pt,leading:6pt,entry-spacing:6pt)
  }
}
