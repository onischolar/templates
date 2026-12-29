#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show figure.where(kind:image,placement:none):set block(above:14.5pt,below:14.5pt)
  show figure.where(kind:image):it=>context{
    if it.placement!=none{set place(clearance:calc.max((14.5pt).to-absolute(),place.clearance.to-absolute()));it}else{it}
  }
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
   align(center,block(above:5pt,below:6pt,text(font:if en{latin-serif}else{zh-kai},size:if en{10.5pt}else{14pt},weight:if en{"bold"}else{"regular"},rows.map(x=>{
    let n=x.affiliation_list.map(u=>u.name).dedup().filter(u=>u in listed and (not en or tr(u)!=none)).map(u=>str(listed.position(c=>c==u)+1))
    [#x.at(field)#if listed.len()>1 and n.len()>0{super(n.join(","))}]
   }).join(if en{", "}else{"，"}))))
   let aff=listed.enumerate().map(((j,u))=>{
    let v=if en{tr(u)}else{u}
    if present(v) and u in active{[#if listed.len()>1{[#(j+1).]}#v]}
   }).filter(v=>v!=none)
   if aff.len()>0{align(center,block(above:2pt,below:7pt,text(size:10.5pt,font:if en{latin-serif}else{zh-serif},[ (#aff.join("; ")) ])))}
  }
 }
 let field(label,v)=if present(v){block(above:4pt,below:3pt,[#strong(label)#v])}
 let H(x)=block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:11pt,weight:"bold",x))
 set page(paper:"a4",margin:20mm,header:none,footer:none,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:8.7pt,spacing:8.7pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
 set heading(numbering:"1.1")
 show heading:it=>block(sticky:true,above:8pt,below:5pt,
  text(font:if it.level<=2{zh-sans}else{zh-serif},size:if it.level==1{14pt}else{12pt},weight:"bold",it))
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set text(font:zh-sans,size:10.5pt,weight:"bold")
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
 show:oni-figures.with(layout:p=>{
  let cap=if p.caption==none{none}else{p.caption.at("child",default:p.caption)}
  let num=if cap!=none and cap.func()==figure.caption and cap.numbering!=none{cap.counter.display(cap.numbering)}else{[]}
  let titles={
    p.words
    if p.caption!=none{p.caption}
    let print-translation(t)=align(center,text(font:latin-serif,size:10.5pt,weight:"bold",[#if p.kind==table{[Tab.]}else{[Fig.]}#num#h(1em)#t]))
    if p.translated!=none{print-translation(p.translated)}
    else if present(f("captions_en")) and cap!=none and cap.func()==figure.caption{context{
      let k=(if p.kind==table{"表"}else{"图"})+str(cap.counter.get().first())+"="
      let row=f("captions_en").split("\n").find(v=>v.starts-with(k))
      if row!=none{print-translation(text(row.slice(k.len())))}
    }}
  }
  if p.above{block(sticky:true,breakable:false,titles);p.body}else{p.body;titles}
  if p.note!=none{block(above:3pt,align(left,text(size:10.5pt,p.note)))}
  p.footnotes
 })
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:10.5pt)
 set table(stroke: (_,y)=>if y==0{(top:.75pt,bottom:.45pt)})
 let full-title(t,sz:22pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:11pt,spacing:11pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 let structured(en:false)={
  let tags=if en{("Objective","Methods","Results","Conclusions")}else{("目的","方法","结果","结论")}
  let ks=if en{("aim_en","method_en","result_en","close_en")}else{("aim","method","result","close")}
  let parts=ks.zip(tags).filter(((key,tag))=>present(f(key))).map(((key,tag))=>[【#tag】#f(key)])
  if parts.len()>0{parts.join([ ]); if present(slot(if en{"abstract-en"}else{"abstract"})){parbreak();slot(if en{"abstract-en"}else{"abstract"})}}else{slot(if en{"abstract-en"}else{"abstract"})}
 }
  let trace=((f("received"),"收稿日期："),(f("funding"),"基金项目："),(f("first_bio"),"作者简介："),(f("corr_bio"),"通信作者："))
  let filled=trace.filter(((v,k))=>present(v))
  let title-notes=if named and filled.len()>0{filled.map(((v,k))=>[#strong(k)#v]).join(linebreak())}
 let front={
 {
  set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  full-title(meta.title)
  if title-notes not in (none,[]){footnote(numbering:_=>[],title-notes);counter(footnote).update(0)}
  authors()
  field("摘 要：",structured())
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  if present(f("clc")){field("中图分类号：",f("clc"))}
  if present(f("document_mark")){field("文献标识码：",f("document_mark"))}
  if present(f("title_en")){full-title(f("title_en"),sz:12pt,face:latin-serif)}
  authors(en:true)
  field("Abstract: ",structured(en:true))
  if meta.keywords_en_list.len()>0{field("Key words: ",meta.keywords_en_list.join("; "))}

 }
 }
 front
 {
 slots.body
 if present(slot("appendix")){
   let app-label = [附录]
   let app = slot("appendix")
   let app-number(..args) = {
     let ns = args.pos()
     if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
   }
   let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
   set heading(numbering: app-number, supplement: app-label)
   counter(heading).update(0)
   counter(figure.where(kind: image)).update(0)
   counter(figure.where(kind: table)).update(0)
   counter(math.equation).update(0)
   show heading.where(level: 1): h => {
     counter(figure.where(kind: image)).update(0)
     counter(figure.where(kind: table)).update(0)
     counter(math.equation).update(0)
     h
   }
   show figure.where(kind: image): set figure(numbering: app-item-number)
   show figure.where(kind: table): set figure(numbering: app-item-number)
   show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
   let children = app.at("children", default: (app,))
   if not children.any(h => h.func() == heading and h.depth == 1) {
     heading(numbering: none, [#app-label A])
     counter(heading).update(1)
   }
   app
 }
 if named and present(slot("acknowledgements")){field("致谢: ",slot("acknowledgements"))}
 if slots.bibliography not in (none,[]) or slots.at("bib_manual",default:none) not in (none,[]){
  H[参考文献:]
  set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:6.5pt,spacing:6.5pt,first-line-indent:0pt,hanging-indent:1em)
  let translations=if present(f("translated_refs")){f("translated_refs").split("\n")}else{()}
  slots.at("bib_manual", default: none)
  for e in slots.bib_entries{
   block(width:100%,breakable:true,below:4pt,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    if e.label!=none{[#e.label#h(.45em)]}
    e.body
    if e.lang=="zh" and e.type in ("article-journal","thesis","paper-conference") and e.key!=""{
     let k=e.key+"="
     let entry=translations.find(row=>row.starts-with(k))
     if entry!=none{
      block(inset:(left:1.5em),above:3pt,below:3pt,text(lang:"en",font:latin-serif,
       "（"+entry.slice(k.len())+"）"))
     }
    }
   })
  }
 }
 }
}
