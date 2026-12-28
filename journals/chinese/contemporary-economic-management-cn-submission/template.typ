#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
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

  show:oni-academic-defaults
  set footnote.entry(separator:none,gap:0pt,clearance:0pt)
  show footnote.entry: _=>[]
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
    let n=if en{en-auth.at(i,default:"")}else{a.name}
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
  let base=(paper:"a4",margin:(x:31.75mm,y:28.6mm),footer:none,numbering:none)
  let heads=context {
    let no=here().page()
    if no==1 {
      let vol=g("volume")
      row(grid(columns:(1fr,2.6fr,1fr),align:(left,center,right),g("issue_date"),[当 代 经 济 管 理],g("issue_date_en")),size:9pt,step:17pt,w:"bold")
      row(grid(columns:(1fr,2.6fr,1fr),align:(left,center,right),if vol!=""{[第 #vol 卷]}else{[]},[CONTEMPORARY ECONOMIC MANAGEMENT],if vol!=""{[Vol. #vol]}else{[]}),size:9pt,step:17pt,w:"bold")
      v(4pt)
      line(length:100%,stroke:.45pt)
    }else{
      let short=if g("short_title")!=""{g("short_title")}else{meta.title}
      row(if aa.len()>0{[#aa.first().name：#short]}else{short},size:9pt,step:12pt)
    }
  }
  let front={
    if meta.title!=""{row(meta.title,size:18pt,step:26pt,font:zh-sans,w:"bold",centred:true,after:13pt)}
    if aa.len()>0{
      row(people(),size:14pt,step:22pt,font:zh,centred:true,after:7pt)
      if units.len()>0{row(affiliations(),size:10.5pt,step:16pt,centred:true,after:7pt)}
    }
    if has("abstract"){field([[摘 要] ],slots.abstract,size:9pt,step:13.5pt,font:zh-kai,head:zh)}
    if meta.keywords_list.len()>0{field([[关键词] ],meta.keywords_list.join("；"),size:9pt,step:13.5pt,font:zh-kai,head:zh)}
    let tags=(("classification",[[中图分类号] ]),("document_code",[[文献标识码] ])).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:9pt,step:13.5pt)}
    v(7pt)
  }
  let details={
    if not blind{
      if g("funding")!="" or has("biography") or g("first_author")!=""{line(length:28%,stroke:.5pt)}
      field([基金项目：],g("funding"),size:7.5pt,step:11pt,head:zh)
      let bio = if has("biography"){slots.biography}else{g("first_author")}
      field([作者简介：],bio,size:7.5pt,step:11pt,head:zh)
    }
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  set page(..base,header:heads,header-ascent:4mm)
  front
  if not blind{place(bottom,float:true,clearance:4pt,details)}
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len()==1{numbering("一、",a.last())}else if a.len()==2{numbering("（一）",a.last())}else if a.len()==3{numbering("1.",a.last())}else{numbering("（1）",a.last())}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:10.5pt,font:zh,weight:"bold")
  show heading.where(level:2):set text(size:10.5pt,font:zh,weight:"regular")
  show heading.where(level:3):set text(size:10.5pt,font:zh,weight:"regular")
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:7.5pt,font:zh-sans)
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
  let notes=counter("journal-endnote")
  {
    show footnote: it=>{
      notes.step()
      context{
        let no=notes.get().first()
        let prefix=numbering("①",no)
        [#super(link(label("journal-endnote-"+str(no)),prefix))#metadata((no:no,prefix:prefix,body:it.body)) <journal-endnote-source>]
      }
    }
    slots.body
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
  }
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:9pt,step:13pt)}
  context{
    let items=query(<journal-endnote-source>)
    if items.len()>0{
      row([[注 释]],size:10.5pt,step:15pt,font:zh-sans,w:"bold")
      for x in items{
        let p=x.value
        row([#p.prefix #p.body],size:7.5pt,step:11pt,font:zh-kai)
        [#metadata(none)#label("journal-endnote-"+str(p.no))]
      }
    }
  }
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([[参考文献]],size:10.5pt,step:15pt,font:zh-sans,w:"bold"))
    set text(size:7.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    slots.bibliography
  }
  if not blind{field([通信地址：],g("contact"),size:7.5pt,step:11pt)}
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:16pt,step:21pt,font:latin-sans,w:"bold",centred:true)}
    if pv("authors_en")!=""{row(people(en:true),size:10.5pt,step:14.5pt,font:ens,centred:true)}
    if pv("units_en")!="" or units.any(u=>english-unit(u)!=""){row(affiliations(en:true),size:7.5pt,step:11.5pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:13.5pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("; "),size:9pt,step:13.5pt,font:ens,head:ens)}
}
