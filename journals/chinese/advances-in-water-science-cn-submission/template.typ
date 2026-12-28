#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], "", ())
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let all-units = authors.map(a => a.affiliation_list).flatten()
  let units = all-units.filter(u => has(u.name)).dedup(key: u => u.name)
  let en-unit(n) = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
  let names(english: false) = authors.filter(a => not english or has(a.at("name_en", default: ""))).map(a => {
    let ids = a.affiliation_list.filter(u => has(u.name)).map(u => str(units.position(x => x.name == u.name) + 1)).dedup()
    [#if english { a.name_en } else { a.name }#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join(if english {[, ]} else {[，]})
  let addresses(english: false) = units.enumerate().filter(((i,u)) => not english or en-unit(u.name) != none).map(((i,u)) => [#if units.len() > 1 { [#(i+1). ] }#if english { en-unit(u.name).name_en } else { u.name }]).join([；])
  let row(c, size: 9pt, font: zh-serif, pos: left, bold: false, above: 2pt, below: 2pt) = block(width: 100%, above: above, below: below, {
    set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: pos == left)
    align(pos, text(c, size: size, font: font, weight: if bold { "bold" } else { "regular" }, top-edge: size, bottom-edge: 0pt))
  })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, top: 25mm, bottom: 27mm), numbering: "1", number-align: center + bottom, footer-descent: 13pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6.3pt, spacing: 6.3pt, justify: true)
  set footnote.entry(separator: line(length: 35mm, stroke: .5pt), clearance: 10pt, gap: 4pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let dates = (
    if has(g("received_date")) { [收稿日期：#g("received_date")] } else { none },
    if has(g("revised_date")) { [修回日期：#g("revised_date")] } else { none },
    if has(g("accepted_date")) { [接受日期：#g("accepted_date")] } else { none },
    if has(g("publication_date")) { [网络出版日期：#g("publication_date")] } else { none },
  ).filter(has)
  let notes = if named {
    let corr = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: ""))).map(a => [#a.name，E-mail：#a.email])
    (
      if dates.len() > 0 { dates.join([；]) } else { none },
      if has(g("funding")) { [#strong[基金项目：]#g("funding")] } else { none },
      if has(g("author_bio")) { [#strong[作者简介：]#g("author_bio")] } else { none },
      if has(g("corresponding_details")) { [#strong[通信作者：]#g("corresponding_details")] } else if corr.len() > 0 { [#strong[通信作者：]#corr.join([；])] } else { none },
    ).filter(has)
  } else { () }
  if has(g("doi")) { row([DOI：#g("doi")]) }
  row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => "*", notes.join(linebreak())) }], size: 21pt, font: zh-strong, bold: true, pos: center, above: 9pt, below: 10pt)
  if authors.len() > 0 { row(names(), size: 14pt, font: zh-fangsong, pos: center, below: 7pt) }
  if units.len() > 0 { row([（#addresses()）], size: 8pt, pos: center, below: 8pt) }
  if has(s("abstract")) { row([#text(font: zh-strong, weight: "bold")[摘要：]#s("abstract")], size: 9pt) }
  if meta.keywords_list.len() > 0 { row([#text(font: zh-strong, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
  if has(g("classification")) or has(g("document_code")) {
    row([#if has(g("classification")) { [#strong[中图分类号：]#g("classification")] }#if has(g("document_code")) { [　#strong[文献标志码：]#g("document_code")] }])
  }
  set heading(numbering: "1.1")
  show heading: set block(sticky: true, above: 8pt, below: 6.3pt)
  show heading: set par(first-line-indent: 0pt, leading: 6.3pt, spacing: 6.3pt)
  show heading.where(level: 1): set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 4): set text(font: zh-serif, size: 10.5pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [图], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [表], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: left + top, inset: (x: 3pt, y: 2.5pt))
  show table: set text(font: zh-serif, size: 8pt)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set math.equation(numbering: "(1)", number-align: end)
  slots.body
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering: none)[附录]})}
  if named and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")]) }
  if has(s("bibliography")) {
    heading(numbering: none)[参考文献：]
    let translations = g("reference_translation").split("\n").map(l => l.split("｜")).filter(x => x.len() == 2 and has(x.last()))
    if translations.len() > 0 and slots.bib_entries.len() > 0 {
      let entries = slots.bib_entries.map(e => {
        let t = translations.find(x => x.first() == e.key)
        if t != none and e.lang == "zh" { e.insert("body", [#e.body #text(font: latin-serif, [（#t.last() (in Chinese)）])]) }
        e
      })
      set text(size: 8.5pt)
      render-bib(s("bib_manual"), size: 8.5pt, leading: 4.5pt, entry-spacing: 4.5pt)
      oni-bib-default(entries: entries, leading: 4.5pt, entry-spacing: 4.5pt)
    } else { render-bib(s("bibliography"), size: 8.5pt, leading: 4.5pt, entry-spacing: 4.5pt) }
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    pagebreak(weak: true)
    if has(g("title_en")) {
      row([#g("title_en")#if named and has(g("funding_en")) { footnote(numbering: _ => "*", g("funding_en")) }], size: 14pt, font: latin-serif, bold: true, pos: center, below: 7pt)
    }
    if authors.any(a => has(a.at("name_en", default: ""))) { row(names(english: true), size: 10.5pt, font: latin-serif, pos: center) }
    if units.any(u => en-unit(u.name) != none) { row([(#addresses(english: true))], size: 9pt, font: latin-serif, pos: center, below: 7pt) }
    if has(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], size: 10.5pt, font: latin-serif) }
    if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], size: 10.5pt, font: latin-serif) }
  }
}
