#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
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
 let corr=(f("corresponding_author_1"),f("corresponding_author_2")).filter(has).dedup()
 let keys=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let no(k)=str(keys.position(x=>x==k)+1)
 let eng(k)={let a=rec.find(u=>u.name==k and has(get(u,"name_en")));if a!=none {a.name_en}}
 let song=latin-serif+zh-serif
 let tx(x,z:12pt,face:song,bold:false)=text(font:face,size:z,weight:if bold {"bold"}else{"regular"},top-edge:z,bottom-edge:0pt,x)
 let field(k,x,face:song,z:12pt)=if has(x){
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  par(tx([#if has(k){tx(k,z:z,face:if face==latin-serif {latin-serif}else{zh-sans},bold:true);h(.35em)}#x],face:face,z:z))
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
   let mark=(if show-id {n}else{()})+(if a.name in corr {("*",)}else{()})
   [#get(a,k)#if mark.len()>0 {super(size:.65em,typographic:false,mark.join(","))}]
  })
  if lines.len()>0 {block(width:100%,below:6pt,sticky:true,align(center,tx(lines.join(if en {", "}else{"，"}),z:if en {9pt}else{10.5pt},face:if en {latin-serif}else{zh-sans})))}
  let rr=keys.filter(u=>u in live and (not en or has(eng(u)))).map(k=>[#if show-id {(no(k)+". ")}#if en {eng(k)}else{k}])
  if rr.len()>0 {block(width:100%,below:6pt,sticky:true,align(center,tx([#if en {"("}else{"（"}#rr.join(if en {"; "}else{"；"})#if en {")"}else{"）"}],z:9pt,face:if en {latin-serif}else{zh-sans})))}
 }
 let heads=counter("feed-industry-head")
 set document(title:meta.title,author:authors.map(u=>u.name))
 set page(paper:"a4",margin:(x:55.3pt,y:62.35pt),header:none,numbering:"1",number-align:bottom+center)
 set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:14.5pt,spacing:14.5pt,justify:true)
 set par.line(numbering:n=>tx(str(n),z:8pt,face:latin-serif),numbering-scope:"document",number-margin:left,number-clearance:9pt)
 set footnote(numbering:"①")
 show footnote.entry:set par.line(numbering:none)
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show heading:hd=>{
  let d=calc.min(hd.level,4)
  heads.step(level:d)
  context {
   let n=heads.get()
   let v=n.slice(0,calc.min(d,n.len())).map(str).join(".")
   block(sticky:true,above:7.8pt,below:7.8pt,{
    set par(first-line-indent:0pt)
    tx([#if v!="" {v;h(.5em)}#hd.body],z:if d==1 {12pt}else{10.5pt},face:if d==1 {zh-fangsong}else if d==2 {zh-sans}else if d==3 {zh-kai}else{song})
   })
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
 show table:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par.line(numbering:none)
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
 let notes=(("作者简介：","author_biography"),("通信作者：","corresponding_biography_1"),("通信作者：","corresponding_biography_2"),("同等贡献作者：","equal_contributor"),("基金项目：","funding")).filter(((_,k))=>named and has(f(k)))
 block(width:100%,above:7.8pt,below:7.8pt,sticky:true,align(center,tx([#meta.title#if notes.len()>0 {footnote(numbering:_=>[],{for (k,v) in notes {field(k,f(v),z:9pt)}})}],z:22pt,face:song,bold:true)))
 if notes.len()>0 {counter(footnote).update(0)}
 byline()
 let abstract(en:false)={
  let names=if en {(("Objective","objective_en"),("Method","method_en"),("Result","result_en"),("Conclusion","conclusion_en"))}else{(("目的","objective_zh"),("方法","method_zh"),("结果","result_zh"),("结论","conclusion_zh"))}
  let items=names.filter(((_,k))=>has(f(k)))
  let raw=s(if en {"abstract-en"}else{"abstract"})
  let indexed=items.map(((l,k))=>[#tx(l,z:10.5pt,face:if en {latin-serif}else{zh-sans},bold:true)#if en {": "}else{"："}#f(k)]).join(if en {[ ]}else{[　]})
  field(if en {"Abstract:"}else{"摘要："},if items.len()>0 and has(raw) {[#raw #indexed]}else if items.len()>0 {indexed}else{raw},face:if en {latin-serif}else{zh-kai},z:10.5pt)
 }
 abstract()
 if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join("；"),face:zh-kai,z:10.5pt)}
 if has(f("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or ("objective_en","method_en","result_en","conclusion_en").any(k=>has(f(k))) {
  v(11pt)
  title(f("title_en"),z:10.5pt,face:latin-serif)
  byline(en:true)
  abstract(en:true)
  if meta.keywords_en_list.len()>0 {field("Key words:",meta.keywords_en_list.join("; "),face:latin-serif,z:10.5pt)}
 }
 v(9pt)
 slots.body
 if has(s("appendix")) {s("appendix")}
 if named and has(s("acknowledgements")) {field("致谢：",s("acknowledgements"),z:9pt)}
 let manual-bib=slots.at("bib_manual", default: none)
 if slots-bib.len()>0 or has(manual-bib) {
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  if has(manual-bib) {
   block(sticky:true,above:8pt,below:6pt,tx([参考文献：],z:10.5pt,face:zh-sans,bold:true))
   manual-bib
   if slots-bib.len()>0 {oni-bib-default(mode:"hanging",entries:slots-bib,leading:5pt,entry-spacing:5pt,hanging-indent:20pt)}
  } else {block(breakable:false,above:8pt,{
   block(below:6pt,tx([参考文献：],z:10.5pt,face:zh-sans,bold:true))
   oni-bib-default(mode:"hanging",entries:slots-bib.slice(0,1),leading:5pt,entry-spacing:5pt,hanging-indent:20pt)
  })
  if slots-bib.len()>1 {oni-bib-default(mode:"hanging",entries:slots-bib.slice(1),leading:5pt,entry-spacing:5pt,hanging-indent:20pt)}}
 }
}
