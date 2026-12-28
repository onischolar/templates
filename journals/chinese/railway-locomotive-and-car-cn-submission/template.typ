#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{g(k)}
  let aa=if blind{()}else{meta.authors}
  let zh=(..latin-serif,..zh-serif)
  let fangsong=zh-fangsong
  let ens=latin-serif
  let unit-rows=pv("author_units").split("\n")
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    if v!=""{v.split("｜").filter(s=>s!="")}else{a.affiliation_list.map(u=>u.name).filter(x=>x!="").dedup()}
  })
  let units=rows.flatten().dedup()
  let orgs=aa.map(a=>a.affiliation_list).flatten()
  let english-unit(u)={let a=orgs.find(x=>x.name==u and x.at("name_en",default:"")!="");if a==none{""}else{a.name_en}}
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{en-auth.at(i,default:"")}else if a.name.match(regex("^[\\p{Han}]{2}$"))!=none{a.name.clusters().join(" ")}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let supplied=en-units.at(i,default:"")
      let v=if en{if supplied!=""{supplied}else{english-unit(u)}}else{u}
      if v==""{[]}else if units.len()>1{[#(i + 1). #v]}else{[#v]}
    }).filter(x=>x!=[])
    if data.len()>0{[(#data.join(if en{[; ]}else{[；]}))]}else{[]}
  }
  let has(k)=k in slots and slots.at(k)!=[]
  let row(c,size:12pt,step:18pt,font:zh,w:"regular",centred:false,justify:false,after:0pt)=block(width:100%,below:after,{
    set text(font:font,size:size,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:step - size,spacing:step - size,justify:justify)
    if centred{align(center,c)}else{c}
  })
  let field(n,value,size:12pt,step:18pt,font:zh,head:zh-sans)=if value not in ("",[],none){
    row([#text(n,font:head,weight:"bold")#value],size:size,step:step,font:font)
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  let base=(paper:"a4",margin:(left:20mm,right:20mm,top:25.4mm,bottom:25.4mm),numbering:none,
    header:{place(top+left,dy:42.55pt,image("journal-wordmark.jpg",width:83pt));move(dy:.502pt,line(length:100%,stroke:.75pt))},header-ascent:1.8mm,
    footer:context align(center,text([#counter(page).display("1") / #(counter(page).final().first())],font:latin-serif,size:9pt)),footer-descent:8mm)
  let front={
    field([投稿栏目：],g("editor_column"),size:12pt,step:22pt,head:zh)
    if meta.title!=""{row(meta.title,size:16pt,step:21pt,font:zh,w:"regular",centred:true,after:12pt)}
    if aa.len()>0{
      row(people(),size:10.5pt,step:21pt,font:zh,centred:true)
      if units.len()>0{row(affiliations(),size:10.5pt,step:21pt,centred:true)}
    }
    if has("abstract"){field([摘 要　],slots.abstract,size:10.5pt,step:23.4pt,head:zh)}
    if meta.keywords_list.len()>0{field([关键词　],meta.keywords_list.join("；"),size:10.5pt,step:21pt,head:zh)}
    let tags=(("classification",[中图分类号：]),("document_code",[文献标志码：]),("doi",[doi: ])).filter(((k,t))=>g(k)!="" and (not blind or k!="doi"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:9pt,step:13.5pt)}
    if not blind{
      field([基金项目：],g("funding"),size:10.5pt,step:20pt,head:zh)
      let bio=if has("biography"){slots.biography}else{g("first_author")}
      field([第一作者：],bio,size:10.5pt,step:20pt,head:zh)
      field([修回日期：],g("revised_date"),size:10.5pt,step:20pt,head:zh)
      field([通信作者：],g("correspondence"),size:10.5pt,step:20pt,head:zh)
    }
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:16pt,step:21pt,font:latin-sans,w:"bold",centred:true)}
    if pv("authors_en")!=""{row(emph(people(en:true)),size:10.5pt,step:20.5pt,font:ens,centred:true)}
    if pv("units_en")!="" or units.any(u=>english-unit(u)!=""){row(affiliations(en:true),size:10.5pt,step:20pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:10.5pt,step:23.4pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:10.5pt,step:23.4pt,font:ens,head:ens)}
    v(7pt)
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  set page(..base)
  front
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()<=3{a.map(str).join(".")}else{[（#a.last()）]}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,font:zh-sans,weight:"bold")
  show heading.where(level:2):set text(size:12pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:zh-kai)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:10.5pt,font:zh)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):f=>{
   let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
   if f.placement!=none or (t!=none and t.children.len()<=1+t.columns.len()*3){f}else{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       show block:set block(breakable:true)
       f.body
     })
   }
 }
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show table:t=>{
    set text(size:7.5pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.at("columns"),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  show link:it=>if repr(it.dest).contains("oni-ref-") and not (it.body.func()==super or (it.body.has("children") and it.body.children.any(a=>a.func()==super))){super(it)}else{it}
  let pieces=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let first=true
  for c in pieces{
    if first and c.func()==heading and c.depth==1{
      first=false
      if c.body in ([引言],[前言],[绪论],[Introduction]){keep-label(c,heading(c.body,numbering:none))}else{c}
    }else{c}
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
      show math.equation.where(block:true): set math.equation(numbering: n => "（" + num(n) + "）", supplement: [式])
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
  if has("appendix"){ render-appendix(slots.appendix) }
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:9pt,step:13pt)}
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献],size:10.5pt,step:15pt,font:zh-sans,w:"bold"))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    render-bib(slots.bibliography,size:10.5pt,leading:10pt,entry-spacing:10pt)
  }
}
