#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={

  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let af(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x!="").dedup()
 let s(k)=slots.at(k,default:none)
 let vmeta(k)=meta.at(k,default:none)
 let has(x)=x!=none and x!="" and x!=[]
 let song=latin-serif.slice(0,5)+zh-serif
 let field(k,x,face:song,z:10.5pt)=if has(x){
  set text(font:face,size:z,top-edge:z,bottom-edge:0pt)
  set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
  [#strong(k)#h(.35em)#x]
 }
 let mid(x,z,face:song)=if has(x){
  block(width:100%,breakable:true,sticky:true,below:9pt,align(center,text(font:face,size:z,top-edge:z,bottom-edge:0pt,weight:"bold",x)))
 }
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:27mm,header:none,footer:none,numbering:none)
 set text(font:song,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
 set heading(numbering:none)
 show heading:h=>block(width:100%,sticky:true,above:9pt,below:0pt,{
  set par(first-line-indent:0pt)
  set text(font:zh-sans,size:if h.level==1 {14pt}else{12pt},weight:"bold")
  h.body
 })
 show ref:r=>context {
  if r.element!=none and r.element.func()==heading {link(r.element.location(),r.element.body)}else{r}
 }
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:26%,stroke:.45pt),clearance:7pt,gap:3pt,indent:0pt)
 let cited=<ccom-true-note>
 let refs(x)=if x.func()==link and repr(x.dest).starts-with("<oni-ref-"){(x.dest,)}
  else if x.has("children"){x.children.map(refs).flatten().dedup()}
  else if x.has("body"){refs(x.body)}else{()}
 show footnote:n=>context {
  [#metadata((loc:n.location(),links:refs(n.body)))#cited]
  n
 }
 show footnote.entry:e=>context {
  let mark=query(cited).find(x=>x.value.loc==e.note.location())
  let ids=if mark==none {()}else{
   let before=query(selector(cited).before(mark.location(),inclusive:false)).map(x=>x.value.links).flatten()
   mark.value.links.filter(x=>x not in before)
  }
  for id in ids {[#metadata(none)#id]}
  e
 }
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false)
 show raw.where(block:true):oni-raw-block
 set table(align:center,stroke:none,inset:(x:4pt,y:3pt))
 show figure.where(kind:image):set figure(supplement:[图],placement:none)
 show figure.where(kind:table):set figure(supplement:[表],placement:none)
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:song,size:10.5pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 mid(meta.title,17pt,face:zh-sans)
 if named and authors.len()>0 {
  block(width:100%,below:6pt,sticky:true,align(center,authors.map(a=>a.name).join("　")))
  for a in authors {
   if af(a).len()>0 {field(a.name+"：",af(a).join("；"))}
  }
 }
 field([摘要：],s("abstract"))
 if meta.keywords_list.len()>0 {field([关键词：],meta.keywords_list.join("；"))}
 if has(vmeta("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
  v(6pt)
  mid(vmeta("title_en"),14pt,face:latin-serif)
  field([Abstract:],s("abstract-en"),face:latin-serif)
  if meta.keywords_en_list.len()>0 {field([Keywords:],meta.keywords_en_list.join("; "),face:latin-serif)}
 }
 if named {field([项目：],vmeta("funding"))}
 v(9pt)
 slots.body
 if has(s("appendix")) {s("appendix")}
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
 if named {
  field([作者简介：],vmeta("author_biography"))
  field([通信地址：],vmeta("contact_address"))
  field([联系电话：],vmeta("contact_phone"))
  if has(s("acknowledgements")) {field([致谢：],s("acknowledgements"))}
 }
}
