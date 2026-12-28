#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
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
  let all-units=aa.map(a=>a.affiliation_list).flatten()
  let rows=aa.enumerate().map(((i,a))=>{
    let v=unit-rows.at(i,default:"")
    let actual=a.affiliation_list.map(u=>u.name).filter(n=>n!="").dedup()
    if actual.len()>0{actual}else if v!=""{v.split("｜").filter(s=>s!="")}else{()}
  })
  let units=rows.flatten().dedup()
  let en-auth=pv("authors_en").split("\n")
  let en-units=pv("units_en").split("\n")
  let people(en:false)=aa.enumerate().map(((i,a))=>{
    let n=if en{if a.at("name_en",default:"")!=""{a.name_en}else{en-auth.at(i,default:"")}}else{a.name}
    let ids=rows.at(i).map(r=>str(units.position(x=>x==r)+1)).join(",")
    if n!=""{[ #n#if ids!="" and units.len()>1{super(ids)} ]}else{[]}
  }).filter(x=>x!=[]).join(if en{[, ]}else{[，]})
  let affiliations(en:false)={
    let data=units.enumerate().map(((i,u))=>{
      let eu=all-units.find(x=>x.name==u and x.at("name_en",default:"")!="")
      let v=if en{if eu!=none{eu.name_en}else{en-units.at(i,default:"")}}else{u}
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
  let base=(paper:"a4",margin:20mm,header:none,footer:none,numbering:none)
  let front={
    if meta.title!=""{row(meta.title,size:16pt,step:21pt,font:zh-sans,centred:true,after:6pt)}
    if g("subtitle")!=""{row(g("subtitle"),size:16pt,step:22pt,font:zh-kai,centred:true)}
    if aa.len()>0{
      row(people(),size:12pt,step:21pt,font:zh-kai,centred:true)
      if units.len()>0{row(affiliations(),size:9pt,step:18.5pt,centred:true)}
    }
    if has("abstract"){field([摘要：],slots.abstract,size:9pt,step:16pt,font:zh-kai,head:zh)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),size:9pt,step:16pt,font:zh-kai,head:zh)}
    let tags=(("classification",[中图分类号：]),("manuscript_no",[文章编号：])).filter(((k,t))=>g(k)!="" and (not blind or k!="manuscript_no"))
    if tags.len()>0{row(tags.map(((k,t))=>[#t#g(k)]).join(h(.6em)),size:9pt,step:13.5pt)}
    if g("title_en")!=""{v(6pt);row(g("title_en"),size:16pt,step:21pt,font:ens,w:"regular",centred:true)}
    if people(en:true)!=[]{row(people(en:true),size:12pt,step:17pt,font:ens,centred:true)}
    if affiliations(en:true)!=[]{row(affiliations(en:true),size:9pt,step:18pt,font:ens,centred:true)}
    if has("abstract-en"){field([Abstract: ],slots.at("abstract-en"),size:9pt,step:13.5pt,font:ens,head:ens)}
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),size:9pt,step:13.5pt,font:ens,head:ens)}
    v(7pt)
  }
  set text(font:zh,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.5pt,spacing:11.5pt,justify:true)
  set columns(gutter:21pt)
  set page(..base,columns:2)
  context{
    if measure(front,width:170mm).height < 210mm{
      place(top,scope:"parent",float:true,clearance:6pt,front)
    }else{
      set page(..base,columns:1)
      front
      set page(..base,columns:2)
    }
  }
  set heading(numbering:(..xs)=>{
    let a=xs.pos()
    if a.len() <= 3{a.map(str).join(".")}else if a.len()==4{[（#a.last()）]}else{numbering("①",a.last())}
  })
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:9pt,below:9pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,font:zh-sans,weight:"regular")
  show heading.where(level:2):set text(size:10.5pt,font:zh-sans)
  show heading.where(level:3):set text(size:10.5pt,font:zh-kai)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(size:9pt,font:zh-sans)
  show figure.caption:set block(above:7pt,below:13pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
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
  let parts=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let first=true
  for c in parts{
    if first and c.func()==heading and c.depth==1{
      first=false
      if c.body in ([引言],[绪论],[Introduction]){
        preserve-heading(c,heading([0 #c.body],numbering:none))
        counter(heading).update(0)
      }else{c}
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
  if not blind and has("acknowledgements"){field([致谢：],slots.acknowledgements,size:9pt,step:14pt,font:zh-kai)}
  if not blind and g("correspondence")!=""{
    row([注：本文通讯作者为 #g("correspondence")。],size:9pt,step:14pt,font:zh-kai)
  }
  if slots.bibliography not in (none,[]){
    block(above:5pt,below:4pt,sticky:true,row([参考文献],size:10.5pt,step:15pt,font:zh-sans,w:"bold",centred:true))
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    render-bib(slots.bibliography,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if not blind{
    let bio=if has("biography"){slots.biography}else{g("first_author")}
    field([作者简介：],bio,size:7.5pt,step:12pt,font:zh-kai)
  }
  if pv("copyright_pdf")!=""{oni-embed-pdf-pages(pv("copyright_pdf"))}
}
