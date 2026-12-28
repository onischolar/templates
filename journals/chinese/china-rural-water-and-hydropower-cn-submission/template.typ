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
   align(center,block(above:5pt,below:6pt,rows.map(x=>{
    let n=x.affiliation_list.map(u=>u.name).dedup().filter(u=>u in listed and (not en or tr(u)!=none)).map(u=>str(listed.position(c=>c==u)+1))
    [#x.at(field)#if listed.len()>1 and n.len()>0{super(n.join(","))}]
   }).join(if en{", "}else{"，"})))
   let aff=listed.enumerate().map(((j,u))=>{
    let v=if en{tr(u)}else{u}
    if present(v) and u in active{[#if listed.len()>1{[#(j+1).]}#v]}
   }).filter(v=>v!=none)
   if aff.len()>0{align(center,block(above:2pt,below:7pt,[ (#aff.join("; ")) ]))}
  }
 }
 let field(label,v)=if present(v){block(above:4pt,below:3pt,[#strong(label)#v])}
 let H(x)=block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:11pt,weight:"bold",x))
 set columns(gutter:6mm)
 set page(columns:2,paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:4pt,spacing:4pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
 set heading(numbering:(..parts)=>{
  let p=parts.pos()
  ((p.first()-1,)+p.slice(1)).map(str).join(".")
 })
 show heading:it=>block(sticky:true,above:8pt,below:5pt,
  text(font:zh-sans,size:if it.level==1{12pt}else{10.5pt},weight:"bold",it))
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
 let structured(en:false)={
  let tags=if en{("Objective","Methods","Results","Conclusions")}else{("目的","方法","结果","结论")}
  let ks=if en{("aim_en","method_en","result_en","close_en")}else{("aim","method","result","close")}
  let parts=ks.zip(tags).filter(((key,tag))=>present(f(key))).map(((key,tag))=>[【#tag】#f(key)])
  if parts.len()>0{parts.join([ ])}else{slot(if en{"abstract-en"}else{"abstract"})}
 }
  let trace=((f("received"),"收稿日期："),(f("funding"),"基金项目："),(f("first_bio"),"作者简介："),(f("corr_bio"),"通信作者："))
  let filled=trace.filter(((v,k))=>present(v))
  let title-notes=if named and filled.len()>0{filled.map(((v,k))=>[#strong(k)#v]).join(linebreak())}
 let front={
 {
  set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  full-title(meta.title)
  authors()
  field("摘 要：",structured())
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  if present(f("title_en")){full-title(f("title_en"),sz:13pt,face:latin-serif)}
  authors(en:true)
  field("Abstract: ",structured(en:true))
  if meta.keywords_en_list.len()>0{field("Key words: ",meta.keywords_en_list.join("; "))}

 }
 }
 let notes-panel=if title-notes not in (none,[]){block(width:100%,{line(length:25%,stroke:.45pt);set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt);set par(leading:4pt,spacing:4pt,first-line-indent:0pt);title-notes})}else{[]}
 context{
  if measure(front,width:451.3pt).height+measure(notes-panel,width:451.3pt).height+16pt>697.9pt{
   set page(columns:1)
   front
   notes-panel
   set page(columns:2)
  }else{
   place(top,scope:"parent",float:true,clearance:7pt,front)
   if notes-panel!=[]{place(bottom,scope:"parent",float:true,clearance:8pt,notes-panel)}
  }
 }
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
 if slots.bibliography not in (none,[]){
  H[参考文献:]
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,hanging-indent:1em)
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
