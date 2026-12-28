#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none {d}else{v}}
  let s(k,d:[])={let v=slots.at(k,default:d);if v==none {d}else{v}}
  let blind=m("is_blind",d:false)
  let authors=if blind {()}else{m("authors",d:())}
  let names=authors.map(a=>a.at("name",default:"")).filter(n=>n!="")
  let units=()
  for a in authors {
    for af in a.at("affiliation_list",default:()) {
      let unit=af.at("name",default:"")
      if unit!="" and unit not in units {units.push(unit)}
    }
  }
  let song=(..zh-serif,..latin-serif).dedup()
  let hei=(..zh-sans,..latin-serif).dedup()
  let kai=(..zh-kai,..latin-serif).dedup()
  let fang=(..zh-fangsong,..latin-serif).dedup()
  let title=m("title")
  let tx(c,f:song,z:12pt,w:"regular")=text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:w,c)
  let flat(c,l:8.7pt)={set par(first-line-indent:0pt,leading:l,spacing:l,justify:false);c}
  set document(title:title,author:names)
  set page(paper:"a4",margin:(left:76.55pt,right:68.05pt,top:96.4pt,bottom:99.2pt),footer-descent:49.6pt,footer:context align(center,tx(str(counter(page).get().first()))))
  set text(font:song,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,fill:black,overhang:false)
  set par(first-line-indent:(amount:24pt,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  show heading: it=>block(width:100%,sticky:true,above:6pt,below:6pt,flat(if it.level==1 {tx(it.body,f:hei,z:14pt)}else{tx(it.body,w:"bold")}))
  show outline.entry: set text(font:fang,size:14pt,top-edge:14pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.where(kind:image): it=>context{
    if it.placement==none {block(above:18pt,below:18pt,it)}
    else{set place(clearance:calc.max(18pt,place.clearance.to-absolute()));it}
  }
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  if not blind and m("approval-number")!="" {
    block(width:100%,sticky:true,below:12pt,flat([课题批准号：#m("approval-number")]))
  }
  if title!="" {
    block(width:100%,sticky:true,below:12pt,align(center,flat(tx(title,f:hei,z:18pt),l:9pt)))
  }
  if units.len()>0 {
    block(width:100%,sticky:true,below:5pt,align(center,flat(tx(units.join("；"),f:kai,z:14pt),l:7pt)))
  }
  if names.len()>0 {
    block(width:100%,sticky:true,below:9pt,align(center,flat(tx(names.join("；"),f:kai,z:14pt),l:7pt)))
  }
  block(width:100%,sticky:true,above:6pt,below:5pt,flat(tx([目录],f:hei,z:16pt)))
  block(width:100%,above:0pt,below:9pt,flat(outline(title:none,depth:3),l:7pt))
  if s("abstract")!=[] {
    block(width:100%,below:6pt,{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
      tx([#tx([摘要：],f:hei)#s("abstract")],f:fang)
    })
  }
  let keywords=m("keywords_list",d:())
  if keywords.len()>0 {
    block(width:100%,below:6pt,flat(tx([#tx([关键词：],f:hei)#keywords.join("；")],f:fang)))
  }
  s("body")
  let entries=s("bib_entries",d:())
  if entries.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,[参考文献])
    {
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      {set par(first-line-indent:0pt,hanging-indent:2em,leading:8.7pt,spacing:8.7pt); slots.at("bib_manual", default: none)}
      if entries.len()>0 {oni-bib-default(mode:"hanging",entries:entries,leading:8.7pt,entry-spacing:8.7pt)}
    }
  }
  let outcomes=m("anonymous-outcomes")
  if blind and outcomes!="" {
    heading(level:1,outlined:false,[课题相关成果])
    for line in outcomes.split("\n").filter(it=>it!="") {
      block(width:100%,above:0pt,below:6pt,flat([#line]))
    }
  }
}
