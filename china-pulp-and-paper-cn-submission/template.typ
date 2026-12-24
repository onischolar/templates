#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let f(k)=get(meta,k)
 let s(k)=get(slots,k)
 let has(x)=x!=none and x!="" and x!=[]
 let slots-bib=slots.bib_entries
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(get(u,"name")))
 let rec=authors.map(aff).flatten()
 let keys=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let contacts=(f("corresponding_author_1"),f("corresponding_author_2")).filter(has).dedup()
 let no(k)=str(keys.position(x=>x==k)+1)
 let eng(k)={let a=rec.find(u=>u.name==k and has(get(u,"name_en")));if a!=none {a.name_en}}
 let song=latin-serif+zh-serif
 let tx(x,z:12pt,face:song,bold:false)=text(font:face,size:z,weight:if bold {"bold"}else{"regular"},top-edge:z,bottom-edge:0pt,x)
 let field(k,x,face:song,z:12pt)=if has(x){
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  par(tx([#if has(k){strong(k);h(.35em)}#x],face:face,z:z))
 }
 let title(x,z:18pt,face:zh-sans,align-to:center)=if has(x) {
  block(width:100%,below:9pt,sticky:true,align(align-to,tx(x,z:z,face:face,bold:true)))
 }
 let byline(en:false)={
  let k=if en {"name_en"}else{"name"}
  let a=authors.filter(a=>has(get(a,k)))
  let live=a.map(own).flatten().dedup()
  let show-id=keys.len()>1
  let lines=a.map(a=>{
   let n=own(a).filter(u=>not en or has(eng(u))).map(no)
   let markers=(if show-id {n}else{()}) + (if a.name in contacts {("*",)}else{()})
   [#get(a,k)#if markers.len()>0 {super(size:.65em,typographic:false,markers.join(","))}]
  })
  if lines.len()>0 {block(width:100%,below:6pt,sticky:true,align(center,tx(lines.join(if en {", "}else{"，"}),z:10.5pt,face:if en {latin-serif}else{song})))}
  let rr=keys.filter(u=>u in live and (not en or has(eng(u)))).map(k=>[#if show-id {(no(k)+". ")}#if en {eng(k)}else{k}])
  if rr.len()>0 {block(width:100%,below:6pt,sticky:true,align(center,tx([#if en {"("}else{"（"}#rr.join(if en {"; "}else{"；"})#if en {")"}else{"）"}],z:10.5pt,face:if en {latin-serif}else{song})))}
 }
 let heads=counter("china-pulp-paper-head")
 set document(title:meta.title,author:authors.map(u=>u.name))
 set page(paper:"a4",margin:19.5mm,header:none,footer:none,numbering:none)
 set text(font:song,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:24pt,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
 set footnote(numbering:"①")
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show heading:hd=>{
  let d=calc.min(hd.level,4)
  context {
   let h1=query(heading.where(level:1)).first()
   if not (d==1 and h1.location()==hd.location() and hd.body in ([引言],[引 言],[前言],[前 言])) {
   heads.step(level:d)
   context {
   let n=heads.get()
   let v=n.slice(0,calc.min(d,n.len())).map(str).join(".")
   block(sticky:true,above:if d==1 {11.4pt}else{0pt},below:0pt,{
    set par(first-line-indent:0pt)
    tx([#if v!="" {v;h(.5em)}#hd.body],z:if d==1 {14pt}else{12pt},face:song,bold:d < 3)
   })
   }
   }
  }
 }
 show ref:r=>context {
  if r.element!=none and r.element.func()==heading {link(r.element.location(),r.element.body)}else{r}
 }
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(align:center,stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  if t.children.any(x=>x.func() in (table.hline,table.vline)){t}
  else {
   let hd=t.children.at(0,default:none)
   if hd!=none and hd.func()==table.header {
    table(columns:t.columns,table.header(table.hline(stroke:.85pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.85pt))
   }else{table(columns:t.columns,table.hline(y:0,stroke:.85pt),table.hline(y:1,stroke:.45pt),..t.children,table.hline(stroke:.85pt))}
  }
 }
 show figure.where(kind:image):set figure(supplement:[图],placement:auto)
 show figure.where(kind:table):set figure(supplement:[表],placement:auto)
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:song,size:10.5pt,weight:"regular",top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 if has(f("topic")) {block(width:100%,above:8pt,below:29pt,sticky:true,align(center,tx(f("topic"),z:14pt,face:song,bold:true)))}
 title(meta.title,z:14pt,face:song)
 if has(f("subtitle")) {title(f("subtitle"),z:14pt,face:song)}
 byline()
 field("摘要：",s("abstract"),z:10.5pt)
 if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join("；"),z:10.5pt)}
 let cls=(( "中图分类号：","clc"),("文献标志码：","document_code")).filter(((_,k))=>has(f(k)))
 if cls.len()>0 {par(first-line-indent:0pt,tx(cls.map(((k,v))=>[#strong(k)#f(v)]).join(h(2em)),z:10.5pt))}
 if has(f("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
  v(10pt)
  title(f("title_en"),z:14pt,face:latin-serif)
  byline(en:true)
  let emails=if named {(f("corresponding_email_1"),f("corresponding_email_2")).filter(has).dedup()}else{()}
  if emails.len()>0 {align(center,tx([（\*E-mail: #emails.join("; ")）],z:10.5pt,face:latin-serif))}
  field("Abstract:",s("abstract-en"),face:latin-serif,z:10.5pt)
  if meta.keywords_en_list.len()>0 {field("Key words:",meta.keywords_en_list.join("; "),face:latin-serif,z:10.5pt)}
 }
 v(9pt)
 slots.body
 if has(s("appendix")) {s("appendix")}
 if named and has(s("acknowledgements")) {field("致谢：",s("acknowledgements"),z:9pt)}
 if has(s("bibliography")) {
  set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
  block(width:100%,above:8pt,below:7pt,sticky:true,align(center,tx([参考文献],z:14pt,face:song,bold:true)))
  manual-and-structured-bib(slots,mode:"hanging",entries:slots-bib,leading:5pt,entry-spacing:5pt,hanging-indent:20pt)
 }
 let ending=(("作者简介：","author_biography"),("通信作者：","corresponding_biography_1"),("通信作者：","corresponding_biography_2"),("基金项目：","funding")).filter(((_,k))=>named and has(f(k)))
 if ending.len()>0 {
  block(width:100%,above:11.4pt,below:7pt,sticky:true,align(center,tx([作者信息与基金项目],z:14pt,face:song,bold:true)))
  for (l,k) in ending {field(l,f(k),z:12pt)}
 }
}
