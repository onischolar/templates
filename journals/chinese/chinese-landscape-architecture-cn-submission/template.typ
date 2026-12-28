
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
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

 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let w=8.5pt
 let g=12.55pt
 let mini=8pt
 let black(x)=text(font:zh-sans,weight:"bold",x)
 let linebox(x,size:w,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:g,spacing:g,justify:false)
  align(center,text(font:font,weight:weight,size:size,top-edge:size,bottom-edge:0pt,x))
 })
 let raw=a.map(x=>x.affiliation_list).flatten()
 let units=raw.map(u=>u.name).filter(p).dedup()
 let an(x)=x.affiliation_list.map(u=>u.name).filter(p).dedup()
 let n(u)=str(units.position(v=>v==u)+1)
 let en(u)={
  let v=raw.find(z=>z.name==u and p(z.at("name_en",default:none)))
  if v!=none{v.name_en}
 }
 let author-unit(english:false)={
  let aa=if english{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let attached=aa.map(an).flatten().dedup()
  let view=units.filter(u=>u in attached and (not english or p(en(u))))
  if aa.len()>0{
   linebox(aa.map(x=>[#if english{x.name_en}else{x.name}#let us=an(x).filter(u=>u in view)
    #if (units.len()>1 and us.len()>0) or x.name==f("corresponding"){super((if units.len()>1{us.map(n).join(",")}else{""})+if x.name==f("corresponding"){"*"}else{""})}]).join(if english{", "}else{"，"}),size:9pt,font:if english{latin-serif}else{zh-sans},below:7pt)
  }
  if view.len()>0{
   let z=view.map(u=>[#if units.len()>1{n(u)+". "}#if english{en(u)}else{u}]).join(if english{"; "}else{"；"})
   linebox(if english{[(#z)]}else{[（#z）]},size:if english{mini}else{w},font:if english{latin-serif}else{zh-sans})
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(left:56.7pt,right:42.55pt,top:99.25pt,bottom:56.7pt),numbering:none,header:none,footer:context {align(right,text(font:latin-serif,size:9pt,weight:"bold",[#counter(page).display("1")#h(2pt)/#h(2pt)#counter(page).final().first()]))},columns:2)
 set columns(gutter:35.4pt)
 set text(font:zh-sans,size:w,top-edge:w,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:g,spacing:g,justify:true)
 set footnote.entry(separator:[],clearance:0pt,gap:0pt,indent:0pt)
 show footnote.entry:_=>[]
 set heading(numbering:"1.1.1")
 show heading:x=>context{
  let z=if x.level==1{9pt}else{8.5pt}
  block(sticky:true,above:2pt,below:2pt,{
   set par(first-line-indent:0pt,leading:12.55pt,spacing:12.55pt)
   text(font:zh-sans,weight:if x.level==1{"bold"}else{"regular"},size:z,top-edge:z,bottom-edge:0pt,[
    #if x.numbering != none { numbering(x.numbering, ..counter(heading).at(x.location())) }#h(1em)#x.body
   ])
  })
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:x=>{
  let z=if x.kind==table{7pt}else{6.5pt}
  block(width:100%,sticky:x.kind==table,above:4pt,below:4pt,{
   set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
   text(font:zh-sans,size:z,weight:"regular",x)
  })
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:7pt,top-edge:7pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show table:t=>{
  let th=t.children.at(0,default:none)
  if th!=none and th.func()==table.header and not t.children.any(z=>z.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.68pt),..th.children,table.hline(stroke:.38pt)),..t.children.slice(1),table.hline(stroke:.68pt))
  }else{t}
 }
 set math.equation(numbering:"(1)")
 let lead(x,z,font,above:0pt,below:0pt)=block(width:100%,above:above,below:below,sticky:true,{
  set par(first-line-indent:0pt,leading:if z==16pt{13.4pt}else{1.65pt},spacing:if z==16pt{13.4pt}else{1.65pt})
  text(font:font,size:z,top-edge:z,bottom-edge:0pt,x)
 })
 let abstract(x,label,lang:zh-serif,leading:6.75pt)=if p(x){
  set text(font:lang,size:mini,top-edge:mini,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:true)
  [#strong(label)#x]
 }
 place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,{
  v(36.75pt)
  lead(meta.title,16pt,zh-sans,below:24pt)
  if p(f("subtitle")){lead(f("subtitle"),12pt,zh-sans,below:10pt)}
  author-unit()
  abstract(s("abstract"),[摘　要：])
  if meta.keywords_list.len()>0{abstract(meta.keywords_list.join("；"),[关 键 词：])}
  if p(f("clc")){abstract(f("clc"),[中图分类号：])}
  if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
   if p(f("title_en")){lead(f("title_en"),11pt,latin-serif,above:14pt,below:8pt)}
   author-unit(english:true)
   abstract(s("abstract-en"),[Abstract: ],lang:latin-serif,leading:1.2pt)
   if meta.keywords_en_list.len()>0{abstract(meta.keywords_en_list.join("; "),[Key words: ],lang:latin-serif,leading:1.2pt)}
  }
  if not meta.is_blind and p(f("funding")){abstract(f("funding"),[基金项目：])}
  v(12pt)
 }))
 let note-n=counter("cla-endnotes")
 let tmap=(:)
 if p(f("translated_refs")){
  for ln in f("translated_refs").split("\n"){
   let parts=ln.split("=")
   if parts.len()>1 and p(parts.first()){tmap.insert(parts.first(),parts.slice(1).join("="))}
  }
 }
 {
  {
   show footnote:v=>{
    note-n.step()
    context [#metadata((note-n.get().first(),v.body)) <cla-endnotes>#super(numbering("①",note-n.get().first()))]
   }
   show figure.where(kind:table): f=>{
    if f.scope=="parent" and f.placement!=none{
     show footnote:v=>{
      note-n.step()
      context super(numbering("①",note-n.get().first()))
     }
     f
    }else{f}
   }
   s("body")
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
   if p(s("appendix")){
     render-appendix(s("appendix"),heading-style:v=>block(sticky:true,above:8pt,black(v)))
   }
  }
  if not meta.is_blind and p(s("acknowledgements")){block(sticky:true,above:8pt,black[致谢]);s("acknowledgements")}
  if not meta.is_blind and p(f("image_credit")){abstract(f("image_credit"),[注：])}
  context {
   let notes=query(<cla-endnotes>)
   if notes.len()>0{
    block(sticky:true,above:8pt,black[注释：])
    set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    for nt in notes{
     let (i,t)=nt.value
     par([#numbering("①",i)#h(.5em)#t])
    }
   }
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
   block(sticky:true,above:8pt,below:4pt,black[参考文献：])
   set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:4.75pt,spacing:4.75pt,justify:false)
   {slots.at("bib_manual", default: none)}
   for e in slots.bib_entries{
    block(width:100%,breakable:true,below:5pt,{
     if e.target!=none{[#metadata(none)#label(e.target)]}
     par((if e.label!=none{[#e.label#h(.4em)]}else{[]})+e.body)
     let z=if e.lang=="zh"{tmap.at(e.key,default:none)}
     if p(z){par(text(font:latin-serif,lang:"en",z))}
    })
   }
  }
 }
}
