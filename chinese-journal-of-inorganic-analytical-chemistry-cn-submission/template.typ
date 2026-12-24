#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let lat=latin-serif.slice(0,5)
 let serif=(..lat,..zh-serif)
 let z=10.5pt
 let hue=rgb("ff0000")
 let tf(v,n,ff:serif,w:"regular")=text(v,font:ff,size:n,top-edge:n,bottom-edge:0pt,weight:w)
 let textline(v,n,ff:serif,w:"regular",g:9.5pt,above:0pt,below:9.5pt,ctr:false,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
  set par(first-line-indent:0pt,leading:g,spacing:g,justify:not ctr)
  if ctr{align(center,tf(v,n,ff:ff,w:w))}else{tf(v,n,ff:ff,w:w)}
 })
 let field(title,v,ff:serif)=if p(v){let g=if ff==lat{5.5pt}else{9.5pt};textline([#strong(title)#v],10.5pt,ff:ff,g:g,below:g)}
 let fields(k)={
  let out=(:)
  if p(f(k)){for l in f(k).split("\n"){let q=l.split("=");if q.len()>1 and p(q.first()){out.insert(q.first(),q.slice(1).join("="))}}}
  out
 }
 let captions=fields("captions_en")
 let translations=fields("references_en")
 let exact(x)=x.affiliation_list.map(y=>y.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let units=raw.map(x=>x.name).filter(p).dedup()
 let id(v)=str(units.position(n=>n==v)+1)
 let eng(v)={
  let q=raw.find(x=>x.name==v and p(x.at("name_en",default:none)))
  if q!=none{q.name_en}
 }
 let en=x=>x.at("name_en",default:none)
 let co=if p(f("corresponding")){f("corresponding").split("\n")}else{()}
 let authors(enmode:false)={
  let authors=if enmode{a.filter(x=>p(en(x)))}else{a}
  let relevant=authors.map(exact).flatten().dedup()
  let u=if enmode{units.filter(x=>x in relevant and p(eng(x)))}else{units}
  if authors.len()>0{
   let badges=authors.map(x=>{
    let nums=exact(x).filter(y=>y in u).map(id)
    let marks=nums.join(",")+(if x.name in co{"*"}else{""})
    [#if enmode{en(x)}else{x.name}#if p(marks){super(marks)}]
   }).join(if enmode{", "}else{"，"})
   textline(badges,9pt,ff:if enmode{lat}else{serif},above:if enmode{10pt}else{31.1pt},below:if u.len()>0{10.6pt}else{11pt},ctr:true,sticky:true)
   for (i,y) in u.enumerate(){
    let addr=if enmode{eng(y)}else{y}
    let open=if i==0{"（"}else{""}
    let close=if i==u.len()-1{"）"}else{if enmode{";"}else{"；"}}
    textline([#open#id(y).#h(.18em)#addr#close],10.5pt,ff:if enmode{lat}else{serif},ctr:true,g:if enmode{5.5pt}else{9.5pt},below:if enmode{5.5pt}else{9.5pt},sticky:true)
   }
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(x:90pt,top:72pt,bottom:72pt),header:none,footer:none,numbering:none)
 set text(font:serif,lang:"zh",size:z,top-edge:z,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
 let hc=(counter("cjia1"),counter("cjia2"),counter("cjia3"),counter("cjia4"))
 show heading:x=>{
  let n=calc.min(x.level,4)-1
  if not (x.body==[引言] and n==0){
   hc.at(n).step()
   for c in hc.slice(n+1){c.update(0)}
   context{
    let no=hc.slice(0,n+1).map(c=>str(c.get().first())).join(".")
    let z=(14pt,12pt,10.5pt,10.5pt).at(n)
    textline([#tf(no,z,ff:lat,w:"bold")#h(.65em)#x.body],z,w:if n < 2{"bold"}else{"regular"},above:6pt,below:4pt,sticky:true)
   }
  }
 }
 set math.equation(numbering:"(1)",number-align:end+horizon)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:38%,stroke:.4pt),clearance:6pt,gap:3.1pt)
 show footnote.entry:set text(font:serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:3.1pt,spacing:3.1pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f => {
   if f.caption != none { block(width:100%,sticky:true,below:f.gap,align(center,f.caption)) }
   set align(center)
   show block:set block(breakable:true)
   f.body
 }
 show figure.caption:x=>context{
  let t=x.kind==table
  let n=str(x.counter.get().first())
  let tag=(if t{"表"}else{"图"})+n
  let en=captions.at(tag,default:none)
  textline({
   text(fill:hue,tag)
   h(.4em)
   x.body
   if p(en){linebreak();tf([#if t{[Table]}else{[Figure]} #n#h(.5em)#en],9pt,ff:lat)}
  },9pt,ctr:true,above:5pt,below:5pt,g:7pt,sticky:t)
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2pt))
 show table.cell:set text(font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(y=>y.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.9pt),..hd.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.9pt))
  }else{t}
 }
 v(44.1pt)
 textline(meta.title,18pt,ff:zh-sans,w:"bold",ctr:true,sticky:true)
 authors()
 if a.len()==0{v(20pt)}
 field([摘要　],s("abstract"))
 if meta.keywords_list.len()>0{field([关键词　],meta.keywords_list.join("；"))}
 let points=((1,f("key_point_1")),(2,f("key_point_2")),(3,f("key_point_3"))).filter(x=>p(x.last()))
 if points.len()>0{
  textline([要点：],10.5pt,w:"bold",sticky:true)
  for x in points{textline([（#x.first()）#x.last()],10.5pt)}
 }
 let codes=((([中图分类号：]),f("clc")),(([文献标志码：]),f("doc_mark"))).filter(x=>p(x.last()))
 if codes.len()>0{textline(codes.map(x=>[#x.first()#x.last()]).join(h(8em)),10.5pt,below:9.5pt)}
 if not meta.is_blind{
  let dates=((([收稿日期：]),f("received")),(([修回日期：]),f("revised"))).filter(x=>p(x.last()))
  let notes=((([基金项目：]),f("funding")),(([作者简介：]),f("first_author")),(([通信作者：]),f("correspondence"))).filter(x=>p(x.last())).map(x=>[#x.first()#x.last()])
  if dates.len()>0{notes.insert(0,dates.map(x=>[#x.first()#x.last()]).join(h(2em)))}
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
 }
 {
  let targets=slots.bib_entries.map(e=>e.target).filter(p).map(label)
  let cited(x)=if x.func()==link{x.dest in targets}else if x.has("children"){x.children.any(cited)}else if x.has("body"){cited(x.body)}else{false}
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join("")}else if x.has("body"){plain(x.body)}else{""}
  show super:r=>if cited(r.body) or plain(r.body).contains(regex("^\\[[0-9][0-9, :–—-]*\\]$")){super(text(fill:hue,r.body))}else{r}
  show link:r=>if r.dest in targets{text(fill:hue,r)}else{r}
  show regex("(图|表)[ 　]?[0-9]+"):r=>text(fill:hue,r)
  s("body")
 }
 if p(s("appendix")){textline([附录],12pt,w:"bold",above:8pt,sticky:true);s("appendix")}
 if not meta.is_blind and p(s("acknowledgements")){textline([致谢],12pt,w:"bold",above:8pt,sticky:true);s("acknowledgements")}
 {
  if slots.bibliography not in (none,[]){
   textline([参考文献],12pt,w:"bold",above:12pt,below:7pt,sticky:true)
   set text(font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,justify:false,leading:6.5pt,spacing:6.5pt)
   slots.at("bib_manual", default: none)
   for e in slots.bib_entries{
    let tr=if e.lang=="zh"{translations.at(e.key,default:none)}
    if e.target!=none{[#metadata(none)#label(e.target)]}
    pad(left:15pt,par({h(-15pt);if e.label!=none{e.label;h(.45em)};e.body;if p(tr){linebreak();tf(tr,9pt,ff:lat)}}))
   }
  }
 }
 for (title,val,private) in (([作者贡献：],f("contributions"),true),([利益冲突：],f("competing_interests"),false),([声明：],f("declaration"),false)){
  if p(val) and (not private or not meta.is_blind){field(title,val)}
 }
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  pagebreak(weak:true)
  if p(f("title_en")){textline(f("title_en"),14pt,ff:lat,w:"bold",ctr:true,sticky:true)}
  authors(enmode:true)
  field([Abstract　],s("abstract-en"),ff:lat)
  if meta.keywords_en_list.len()>0{field([Keywords　],meta.keywords_en_list.join("; "),ff:lat)}
 }
}
