#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let take(k) = slots.at(k, default: [])
  let val(k) = meta.at(k, default: "")
  let filled(k) = take(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let groups = authors.map(a => a.affiliation_list).flatten()
  let institutions = groups.map(a => a.name).dedup()
  let english-unit(n) = groups.find(a => a.name == n and a.at("name_en", default: "") != "")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25.4mm, y: 25.4mm), numbering: "1")
  set text(font: zh-serif, size: 11pt, lang: "zh", top-edge: 11pt, bottom-edge: 0pt)
  let leading = 5.5pt
  set par(first-line-indent: (amount: 2em, all: true), leading: leading, spacing: leading, justify: true)
  let centered(body, size: 10.5pt, font: zh-serif, weight: "regular", before: 5pt, after: 5pt) = block(width: 100%, above: before, below: after, align(center, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: .5em, spacing: .5em, justify: false)
    body
  }))
  let names(en: false) = {
    let items = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => {
      if en { a.name_en } else { a.name }
      if institutions.len() > 1 and a.affiliation_list.len() > 0 {
        super(a.affiliation_list.map(u => str(institutions.position(n => n == u.name) + 1)).dedup().join(","))
      }
      if a.at("corresponding", default: false) { super(text("*")) }
    })
    if en { items.join(", ", last: " and ") } else { items.join([，]) }
  }
  let institutions-text(en: false) = {
    let selected = institutions.enumerate().filter(((i, n)) => not en or english-unit(n) != none)
    selected.map(((i, n)) => [
      #if institutions.len() > 1 { [#(i+1) ] }#if en { english-unit(n).name_en } else { n }
    ]).join(if en { [; ] } else { [；] })
  }
  let metadata-note = not meta.is_blind and (val("funding") != "" or val("author_bio") != "" or val("received_date") != "" or val("corresponding_bio") != "")
  let has-fund = not meta.is_blind and val("funding") != ""
  set footnote.entry(separator: line(length: 28%, stroke: .4pt), indent: 0pt, clearance: 9pt, gap: 2pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let notes = {
    if val("funding") != "" { val("funding"); parbreak() }
    for (key, name) in (("author_bio", "第一作者简介"), ("corresponding_bio", "通信作者"), ("received_date", "收稿日期")) {
      if val(key) != "" {
        [#strong(name)　#val(key)]
        parbreak()
      }
    }
  }
  centered([
    #meta.title
    #if metadata-note { footnote(numbering: _ => if has-fund { "*" } else { "" }, notes) }
  ], size: 19pt, font: zh-serif, weight: "bold", before: 6pt, after: 10pt)
  if metadata-note { counter(footnote).update(0) }
  if authors.len() > 0 { centered(names(), size: 12pt, font: zh-kai) }
  if institutions.len() > 0 { centered([（#institutions-text()）], size: 9pt) }
  let abstract-cn(body) = block(width: 100%, above: 6pt, below: 4pt, {
    set text(size: 10pt, top-edge: 10pt, bottom-edge: 0pt)
    set par(leading: 5pt, spacing: 5pt, first-line-indent: 2em, justify: true)
    body
  })
  if filled("abstract") { abstract-cn([#strong[摘　要]　#take("abstract")]) }
  if meta.keywords_list.len() > 0 { abstract-cn([#strong[关键词]　#meta.keywords_list.join("；")]) }
  if val("classification") != "" or val("document_code") != "" {
    centered([
      #if val("classification") != "" { [#strong[中图分类号：]#val("classification")] }
      #if val("classification") != "" and val("document_code") != "" { h(2em) }
      #if val("document_code") != "" { [#strong[文献标志码：]#val("document_code")] }
    ], size: 9pt)
  }
  if val("title_en") != "" { centered(val("title_en"), size: 15pt, font: latin-serif, weight: "bold", before: 12pt, after: 9pt) }
  if authors.any(a => a.at("name_en", default: "") != "") { centered(names(en: true), size: 11pt, font: latin-serif) }
  if institutions.any(n => english-unit(n) != none) { centered([( #institutions-text(en: true) )], size: 9pt, font: latin-serif) }
  if filled("abstract-en") {
    centered([Abstract], size: 11pt, font: latin-serif, weight: "bold", before: 8pt, after: 6pt)
    block(width: 100%, {
      set text(size: 10pt, font: latin-serif, top-edge: 10pt, bottom-edge: 0pt)
      set par(leading: 5pt, spacing: 5pt, first-line-indent: 2em)
      take("abstract-en")
    })
  }
  if meta.keywords_en_list.len() > 0 {
    block(width: 100%, above: 6pt, below: 10pt, {
      set text(font: latin-serif, size: 10pt)
      set par(first-line-indent: 0pt, leading: 5pt)
      [#strong[Key words:] #meta.keywords_en_list.join(", ")]
    })
  }
  set heading(numbering: "1.1")
  show heading: set text(font: zh-sans, size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(font: zh-serif, size: 13pt, weight: "bold")
  show heading: set block(above: 8pt, below: 5.5pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set block(sticky: true, width: 100%)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  take("body")
  if not meta.is_blind and filled("acknowledgements") {
    heading(numbering: none)[致谢]
    take("acknowledgements")
  }
  let entries = slots.at("bib_entries", default: ())
  let entries-en = entries.filter(e => e.lang != "zh")
  let entries-zh = entries.filter(e => e.lang == "zh")
  let translated = val("english_references").split("\n").filter(t => t != "")
  let content-text(c) = {
    if c.has("text") { c.text }
    else if c.has("children") { c.children.map(content-text).join() }
    else if c.has("body") { content-text(c.body) }
    else { "" }
  }
  if entries.any(e=>e.label!=none){
    heading(numbering: none)[References]
    if filled("bib_manual") { render-bib(take("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
    set text(font: latin-serif, size: 9pt)
    oni-bib-default(mode: "hanging", entries: entries, hanging-indent: 2em, leading: 4.5pt, entry-spacing: 4.5pt)
    oni-bib-default(mode: "hanging", entries: translated.map(t => (body: text(t), target: none, label: none)), hanging-indent: 2em, leading: 4.5pt, entry-spacing: 4.5pt)
  }else{
    if entries-en.len() > 0 or translated.len() > 0 or filled("bib_manual") {
      heading(numbering: none)[References]
      if filled("bib_manual") { render-bib(take("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
      let all-en = entries-en + translated.map(t => (body: text(t), target: none, label: none))
      set text(font: latin-serif, size: 9pt)
      oni-bib-default(mode: "hanging", entries: all-en.sorted(key: e => lower(content-text(e.body))), hanging-indent: 2em, leading: 4.5pt, entry-spacing: 4.5pt)
    }
    if entries-zh.len() > 0 {
      heading(numbering: none)[附中文参考文献]
      set text(size: 9pt)
      oni-bib-default(mode: "hanging", entries: entries-zh.sorted(key: e => e.order), hanging-indent: 2em, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
  if filled("appendix") {
    let app-label = [附录]
    let app = take("appendix")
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
}
