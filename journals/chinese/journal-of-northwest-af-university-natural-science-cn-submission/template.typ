#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let v(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let units = people.map(a => a.affiliation_list).flatten()
  let orgs = units.map(a => a.name).filter(n => n != "").dedup()
  let english(n) = units.find(u => u.name == n and u.at("name_en", default: "") != "")
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm), numbering: "1")
  set text(font: zh-serif, lang: "zh", size: 10.5pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let front(c, size: 10.5pt, font: zh-serif, centered: false, bold: false, gap: 5pt, sticky: false) = block(width: 100%, above: gap, below: gap, sticky: sticky, align(if centered { center } else { left }, {
    set text(font: font, size: size, weight: if bold { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: not centered)
    c
  }))
  let names(en: false) = people.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if orgs.len() > 1 { super(a.affiliation_list.map(u => orgs.position(n => n == u.name)).filter(i => i != none).map(i => str(i+1)).dedup().join(",")) }
  ]).join(if en { [, ] } else { [，] })
  let affiliations(en: false) = orgs.enumerate().filter(((i,n)) => not en or english(n) != none).map(((i,n)) => [
    #if orgs.len() > 1 { [#(i+1). ] }
    #if en { english(n).name_en } else { n }
  ]).join([；])
  let first = people.at(0, default: (:))
  let first-email = first.at("email", default: "")
  let correspondents = people.filter(a => a.at("corresponding", default: false))
  let corresponding = correspondents.map(a => [
    #a.name#if a.at("email", default: "") not in ("", none) { [（E-mail：#a.email）] }
  ]).join([；])
  let note = {
    if v("received_date") != "" or v("revised_date") != "" {
      if v("received_date") != "" { [#strong[［收稿日期］]#v("received_date")　] }
      if v("revised_date") != "" { [#strong[［修回日期］]#v("revised_date")] }
      parbreak()
    }
    if v("funding") != "" { [#strong[［基金项目］]#v("funding")]; parbreak() }
    if v("author_bio") != "" or first-email not in ("",none) {
      [#strong[［作者简介］]#v("author_bio")]
      if first-email not in ("",none) { [　E-mail：#first-email] }
      parbreak()
    }
    if correspondents.len() > 0 or v("corresponding_bio") != "" {
      [#strong[［通信作者］]#corresponding]
      if v("corresponding_bio") != "" { [　#v("corresponding_bio")] }
    }
  }
  let note-present = not meta.is_blind and (("received_date","revised_date","funding","author_bio","corresponding_bio").any(k => v(k) != "") or first-email not in ("",none) or correspondents.len() > 0)
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  front([#meta.title#if note-present { footnote(numbering: _ => "", note) }], size: 22pt, font: zh-sans, centered: true, bold: true, gap: 12pt, sticky: true)
  if note-present { counter(footnote).update(0) }
  if people.len() > 0 { front(names(), size: 12pt, font: zh-fangsong, centered: true, sticky: true) }
  if orgs.len() > 0 { front([（#affiliations()）], size: 7.5pt, centered: true) }
  if has("abstract") { front([#text(font: zh-sans)[［摘　要］]#part("abstract")], size: 9pt) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-sans)[［关键词］]#meta.keywords_list.join("；")], size: 9pt) }
  if v("classification") != "" or v("document_code") != "" or v("article_number") != "" {
    front([
      #if v("classification") != "" { [#text(font: zh-sans)[［中图分类号］]#v("classification")　] }
      #if v("document_code") != "" { [#text(font: zh-sans)[［文献标志码］]#v("document_code")　] }
      #if v("article_number") != "" { [#text(font: zh-sans)[［文章编号］]#v("article_number")] }
    ], size: 9pt)
  }
  if v("title_en") != "" { front(v("title_en"), size: 16pt, font: latin-serif, centered: true, bold: false, gap: 10pt, sticky: true) }
  if people.any(a => a.at("name_en", default: "") != "") { front(names(en: true), font: latin-serif, size: 10.5pt, centered: true) }
  if orgs.any(n => english(n) != none) { front([(#affiliations(en: true))], font: latin-serif, size: 7.5pt, centered: true) }
  if has("abstract-en") { front([#strong[Abstract: ]#part("abstract-en")], font: latin-serif, size: 9pt) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 9pt) }
  let body = part("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let intro = heads.at(0, default: none)
  let has-intro = intro != none and intro.body in ([引言], [前言])
  set heading(numbering: (..args) => {
    let ns = args.pos()
    if has-intro {
      if ns.len() == 1 and ns.first() == 1 { return [] }
      ns.at(0) -= 1
    }
    numbering("1.1", ..ns)
  })
  show heading.where(level: 1): h => if has-intro and h.body in ([引言], [前言]) { [] } else { h }
  show heading.where(level: 1): set text(font: zh-serif, size: 14pt, weight: "regular")
  show heading.where(level: 2): set text(font: zh-sans, size: 10.5pt, weight: "bold")
  show heading.where(level: 4): set text(font: zh-kai, size: 10.5pt)
  show heading.where(level: 1): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 4): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 4): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 3): it => context {
    h(-2em)
    text(font: zh-kai, size: 10.5pt, [#if it.numbering != none { counter(heading).display(it.numbering); h(.5em) }#it.body])
    h(1em)
  }
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.6em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.where(kind: table): set text(font: zh-serif)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  oni-run-in-headings(body, levels: (3,))
  if has("appendix") {
    let app-label = [附录]
    let app = part("appendix")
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
    oni-run-in-headings(app, levels: (3,))
  }
  if not meta.is_blind and has("acknowledgements") { heading(numbering: none)[致谢]; part("acknowledgements") }
  if has("bibliography") or has("bib_manual") {
    heading(numbering: none)[［参考文献］]
    let refs = if has("bibliography") { part("bibliography") } else { part("bib_manual") }
    render-bib(refs, size: 7.5pt, leading: 4.5pt, entry-spacing: 4.5pt)
  }
  if not meta.is_blind and has("funding-proof") {
    heading(numbering: none)[基金项目证明]
    part("funding-proof")
  }
}
