#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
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
 set page(paper:"a4",margin:(left:73.8pt,right:78pt,top:101pt,bottom:81pt),header:none,footer:none,numbering:none)
 set text(font:song,lang:"zh",size:10.29pt,top-edge:10.29pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),leading:5.51pt,spacing:5.51pt,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:26%,stroke:.4pt),clearance:7pt,gap:4.8pt,indent:0pt)
 show footnote.entry:set text(font:song,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.8pt,spacing:4.8pt)
 show heading:hd=>{
  set par(first-line-indent:0pt,justify:false)
  if hd.level==1{
   n1.step()
   n2.update(0); n3.update(0); n4.update(0)
   context block(width:100%,sticky:true,above:7pt,below:5pt,inset:(left:21pt),text(font:zh-sans,weight:"bold",size:10.29pt,[#n1.display("一")、#hd.body]))
  }else{
   if hd.level==2{n2.step();n3.update(0);n4.update(0)}
   if hd.level==3{n3.step();n4.update(0)}
   if hd.level>=4{n4.step()}
   context block(width:100%,sticky:true,above:4.6pt,below:4.6pt,inset:(left:18pt),[
    #if hd.level==2{n2.display("（一）")}else if hd.level==3{n3.display("1.")}else{n4.display("(1)")}
    #h(.4em)#text(font:if hd.level==2{zh-kai}else{song},size:if hd.level==2{10.5pt}else{10pt},hd.body)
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
 let lab(t)=text(font:zh-sans,weight:"bold",t)
 let unit-no(u)=str(units.position(x=>x==u)+1)
 let enunit(u)={
  let e=authors.map(a=>a.affiliation_list).flatten().find(x=>x.name==u and ok(x.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let make-names(list,en:false)=list.map(x=>{
  let marks=unit(x).dedup().filter(u=>not en or enunit(u)!=none)
  [#if en{x.name_en}else{x.name}#if units.len()>1 and marks.len()>0{super(marks.map(unit-no).join(","))}]
 })
 if authors.len()>0{
  v(19pt)
  cent(meta.title,size:19.7pt,below:13pt)
  if ok(f("subtitle")){cent(f("subtitle"),size:13.68pt,below:12pt)}
  cent(make-names(authors).join("　"),size:13.68pt,face:kai,below:13pt)
  if units.len()>0{
   let u=units.map(x=>[#if units.len()>1{unit-no(x)+". "}#x])
   cent([（#u.join("；")）],size:8.83pt,below:10pt)
  }
  if named-en.len()>0{
   cent(make-names(named-en,en:true).join(", "),face:latin-serif,below:8pt)
   let active=named-en.map(unit).flatten().dedup()
   let u=units.filter(x=>x in active and enunit(x)!=none).map(x=>[#if units.len()>1{unit-no(x)+". "}#enunit(x)])
   if u.len()>0{cent([(#u.join("; "))],face:latin-serif,size:8.83pt,below:10pt)}
  }
  for (key,title) in (("author_details","作者资料："),("contact","通讯地址、邮编及联系方式："),("funding","基金项目：")){
   if ok(f(key)){field(lab(title),f(key),indent:0pt)}
  }
  if ok(s("acknowledgements")){field(lab("致谢："),s("acknowledgements"),indent:0pt)}
  pagebreak(weak:true)
 }
 v(21pt)
 {
  set text(font:song,size:19.7pt,top-edge:19.7pt,bottom-edge:0pt)
  set par(leading:6.5pt,spacing:6.5pt,first-line-indent:0pt,justify:false)
  align(center,block(width:385pt,sticky:true,below:8pt,meta.title))
 }
 if ok(f("subtitle")){cent(f("subtitle"),size:13.68pt,bold:true,below:13pt)}
 {
  set text(font:kai,size:10.29pt,top-edge:10.29pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.51pt,spacing:5.51pt)
  field(lab("摘要："),s("abstract"),indent:21pt)
  if meta.keywords_list.len()>0{field(lab("关键词："),meta.keywords_list.join("；"),indent:21pt)}
  let codes=(("中图分类号：",f("clc")),("文献标志码：",f("doc_code"))).filter(x=>ok(x.last()))
  if codes.len()>0{
   set par(first-line-indent:21pt)
   par(codes.map(x=>[#lab(x.first())#x.last()]).join(h(1.8em)))
  }
 }
 v(18pt)
 slots.body
 if ok(s("appendix")){cent(lab([附录]),size:11pt,above:10pt,below:6pt);s("appendix")}
 if slots.at("bibliography",default:none) not in (none,[]){
  block(sticky:true,above:9pt,below:6pt,text(font:zh-sans,weight:"bold",size:10.29pt,[参考文献：]))
  set text(font:song,size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
  { {set par(first-line-indent:0pt,leading:4.2pt,spacing:4.2pt,hanging-indent:15pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:15pt,entry-spacing:4.2pt,leading:4.2pt)}}
 }
 if ok(f("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(17pt)
  if ok(f("title_en")){cent(f("title_en"),size:13.68pt,bold:true,face:latin-serif,below:9pt)}
  set text(font:latin-serif,lang:"en",size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  field(strong("Abstract:"),s("abstract-en"),indent:18pt)
  if meta.keywords_en_list.len()>0{field(strong("Key words:"),meta.keywords_en_list.join("; "),indent:18pt)}
 }
}
