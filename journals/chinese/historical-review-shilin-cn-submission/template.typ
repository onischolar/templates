#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "chicago-notes-bibliography")
 show: oni-academic-defaults
 let authors=if meta.is_blind{()}else{meta.authors}
 let named-en=authors.filter(a=>a.at("name_en",default:"")!="")
 let ok(x)=x!=none and x!="" and x!=[]
 let f(k)=meta.at(k, default:none)
 let s(k)=slots.at(k, default:[])
 let song=(latin-serif,zh-serif).flatten()
 let kai=zh-kai
 let cent(t,size:10.5pt,bold:false,above:0pt,below:0pt,face:song)={
  set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt,justify:false)
  block(width:100%,above:above,below:below,sticky:true,align(center,text(font:face,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt,t)))
 }
 let field(tag,t,indent:0pt)=if ok(t){
  set par(first-line-indent:indent)
  par([#tag#h(.45em)#t])
 }
 let unnumbered(h)=h.level==1 and h.body.func()==text and h.body.text in ("引言","导言","结论","余论","结语")
 let n1=counter("sl-main")
 let n2=counter("sl-sub")
 let n3=counter("sl-minor")
 let n4=counter("sl-lowest")
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:3.18cm,y:2.54cm),header:counter(footnote).update(0),footer:none,numbering:none)
 set text(font:song,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),leading:4.6pt,spacing:4.6pt,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:26%,stroke:.4pt),clearance:7pt,gap:3.2pt,indent:0pt)
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 let targets=slots.bib_entries.map(e=>e.target).filter(ok).map(label)
 show link:l=>if not other-style and (l.dest in targets) {l.body}else{l}
 show heading:hd=>{
  set par(first-line-indent:0pt,justify:false)
  if hd.level==1{
   if not unnumbered(hd){n1.step()}
   n2.update(0); n3.update(0); n4.update(0)
   context cent([#if not unnumbered(hd){[#n1.display("一")#h(1em)]}#hd.body],size:14pt,bold:true,above:9pt,below:9pt)
  }else{
   if hd.level==2{n2.step();n3.update(0);n4.update(0)}
   if hd.level==3{n3.step();n4.update(0)}
   if hd.level>=4{n4.step()}
   context block(width:100%,sticky:true,above:4.6pt,below:4.6pt,[
    #if hd.level==2{n2.display("（一）")}else if hd.level==3{n3.display("1.")}else{n4.display("(1)")}
    #h(.4em)#hd.body
   ])
  }
 }
 show quote.where(block:true):q=>{
  set text(font:kai)
  set par(first-line-indent:(amount:21pt,all:true))
  block(width:100%,inset:(left:21pt),above:4.6pt,below:4.6pt,par(q.body))
 }
 show figure: fig=>{
  show regex("^(图片说明|说明|资料来源)[：:].+"): note=>{
   set text(font:song,size:9pt,weight:"regular",top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:(amount:18pt,all:true),leading:3.6pt,spacing:3.6pt,justify:false)
   let rows=if note.text.starts-with("说明："){note.text.split("资料来源：")}else{(note.text,)}
   block(width:100%,align(left,rows.enumerate().map(((i,row))=>par(if i==0{row}else{"资料来源："+row})).join()))
  }
  fig
 }
 show figure.where(kind:image):it=>context {
   let step=text.size + par.leading
   if it.placement==none {block(above:step,below:step,it)}
   else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.75em)])
 show figure.caption:set text(font:song,weight:"bold",size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
 show figure.caption:set align(center)
 set table(align:center,stroke:none,inset:(x:3pt,y:3pt))
 show table.header:set text(weight:"bold")
 show table.cell:set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt)
 show table:t=>{
  let head=t.children.at(0,default:none)
  if head!=none and head.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.65pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.65pt))
  }else{t}
 }
 let unit(x)=x.affiliation_list.map(y=>y.name).filter(ok)
 let units=authors.map(unit).flatten().dedup()
 let bio=if ok(f("bio")){f("bio")}else{
  units.map(u=>authors.filter(a=>u in unit(a)).map(a=>a.name).join("、")+"，"+u).join("；")
 }
 cent(meta.title,size:22pt,bold:true,below:11pt)
 if ok(f("subtitle")){cent(f("subtitle"),size:16pt,bold:true,below:10pt)}
 if authors.len()>0{cent(authors.map(a=>a.name).join("　"),below:8pt)}
 field("[摘　要]",s("abstract"))
 if meta.keywords_list.len()>0{field("[关键词]",meta.keywords_list.join("；"))}
 let codes=(("[中图分类号]",f("clc")),("[文献标识码]",f("doc_code")),("[文章编号]",f("article_code")))
  .filter(x=>ok(x.last())).map(x=>[#x.first()#h(.45em)#x.last()])
 if codes.len()>0{
  set par(first-line-indent:0pt)
  par(codes.join(h(1.4em)))
 }
 if authors.len()>0{field("[作者简介]",bio)}
 v(9pt)
 slots.body
 if ok(s("appendix")){
  cent([附录],size:14pt,bold:true,above:9pt,below:9pt)
  s("appendix")
 }
 if not meta.is_blind{
  set text(font:kai)
  set par(first-line-indent:0pt)
  for value in (f("funding"),s("acknowledgements")).filter(ok){par([﹝#value﹞])}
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
 if ok(f("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(12pt)
  if ok(f("title_en")){cent(f("title_en"),size:14pt,bold:true,face:latin-serif,below:7pt)}
  if named-en.len()>0{cent(named-en.map(a=>a.name_en).join("　"),face:latin-serif)}
  let e=named-en.map(a=>a.affiliation_list.map(u=>u.at("name_en",default:none))).flatten().filter(ok).dedup()
  if e.len()>0{cent(e.join("; "),face:latin-serif,below:5pt)}
  set text(font:latin-serif,lang:"en")
  block(sticky:meta.keywords_en_list.len()>0,field("Abstract:",s("abstract-en")))
  if meta.keywords_en_list.len()>0{field("Keywords:",meta.keywords_en_list.join("; "))}
 }
}
