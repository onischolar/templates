#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let byline(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = units(a).map(u => str(names.position(v => v == u.name) + 1)).dedup()
      [#a.at(key)#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = names.enumerate().map(((i, n)) => {
    let match = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let val = if en { if match != none { match.name_en } } else { n }
    if has(val) { [#if names.len() > 1 { [#(i + 1). ] }#val] }
  }).filter(has).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x:28mm,y:25mm), numbering: "1", number-align: center + bottom)
  let lead = 7pt
  set text(font: zh-serif, size: 12pt, lang: "zh", region: "TW", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let line-row(value, stick: false, fs: 10.5pt, font: zh-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, sticky:stick, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, region: if en { none } else { "TW" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  let notes=if named{(if has(g("funding")){[資助項目：#g("funding")]},if has(g("author_bio")){[作者：#g("author_bio")]},if has(addresses()){addresses()},if has(g("contact")){[聯絡資料：#g("contact")]},if has(s("acknowledgements")){s("acknowledgements")}).filter(has)}else{()}
  line-row(meta.title,fs:20pt,font:zh-strong,weight:"bold",edge:center,gap:20pt)
  if named and authors.len()>0{
    line-row([#byline()#if notes.len()>0{footnote(numbering:_=>[\*],notes.join(linebreak()))}],fs:12pt,edge:center,gap:18pt)
    if notes.len()>0{counter(footnote).update(0)}
  }else if notes.len()>0{line-row(notes.join(linebreak()),fs:10pt)}
  let abstract-page(en:false)={
    let a=if en{s("abstract-en")}else{s("abstract")}
    let kws=if en{meta.keywords_en_list}else{meta.keywords_list}
    let title=if en{g("title_en")}else{meta.title}
    if has(a) or kws.len()>0 or (en and has(title)){
      pagebreak(weak:true)
      if has(title){line-row(title,fs:18pt,font:if en{latin-serif}else{zh-strong},weight:"bold",en:en,edge:center,gap:12pt,stick:true)}
      if has(a){line-row(if en{[(Abstract)]}else{[（提要）]},font:if en{latin-serif}else{zh-serif},en:en,edge:center,gap:10pt,stick:true)}
      if named{line-row(byline(en:en),font:if en{latin-serif}else{zh-serif},en:en,edge:center,gap:18pt,stick:true)}
      if has(a){line-row(a,fs:12pt,font:if en{latin-serif}else{zh-serif},en:en,gap:10pt)}
      if kws.len()>0{line-row([#strong(if en{[Keywords: ]}else{[關鍵詞：]})#kws.join(if en{"; "}else{"　"})],font:if en{latin-serif}else{zh-serif},en:en,gap:8pt)}
    }
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    let formats=("一、","（一）","1.","（1）")
    numbering(formats.at(calc.min(n.len()-1,3)),n.last())
  },supplement:[節])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:10pt,below:10pt)
  show heading.where(level:1):set align(center)
  show quote.where(block:true):it=>block(width:100%,above:lead,below:lead,{
    set par(first-line-indent:0pt)
    pad(left:3em,it.body)
  })
  show: oni-figures.with(translated: (image: [Figure], table: [Table]), layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 5pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if not p.above { v(4pt); caption }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [圖])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  slots.body
  if has(s("appendix")) {
    let app-label = [附錄]
    let app = s("appendix")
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
  let entries=slots.bib_entries.map(e=>{let c=e;c.insert("label",none);c})
  let manual=s("bib_manual")
  let wanted=if has(g("order_keys")){str(g("order_keys")).split().filter(has)}else{()}
  let order(e)={
    let i=wanted.position(k=>k==e.key or k==e.id)
    if i==none{wanted.len()+e.order}else{i}
  }
  let book(e)=e.type in ("book","classic","report","thesis","standard","manuscript")
  if has(manual) or entries.len()>0{
    pagebreak(weak:true)
    line-row([徵引書目],fs:16pt,font:zh-strong,weight:"bold",edge:center,gap:12pt)
    if has(manual){render-bib(manual,size:11pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em)}
    if slots.bib_entries.any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt,hanging-indent:2em)
    }else{
      for (title,es) in (([一、專書],entries.filter(book)),([二、論文],entries.filter(e=>not book(e)))){
        if es.len()>0{
          line-row(title,fs:12pt,font:zh-strong,weight:"bold",gap:8pt)
          for group in (es.filter(e=>e.lang=="zh"),es.filter(e=>e.lang=="ja"),es.filter(e=>e.lang!="zh" and e.lang!="ja")){
            if group.len()>0{oni-bib-default(mode:"hanging",entries:group.sorted(key:order),leading:6pt,entry-spacing:6pt,hanging-indent:2em)}
          }
        }
      }
    }
  }
  abstract-page()
  abstract-page(en:true)
}
