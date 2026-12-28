#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(key) = meta.at(key, default: "")
  let s(key) = slots.at(key, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let aa = if named { meta.authors } else { () }
  let raw = aa.map(a => a.affiliation_list).flatten()
  let units = raw.map(u => u.name).filter(has).dedup()
  let translate(name) = {
    let u = raw.find(u => u.name == name and has(u.at("name_en", default: none)))
    if u != none { u.name_en }
  }
  let by(a, en: false) = {
    let ids = a.affiliation_list.map(u => u.name).filter(u => u in units)
      .dedup().map(u => str(units.position(v => v == u) + 1))
    let n = if en { a.name_en } else { a.name }
    [#n#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }
  let row(body, font: zh-serif, size: 10.5pt, pitch: 17pt, where: left,
    weight: "regular", above: 0pt, below: 0pt, sticky: false) = {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(0pt, pitch - size),
        spacing: calc.max(0pt, pitch - size), justify: where == left)
      align(where, body)
    })
  }
  set document(title: meta.title, author: aa.map(a => a.name))
  set page(paper: "a4", margin: (x: 65.2pt, top: 79.4pt, bottom: 72pt),
    header-ascent: 8pt, header: context {
      let n = counter(page).get().first()
      if n > 1 {
        set text(font: zh-serif, size: 7.5pt)
        set par(first-line-indent: 0pt)
        grid(columns: (1fr, 5fr, 1fr), align: (left, center, right),
          if calc.even(n) { str(n) } else { [] },
          if calc.even(n) { [中 国 造 船] } else { meta.title },
          if calc.odd(n) { str(n) } else { [] })
        line(length: 100%, stroke: .45pt)
      }
    })
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6.5pt, spacing: 6.5pt, justify: true)
  row(grid(columns: (1fr, 3fr, 1fr), align: (left, center, right),
    if has(g("volume")) and has(g("issue")) { [第#g("volume")卷 第#g("issue")期] } else { [] },
    [中 国 造 船],
    if has(g("volume")) and has(g("issue")) { text(font: latin-serif)[Vol. #g("volume") No. #g("issue")] } else { [] }),
    size: 7.5pt, pitch: 12pt)
  row(grid(columns: (1fr, 3fr, 1fr), align: (left, center, right),
    if has(g("year")) and has(g("month")) { [#g("year")年#g("month")月] } else { [] },
    text(font: latin-serif)[SHIPBUILDING OF CHINA], []), size: 7.5pt, pitch: 12pt)
  line(length: 100%, stroke: .65pt)
  if has(g("article_number")) { row([文章编号：#g("article_number")], size: 9pt, above: 6pt) }
  row(meta.title, font: zh-strong, size: 22pt, pitch: 28pt,
    where: center, above: 16pt, below: 14pt, sticky: true)
  if aa.len() > 0 {
    row(aa.map(a => by(a)).join("，"), font: zh-kai, size: 12pt,
      where: center, below: 8pt, sticky: true)
  }
  if units.len() > 0 {
    let form = units.enumerate().map(((i,u)) =>
      [#if units.len() > 1 { [#(i + 1). ] }#u]).join("；")
    row([(#form)], font: zh-kai, size: 9pt, where: center, below: 17pt, sticky: true)
  }
  if has(s("abstract")) {
    row([摘　要], font: zh-strong, size: 12pt, where: center, below: 8pt, sticky: true)
    block(width: 100%, inset: (x: 21pt), {
      set text(font: zh-fangsong, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
      set par(leading: 8pt, spacing: 8pt, first-line-indent: (amount: 2em, all: true))
      s("abstract")
    })
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, inset: (x: 21pt), row([#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")],
      font: zh-fangsong, size: 9pt, above: 8pt))
  }
  let misc = (("中图分类号：","clc"), ("文献标识码：","document_code"), ("DOI：","doi"))
    .filter(((l,k)) => has(g(k)))
  if misc.len() > 0 {
    row(misc.map(((l,k)) => [#text(font: zh-strong,l)#g(k)]).join([#h(1em)]),
      font: zh-fangsong, size: 9pt, above: 8pt, below: 8pt)
  }
  let firstnotes = (
    if has(g("received")) { [收稿日期：#g("received")] } else { [] },
    if named and has(g("funding")) { [基金项目：#g("funding")] } else { [] }
  ).filter(has)
  if firstnotes.len() > 0 {
    place(bottom, float: true, clearance: 12pt,
      block(width: 100%, {
        line(length: 35%, stroke: .5pt)
        row(firstnotes.join(linebreak()), size: 9pt, pitch: 12pt)
      }))
  }
  set footnote.entry(clearance: 14pt, gap: 3pt)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set heading(numbering: (..n) => {
    let ns = n.pos()
    numbering("1.1", ns.first() - 1, ..ns.slice(1))
  })
  show heading: set block(sticky: true, above: 8.2pt, below: 8.2pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(font: zh-strong, size: 14pt, weight: "regular")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "regular")
  show heading.where(level: 3): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(center, c))
  set table(align: left + top, inset: (x: 2pt, y: 2.5pt))
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set math.equation(numbering: "(1)", number-align: end)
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
  if named and has(s("acknowledgements")) { heading(numbering: none)[致谢]; s("acknowledgements") }
  if has(s("bibliography")) {
    heading(numbering: none)[参 考 文 献]
    render-bib(s("bibliography"), size: 9pt, leading: 7pt, entry-spacing: 7pt)
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if has(g("title_en")) {
      row(g("title_en"), font: latin-serif, size: 16pt, pitch: 23pt,
        where: center, weight: "bold", above: 17pt, below: 12pt, sticky: true)
    }
    let en = aa.filter(a => has(a.at("name_en", default: none)))
    if en.len() > 0 {
      row(en.map(a => by(a, en: true)).join(", "), font: latin-serif,
        size: 12pt, where: center, below: 8pt, sticky: true)
    }
    let eu = units.enumerate().filter(((i,u)) => has(translate(u)))
    if eu.len() > 0 {
      let form = eu.map(((i,u)) => [#if units.len() > 1 { [#(i + 1). ] }#translate(u)]).join("; ")
      row([(#form)], font: latin-serif, size: 9pt, where: center, below: 14pt, sticky: true)
    }
    if has(s("abstract-en")) {
      row([#strong[Abstract] #s("abstract-en")], font: latin-serif,
        size: 10.5pt, pitch: 17pt, sticky: meta.keywords_en_list.len() > 0)
    }
    if meta.keywords_en_list.len() > 0 {
      row([#strong[Key words:] #meta.keywords_en_list.join("; ")], font: latin-serif)
    }
  }
  if named and (has(g("author_bios")) or has(g("correspondence"))) {
    row([作者简介], font: zh-strong, above: 14pt, sticky: true)
    if has(g("author_bios")) { row(g("author_bios"), size: 9pt) }
    if has(g("correspondence")) { row([*通讯作者：*#g("correspondence")], size: 9pt) }
  }
}
