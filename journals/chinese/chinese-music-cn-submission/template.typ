#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
 show: oni-academic-defaults
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
 let kai=zh-kai.slice(3)+zh-kai.slice(0,3)
 let ok(x)=x!=none and x!="" and x!=[]
 let m(x)=meta.at(x,default:none)
 let s(x)=slots.at(x,default:[])
 let mid(x,z,bold:false,after:6pt)=if ok(x){block(width:100%,sticky:true,below:after,{
  set par(first-line-indent:0pt,justify:false)
  align(center,text(size:z,top-edge:z,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},x))
 })}
 let row(k,x)=if ok(x){
  set par(first-line-indent:0pt)
  par([#k#x])
 }
 let authors=if meta.is_blind{()}else{meta.authors}
 set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
 let auth-u(a)=a.affiliation_list.map(x=>x.name).filter(ok).dedup()
 let units=authors.map(auth-u).flatten().dedup()
 let num(x)=units.position(y=>y==x)+1
 set footnote.entry(separator:line(length:32%,stroke:.4pt),clearance:6pt,indent:0pt,gap:2.5pt)
 let marks=<cm-foot-mark>
 let key(p)=label("cm-foot-"+str(query(selector(marks).before(p.location(),inclusive:false)).len()+1))
 let ref-targets(b)=if b.func()==link and repr(b.dest).starts-with("<oni-ref-"){(b.dest,)}
  else if b.has("children"){b.children.map(ref-targets).flatten().dedup()}
  else if b.has("body"){ref-targets(b.body)}else{()}
 let note-body(b)=if b.func()==footnote{[#h(.4em)#note-body(b.body)]}
  else if b.has("children"){b.children.map(note-body).join()}else{b}
 show footnote.entry:e=>context {
  let p=query(marks).find(a=>a.value.loc==e.note.location())
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  if p!=none{
   let before=query(selector(marks).before(p.location(),inclusive:false))
   [#metadata(none)#key(p)#for t in (if other-style {()} else {p.value.refs.filter(a=>a not in before.map(b=>b.value.refs).flatten())}){
    [#metadata(none)#t]
   }#link(p.location(),numbering("①",before.len()+1))#h(.5em)#note-body(e.note.body)]
  }else{note-body(e.note.body)}
 }
 mid(meta.title,16pt,bold:true)
 if ok(m("subtitle")){mid(if m("subtitle").starts-with("——"){m("subtitle")}else{[——#m("subtitle")]},12pt)}
 if authors.len()>0{
  mid(authors.map(a=>{
   let u=auth-u(a)
   [#a.name#if units.len()>1 and u.len()>0{super(u.map(x=>str(num(x))).join(","))}]
  }).join("，"),12pt,after:4pt)
  if units.len()>0{
   mid(units.map(x=>[#if units.len()>1{[#num(x).]}#x]).join("；"),10.5pt)
  }
 }
 row([摘要：],s("abstract"))
 row([关键词：],meta.keywords_list.join("，"))
 let counters=(counter("cm-h1"),counter("cm-h2"),counter("cm-h3"),counter("cm-h4"),counter("cm-h5"))
 show heading:it=>{
  let i=calc.min(it.level,5)-1
  counters.at(i).step()
  for c in counters.slice(i+1){c.update(0)}
  context {
   block(width:100%,sticky:true,above:12pt,below:7.5pt,{
    set par(first-line-indent:0pt,justify:false)
    let mark=counters.at(i).display(("一、","（一）","1.","（1）","1)").at(i))
    text(weight:"bold",[#mark#h(.35em)#it.body])
   })
  }
 }
 show quote.where(block:true):it=>block(inset:(x:24pt),above:7.5pt,below:7.5pt,{
  set text(font:kai)
  set par(first-line-indent:0pt)
  it.body
  if it.attribution!=none{align(right,[— #it.attribution])}
 })
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set text(font:zh-serif)
 set figure.caption(separator:h(.55em))
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show figure.caption.where(position:top):set block(sticky:true)

 {
  show footnote:e=>context {
   [#metadata((loc:e.location(),refs:ref-targets(e.body))) <cm-foot-mark>]
   let p=query(marks).find(a=>a.value.loc==e.location())
   if p!=none{
    let before=query(selector(marks).before(p.location(),inclusive:false))
    let dest=if query(key(p)).len()>0{key(p)}else{e.location()}
    super(link(dest,numbering("①",before.len()+1)))
   }
  }
  s("body")
  if ok(s("appendix")){mid([附录],12pt,bold:true);s("appendix")}
 }
 if not meta.is_blind{
  row([作者简介：],m("author_biography"))
  row([基金项目：],m("funding"))
  if "acknowledgements" in slots{slots.acknowledgements}
 }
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
 if ok(s("abstract-en")) or meta.keywords_en_list.len()>0 or ok(m("title_en")){
  v(7.5pt)
  set text(font:latin-serif,lang:"en")
  mid(m("title_en"),14pt,bold:true)
  row([Abstract: ],s("abstract-en"))
  row([Keywords: ],meta.keywords_en_list.join(", "))
 }
}
