#import "/__oni__/prelude.typ": *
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
  let key=if en{"name_en"}else{"name"}
  let rows=a.filter(x=>present(x.at(key,default:none)))
  let face=if en{latin-serif}else{zh-kai}
  let parts=listed.map(u=>{
   let t=if en{tr(u)}else{u}
   let people=rows.filter(x=>x.affiliation_list.any(v=>v.name==u))
   if present(t) and people.len()>0{
    let names=people.map(x=>x.at(key)).join(if en{", "}else{"、"})
    let org=text(font:face,size:if en{10.5pt}else{12pt},t)
    let persons=text(font:face,size:if en{12pt}else{14pt},names)
    if en{[#persons #h(1em)#org]}else{[#org #h(1em)#persons]}
   }
  }).filter(v=>v!=none)
  let alone=rows.filter(x=>not x.affiliation_list.any(v=>v.name in listed and (not en or present(tr(v.name))))).map(x=>x.at(key))
  if alone.len()>0 {parts.push(text(font:face,size:if en{12pt}else{14pt},alone.join(if en{", "}else{"、"})))}
  if parts.len()>0 {
   context {
    let joined=parts.join([#h(1em)])
    let byline=if en or measure(joined).width>136mm{parts.join(linebreak())}else{joined}
    align(center,block(width:100%,above:5pt,below:5pt,byline))
   }
  }
 }
 let field(label,v,en:false)=if present(v){
  let contents=text(font:if en{latin-serif}else{zh-kai},size:9pt,v)
  par([#text(font:if en{latin-serif}else{zh-sans},size:9pt,weight:"bold",label)#contents])
 }
 let H(x)=block(width:100%,sticky:true,above:15pt,below:4.5pt,text(font:zh-sans,size:9pt,weight:"bold",x))
 set page(width:196mm,height:240mm,margin:30mm,header:none,footer:none,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:4.5pt,spacing:4.5pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:(latin-serif,zh-serif).flatten(),size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
 set heading(numbering:(..p)=>{
  let n=p.pos()
  if n.len()==1{numbering("1.",n.first())}
  else if n.len()>=4{numbering("(1)",n.last())}
  else{n.map(str).join(".")}
 })
 show heading:it=>context{
  let mark=if it.numbering==none{none}else{counter(heading).display(it.numbering)}
  let t=if mark==none{it.body}else{[#mark #it.body]}
  if it.level>=4{t}
  else{
   let face=if it.level<=2{zh-sans}else{zh-fangsong}
   block(width:100%,sticky:true,above:if it.level==1{19.5pt}else{4.5pt},below:4.5pt,text(font:face,size:10.5pt,weight:if it.level==1{"bold"}else{"regular"},t))
  }
 }
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.5em)])
 show figure.caption:set align(center)
 show figure.caption.where(position:top):it=>block(sticky:true,it)
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure:set block(above:15pt,below:15pt)
 show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let full-title(t,sz:16pt,face:zh-kai)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 let note=if named and (present(f("funding")) or present(slot("acknowledgements"))){
  [
   #if present(f("funding")){f("funding")}
   #if present(slot("acknowledgements")){linebreak();slot("acknowledgements")}
  ]
 }
 let star=if note!=none{footnote(numbering:n=>[﹡],note)}
 if present(f("subtitle")){
  full-title(meta.title)
  full-title([——#f("subtitle")#star])
 }else{full-title([#meta.title#star])}
 if note!=none{counter(footnote).update(0)}
 if named{authors();v(15pt)}
 {
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt)
  field("提要：",slot("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  if present(f("clc")) or present(f("doc_code")) or present(f("article_code")){
   block(width:100%,[#if present(f("clc")){[\[中图分类号\] #f("clc") #h(.6em)]}#if present(f("doc_code")){[\[文献标识码\] #f("doc_code") #h(.6em)]}#if present(f("article_code")){[\[文章编号\] #f("article_code")]}])
  }
  if present(f("title_en")){
   let s=if present(f("subtitle_en")){f("title_en")+": "+f("subtitle_en")}else{f("title_en")}
   full-title(s,sz:14pt,face:latin-serif)
  }
  if named{authors(en:true)}
  field("Abstract: ",slot("abstract-en"),en:true)
  if meta.keywords_en_list.len()>0{field("Key words: ",meta.keywords_en_list.join("; "),en:true)}
 }
 let nodes=slots.body.fields().at("children",default:())
 if nodes.len()==0{slots.body}else{
  let pending=false
  for (i,x) in nodes.enumerate(){
   if pending and x.func()==parbreak{
    let next=nodes.slice(i+1).find(y=>repr(y.func()) not in ("metadata","context","space"))
    if next!=none and repr(next.func()) in ("text","strong","emph","ref","link","styled","sequence"){h(.35em)}else{x}
    pending=false
   }else{
    x
    if repr(x.func()) not in ("metadata","context","space"){pending=x.func()==heading and x.fields().at("depth",default:1)>=4}
   }
  }
 }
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
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  H[参考文献]
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,hanging-indent:2em)
  slots.bibliography
 }
 if named{
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  field("通讯作者：",f("corresponding"))
  field("Corresponding author: ",f("corresponding_en"),en:true)
  if present(f("submitted")){v(15pt);field("收稿日期：",f("submitted"))}
 }
}
