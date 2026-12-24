#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, d: "") = { let q = meta.at(k, default: d); if q == none {d}else{q} }
  let s(k, d: []) = { let q = slots.at(k, default: d); if q == none {d}else{q} }
  let title = m("title")
  let blind = m("is_blind", d: false)
  let names = if blind {()} else {m("authors", d: ()).map(q=>q.at("name",default:"")).filter(q=>q!="")}
  let dept = if blind {""} else {m("department")}
  let cjk = (..zh-serif, ..latin-serif).dedup()
  let kai = (..zh-kai, ..latin-serif).dedup()
  let short(c) = {set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt); c}
  let body-size = 12pt
  let baseline = 18pt
  let gap = baseline - body-size
  let key = m("keywords_list", d: ())
  set document(title:title,author:names)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:cjk,lang:"zh",size:body-size,top-edge:body-size,bottom-edge:0pt,fill:black,overhang:false)
  set par(first-line-indent:(amount:24pt,all:true),leading:gap,spacing:gap,justify:true)
  set heading(numbering:none)
  show heading: it => block(width:100%,sticky:true,above:gap,below:gap,short(text(font:cjk,size:12pt,weight:"bold",it.body)))
  show footnote.entry: set text(size:10.5pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  show figure.where(kind:image): it => context {
    if it.placement == none {block(above:baseline,below:baseline,it)}
    else {set place(clearance:calc.max(baseline,place.clearance.to-absolute())); it}
  }
  set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
  if title != "" {block(width:100%,below:8pt,sticky:true,align(center,short(text(font:cjk,size:16pt,weight:"bold",top-edge:16pt,bottom-edge:0pt,title))))}
  if dept != "" or names.len()>0 {
    let parts = (dept, names.join("、")).filter(x=>x!="")
    block(width:100%,below:10pt,sticky:true,align(center,short(text(font:cjk,size:14pt,top-edge:14pt,bottom-edge:0pt,parts.join("　")))))
  }
  if s("abstract") != [] {
    block(width:100%,above:4pt,below:3pt,{set text(font:kai,size:12pt);set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true);[摘要：#s("abstract")]})
  }
  if key.len()>0 {block(width:100%,below:8pt,short(text(font:kai,size:12pt,[关键词：#key.join("；")]))) }
  s("body")
  let entries = s("bib_entries",d:())
  if entries.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,numbering:none,[参考文献])
    set text(font:kai,size:12pt,top-edge:12pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
    {set par(first-line-indent:0pt,hanging-indent:2em,leading:gap,spacing:gap); slots.at("bib_manual",default:none)}
    if entries.len()>0 {oni-bib-default(mode:"hanging",entries:entries,leading:gap,entry-spacing:gap)}
  }
}
