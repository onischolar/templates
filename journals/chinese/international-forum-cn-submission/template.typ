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
  set footnote(numbering: page-footnotes("①"))
  let present(x) = x not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let writers = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: writers.map(a => a.name))
  // The guide does not prescribe finished trim dimensions. Use normal A4 for submission.
  set page(paper: "a4", margin: (x: 27mm, top: 24mm, bottom: 25mm), numbering: "1", number-align: center+bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 7pt, spacing: 7pt, justify: true)

  // Native page footnotes with circled signs; funding is a separate star note.
  let has-funding = not meta.is_blind and present(value("funding"))
  set footnote.entry(separator: line(length: 36%, stroke: .4pt), clearance: 12pt, indent: 0pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  let title-row(c, face: zh-serif, size: 12pt, weight: "regular", at: center, pitch: 19pt, gap: 8pt, sticky: false) = {
    block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
      set text(font: face, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: at == left)
      align(at, c)
    })
  }
  title-row([#meta.title#if has-funding {footnote(numbering: _ => [\*], value("funding"))}], face: zh-strong, size: 22pt, pitch: 30pt, gap: 17pt, sticky: true)
  counter(footnote).update(0)
  if writers.len() > 0 {
    title-row(writers.map(a => a.name).join("　"), face: zh-kai, size: 14pt, pitch: 22pt, gap: 18pt)
  }
  let abstract-row(label, content) = {
    if present(content) {
      block(width: 100%, above: 0pt, below: 3pt, {
        set text(font: zh-kai, size: 11pt)
        set par(first-line-indent: (amount: 1.5em, all: true), leading: 7pt, spacing: 7pt, justify: true)
        [#text(font: zh-strong)[【#label】]#content]
      })
    }
  }
  abstract-row("内容提要", part("abstract"))
  if meta.keywords_list.len() > 0 { abstract-row("关键词", meta.keywords_list.join("；")) }
  if not meta.is_blind {
    let author-info = if present(value("author_bio")) { value("author_bio") } else {
      writers.map(a => {
        let units = a.at("affiliation_list", default: ()).map(u => u.name).filter(present).dedup()
        [#a.name#if units.len() > 0 {[，#units.join("、")]}]
      }).join("；")
    }
    abstract-row("作者简介", author-info)
    abstract-row("通信信息", value("contact"))
  }
  if present(value("publication_doi")) { abstract-row("DOI", value("publication_doi")) }
  let codes = ()
  for (key, label) in (("clc","中图分类号"),("document_code","文献标识码"),("article_number","文章编号")) {
    if present(value(key)) { codes.push([#text(font: zh-strong)[【#label】]#value(key)]) }
  }
  if codes.len() > 0 { title-row(codes.join(h(.5em)), face: zh-kai, size: 11pt, at: left, pitch: 18pt, gap: 9pt) }

  set heading(numbering: (..n) => {
    let p = n.pos()
    if p.len() == 1 { numbering("一、",p.last()) }
    else if p.len() == 2 { numbering("（一）",p.last()) }
    else if p.len() == 3 { numbering("1.",p.last()) }
    else { numbering("(1)",p.last()) }
  })
  show heading: set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
  show heading: set block(above: 8pt, below: 7pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-kai, size: 14pt, weight: "regular")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(font: zh-strong, size: 12pt)
  set figure(numbering: "1")
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind:image): set figure(supplement: [图])
  show figure.where(kind:table): set figure(supplement: [表])
  show figure.where(kind:image): set figure.caption(position: bottom)
  show figure.where(kind:table): set figure.caption(position: top)
  set figure.caption(separator: h(.8em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show: oni-caption-en-above

  part("body")
  if present(part("appendix")) {
    render-appendix(part("appendix"))
  }
  if not meta.is_blind and present(part("acknowledgements")) {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  if not meta.is_blind and present(part("biography")) {
    heading(numbering: none)[作者简介]
    part("biography")
  }
  // The current journal uses footnotes, not a generated bibliography.
  if present(part("bib_manual")) {
    heading(numbering: none)[参考资料]
    render-bib(part("bib_manual"), size: 10.5pt, leading: 5pt)
  }
  if present(value("title_en")) or present(part("abstract-en")) or meta.keywords_en_list.len() > 0 {
    pagebreak(weak: true)
    if present(value("title_en")) {
      title-row(value("title_en"), face: latin-serif, size: 17pt, weight: "bold", pitch: 24pt, gap: 15pt, sticky: true)
    }
    if writers.len() > 0 {
      title-row(writers.map(a => {
        let en = a.at("name_en", default: "")
        if present(en) { en } else { a.name }
      }).join(", "), face: latin-serif, size: 12pt, pitch: 19pt)
    }
    if present(part("abstract-en")) { title-row([#strong[Abstract:] #part("abstract-en")], face: latin-serif, at: left, pitch: 19pt) }
    if meta.keywords_en_list.len() > 0 { title-row([#strong[Keywords:] #meta.keywords_en_list.join("; ")], face: latin-serif, at: left, pitch: 19pt) }
  }
}
