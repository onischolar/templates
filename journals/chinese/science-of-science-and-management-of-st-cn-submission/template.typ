#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [])
  let mode = g("output_kind")
  let blind = meta.is_blind or mode == "paper"
  let authors = if blind { () } else { meta.authors }
  let records = authors.map(a => a.affiliation_list).flatten()
  let units = records.map(u => u.name).filter(has).dedup()
  let face = zh-serif
  let size = 10.5pt
  let pitch = 15.6pt
  let lead = pitch - size
  let width = 210mm - 180pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 90pt, y: 72pt))
  set text(font: face, size: size, lang: "zh", top-edge: size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let row(c, fs: size, font: face, weight: "regular", where: left, gap: lead, pp: pitch) = if has(c) {
    block(width: 100%, above: gap, below: gap, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      let ld = calc.max(2pt, pp - fs)
      set par(first-line-indent: 0pt, leading: ld, spacing: ld, justify: where == left)
      align(where, c)
    })
  }
  let names(en: false) = authors.filter(a => not en or has(a.at("name_en", default: ""))).map(a => {
    let n = if en { a.name_en } else { a.name }
    let ix = a.affiliation_list.map(u => units.position(v => v == u.name)).filter(i => i != none).dedup()
    [#n#if units.len() > 1 and ix.len() > 0 { super(ix.map(i => str(i + 1)).join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let unit-line(en: false) = units.enumerate().map(((i, u)) => {
    let actual = if en { records.find(r => r.name == u and has(r.at("name_en", default: ""))) } else { none }
    let n = if en { if actual == none { "" } else { actual.name_en } } else { u }
    if has(n) { if units.len() > 1 { [#(i + 1). #n] } else { [#n] } }
  }).filter(x => x != none).join(if en { [; ] } else { [；] })
  let title-info() = {
    row(meta.title, fs: 16pt, weight: "bold", where: center, pp: 24pt, gap: 12pt)
    if has(g("subtitle")) { row([——#g("subtitle")], fs: 16pt, weight: "bold", where: center, pp: 24pt) }
  }
  let identities(mark: []) = {
    if authors.len() > 0 {
      row([#names()#mark], fs: 12pt, weight: "bold", where: center, pp: 20pt)
      if has(unit-line()) { row([（#unit-line()）], fs: 7.5pt, where: center) }
    }
  }
  let info() = {
    if not blind {
      for (label, k) in (("基金项目：", "funding"), ("作者简介：", "author_bio"),
        ("通讯作者：", "corresponding_author"), ("通讯邮箱：", "corresponding_email"),
        ("联系信息：", "author_contact")) {
        if has(g(k)) { row([#label#g(k)]) }
      }
    }
  }
  set footnote(numbering: "①")
  set footnote.entry(gap: 4pt, clearance: 12pt, separator: line(length: 75pt, stroke: .4pt))
  show footnote.entry: set text(size: 7.5pt, top-edge: 7.5pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  if mode == "info" and not meta.is_blind {
    row([稿件信息], fs: 15pt, weight: "bold", where: center, pp: 22pt)
    title-info()
    identities()
    if has(g("title_en")) { row(g("title_en"), font: latin-serif, weight: "bold", where: center) }
    if has(names(en: true)) { row(names(en: true), font: latin-serif, where: center) }
    if has(unit-line(en: true)) { row(unit-line(en: true), font: latin-serif, where: center) }
    info()
  } else {
    if has(g("section")) { row([【#g("section")】], weight: "bold") }
    title-info()
    if authors.len() > 0 {
      let fields = (("收稿日期：", "received"), ("基金项目：", "funding"),
        ("作者简介：", "author_bio"), ("通讯作者：", "corresponding_author"),
        ("通讯邮箱：", "corresponding_email"), ("联系信息：", "author_contact")).filter(pair => has(g(pair.last())))
      let note = fields.map(pair => [#pair.first()#g(pair.last())]).join(parbreak())
      identities(mark: if fields.len() > 0 { footnote(numbering: "*", note) } else { [] })
      if fields.len() > 0 { counter(footnote).update(0) }
    }
    pad(x: 11.7pt, {
      if has(s("abstract")) { row([#strong[摘　要：]#s("abstract")], fs: 9pt) }
      if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")], fs: 9pt) }
    })
    let hnum(..n) = {
      let a = n.pos()
      let b = (a.first() - 1,) + a.slice(1)
      b.map(str).join(".")
    }
    set heading(numbering: hnum)
    show heading: h => context block(width: 100%, sticky: true, above: lead, below: lead, {
      let fs = if h.level == 1 { 12pt } else { 10.5pt }
      set text(font: face, size: fs, weight: "bold", top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead)
      align(left, [#if h.numbering != none { [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body] } else { h.body }])
    })
    set figure(numbering: "1", gap: 4pt)
    set figure.caption(separator: h(.6em))
    show figure.where(kind: image): set figure(supplement: [图])
    show figure.where(kind: table): set figure(supplement: [表])
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure: set block(above: pitch, below: pitch)
    show figure.caption: f => block(width: 100%, sticky: f.position == top, align(center, {
      set text(font: face, size: 9pt, weight: "bold", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
      f
    }))
    set table(align: left + top, inset: (x: 2pt, y: 2.5pt))
    show table: set text(size: 9pt)
    show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    set math.equation(numbering: "(1)", number-align: right)
    s("body")
    if has(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
    if not blind and has(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
    if has(s("notes")) {
      row([注释], weight: "bold")
      row(s("notes"), fs: 9pt)
    }
    if has(s("bibliography")) {
      row([参考文献], weight: "bold")
      if slots.bib_entries.len() > 0 {
        let manual = slots.at("bib_manual", default: none)
        if has(manual) { render-bib(manual, size: 9pt, leading: 4pt) }
        let exact = g("reference_entries").split("\n").map(x => x.split("｜")).filter(x => x.len() == 2 and has(x.last()))
        set text(size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
        set par(first-line-indent: 0pt, hanging-indent: 1em, leading: 4pt)
        let rank(e) = if e.lang in ("zh", "ja", "en", "ru") {
          ("zh", "ja", "en", "ru").position(l => l == e.lang) + 1
        } else { 5 }
        let numeric=slots.bib_entries.any(e=>e.label!=none)
        let ordered=if numeric{slots.bib_entries}else{slots.bib_entries.sorted(key: rank)}
        for e in ordered {
          let edit = exact.find(x => x.first() == e.key)
          let main = if edit != none { text(edit.last()) } else { e.body }
          block(width: 100%, {
            [#if numeric and e.label!=none{e.label;h(.5em)}#main#if e.target != none { label(e.target) }]
          })
        }
      } else {
        render-bib(s("bibliography"), size: 9pt, leading: 4pt, hanging-indent: 1em)
      }
    }
    if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
      row(g("title_en"), fs: 12pt, font: latin-serif, weight: "bold", where: center, pp: 18pt, gap: 12pt)
      if has(g("subtitle_en")) { row(g("subtitle_en"), fs: 12pt, font: latin-serif, weight: "bold", where: center, pp: 18pt) }
      if authors.len() > 0 and has(names(en: true)) { row(names(en: true), fs: 10.5pt, font: latin-serif, where: center) }
      if authors.len() > 0 and has(unit-line(en: true)) { row([(#unit-line(en: true))], fs: 7.5pt, font: latin-serif, where: center) }
      if has(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], font: latin-serif) }
      if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif, fs: 9pt) }
    }
    if has(s("long-abstract")) { row([长摘要：#s("long-abstract")]) }
  }
}
