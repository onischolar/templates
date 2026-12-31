#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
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
  set footnote(numbering: page-footnotes("①"))
  let val(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).dedup()
  let translated(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let lead = 8pt
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 32mm, y: 25.4mm), numbering: "1", header: none)
  set text(font: zh-serif, size: 10pt, lang: "zh", top-edge: 10pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let has-grant = not meta.is_blind and val("funding") != ""
  let has-info = not meta.is_blind and (has-grant or val("author_bio") != "" or val("corresponding_bio") != "")
  set footnote.entry(separator: line(length: 35%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 9pt)
  show footnote.entry: set text(font: zh-serif, size: 7.5pt, top-edge: 7.5pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  let info = {
    if has-grant { [#strong[基金项目：]#val("funding")]; parbreak() }
    if val("author_bio") != "" { [#strong[作者简介：]#val("author_bio")]; parbreak() }
    if val("corresponding_bio") != "" { [#strong[通信作者：]#val("corresponding_bio")] }
  }
  let full(c, font: zh-serif, size: 10.5pt, pitch: 18pt, weight: "regular", where: left, gap: 3pt) = block(width: 100%, above: gap, below: gap, align(where, {
    set text(font: font, size: size, top-edge: size, bottom-edge: 0pt, weight: weight)
    set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: where == left)
    c
  }))
  let byline(en: false) = people.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if units.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(units.position(n => n == u.name) + 1)).dedup().join(",")) }
  ]).join(if en { [, ] } else { [　] })
  let orgs(en: false) = units.enumerate().filter(((i,n)) => not en or translated(n) != none).map(((i,n)) => [
    #if units.len()>1 { [#(i+1). ] }#if en { translated(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  full([#meta.title#if has-info { footnote(numbering: _ => if has-grant { "*" } else { "" }, info) }], font: zh-kai, size: 26pt, pitch: 34pt, where: center, gap: 8pt)
  counter(footnote).update(0)
  if people.len() > 0 { full(byline(), font: zh-fangsong, size: 14pt, pitch: 22pt, where: center, gap: 6pt) }
  if units.len() > 0 { full([（#orgs()）], size: 9pt, pitch: 15pt, where: center) }
  if has("abstract") {
    full({
      show regex("\\[(目的|方法|结果/结论)\\]"): set text(font: zh-sans, size: 9pt, weight: "bold")
      [#text(font: zh-sans, size: 9pt, weight: "bold")[摘　要：]#s("abstract")]
    }, font: zh-kai, gap: 9pt)
  }
  if meta.keywords_list.len()>0 { full([#text(font: zh-sans, size: 9pt, weight: "bold")[关键词：]#meta.keywords_list.join("；")], font: zh-kai) }
  if val("classification") != "" { full([#text(font: zh-sans, size: 9pt, weight: "bold")[中图分类号：]#val("classification")], font: zh-kai) }
  if val("doi") != "" { full([#text(font: zh-sans, size: 9pt, weight: "bold")[DOI：]#val("doi")], font: zh-kai) }
  if val("title_en") != "" { full(val("title_en"), font: latin-serif, size: 12pt, weight: "bold", where: center, pitch: 18pt, gap: 12pt) }
  if people.any(a => a.at("name_en", default: "") != "") { full(byline(en: true), font: latin-serif, size: 10.5pt, where: center) }
  if units.any(n => translated(n) != none) { full([(#orgs(en: true))], font: latin-serif, size: 9pt, where: center, pitch: 15pt) }
  if has("abstract-en") {
    full({
      show regex("\\[(Purpose|Method|Result/Conclusion)\\]"): set text(weight: "bold")
      [#strong[Abstract:]#s("abstract-en")]
    }, font: latin-serif, size: 7.5pt, pitch: 18pt)
  }
  if meta.keywords_en_list.len()>0 { full([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 7.5pt, pitch: 18pt) }
  let body = s("body")
  let first = body.fields().at("children", default: (body,)).find(x => x.func() == heading and x.at("depth", default: 1) == 1)
  let intro = first != none and first.body == [引言]
  set heading(numbering: (..args) => {
    let nums = args.pos()
    if intro {
      if nums.len() == 1 and nums.first() == 1 { return [] }
      nums.at(0) -= 1
    }
    numbering("1.1", ..nums)
  })
  show heading: set text(font: zh-sans, size: 10pt, weight: "bold")
  show heading.where(level:1): set text(size: 10.5pt)
  show heading: set par(first-line-indent: 0pt, leading: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: h => pad(left: if h.level == 1 { 0pt } else { (h.level - 1) * 10pt }, h)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.6em))
  show figure.caption: set text(font: zh-sans, size: 7.5pt, weight: "bold")
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 6.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if has("appendix") { render-appendix(s("appendix")) }
  if not meta.is_blind and has("acknowledgements") { heading(numbering: none)[致谢]; s("acknowledgements") }
  if val("ai_disclosure") != "" { full([#strong[AI 使用说明：]#val("ai_disclosure")]) }
  if has("bibliography") or has("bib_manual") {
    align(center, block(sticky: true, text(font: zh-sans, size: 7.5pt, weight: "bold")[参　考　文　献]))
    if has("bibliography") { render-bib(s("bibliography"), size: 7.5pt, leading: 6pt, entry-spacing: 6pt) }
    else {
      set text(size: 7.5pt)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
      s("bib_manual")
    }
  }
}
