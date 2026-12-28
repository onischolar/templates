#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let units=a.map(x=>x.affiliation_list).flatten()
 let listed=units.map(x=>x.name).filter(x=>x!=none and x!="").dedup()
 let present(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let slot(k)=slots.at(k,default:[])
 let tr(v)={
  let e=units.find(u=>u.name==v and present(u.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let authors(en:false)={
  let field=if en{"name_en"}else{"name"}
  let rows=a.filter(x=>present(x.at(field,default:none)))
  let active=rows.map(x=>x.affiliation_list).flatten().map(v=>v.name).dedup()
  if rows.len()>0{
   let face=if en{latin-serif}else{zh-kai}
   let sz=if en{12pt}else{14pt}
   align(center,block(above:11pt,below:9pt,text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,rows.map(x=>{
    let n=x.affiliation_list.map(u=>u.name).dedup().filter(u=>u in listed and (not en or tr(u)!=none)).map(u=>str(listed.position(c=>c==u)+1))
    [#x.at(field)#if listed.len()>1 and n.len()>0{super(n.join(","))}]
   }).join(if en{", "}else{"，"}))))
   let aff=listed.enumerate().map(((j,u))=>{
    let v=if en{tr(u)}else{u}
    if present(v) and u in active{[#if listed.len()>1{[#(j+1).]}#v]}
   }).filter(v=>v!=none)
   if aff.len()>0{align(center,block(above:4pt,below:8pt,[ (#aff.join("; ")) ]))}
  }
 }
 let field(label,v)=if present(v){block(above:4pt,below:3pt,[#strong(label)#v])}
 let H(x)=block(sticky:true,above:8pt,below:4pt,text(font:zh-serif,size:9pt,weight:"bold",x))
 set page(paper:"a4",margin:(x:20mm,top:28mm,bottom:21mm),header:none,footer:context{
  let p=counter(page).get().first()
  if p>1{align(right,text(font:latin-serif,size:9pt,str(p)))}
 },footer-descent:22%,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:14.5pt,spacing:14.5pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
 set heading(numbering:(..parts)=>{
  let p=parts.pos()
  ((p.first()-1,)+p.slice(1)).map(str).join(".")
 })
 show heading:it=>block(sticky:true,above:8pt,below:5pt,
  text(font:if it.level==1{zh-serif}else{zh-sans},size:if it.level==1{14pt}else{10.5pt},weight:"bold",it))
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(2em)])
 show figure.caption:it=>context{
  let table-mode=it.kind==table
  let n=it.counter.get().first()
  let label=if table-mode{"表"}else{"图"}
  let en=if table-mode{"Tab."}else{"Fig."}
  let k=label+str(n)+"="
  let rows=if present(f("captions_en")){f("captions_en").split("\n")}else{()}
  let row=rows.find(v=>v.starts-with(k))
  let title=[#label#n#h(1em)#it.body]
  align(center,block(sticky:table-mode,above:4pt,below:4pt,[
   #set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
   #set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
   #title
   #if row!=none{linebreak();text(font:latin-serif,[#en#n#h(2em)#row.slice(k.len())])}
  ]))
 }
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:10.5pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let full-title(t,sz:18pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 {
  set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(leading:11.8pt,spacing:11.8pt,first-line-indent:0pt,justify:false)
  if present(f("article_code")){block(below:10pt,text(font:zh-serif,size:7.5pt,[文章编号：#f("article_code")]))}
  full-title(meta.title)
  authors()
  field("摘要：",slot("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  let c=((f("clc"),"中图分类号："),(f("doc_code"),"文献标志码：")).filter(((v,k))=>present(v))
  if c.len()>0{block(below:5pt,c.map(((v,k))=>[#strong(k)#v]).join(h(1.5em)))}
  {
   set text(font:latin-serif,lang:"en",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
   if present(f("title_en")){full-title(f("title_en"),sz:14pt,face:latin-serif)}
   authors(en:true)
   field("Abstract: ",slot("abstract-en"))
   if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
  let trace=((f("received"),"收稿日期："),(f("funding"),"基金项目："),(f("first_bio"),"作者简介："))
  let filled=trace.filter(((v,k))=>present(v))
  if named and filled.len()>0{footnote(numbering:_=>[],filled.map(((v,k))=>[#strong(k)#v]).join(linebreak()))}
 }
 v(12pt)
 slots.body
 let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
   counter(heading).update(0)
   set heading(supplement: lab, numbering: (..args) => {
     let ns = args.pos()
     if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
     else { numbering("A.1", ..ns) }
   })
   show heading.where(level: 1): h => if heading-style == none { h } else { context {
     let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
     heading-style(if n == [] { h.body } else { [#n #h.body] })
   }}
   let nodes = doc.fields().at("children", default: (doc,))
   let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
   let part(content, letter) = {
     for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
     counter(math.equation).update(0)
     let num(n) = letter + str(n)
     show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
     show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
     flow(content)
   }
   if cuts.len() == 0 {
     heading(numbering: none)[#lab A]
     counter(heading).update((1,))
     part(doc, "A")
   } else {
     for (i, start) in cuts.enumerate() {
       let stop = cuts.at(i + 1, default: nodes.len())
       nodes.at(start)
       let prefix = if i == 0 { nodes.slice(0, start) } else { () }
       part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
     }
   }
 }
 if present(slot("appendix")){
   render-appendix(slot("appendix"),heading-style:H)
 }
 if named and present(slot("acknowledgements")){field("致谢：",slot("acknowledgements"))}
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
  H[参考文献：]
  set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:8pt,entry-spacing:8pt,hanging-indent:18pt)
 }
}
