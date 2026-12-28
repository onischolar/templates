#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name)).map(u=>(name:u.name,name_en:u.at("name_en",default:""))).dedup(key:u=>u.name)
  let indices(a)=a.affiliation_list.map(u=>u.name).filter(u=>u in units.map(x=>x.name)).dedup().map(u=>str(units.position(x=>x.name==u)+1))
  let name(a,english:false)={
    let display=if english and has(a.at("name_en",default:"")) {a.at("name_en",default:"")}else{a.name}
    let ix=indices(a)
    [#display#if units.len()>1 and ix.len()>0 {super(ix.join(","))}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  // Section III(10): numbered notes appear together after the article.
  let note-label(n)=label("dnwh-endnote-"+str(n))
  let mark(n)=[\[#n\]]
  let citation-labels=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in citation-labels {it.body}else{it}
  set footnote(numbering:mark)
  set footnote.entry(separator:[],gap:0pt,clearance:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),mark(n)))
  }
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(size:size,font:font,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,weight:"bold",where:center,below:12pt)
  if authors.len()>0 {row(authors.map(a=>name(a)).join("　"),size:12pt,where:center)}
  if units.len()>0 {
    for (i,u) in units.enumerate() {
      row([（#if units.len()>1 {[(#(i+1)) ]}#u.name）],where:center)
    }
    v(6pt)
  }
  if named {
    let details=block(width:100%,{
      line(length:35%,stroke:0.5pt)
      if has(field("received_date")) {row([#strong[收稿日期：]#field("received_date")],size:9pt)}
      if has(field("author_bio")) {row([#strong[作者简介：]#field("author_bio")],size:9pt)}
      if has(field("funding")) {row([#strong[基金项目：]#field("funding")],size:9pt)}
      if has(field("correspondence")) {row([#strong[联系方式：]#field("correspondence")],size:9pt)}
    })
    if ("received_date","author_bio","funding","correspondence").any(k=>has(field(k))) {
      context {
        if measure(details,width:160mm).height < 180pt {place(bottom,float:true,clearance:6pt,details)}else{details}
      }
    }
  }
  if has(slot("abstract")) {row([#strong[内容提要：]#slot("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("　")])}
  if has(field("classification")) or has(field("document_code")) {
    row([
      #if has(field("classification")) {[#strong[中图分类号：]#field("classification")]}
      #if has(field("document_code")) {h(1em); [#strong[文献标识码：]#field("document_code")]}
    ],below:8pt)
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1、",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:2em,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"一")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"一")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  slot("body")
  if named and has(slot("acknowledgements")) {row([#strong[附记：]#slot("acknowledgements")],above:6pt)}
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
  if has(slot("appendix")) { render-appendix(slot("appendix")) }
  context {
    let notes=query(footnote)
    let manual=slots.at("bib_manual",default:none)
    if notes.len()>0 or manual!=none {
      v(6pt)
      line(length:35%,stroke:0.5pt)
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:9pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:4pt,spacing:4pt)
          [#mark(n)#note-label(n) #f.body]
        })
      }
      if manual!=none {
        set text(size:9pt)
        set par(first-line-indent:0pt,hanging-indent:2em,leading:4pt,spacing:4pt)
        manual
      }
    }
  }
  if has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a=>oni-a.at("name_en",default:"") not in (none,"")) {
    v(9pt)
    set text(font:latin-serif,lang:"en")
    if has(field("title_en")) {row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,sticky:true)}
    if authors.len()>0 and authors.any(a=>has(a.at("name_en",default:""))) {
      row(authors.filter(a=>has(a.at("name_en",default:""))).map(a=>name(a,english:true)).join("  "),font:latin-serif,where:center,sticky:true)
    }
    if units.any(u=>has(u.name_en)) {
      for (i,u) in units.enumerate() {
        if has(u.name_en) {row([#if units.len()>1 {[(#(i+1)) ]}#u.name_en],font:latin-serif,where:center,sticky:true)}
      }
    }
    if has(slot("abstract-en")) {row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
