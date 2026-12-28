#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/GB-T-7714%E2%80%942025%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%89/GB-T-7714%E2%80%942025%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%89.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, [], (), "")
  let authors = if meta.is_blind { () } else { meta.authors }
  let allunits = authors.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = allunits.dedup(key: u => u.name)
  let enunit(u) = allunits.find(x => x.name == u.name and has(x.at("name_en", default: "")))
  let names(en: false) = authors.filter(a => not en or has(a.at("name_en", default: ""))).map(a => {
    let ids = a.affiliation_list.filter(u => has(u.name)).map(u => str(units.position(x => x.name == u.name) + 1)).dedup()
    [#if en { a.name_en } else { a.name }#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join("　")
  let addresses(en: false) = units.enumerate().filter(((i,u)) => not en or enunit(u) != none).map(((i,u)) => [
    #if units.len() > 1 { [#(i + 1). ] }#if en { enunit(u).name_en } else { u.name }
  ]).join(if en { "; " } else { "；" })
  let size = 10.29pt
  let pitch = 16.6pt
  let lead = pitch - size
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 63.9pt, top: 78pt, bottom: 89pt),
    footer: none, header: context {
      let p = counter(page).get().first()
      set text(font: zh-serif, size: 8.83pt)
      set par(first-line-indent: 0pt, justify: false)
      if p == 1 {
        align(center, [清　华　大　学　教　育　研　究#linebreak()#text(font: latin-serif)[TSINGHUA JOURNAL OF EDUCATION]])
      } else {
        grid(columns: (35pt, 1fr, 35pt),
          align(left, if calc.rem(p,2) == 0 { [· #p ·] }),
          align(center, if calc.rem(p,2) == 0 { [清华大学教育研究] } else { meta.title }),
          align(right, if calc.odd(p) { [· #p ·] }))
      }
      v(1.5pt)
      line(length: 100%, stroke: .4pt)
    })
  set text(font: zh-serif, size: size, lang: "zh", top-edge: size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let section(..n) = {
    let p = n.pos()
    let k = p.last()
    if p.len() == 1 { [#numbering("一", k)、] }
    else if p.len() == 2 { [（#numbering("一", k)）] }
    else if p.len() == 3 { [#k. ] }
    else { [（#k）] }
  }
  set heading(numbering: section)
  show heading: hd => context {
    let fs = if hd.level == 1 { 13.68pt } else { size }
    let n = if hd.numbering == none { [] } else if hd.numbering == section { section(..counter(heading).at(hd.location())) } else { [#numbering(hd.numbering, ..counter(heading).at(hd.location())) ] }
    block(width: 100%, sticky: true, above: if hd.level==1 { 13pt } else { lead }, below: lead, {
      set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
      align(if hd.level == 1 { center } else { left },
        pad(left: if hd.level == 1 { 0pt } else { 2em },
          text(font: if hd.level == 1 { zh-serif } else { zh-sans }, size: fs,
            weight: if hd.level == 1 { "regular" } else { "bold" }, top-edge: fs, bottom-edge: 0pt, [#n#hd.body])))
    })
  }
  let bios = if has(g("author_bio")) { g("author_bio") } else {
    authors.map(a => [#a.name#if a.affiliation_list.len() > 0 {
      [，#a.affiliation_list.map(u => u.name).dedup().join("；")]
    }]).join("；")
  }
  let notes = if meta.is_blind { () } else {
    (
      if has(g("received_date")) { [收稿日期：#g("received_date")] },
      if has(g("funding")) { [基金项目：#g("funding")] },
      if has(bios) { [作者简介：#bios] },
      if has(g("contact")) { [联系方式：#g("contact")] },
      if has(s("acknowledgements")) { [致谢：#s("acknowledgements")] },
    ).filter(has)
  }
  let cite-targets = slots.bib_entries.filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and (l.dest in cite-targets) { l.body } else { l }
  let circ(n) = if n <= 20 { numbering("①", n) } else { str(n) }
  set footnote.entry(separator: line(length: 42%, stroke: .4pt), gap: 2pt, clearance: 9pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 8.83pt, top-edge: 8.83pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.7pt, spacing: 3.7pt)
  let full(c, font: zh-serif, fs: size, where: center, bold: false,
      italic: false, above: lead, below: lead, sticky: false, inset: 0pt) = block(width: 100%, sticky: sticky, above: above, below: below, inset: (x: inset), align(where, {
      set text(font: font, size: fs, weight: if bold { "bold" } else { "regular" },
        style: if italic { "italic" } else { "normal" }, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(3pt, pitch - fs), spacing: lead, justify: where == left)
      c
    }))
  let title-note = if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) } else { [] }
  full([#meta.title#title-note], fs: 19.7pt, above: 24pt, below: 8pt, sticky: true)
  if has(g("subtitle")) { full([——#g("subtitle")], fs: 13.68pt, above: 4pt, below: 15pt, sticky: true) }
  if authors.len() > 0 { full(names(), font: zh-kai, fs: 14.75pt, above: 15pt, below: 8pt, sticky: true) }
  if units.len() > 0 { full([（#addresses()）], font: zh-kai, fs: 8.83pt, above: 4pt, below: 15pt, sticky: true) }
  let abs-row(k, c) = if has(c) {
    block(width: 100%, inset: (x: 21pt), above: 0pt, below: 0pt, {
      set text(font: zh-serif, size: 8.83pt, top-edge: 8.83pt, bottom-edge: 0pt)
      set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 6.2pt, spacing: 6.2pt)
      [#text(font: zh-sans, weight: "bold")[#k：]#c]
    })
  }
  abs-row("摘　要", s("abstract"))
  if meta.keywords_list.len() > 0 { abs-row("关键词", meta.keywords_list.join("；")) }
  let fields = (("中图分类号", g("classification")), ("文献标识码", g("document_code")), ("文章编号", g("article_number")))
    .filter(x => has(x.last())).map(x => [#text(font: zh-sans, weight: "bold")[#x.first()：]#x.last()])
  if fields.len() > 0 {
    block(width: 100%, inset: (x: 21pt), above: 0pt, below: 0pt, {
      set text(font: zh-serif, size: 8.83pt)
      set par(first-line-indent: (amount: 2em, all: true), leading: 6.2pt)
      fields.join("　　")
    })
  }
  if has(g("doi")) { abs-row("DOI", g("doi")) }
  if has(s("abstract")) or meta.keywords_list.len() > 0 { v(14pt) }
  set figure(numbering: "1", gap: 4pt)
  set figure.caption(separator: h(.8em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: lead, below: lead)
  show figure.caption: set text(font: zh-serif, size: 8.83pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.7pt, spacing: 3.7pt)
  set table(stroke: .35pt + black, align: (x,y) => if y==0 { center } else { left + top }, inset: 3pt)
  show table.cell: set text(font: zh-serif, size: 8.83pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.7pt, spacing: 3.7pt)
  set math.equation(numbering: "(1)", number-align: right, supplement: [式])
  s("body")
  if has(s("appendix")) {
    let app-label = [附录]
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
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let lang = meta.at("lang", default:"zh-CN")
    let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { [本刊採隨文註釋，不列文末參考文獻表。手錄書目仍保留於原稿，請將相關條目移入相應註釋。] }
      else if meta.at("lang_code",default:"zh")=="zh" { [本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。] }
      else { [This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.] }
    block(width:100%,above:5pt,below:5pt,text(notice))
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    set text(font: latin-serif, size: size, lang: "en", top-edge: size, bottom-edge: 0pt)
    if has(g("title_en")) { full(g("title_en"), font: latin-serif, fs: 13.68pt, bold: true, above: 24pt, sticky: true) }
    if has(g("subtitle_en")) { full([—#g("subtitle_en")], font: latin-serif, fs: 12.23pt, bold: true, sticky: true) }
    if has(names(en: true)) and authors.any(a => has(a.at("name_en", default: ""))) {
      full(names(en: true), font: latin-serif, fs: 11.84pt, sticky: true)
    }
    if has(addresses(en: true)) {
      full([(#addresses(en: true))], font: latin-serif, fs: 8.83pt, italic: true, sticky: true)
    }
    {
      set text(font: latin-serif, size: size)
      set par(first-line-indent: (amount: 2em, all: true), leading: 2.8pt, spacing: 2.8pt, justify: true)
      if has(s("abstract-en")) { [#strong[Abstract:] #s("abstract-en")]; parbreak() }
      if meta.keywords_en_list.len() > 0 { [#strong[Key words:] #meta.keywords_en_list.join("; ")] }
    }
  }
}
