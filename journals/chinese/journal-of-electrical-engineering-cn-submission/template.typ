#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affs=authors.map(a=>a.affiliation_list).flatten()
  let names=affs.map(a=>a.name).filter(filled).dedup()
  let byline(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in names).dedup().map(n=>str(names.position(v=>v==n)+1))
    [#if en and filled(a.at("name_en",default:"")) {a.name_en}else{a.name}#if names.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {h(1em)}else{h(1em)})
  let addr(en:false)=names.enumerate().map(((i,u))=>{
    let v=affs.find(a=>a.name==u and filled(a.at("name_en",default:"")))
    [#if names.len()>1 [#(i+1). ]#if en and v!=none {v.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:55.3pt,right:55.3pt,top:60.95pt,bottom:60.95pt),columns:2,header:context {
    set text(font:zh-serif,size:8pt)
    let p=counter(page).get().first()
    if p==1 {
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),gutter:5pt,
        [#if filled(field("volume")) [第 #field("volume") 卷]#if filled(field("issue")) [ 第 #field("issue") 期]#if filled(field("publication_date")) {linebreak();field("publication_date")}],
        [#text(font:zh-serif,size:11pt)[电 气 工 程 学 报]#linebreak()#text(font:latin-serif,size:8pt)[JOURNAL OF ELECTRICAL ENGINEERING]],
        [#if filled(field("volume")) [Vol. #field("volume")]#if filled(field("issue")) [ No. #field("issue")]])
      line(length:100%,stroke:.4pt)
    }else{
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),[ #p ],[电 气 工 程 学 报],[#if filled(field("volume")) [第 #field("volume") 卷]])
      line(length:100%,stroke:.4pt)
    }
  })
  set columns(gutter:21.2pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  let line-row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,c)
  })
  let front={
    if filled(field("doi")) {line-row([DOI：#field("doi")],size:9pt,below:8pt)}
    line-row(meta.title,size:22pt,font:zh-strong,pos:center,below:12pt,sticky:true)
    if authors.len()>0 {line-row(byline(),size:14pt,font:zh-fangsong,pos:center,sticky:true)}
    if names.len()>0 {line-row([（#addr()）],size:10.5pt,pos:center,below:9pt)}
    if filled(slot("abstract")) {line-row([#text(font:zh-strong)[摘要：]#slot("abstract")],size:9pt)}
    if meta.keywords_list.len()>0 {line-row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt)}
    if filled(field("classification")) {line-row([#text(font:zh-strong)[中图分类号：]#field("classification")],size:9pt)}
    if filled(field("title_en")) or filled(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
      if filled(field("title_en")) {line-row(field("title_en"),size:15pt,font:latin-serif,weight:"bold",pos:center,above:9pt,sticky:true)}
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line-row(byline(en:true),font:latin-serif,size:12pt,pos:center,sticky:true)}
      if names.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {line-row([( #addr(en:true) )],font:latin-serif,pos:center,below:8pt)}
      if filled(slot("abstract-en")) {line-row([*Abstract:* #slot("abstract-en")],size:9pt,font:latin-serif)}
      if meta.keywords_en_list.len()>0 {line-row([*Key words:* #meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif)}
    }
  }
  let notes=()
  if signed {
    for (k,tag) in (("funding","基金项目"),("received_date","收到初稿"),("revised_date","收到修改稿")) {
      if filled(field(k)) {notes.push([#tag：#field(k)])}
    }
  }
  let note-block={
    set text(font:zh-serif,size:7.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    notes.join("；")
  }
  context {
    let width=595.28pt - 110.6pt
    let tall=measure(front,width:width).height+measure(note-block,width:width).height>620pt
    if not filled(slot("body")) or tall {
      set page(columns:1)
      if notes.len()>0 {
        footnote(numbering:n=>[],note-block)
        counter(footnote).update(0)
      }
      front
    }else{
      place(top,scope:"parent",float:true,front)
      if notes.len()>0 {
        footnote(numbering:n=>[],note-block)
        counter(footnote).update(0)
      }
    }
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:4.5pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9pt)
  show figure.where(kind:table):set text(font:zh-strong)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  slot("body")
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
  if filled(slot("appendix")) { render-appendix(slot("appendix")) }
  if signed and filled(slot("acknowledgements")) {line-row([致谢：#slot("acknowledgements")],size:9pt)}
  let refs=slot("bibliography")
  if filled(refs) {
    line-row([参 考 文 献],size:10.5pt,font:zh-strong,pos:center,above:8pt,sticky:true)
    render-bib(refs,size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if signed {
    if filled(field("author_bio")) {line-row([*作者简介：*#field("author_bio")],size:9pt)}
    if filled(field("corresponding_bio")) {line-row([*通信作者：*#field("corresponding_bio")],size:9pt)}
    if filled(slot("author-note")) {
      set figure(numbering:none)
      slot("author-note")
    }
    let emails=authors.filter(a=>filled(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {line-row([E-mail：#emails.join("；")],size:9pt)}
  }
}
