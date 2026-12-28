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
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).dedup()
  let en-unit(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let leading = 5.25pt
  let frame = (paper: "a4", margin: (x: 31.75mm, y: 25.4mm), numbering: "1", header: none)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(..frame, columns: 2)
  set columns(gutter: 21pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: leading, spacing: leading, justify: true)
  let line(c, size: 9pt, font: zh-serif, weight: "regular", where: left, gap: 3pt, pitch: 15pt) = block(width: 100%, above: gap, below: gap, align(where, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: where == left)
    c
  }))
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if units.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(units.position(n => n == u.name) + 1)).dedup().join(",")) }
  ]).join(if en { [, ] } else { [，] })
  let unit-line(en: false) = units.enumerate().filter(((i,n)) => not en or en-unit(n) != none).map(((i,n)) => [
    #if units.len() > 1 { [#(i+1). ] }#if en { en-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let front = block(width: 100%, {
    line(meta.title, size: 22pt, font: zh-sans, weight: "bold", where: center, pitch: 28pt, gap: 8pt)
    if authors.len() > 0 { line(byline(), size: 12pt, font: zh-fangsong, where: center, pitch: 20pt) }
    if units.len() > 0 { line([（#unit-line()）], where: center, pitch: 16pt) }
    if s("abstract") != [] { line([#text(font: zh-sans, weight: "bold")[摘要：]#s("abstract")], pitch: 12pt) }
    if meta.keywords_list.len() > 0 { line([#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("；")], pitch: 12pt) }
    if g("classification") != "" { line([#strong[中图分类号：]#g("classification")], pitch: 12pt) }
    if g("document_code") != "" { line([#strong[文献标识码：]#g("document_code")], pitch: 12pt) }
    if g("article_number") != "" { line([#strong[文章编号：]#g("article_number")], pitch: 12pt) }
  })
  context {
    if measure(front, width: 146.5mm).height > 560pt {
      set page(..frame, columns: 1)
      front
    } else { place(top, scope: "parent", float: true, clearance: 12pt, front) }
  }
  let body = s("body")
  let first = body.fields().at("children", default: (body,)).find(x => x.func() == heading and x.at("depth", default: 1) == 1)
  let intro = first != none and first.body == [引言]
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro { n.at(0) -= 1 }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-sans, weight: "bold", size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading.where(level: 4): set text(font: zh-serif, weight: "regular")
  show heading: set block(above: leading, below: leading, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: leading)
  set figure(gap: leading, numbering: "1")
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(0.7em))
  show figure.caption: set text(font: zh-sans, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption: set block(width: 100%, sticky: true)
  show table: set text(size: 9pt)
  set table(align: left + top, inset: (x: 3pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if s("appendix") != [] { render-appendix(s("appendix")) }
  if not meta.is_blind and s("acknowledgements") != [] { heading(numbering: none)[致谢]; s("acknowledgements") }
  if s("bibliography") not in ([], none) or s("bib_manual") not in ([], none) {
    block(sticky: true, text(font: zh-sans, size: 9pt, weight: "bold")[参考文献：])
    if s("bibliography") not in ([], none) {
      render-bib(s("bibliography"), size: 9pt, leading: 4pt, entry-spacing: 4pt)
    } else {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
      s("bib_manual")
    }
  }
  let en-front = block(width: 100%, {
    if g("title_en") != "" { line(g("title_en"), size: 17pt, font: latin-serif, weight: "bold", where: center, pitch: 23pt) }
    if authors.any(a => a.at("name_en", default: "") != "") { line(byline(en: true), size: 10pt, font: latin-serif, pitch: 15pt) }
    if units.any(n => en-unit(n) != none) { line([(#unit-line(en: true))], size: 10pt, font: latin-serif, pitch: 15pt) }
    if s("abstract-en") != [] { line([#strong[Abstract: ]#s("abstract-en")], size: 10pt, font: latin-serif, pitch: 15pt) }
    if meta.keywords_en_list.len() > 0 { line([#strong[Key words: ]#meta.keywords_en_list.join("; ")], size: 10pt, font: latin-serif, pitch: 15pt) }
    if not meta.is_blind {
      for (k, label) in (("funding", "基金项目："), ("received_date", "收稿日期："), ("author_bio", "作者简介："), ("corresponding_bio", "通信作者：")) {
        if g(k) != "" { line([#strong(label)#g(k)], font: zh-kai, pitch: 13pt) }
      }
    }
  })
  if g("title_en") != "" or s("abstract-en") != [] or meta.keywords_en_list.len()>0 or (not meta.is_blind and (g("funding") != "" or g("author_bio") != "" or g("corresponding_bio") != "" or g("received_date") != "")) {
    set page(..frame, columns: 1)
    en-front
  }
}
