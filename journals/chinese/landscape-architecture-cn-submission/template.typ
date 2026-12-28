#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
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
 let ok(x)=x!=none and x!="" and x!=[]
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let a=if meta.is_blind{()}else{meta.authors}
 let doc=if meta.is_blind{"main"}else{m("document_part")}
 let al(x)=x.affiliation_list.filter(u=>ok(u.name))
 let us=a.map(x=>al(x).map(u=>u.name)).flatten().dedup()
 let number(u)=us.position(x=>x==u)+1
 let en-unit(u)={
  let y=a.map(al).flatten().find(v=>v.name==u and ok(v.at("name_en",default:none)))
  if y!=none{y.name_en}
 }
 let correspondence=a.find(x=>x.name==m("corresponding"))
 let r(x,en:false)={
  let list=al(x).map(y=>y.name).dedup().filter(y=>not en or en-unit(y)!=none)
  let marker=if list.len()>0{list.map(y=>str(number(y))).join(if en{", "}else{"，"})}else{""}
  if marker!="" or (correspondence!=none and correspondence.name==x.name){
   super([#marker#if correspondence!=none and correspondence.name==x.name{text("*")}])
  }
 }
 let p(l,x)=if ok(x){[#l#x];parbreak()}
 let rows(x)=if ok(x){for line in x.split("\n").filter(x=>ok(x)){par(line)}}
 let face(x,z,font:zh-serif,bold:false)=text(font:font,size:z,top-edge:z,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},x)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
 if doc!="main" and not meta.is_blind and (a.len()>0 or ("submission_date","revision_contact","bio_zh","bio_en","funding").any(k=>ok(m(k)))){
  page(paper:"a4",margin:(x:90pt,top:56.7pt,bottom:63.8pt),header:none,footer:none,numbering:none,{
   p(strong[投稿日期：],m("submission_date"))
   p(strong[文章返修联系人：],m("revision_contact"))
   if a.len()>0{
    v(15pt);par(strong[作者姓名（中英文）：])
    p([],a.map(x=>[#x.name#r(x)]).join("　"))
    let ea=a.filter(x=>ok(x.at("name_en",default:none)))
    p([],ea.map(x=>[#x.name_en#r(x,en:true)]).join(", "))
    for u in us{par([#number(u) #u])}
    let active=ea.map(x=>al(x).map(u=>u.name)).flatten().dedup()
    for u in us.filter(y=>y in active and en-unit(y)!=none){par([#number(u) #en-unit(u)])}
   }
   if ok(m("bio_zh")) or ok(m("bio_en")) or correspondence!=none{
    v(15pt);par(strong[作者简介（中英文）：]);rows(m("bio_zh"))
    if correspondence!=none{p([通信作者邮箱：],correspondence.at("email",default:none))}
    rows(m("bio_en"))
    if correspondence!=none and ok(m("bio_en")){p([Corresponding author Email: ],correspondence.at("email",default:none))}
   }
   if ok(m("funding")){v(15pt);p(strong[基金项目：],m("funding"))}
   if ok(s("acknowledgements")){v(15pt);p(strong[致谢：],s("acknowledgements"))}
  })
 }
 if doc!="author-info"{
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,numbering:none)
  show footnote.entry:_=>[]
  set footnote.entry(separator:none)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
  show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:4pt,y:3pt),stroke:none)
  show table:x=>{
   let top=x.children.at(0,default:none)
   if top!=none and top.func()==table.header and not x.children.any(v=>v.func() in (table.hline,table.vline)){
    table(columns:x.columns,inset:x.inset,align:x.align,table.header(table.hline(stroke:.85pt),..top.children,table.hline(stroke:.5pt)),..x.children.slice(1),table.hline(stroke:.85pt))
   }else{x}
  }
  show table:set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
  let centered(x,font)=if ok(x){block(width:100%,below:10pt,sticky:true,align(center,face(x,18pt,font:font)))}
  centered(meta.title,zh-serif)
  centered(m("title_en"),latin-serif)
  let cc=("objective","methods","results","conclusion")
  let cn=("【目的】","【方法】","【结果】","【结论】")
  let eng=("[Objective] ","[Methods] ","[Results] ","[Conclusion] ")
  let z=cc.map(k=>m(k+"_zh"))
  let e=cc.map(k=>m(k+"_en"))
  let all-zh=z.all(ok)
  let all-en=e.all(ok)
  if all-zh{par([#strong[摘要：]#for (i,v) in z.enumerate(){[#cn.at(i)#v]}])}
  else{p(strong[摘要：],s("abstract"))}
  p(strong[关键词：],meta.keywords_list.join("；"))
  {
   set text(font:latin-serif,lang:"en")
   if all-en{
    par(strong[Abstract:])
    for (i,v) in e.enumerate(){par([#eng.at(i)#v])}
   }else{p(strong[Abstract: ],s("abstract-en"))}
   p(strong[Keywords: ],meta.keywords_en_list.join("; "))
  }
  let first=counter("la-first-head")
  let chapters=(counter("la-l1"),counter("la-l2"),counter("la-l3"),counter("la-l4"))
  show heading:item=>{
   let j=calc.min(item.level,4)-1
   first.step()
   context {
    let intro=j==0 and first.get().first()==1 and item.body in ([引言],[前言],[绪论],[导言])
    if not intro and j>0 and chapters.first().get().first()==0{
     block(width:100%,sticky:true,above:4pt,below:9pt,face(item.body,10.5pt,bold:true))
    }else if not intro{
     chapters.at(j).step()
     for c in chapters.slice(j+1){c.update(0)}
     context {
      let counts=chapters.slice(0,j+1).map(x=>str(x.get().first())).join(".")
      block(width:100%,sticky:true,above:if j==0{12pt}else{4pt},below:9pt,face([#counts#h(.8em)#item.body],if j==0{14pt}else{10.5pt},bold:true))
     }
    }
   }
  }
  let notes=counter("la-seq-note")
  let key(side,i)=label("la-"+side+"-"+str(i))
  v(7pt)
  {
   set par(first-line-indent:(amount:2em,all:true),justify:true)
   show footnote:x=>{
    notes.step()
    context {
     let i=notes.get().first()
     [#metadata((i,x.body)) <la-real-note>#metadata(none)#key("mark",i)#link(key("note",i),super(numbering("①",i)))]
    }
   }
   s("body")
   if ok(s("appendix")){par(strong[附录]);s("appendix")}
  }
  let section(t)=block(width:100%,sticky:true,above:12pt,below:9pt,strong(t))
  context {
   let found=query(<la-real-note>)
   if found.len()>0{
    section([注释(Notes)：])
    set par(first-line-indent:0pt,hanging-indent:1.3em)
    for f in found{
     let (i,b)=f.value
     par([#metadata(none)#key("note",i)#link(key("mark",i),numbering("①",i))#h(.45em)#b])
    }
   }
  }
  if (slots.bibliography not in (none,[])){
   section([参考文献(References)：])
   render-bib(slots.at("bib_manual", default: none), leading: 9pt, entry-spacing: 9pt, hanging-indent: 10.5pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:10.5pt,leading:9pt,entry-spacing:9pt)}
  }
  if ok(m("figure_sources")){section([图表来源：]);rows(m("figure_sources"))}
 }
}
