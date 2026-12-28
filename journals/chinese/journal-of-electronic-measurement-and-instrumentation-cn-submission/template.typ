#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: [])
  let has(k) = part(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).dedup()
  let en-unit(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let funding = not meta.is_blind and val("funding") != ""
  let date = not meta.is_blind and val("received_date") != ""
  let note = date or funding
  let width = 172mm
  let lead = 4.5pt
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 19mm, y: 25mm), columns: 2, numbering: "1")
  set columns(gutter: 7mm)
  set text(font: zh-serif, size: 10pt, lang: "zh", top-edge: 10pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let full(c, font: zh-serif, size: 9pt, weight: "regular", where: left, gap: 3pt) = block(width: 100%, above: gap, below: gap, align(where, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: where == left)
    c
  }))
  let byline(en: false) = people.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if units.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(units.position(n => n == u.name) + 1)).dedup().join(",")) }
  ]).join([　])
  let orgs(en: false) = units.enumerate().filter(((i,n)) => not en or en-unit(n) != none).map(((i,n)) => [
    #if units.len() > 1 { [#(i+1). ] }
    #if en { en-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let foot-content = {
    if date { [收稿日期：#val("received_date")　Received Date: #val("received_date")]; parbreak() }
    if funding { [\*基金项目：#val("funding")] }
  }
  let front(with-note: false) = {
    full([#meta.title#if funding { super("*") }#if with-note and note { footnote(numbering: _ => "", foot-content) }], font: zh-sans, size: 20pt, weight: "bold", where: center, gap: 10pt)
    if people.len() > 0 { full(byline(), font: zh-kai, size: 11pt, where: center, gap: 7pt) }
    if units.len() > 0 { full([(#orgs())], where: center, gap: 4pt) }
    if has("abstract") { full([#strong[摘　要：]#part("abstract")]) }
    if meta.keywords_list.len() > 0 { full([#strong[关键词：]#meta.keywords_list.join("；")]) }
    if ("classification", "document_code", "subject_code").any(k => val(k) != "") {
      full([
        #if val("classification") != "" { [#strong[中图分类号：]#val("classification")　] }
        #if val("document_code") != "" { [#strong[文献标识码：]#val("document_code")　] }
        #if val("subject_code") != "" { [#strong[国家标准学科分类代码：]#val("subject_code")] }
      ])
    }
    if val("title_en") != "" { full([#val("title_en")#if funding { super("*") }], font: latin-serif, size: 14pt, weight: "bold", where: center, gap: 10pt) }
    if people.any(a => a.at("name_en", default: "") != "") { full(byline(en: true), font: latin-serif, size: 10.5pt, where: center) }
    if units.any(n => en-unit(n) != none) { full([(#orgs(en: true))], font: latin-serif, where: center) }
    if has("abstract-en") { full([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
    if meta.keywords_en_list.len() > 0 { full([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  }
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), clearance: 8pt, gap: 3pt, indent: 0pt)
  show footnote.entry: set text(size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  context {
    if measure(front(), width: width).height <= 205mm {
      place(top, scope: "parent", float: true, clearance: 12pt, front())
      if note { footnote(numbering: _ => "", foot-content) }
    } else {
      page(columns: 1, {
        front(with-note: true)
      })
    }
  }
  let body = part("body")
  let first = body.fields().at("children", default: (body,)).find(c => c.func() == heading and c.at("depth", default: 1) == 1)
  let intro = first != none and first.body in ([引言], [前言])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro { n.at(0) -= 1 }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-sans, size: 10pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set block(above: 7pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, justify: false)
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 8pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show table: set text(size: 8pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if has("appendix") { render-appendix(part("appendix")) }
  if not meta.is_blind and has("acknowledgements") { heading(numbering: none)[致谢]; part("acknowledgements") }
  if has("bibliography") or has("bib_manual") {
    block(sticky: true, text(font: zh-sans, size: 10pt, weight: "bold")[参考文献])
    if has("bibliography") { render-bib(part("bibliography"), size: 8.5pt, leading: 4pt, entry-spacing: 4pt) }
    else { render-bib(part("bib_manual"), size: 8.5pt, leading: 4pt, entry-spacing: 4pt) }
  }
  if not meta.is_blind and (has("author-note") or ("author_bio", "author_bio_en", "corresponding_bio", "corresponding_bio_en").any(k => val(k) != "")) {
    block(sticky: true, text(font: zh-sans, weight: "bold")[作者简介])
    if val("author_bio") != "" { full(val("author_bio")) }
    if val("author_bio_en") != "" { full(val("author_bio_en"), font: latin-serif) }
    if val("corresponding_bio") != "" { full(val("corresponding_bio")) }
    if val("corresponding_bio_en") != "" { full(val("corresponding_bio_en"), font: latin-serif) }
    if has("author-note") { part("author-note") }
  }
}
