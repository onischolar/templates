#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:2em))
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
  set page(paper: "a4", margin: 1.25in, numbering: none)
  let paper-serif = latin-text.slice(0,2) + ("PMingLiU", "Songti TC") + zh-serif
  let lead = 2.4pt
  set text(font: paper-serif, size: 12pt, lang: "zh", region: "TW", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering:"1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set text(font: paper-serif, size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  let line-row(value, stick:false, fs: 10.5pt, font: paper-serif, en: false, weight: "regular", edge: left, gap: 5pt) = if has(value) {
    block(width: 100%, below: gap, sticky:stick, {
      set text(font: font, size: fs, lang: if en { "en" } else { "zh" }, region: if en { none } else { "TW" }, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: edge == left)
      align(edge, value)
    })
  }
  let field(tag, value, en: false) = if has(value) {
    line-row([#strong(tag)#value], font: if en { latin-serif } else { zh-serif }, en: en)
  }
  line-row(meta.title,fs:16pt,font:paper-serif,weight:"bold",edge:center,gap:12pt)
  if named {
    line-row(authors.map(a=>a.name).join("，"),fs:12pt,edge:center)
    line-row(addresses(),fs:12pt,edge:center)
  }
  if has(s("abstract")){line-row([提要],fs:12pt,weight:"bold",gap:6pt);line-row(s("abstract"),fs:12pt,gap:6pt)}
  if meta.keywords_list.len()>0{line-row([關鍵詞],fs:12pt,weight:"bold",gap:6pt);line-row(meta.keywords_list.join("，"),fs:12pt,gap:8pt)}
  set heading(numbering:"1.1.",supplement:[節])
  show heading:set text(font:paper-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:14.4pt,below:2.4pt)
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
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: paper-serif, size: 9pt, weight: "regular")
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
  if named and (has(s("acknowledgements")) or has(g("funding"))){
    heading(numbering:none)[鳴謝]
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(g("funding")){g("funding")}
  }
  let bib=s("bibliography")
  if has(bib){heading(numbering:none)[參考文獻];let tr=(:)
    for ln in g("translated_refs").split("\n"){
      let v=ln.split("=")
      if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}
    }
    let has-native-line(c)=c.func()==linebreak or c.fields().at("children",default:()).any(has-native-line)
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(s("bib_manual"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:2em)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v) and e.lang=="zh" and not has-native-line(e.body){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,v)])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:2em)
    }else{render-bib(bib,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:2em)}}
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(g("title_en")){line-row(g("title_en"),stick:has(s("abstract-en")),fs:14pt,font:latin-serif,en:true,weight:"bold",edge:center,gap:8pt)}
    if named{line-row(authors.map(a=>a.at("name_en",default:"")).filter(has).join(", "),fs:12pt,font:latin-serif,en:true,edge:center);line-row(addresses(en:true),fs:12pt,font:latin-serif,en:true,edge:center)}
    if has(s("abstract-en")){line-row([Abstract],stick:true,fs:12pt,font:latin-serif,en:true,weight:"bold",gap:6pt);line-row(s("abstract-en"),fs:12pt,font:latin-serif,en:true)}
    if meta.keywords_en_list.len()>0{line-row([Keywords],stick:true,fs:12pt,font:latin-serif,en:true,weight:"bold",gap:6pt);line-row(meta.keywords_en_list.join(", "),fs:12pt,font:latin-serif,en:true)}
    if named{field([聯絡資料：],g("contact"))}
  }
}
