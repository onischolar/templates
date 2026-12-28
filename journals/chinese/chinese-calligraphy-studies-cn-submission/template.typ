#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if get("include_bibliography") != true and l.dest in targets { l.body } else { l }
  set footnote(numbering: "[1]")
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 28mm, numbering: "1", number-align: center)
  set text(font: zh-serif, size: 12pt, lang: "zh", region: "TW", top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: (amount: 24pt, all: true), leading: 9pt, spacing: 9pt, justify: true)
  block(width: 100%, below: 13pt, align(center, text(font: zh-serif, size: 17pt, weight: "bold", meta.title)))
  if authors.len() > 0 {
    block(width: 100%, below: 13pt, align(center, text(size: 12pt, authors.map(a => a.name).join([　]))))
  }
  let front(label, body, font: zh-serif, language: "zh", sticky: false) = if has(body) {
    block(width: 100%, sticky: sticky, {
      set text(font: font, size: 11pt, lang: language)
      set par(leading: 7pt, spacing: 7pt, first-line-indent: 0pt)
      strong(label)
      h(0.4em)
      body
    })
  }
  if has(slot("abstract")) {
    block(width: 100%, below: 7pt, {
      set text(size: 11pt)
      set par(leading: 7pt, spacing: 7pt, first-line-indent: 0pt)
      strong[内容提要：]
      parbreak()
      slot("abstract")
    })
  }
  if meta.keywords_list.len() > 0 { front([關鍵詞：], meta.keywords_list.join("　")) }
  if has(slot("abstract")) or meta.keywords_list.len() > 0 { v(11pt) }
  set heading(numbering: (..numbers) => {
    let h = numbers.pos()
    let n = h.last()
    if h.len() == 1 { numbering("一、", n) }
    else if h.len() == 2 { numbering("（一）", n) }
    else if h.len() == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }, supplement: [節])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 9pt, spacing: 9pt)
  show heading: set block(above: 12pt, below: 9pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [圖])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: 9pt, below: 9pt)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(center, cap))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
  if has(slot("appendix")) {
    let app-label = [附錄]
    let app = slot("appendix")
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
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致謝]
    slot("acknowledgements")
  }
  if has(slot("bib_manual")) or get("include_bibliography") == true {
    let entries = slots.at("bib_entries", default: ())
    if has(slot("bib_manual")) or entries.len() > 0 {
      heading(numbering: none)[參考文獻]
      set text(font: zh-serif, size: 10.5pt)
      set par(first-line-indent: 0pt, hanging-indent: 14pt, leading: 5pt, spacing: 5pt)
      if has(slot("bib_manual")) {
        render-bib(slot("bib_manual"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
      }
      if get("include_bibliography") == true {
        for e in entries {
          let line = par(e.body)
          if e.at("target", default: none) != none { [#line#label(e.target)] } else { line }
        }
      }
    }
  }
  if named {
    let units = authors.map(a => a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)).flatten().dedup()
    if units.len() > 0 { front([單位：], units.join("；")) }
    front([作者簡介：], get("author_bio"))
    front([聯絡方式：], get("contact"))
    front([項目資助：], get("funding"))
  }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(14pt)
    if has(meta.at("title_en", default: "")) {
      block(width: 100%, below: 5pt, sticky: true, align(center, text(font: latin-serif, size: 13pt, lang: "en", weight: "bold", meta.title_en)))
    }
    if authors.len() > 0 {
      let names = authors.map(a => a.at("name_en", default: "")).filter(has)
      if names.len() > 0 {
        block(width: 100%, below: 6pt, sticky: true, align(center, text(font: latin-serif, size: 11pt, lang: "en", names.join(", "))))
      }
    }
    front([Abstract:], slot("abstract-en"), font: latin-serif, language: "en", sticky: meta.keywords_en_list.len() > 0)
    if meta.keywords_en_list.len() > 0 { front([Key words:], meta.keywords_en_list.join("; "), font: latin-serif, language: "en") }
  }
}
