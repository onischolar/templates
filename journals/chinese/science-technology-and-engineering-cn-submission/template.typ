#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliation = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let offices = affiliation.map(u => u.name).filter(has).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  // Official 2026 manuscript: A4, 20mm all margins, 10.5pt Song, single-spaced and two columns.
  let page-options = (paper:"a4", margin:20mm, numbering:"1", number-align:bottom+center)
  set page(..page-options, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent:(amount:2em,all:true), leading:2.1pt, spacing:2.1pt, justify:true)
  let caption-row(content, font:zh-serif, size:9pt, weight:"regular", al:left, gap:5pt, sticky:false) = block(width:100%, below:gap, sticky:sticky, {
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.2,spacing:size*.2,justify:al==left)
    align(al,content)
  })
  let person(a,en:false) = {
    let tr = a.at("name_en",default:"")
    if en and has(tr) { tr } else { a.name }
    let ids = a.at("affiliation_list", default:()).map(u=>u.name).filter(n=>n in offices).dedup()
    if offices.len()>1 and ids.len()>0 {
      super(ids.map(n=>str(offices.position(x=>x==n)+1)).join(","))
    }
    if a.at("corresponding", default:false) { super("*") }
  }
  let office-text(en:false) = {
    let out = ()
    for (i,n) in offices.enumerate() {
      let orig = affiliation.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let s = if en { if orig!=none { orig.name_en } } else { n }
      if has(s) { out.push(if offices.len()>1 { [#(i+1). #s] } else { s }) }
    }
    out.join(if en{"; "}else{"；"})
  }
  let first-page() = {
    caption-row(meta.title,font:zh-strong,size:22pt,weight:"bold",al:center,gap:12pt,sticky:true)
    if authors.len()>0 {
      caption-row(authors.map(a=>person(a)).join("，"),font:zh-kai,size:12pt,al:center,gap:7pt,sticky:true)
      if offices.len()>0 { caption-row([（#office-text()）],size:7.5pt,al:center,gap:10pt) }
    }
    if has(part("abstract")) {
      caption-row([#text(font:zh-strong,weight:"bold")[摘　要　]#part("abstract")],font:zh-kai)
    }
    if meta.keywords_list.len()>0 {
      caption-row([#text(font:zh-strong,weight:"bold")[关键词　]#meta.keywords_list.join("；")],font:zh-kai)
    }
    let codes = ()
    for (k,l) in (("clc","中图分类号　"),("document_code","文献标识码　"),("doi","DOI：")) {
      if has(field(k)) { codes.push([#text(font:zh-strong,weight:"bold",l)#field(k)]) }
    }
    if codes.len()>0 { caption-row(codes.join(h(2em)),gap:10pt) }
    if has(field("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0 {
      if has(field("title_en")) { caption-row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",al:center,gap:8pt,sticky:true) }
      if authors.len()>0 {
        caption-row(authors.map(a=>person(a,en:true)).join(", "),font:latin-serif,size:10.5pt,al:center)
        let en=office-text(en:true)
        if has(en) { caption-row([(#en)],font:latin-serif,size:7.5pt,al:center,gap:8pt) }
      }
      if has(part("abstract-en")) { caption-row([#strong[［Abstract］ ]#part("abstract-en")],font:latin-serif,size:10.5pt) }
      if meta.keywords_en_list.len()>0 { caption-row([#strong[［Keywords］ ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,gap:10pt) }
    }
  }
  let info = ()
  if not meta.is_blind {
    for (key,label) in (("received_date","收稿日期："),("revised_date","修订日期："),("funding","基金项目："),("author_bio","第一作者："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if has(field(key)) { info.push([#strong(label)#field(key)]) }
    }
  }
  let info-block()=block(width:100%,{
    set text(font:zh-serif,size:7.5pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    line(length:60%,stroke:.5pt)
    for item in info { item; parbreak() }
  })
  let body=part("body")
  let first=if has(body){body.at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let unnumbered=first!=none and first.body in ([引言],[前言])
  set heading(numbering:(..arguments)=>{
    let nums=arguments.pos()
    if nums.len()==1 and unnumbered and nums.first()==1 { [] }
    else if nums.len()==4 { [（#nums.last()）] }
    else if nums.len()>0 { (nums.first() - (if unnumbered{1}else{0}),..nums.slice(1)).map(str).join(".") }
  })
  show heading: set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:3): set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:4): set text(font:zh-serif,weight:"regular")
  show heading: set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show heading: set block(above:5pt,below:5pt,sticky:true)
  show heading: set align(left)
  show heading.where(level:4): set block(inset:(left:2em))
  set figure(numbering:"1")
  show figure: set block(above:5pt,below:5pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.35em))
  show figure.caption: set text(font:zh-serif,size:9pt)
  show figure.caption: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show table.cell: set text(font:zh-serif,size:7.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,text(font:zh-strong,weight:"bold",p.captions)))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none { block(width:100%,above:3pt,align(left,text(size:7.5pt,p.note))) }
    p.footnotes
  })
  show footnote.entry: set text(font:zh-serif,size:7.5pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  context{
    if not has(body){
      set page(..page-options,columns:1)
      first-page()
      if info.len()>0{place(bottom,float:true,clearance:5pt,info-block())}
    }else{
      let h=measure(block(width:100%,first-page()),width:170mm).height
      let note-h=if info.len()>0{measure(info-block(),width:82mm).height}else{0pt}
      // Keep the front float and the independent author information away from page-spanning content.
      if h+note-h+40pt>257mm{
        set page(..page-options,columns:1)
        first-page()
        if info.len()>0 { place(bottom,float:true,clearance:5pt,info-block()) }
        set page(..page-options,columns:2)
      }else{
        place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,first-page()))
        if info.len()>0 { place(bottom,float:true,clearance:5pt,info-block()) }
      }
      body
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
    if has(part("appendix")) { render-appendix(part("appendix")) }
    if not meta.is_blind and has(part("acknowledgements")) { heading(numbering:none)[致谢]; part("acknowledgements") }
    if has(part("bibliography")) {
      caption-row([参 考 文 献],font:zh-strong,size:10.5pt,weight:"bold",al:center,sticky:true)
      set par(justify:false)
      render-bib(part("bibliography"),size:7.5pt,leading:2.1pt,entry-spacing:2.1pt)
    }
  }
}
