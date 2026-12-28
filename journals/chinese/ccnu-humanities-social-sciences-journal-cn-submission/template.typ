#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
 show: oni-academic-defaults
 let authors=if meta.is_blind{()}else{meta.authors}
 let named-en=authors.filter(a=>a.at("name_en",default:"")!="")
 let ok(x)=x!=none and x!="" and x!=[]
 let f(k)=meta.at(k, default:none)
 let s(k)=slots.at(k, default:[])
 let song=zh-serif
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
 set page(width:216mm,height:303mm,margin:(left:70.75pt,right:75.3pt,top:75pt,bottom:71pt),header:counter(footnote).update(0),footer:none,numbering:none)
 set text(font:song,lang:"zh",size:9.7pt,top-edge:9.7pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:20.95pt,all:true),leading:6.1pt,spacing:6.1pt,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:26%,stroke:.4pt),clearance:7pt,gap:3.2pt,indent:0pt)
 show footnote.entry:set text(font:song,size:8.25pt,top-edge:8.25pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
 let targets=slots.bib_entries.map(e=>e.target).filter(ok).map(label)
 show link:l=>if not other-style and (l.dest in targets) {l.body}else{l}
 show heading:hd=>{
  set par(first-line-indent:0pt,justify:false)
  if hd.level==1{
   if not unnumbered(hd){n1.step()}
   n2.update(0); n3.update(0); n4.update(0)
   context cent([#if not unnumbered(hd){[#n1.display("一")、]}#hd.body],size:11.16pt,bold:true,above:8.6pt,below:6.6pt,face:zh-sans)
  }else{
   if hd.level==2{n2.step();n3.update(0);n4.update(0)}
   if hd.level==3{n3.step();n4.update(0)}
   if hd.level>=4{n4.step()}
   context block(width:100%,sticky:true,above:4.6pt,below:4.6pt,[
    #if hd.level==2{n2.display("（一）")}else if hd.level==3{n3.display("1.")}else{n4.display("(1)")}
    #h(.4em)#text(font:if hd.level==2{zh-kai}else{song},hd.body)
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
 let mark(u)=str(units.position(x=>x==u)+1)
 let listed=a=>unit(a).dedup()
 let enunit(u)={
  let e=authors.map(a=>a.affiliation_list).flatten().find(x=>x.name==u and ok(x.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let show-authors(en:false)={
  let who=if en{named-en}else{authors}
  let active=who.map(listed).flatten().dedup()
  let names=who.map(a=>{
   let u=listed(a).filter(n=>not en or enunit(n)!=none)
   [#if en{a.name_en}else{a.name}#if units.len()>1 and u.len()>0{super(u.map(mark).join(","))}]
  })
  let face=if en{latin-serif}else{zh-kai}
  if names.len()>0{cent(names.join(if en{", "}else{"　"}),size:if en{9.7pt}else{13.1pt},face:face,below:10pt)}
  let display=units.filter(u=>u in active and (not en or enunit(u)!=none)).map(u=>[#if units.len()>1{mark(u)+". "}#if en{enunit(u)}else{u}])
  if display.len()>0{cent([（#display.join(if en{"; "}else{"；"})）],size:8.25pt,face:if en{latin-serif}else{song},below:19pt)}
 }
 let lab(t)=text(font:zh-sans,weight:"bold",t)
 let note-field(k,t)=if ok(f(k)){
  set text(font:song,size:8.25pt,top-edge:8.25pt,bottom-edge:0pt)
  set par(leading:5.6pt,spacing:5.6pt)
  field(lab(t),f(k),indent:18pt)
 }
 v(43pt)
 cent(meta.title,size:19.7pt,bold:true,below:12pt)
 if ok(f("subtitle")){cent(f("subtitle"),face:zh-kai,size:13.1pt,below:10pt)}
 show-authors()
 {
  set text(font:kai,size:9.7pt,top-edge:9.7pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6.1pt,spacing:6.1pt)
  pad(left:20pt,right:17pt,{
   field(lab("摘要"),s("abstract"),indent:20.95pt)
   if meta.keywords_list.len()>0{field(lab("关键词"),meta.keywords_list.join("；"),indent:20.95pt)}
   if not meta.is_blind{note-field("funding","基金项目");note-field("bio","作者简介")}
  })
 }
 v(19pt)
 slots.body
 if ok(s("appendix")){cent(lab([附录]),size:11.16pt,above:10pt,below:6pt);s("appendix")}
 if not meta.is_blind and ok(s("acknowledgements")){field(lab("致谢"),s("acknowledgements"),indent:20.95pt)}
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
  v(21pt)
  if ok(f("title_en")){cent(f("title_en"),size:14.75pt,bold:true,face:latin-serif,below:9pt)}
  show-authors(en:true)
  pad(left:32pt,right:26pt,{
   set text(font:latin-serif,lang:"en",size:9.7pt,top-edge:9.7pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:6.1pt,spacing:6.1pt)
   field(strong("Abstract"),s("abstract-en"))
   if meta.keywords_en_list.len()>0{field(strong("Keywords"),meta.keywords_en_list.join("; "))}
  })
 }
 if not meta.is_blind{note-field("contact","联系方式")}
}
