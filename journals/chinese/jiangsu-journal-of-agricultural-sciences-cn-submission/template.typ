#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let continued = (piece, last) => if piece > 0 {
    block(width: 100%, align(left, text(font: zh-strong, size: 8.5pt, weight: "bold", [续表#counter(figure.where(kind: table)).display()　Continued#counter(figure.where(kind: table)).display()])))
  }
  show: oni-academic-defaults.with(continued: continued, table-align: left)
  let available(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let au = if meta.is_blind { () } else { meta.authors }
  let ad = au.map(a => a.at("affiliation_list", default: ())).flatten()
  let distinct = ad.map(a => a.name).filter(available).dedup()
  set document(title: meta.title, author: au.map(a => a.name))
  let paper = (paper: "a4", margin: (x: 21mm, y: 23mm), numbering: "1", number-align: bottom + center)
  set page(..paper, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.5pt, spacing: 5.5pt, justify: true)
  let signature(a, en: false) = {
    let value = a.at("name_en", default: "")
    if en and available(value) {
      let words = value.split(" ").filter(w => w != "")
      if a.name.match(regex("[一-龥]")) != none and words.len() > 0 {
        (upper(words.first()), ..words.slice(1)).join(" ")
      } else { value }
    } else { a.name }
    let aff = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in distinct).dedup()
    if distinct.len() > 1 and aff.len() > 0 {
      super(aff.map(n => str(distinct.position(v => v == n) + 1)).join(","))
    }
  }
  let address(en: false) = {
    let result = ()
    for (i,n) in distinct.enumerate() {
      let tr = ad.find(u => u.name == n and available(u.at("name_en", default: "")))
      let value = if en { if tr != none { tr.name_en } else { none } } else { n }
      if available(value) { result.push(if distinct.len() > 1 { [#(i+1). #value] } else { value }) }
    }
    result.join(if en { [; ] } else { "；" })
  }
  let row(value, family, size, weight: "regular", style: "normal", after: 5pt, sticky: false) = block(width: 100%, above: 0pt, below: after, sticky: sticky, {
    set text(font: family, size: size, weight: weight, style: style)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(left,value)
  })
  let brief(label,value,en:false) = block(width:100%, inset:(x:6mm), above:0pt, below:4pt, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 9pt)
    set par(first-line-indent: 2em, leading: 5pt, spacing: 5pt, justify: true)
    text(font: if en { latin-serif } else { zh-strong }, weight:"bold", label)
    value
  })
  let notes=()
  if available(get("received_date")) { notes.push([收稿日期：#get("received_date")]) }
  if not meta.is_blind {
    for (k,label) in (("funding","基金项目："),("funding_en","Funding: "),("author_bio","作者简介："),("corresponding_info","通讯作者："),("contact_address","通信地址：")) {
      if available(get(k)) { notes.push([#label#get(k)]) }
    }
  }
  let has-notes=notes.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - if has-notes { 1 } else { 0 })))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let front()={
    row(meta.title, zh-strong, 20pt, weight:"bold", after:14pt, sticky:true)
    if au.len()>0 {
      row(au.map(a=>signature(a)).join("，"),zh-kai,12pt,sticky:true)
      if distinct.len()>0 {row([（#address()）],zh-serif,8.5pt,after:7pt)}
    }
    if available(slot("abstract")) {brief("摘要：",slot("abstract"))}
    if meta.keywords_list.len()>0 {brief("关键词：",meta.keywords_list.join("；"))}
    let marks=()
    if available(get("clc")) {marks.push([#strong[中图分类号：]#get("clc")])}
    if available(get("document_code")) {marks.push([#strong[文献标识码：]#get("document_code")])}
    if marks.len()>0 {brief("",marks.join(h(2em)))}
    if available(get("title_en")) {
      row(get("title_en"),latin-serif,15pt,weight:"bold",after:9pt,sticky:true)
      if au.len()>0 {
        row(au.map(a=>signature(a,en:true)).join(", "),latin-serif,10.5pt,sticky:true)
        let v=address(en:true)
        if available(v) {row([(#v)],latin-serif,8pt,style:"italic",after:6pt)}
      }
    }
    if available(slot("abstract-en")) {brief("Abstract: ",slot("abstract-en"),en:true)}
    if meta.keywords_en_list.len()>0 {brief("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  }
  set heading(numbering:"1.1.1")
  show heading: set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1): set text(font:zh-strong,size:13.5pt)
  show heading.where(level:2): set text(font:zh-strong,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading: set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:6pt,below:6pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption: set text(font:zh-strong,size:8.5pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show table.cell: set text(font:zh-serif,size:8pt)
  show table.cell: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  let caption(p, keep:false)=block(width:100%,sticky:keep,align(left,p.captions))
  let note(p)=if p.note != none {block(width:100%,align(left,text(font:zh-serif,size:8pt,p.note)))}
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    if p.above {
      caption(p,keep:true)
      p.body
      note(p)
    } else {
      p.body
      note(p)
      caption(p)
    }
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:5.5pt,below:5.5pt)
  context {
    let h=measure(block(width:100%,front()),width:168mm).height
    let nh=if has-notes {measure(text(size:8pt,notes.join(linebreak())),width:81mm).height}else{0pt}
    if h + nh + 36pt > 221mm {
      set page(..paper,columns:1)
      if has-notes {footnote(numbering:_=>[],notes.join(linebreak()))}
      front()
      set page(..paper,columns:2)
    } else {
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
      if has-notes {footnote(numbering:_=>[],notes.join(linebreak()))}
    }
    slot("body")
    if available(slot("appendix")) {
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
    if not meta.is_blind and available(slot("acknowledgements")) {
      heading(numbering:none)[致谢]
      slot("acknowledgements")
    }
    if available(slot("bibliography")) {
      heading(numbering:none)[参考文献：]
      set par(justify:false)
      render-bib(slot("bibliography"),size:8pt,leading:4.5pt,entry-spacing:4.5pt)
    }
  }
}
