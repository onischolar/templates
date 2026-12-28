#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let af(a)=a.affiliation_list.map(u=>u.name).filter(x=>x not in ("",none)).dedup()
 let song=latin-serif+zh-serif
 let kai=zh-kai
 let size=if get("body_size",default:"small-four")=="five"{10.5pt}else{12pt}
 let leading=20pt - size
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25.4mm,header:none,footer:context align(center,counter(page).display("1")),numbering:none)
 set text(font:song,size:size,top-edge:size,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
 set heading(numbering:none)
 show heading:h=>block(width:100%,sticky:true,above:leading,below:leading,{
  set par(first-line-indent:0pt)
  set text(font:zh-sans,size:if h.level==1{14pt}else{size},weight:"bold")
  h.body
 })
 show ref:r=>if r.element!=none and r.element.func()==heading{link(r.target,r.element.body)}else{r}
 show quote.where(block:true):q=>block(width:100%,inset:(left:2em),above:leading,below:leading,{
  set text(font:kai)
  q.body
  if q.attribution!=none{[ —— #q.attribution]}
 })
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:26%,stroke:.45pt),clearance:12pt,gap:5pt,indent:0pt)
 let corrected=get("note_text").split("\n").map(x=>x.split("｜")).filter(v=>v.len()==2 and v.last()!="")
 let note-format(s)={
  let parts=s.split("*")
  if calc.odd(parts.len()){for (i,t) in parts.enumerate(){if calc.odd(i){emph(t)}else{t}}}else{s}
 }
 let cited=<music-true-note>
 let refs(x)=if x.func()==link and repr(x.dest).starts-with("<oni-ref-"){(x.dest,)}
  else if x.has("children"){x.children.map(refs).flatten().dedup()}
  else if x.has("body"){refs(x.body)}else{()}
 show footnote:n=>context{
  [#metadata((loc:n.location(),links:refs(n.body)))#cited]
  n
 }
 show footnote.entry:e=>context{
  let mark=query(cited).find(x=>x.value.loc==e.note.location())
  let ids=if mark==none{()}else{
   let before=query(selector(cited).before(mark.location(),inclusive:false)).map(x=>x.value.links).flatten()
   mark.value.links.filter(x=>x not in before)
  }
  for id in ids{[#metadata(none)#id]}
  let number=str(counter(footnote).at(e.note.location()).first())
  let replacement=corrected.find(v=>v.first()==number)
  block(breakable:true,inset:(bottom:12pt),{
   if replacement!=none and mark!=none and mark.value.links.len()==1{
    show link:l=>if not other-style and (repr(l.dest).starts-with("<oni-ref-")) {note-format(replacement.last())}else{l}
    e
   }else{e}
  })
 }
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 set figure(numbering:"1",gap:6pt,placement:none)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):f=>{
  set figure.caption(position:top)
  show block:set block(breakable:true)
  block(width:100%,breakable:true,f)
 }
 show figure.where(kind:"score"):set figure(supplement:[谱例])
 show figure.where(kind:"score"):set figure.caption(position:top)
 set figure.caption(separator:h(1em))
 show figure.caption:c=>block(width:100%,sticky:c.position==top,align(if c.kind=="score"{left}else{center},{
  set text(font:kai,size:10.5pt)
  set par(first-line-indent:0pt,justify:false)
  if c.kind=="score"{h(2em)}
  c
 }))
 show figure:set block(above:20pt,below:20pt)
 set table(align:left+top,inset:(x:4pt,y:3pt),fill:none,stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
 set math.equation(numbering:"(1)")
 show math.equation.where(block:true):set block(above:20pt,below:20pt)
 let field(label,value,face:song)=if value not in ("",none,[],[ ]){
  block(width:100%,above:0pt,below:leading,{
   set text(font:face,size:10.5pt)
   set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
   [#strong(label)#value]
  })
 }
 block(width:100%,below:10pt,align(center,text(font:zh-sans,size:18pt,weight:"bold",meta.title)))
 if authors.len()>0{
  block(width:100%,below:6pt,align(center,authors.map(a=>a.name).join("　")))
  for a in authors{if af(a).len()>0{field(a.name+"：",af(a).join("；"))}}
 }
 if has("abstract"){field([内容提要：],slots.abstract)}
 if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
 if get("title_en") not in ("",none){block(width:100%,above:6pt,below:6pt,align(center,text(font:latin-serif,size:14pt,weight:"bold",get("title_en"))))}
 if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),face:latin-serif)}
 if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),face:latin-serif)}
 if named and get("funding") not in ("",none){field([基金项目：],get("funding"))}
 v(6pt)
 slots.at("body",default:[])
 if has("appendix"){heading(numbering:none)[附录];slots.appendix}
 if has("long-abstract"){heading(numbering:none)[内容提要（长版）];slots.at("long-abstract")}
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
 if named{
  if has("acknowledgements"){field([致谢：],slots.acknowledgements)}
  if get("author_info") not in ("",none){field([作者简介：],get("author_info"))}
  if get("contact_address") not in ("",none){field([通信地址：],get("contact_address"))}
  if get("contact_phone") not in ("",none){field([联系电话：],get("contact_phone"))}
  for a in authors{if a.at("email",default:"") not in ("",none){field(a.name+"：",a.email)}}
 }
}
