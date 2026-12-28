#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[])
 let sng=(latin-serif,zh-serif).flatten()
 let hei=(latin-serif.slice(0,2),zh-sans).flatten()
 let kai=(latin-serif.slice(0,2),zh-kai).flatten()
 let fang=(latin-serif.slice(0,2),zh-fangsong).flatten()
 let sz(pt,v,font:sng,bold:false)=text(font:font,size:pt,top-edge:pt,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},v)
 let field(k,v,sticky:false)=if ok(v){block(width:100%,sticky:sticky,above:0pt,below:5.1pt,[#k#h(1em)#v])}
 let centered(pt,face,v,after:5.1pt,bold:false)=block(width:100%,sticky:true,below:after,align(center,sz(pt,v,font:face,bold:bold)))
 let units=authors.map(a=>a.affiliation_list).flatten()
 let ids=units.map(a=>a.name).filter(ok).dedup()
 let uname(u,en:false)=if en{units.filter(a=>a.name==u).map(a=>a.at("name_en",default:none)).find(ok)}else{u}
 let profiles(en:false)={
  let k=if en{"name_en"}else{"name"}
  let people=authors.filter(a=>ok(a.at(k,default:none)))
  if people.len()>0{
   let own=people.map(a=>a.affiliation_list).flatten().map(u=>u.name).dedup()
   let use-number=ids.len()>1
   let names=people.map(a=>{
    let own-aff=a.affiliation_list.map(u=>u.name).filter(u=>u in ids and ok(uname(u,en:en))).dedup()
    [#a.at(k)#if use-number and own-aff.len()>0{super(own-aff.map(u=>str(ids.position(x=>x==u)+1)).join(","))}]
   }).join(if en{", "}else{"　"})
   centered(if en{10pt}else{16pt},if en{latin-serif}else{fang},names)
   let addresses=ids.enumerate().map(((i,u))=>{
    let a=uname(u,en:en)
    if u in own and ok(a){[#if use-number{str(i+1)+".";h(.2em)}#a]}
   }).filter(ok)
   if addresses.len()>0{
    centered(if en{8pt}else{7.5pt},if en{latin-serif}else{sng},
     if en{[(#emph(addresses.join("; ")))]}else{[（#addresses.join("；")）]})
   }
  }
 }
 let editorial-note(n)=[]
 let foot=if named{
  let fields=(( [作者简介：],m("author_note") ),( [基金项目：],m("funding") )).filter(((_,v))=>ok(v))
  if fields.len()>0{
   footnote(numbering:editorial-note,fields.map(((n,v))=>[#sz(7.5pt,n,font:hei)#v]).join(linebreak()))
  }
 }
 show:oni-academic-defaults
 set footnote(numbering: page-footnotes("①"))
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
 set text(font:sng,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:5.1pt,spacing:5.1pt)
 set footnote.entry(indent:7.5pt,separator:line(length:30mm,stroke:.45pt),clearance:8pt,gap:2pt)
 show footnote.entry:set text(font:sng,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show footnote.entry:e=>if e.note.numbering==editorial-note{block(width:100%,inset:(left:7.5pt),e.note.body)}else{e}
 set heading(numbering:(..a)=>a.pos().map(str).join("."))
 show heading:hg=>context{
  let number=if hg.numbering!=none{counter(heading).display(hg.numbering)}else{none}
  let pt=if hg.level==1{14pt}else{10.5pt}
  let plain=hg.body.fields().at("text",default:none)
  let title=if plain!=none and plain.match(regex("^\\p{Han}{2}$"))!=none{plain.clusters().join("　")}else{hg.body}
  set par(first-line-indent:0pt)
  block(width:100%,sticky:true,above:if hg.level==1{15.6pt}else{4pt},below:if hg.level==1{15.6pt}else{4pt},
   sz(pt,[#if number!=none{number;h(1em)}#title],font:if hg.level>=3{kai}else{hei}))
 }
 show quote.where(block:true):q=>block(inset:(left:21pt),[
  #set text(font:kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  #set par(first-line-indent:(amount:21pt,all:true))
  #par(first-line-indent:(amount:21pt,all:true),q.body)
  #if q.attribution!=none{align(right,[— #q.attribution])}
 ])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):it=>{
  set text(size:8.82pt)
  let t=if it.body.func()==table{it.body}else if it.body.func()==[].func(){it.body.children.find(x=>x.func()==table)}else{none}
  if t!=none and t.children.len()<=1+t.columns.len()*3{it}else{
    block(width:100%,breakable:true,{
      if it.caption!=none{block(sticky:true,above:0pt,below:it.gap,it.caption)}
      show block:set block(breakable:true)
      it.body
    })
  }
 }
 set figure.caption(separator:h(1em))
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.caption.where(kind:image):set text(font:sng,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show figure.caption.where(kind:table):set text(font:hei,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption.where(position:top):p=>block(sticky:true,p)
 set table(stroke:none,inset:(x:3.5pt,y:2.5pt))
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:1pt))
  }else{t}
 }
 show table:set text(font:sng,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
 {
  set par(first-line-indent:0pt,justify:false,leading:5.1pt,spacing:5.1pt)
  v(9pt)
  centered(22pt,hei,[#meta.title#foot],after:8pt)
  if ok(m("subtitle")){centered(16pt,hei,[—— #m("subtitle")],after:8pt)}
  profiles()
  block(width:100%,above:7pt,inset:(x:21pt),[
   #set text(font:kai,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
   #set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:5.1pt,spacing:5.1pt)
   #if ok(s("abstract")){par(first-line-indent:(amount:21pt,all:true),[#sz(10.5pt,[摘　要],font:hei)#h(1em)#s("abstract")])}
   #if meta.keywords_list.len()>0{par(first-line-indent:(amount:21pt,all:true),[#sz(10.5pt,[关键词],font:hei)#h(1em)#meta.keywords_list.join("　")])}
  ])
 }
 slots.body
 if named and ok(s("acknowledgements")){
  block(width:100%,above:15.6pt,par(first-line-indent:(amount:21pt,all:true),[#sz(10.5pt,[致　谢],font:hei)#h(1em)#sz(10.5pt,s("acknowledgements"),font:kai)]))
 }
 if ok(s("bibliography")){
  block(width:100%,sticky:true,above:15.6pt,below:15.6pt,align(center,sz(10.5pt,[参　考　文　献],font:hei)))
  {
   set text(font:sng,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:8.1pt,spacing:8.1pt)
   s("bibliography")
  }
 }
 {
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.6pt,spacing:5.6pt)
  if ok(m("title_en")){v(15.6pt);centered(12pt,latin-serif,m("title_en"),bold:true)}
  profiles(en:true)
  set par(first-line-indent:(amount:10pt,all:true))
  if ok(s("abstract-en")){par(first-line-indent:(amount:10pt,all:true),[#strong[Abstract]#h(1em)#s("abstract-en")])}
  if meta.keywords_en_list.len()>0{par(first-line-indent:(amount:10pt,all:true),[#strong[Keywords]#h(1em)#meta.keywords_en_list.join(", ")])}
 }
 let render-appendix(doc) = {
   counter(heading).update(0)
   set heading(supplement: [附录], numbering: (..args) => {
     let ns = args.pos()
     if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
     else { numbering("A.1", ..ns) }
   })
   let nodes = doc.fields().at("children", default: (doc,))
   let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
   let part(content, letter) = {
     for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
     counter(math.equation).update(0)
     let num(n) = letter + str(n)
     show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
     set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
     content
   }
   if cuts.len() == 0 {
     heading(numbering: none)[附录 A]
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
 if ok(s("appendix")){ render-appendix(s("appendix")) }
 if named and (ok(m("first_author_bio")) or ok(m("second_author_bio"))){
  pagebreak(weak:true)
  centered(14pt,hei,[作者简介],after:12pt)
  field(strong[第一作者],m("first_author_bio"))
  field(strong[第二作者],m("second_author_bio"))
 }
}
