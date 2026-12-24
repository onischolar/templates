#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let exists(v)=v!=none and v!=""
  let authorships=authors.map(a=>a.affiliation_list)
  let units=authorships.flatten().map(a=>a.name).filter(exists).dedup()
  let group=if named and authors.len()>3 {value("author_group")}else{none}
  let indexed=units.len()>1 or (authors.len()>1 and not exists(group))
  let layout(body,size:10.5pt,pitch:31.2pt,indent:0pt,weight:"regular",face:zh-serif)={
    set text(font:face,size:size,top-edge:size,bottom-edge:0pt,weight:weight,lang:"zh")
    set par(first-line-indent:(amount:indent,all:true),leading:pitch - size,spacing:pitch - size,justify:true)
    body
  }
  set page(paper:"a4",margin:(left:89.85pt,right:89.85pt,top:72pt,bottom:72pt),header:none,footer:none)
  set document(title:meta.title,author:if exists(group) {(group,)}else{authors.map(a=>a.name)})
  set heading(numbering:(..n)=>{
    let ns=n.pos()
    numbering(if ns.len()==1 {"一、"}else if ns.len()==2 {"（一）"}else if ns.len()==3 {"1．"}else{"（1）"},ns.last())
  })
  show heading: it=>context block(sticky:true,above:20.7pt,below:20.7pt,inset:(left:21pt),layout(
    [#if it.numbering!=none {counter(heading).display(it.numbering)}#it.body],
    weight:if it.level==1 {"bold"}else{"regular"}))
  set figure(gap:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set figure.caption(separator:h(0.5em))
  set table(stroke:(x,y)=>if y==0 {(top:1pt,bottom:.5pt)}else{(bottom:.5pt)},inset:(x:5pt,y:4pt))
  show table:it=>block(stroke:(bottom:1pt),layout(it,size:9pt,pitch:14pt))
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  align(center,block(sticky:true,below:12pt,layout(meta.title,size:16pt,pitch:25pt,weight:"bold")))
  if exists(value("subtitle")) {
    block(sticky:true,below:15.6pt,layout([#h(135.84pt)——#value("subtitle")],size:12pt,pitch:20pt,weight:"bold"))
  }
  if authors.len()>0 {
    align(center,block(sticky:true,below:12pt,layout(if exists(group) {group}else{authors.map(a=>{
      let ns=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in units).map(u=>str(units.position(x=>x==u)+1))
      [#a.name#if indexed and ns.len()>0 {super(ns.join(","))}]
    }).join("，")},pitch:17pt)))
    if units.len()>0 {
      align(center,block(below:14pt,layout([（#units.enumerate().map(((i,u))=>[#if indexed {[#(i+1). ]}#u]).join([；#linebreak()])）],pitch:18pt)))
    }
  }
  if "abstract" in slots and slots.abstract!=none {
    block(sticky:true,below:12pt,layout([#strong[[摘　要]] #slots.abstract],size:9pt))
  }
  if meta.keywords_list.len()>0 {
    block(sticky:true,below:10pt,layout([#strong[[关键词]] #meta.keywords_list.join("；")],size:9pt,pitch:20pt))
  }
  let cols=(("中图分类号：","clc"),("文献标志码：","doc_code"),("文章编号：","article_number"))
    .filter(((_,k))=>exists(value(k))).map(((s,k))=>[#s#value(k)])
  if cols.len()>0 {block(sticky:true,below:15pt,layout(cols.join(h(2em)),size:9pt,pitch:20pt))}
  layout(slots.body,indent:21pt)
  if slots.at("bibliography",default:none)!=none {
    block(sticky:true,above:21pt,below:9pt,layout([参考文献：],weight:"bold",pitch:20pt))
    layout(slots.bibliography,pitch:18pt)
  }
  if "appendix" in slots {block(sticky:true,above:21pt,below:9pt,layout([附录],weight:"bold",pitch:20pt));layout(slots.appendix,indent:21pt)}
}
