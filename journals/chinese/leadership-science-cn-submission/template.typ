#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let author-names = if named { meta.authors.map(a => a.name) } else { () }
  let plain(x, font: zh-serif, size: 12pt, align-to: left, weight: "regular", indent: 24pt, pitch: 25pt) = {
    block(width: 100%, {
      set text(font: font, size: size, weight: weight, top-edge: 1em, bottom-edge: 0pt, fill: black)
      set par(first-line-indent: 0pt, justify: align-to == left, leading: pitch - size, spacing: pitch - size)
      if align-to == left { h(indent); x } else { align(align-to, x) }
    })
  }
  set document(title: meta.title, author: author-names)
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm))
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(leading: 13pt, spacing: 13pt, first-line-indent: (amount: 24pt, all: true), justify: true)
  plain(meta.title, font: zh-serif, size: 16pt, weight: "bold", align-to: center, indent: 0pt)
  if has(get("subtitle")) {
    plain([——#get("subtitle")], font: zh-fangsong, size: 15pt, align-to: center, indent: 0pt)
  }
  if author-names.len() > 0 {
    v(25pt)
    plain(author-names.join([　]), font: zh-kai, size: 14pt, align-to: center, indent: 0pt)
  }
  v(25pt)
  let front(label, body) = if has(body) {
    plain([【#label】 #body], font: zh-fangsong)
  }
  front([摘要], slot("abstract"))
  if meta.keywords_list.len() > 0 { front([关键词], meta.keywords_list.join("；")) }
  if named {
    if has(get("author_bio")) { front([作者简介], get("author_bio")) }
    else {
      let rows = meta.authors.map(a => {
        let units = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
        if units.len() > 0 { [#a.name，#units.join("、")] } else { [] }
      }).filter(has)
      if rows.len() > 0 { front([作者简介], rows.join([；])) }
    }
    front([基金项目], get("funding"))
  }
  front([中图分类号], get("classification"))
  if has(slot("abstract")) or meta.keywords_list.len() > 0 { v(25pt) }
  set heading(numbering: (..ns) => {
    let level = ns.pos().len()
    let n = ns.pos().last()
    if level == 1 { numbering("一、", n) }
    else if level == 2 { numbering("（一）", n) }
    else if level == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }, supplement: [节])
  show heading: set text(size: 12pt, weight: "bold", hyphenate: false)
  show heading: set par(first-line-indent: (amount: 24pt, all: true), justify: false, leading: 13pt, spacing: 13pt)
  show heading: set block(above: 13pt, below: 13pt, sticky: true)
  show heading.where(level: 2): set text(font: zh-kai, weight: "regular")
  show heading.where(level: 3): set text(font: zh-strong)
  show heading.where(level: 4): set text(font: zh-serif, weight: "regular")
  show heading: hd => pad(left: 24pt, hd)
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 13pt, below: 13pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(size: 12pt, font: zh-serif)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
  show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(center, cap))
  show table.cell: set text(size: 12pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  let note-count = counter("leadership-note")
  let note-anchor(n) = label("leadership-note-" + str(n))
  let note-symbol(n) = numbering("①", n)
  let note-show(n) = {
    note-count.step()
    context {
      let i = note-count.get().first()
      super(link(note-anchor(i), note-symbol(i)))
      [#metadata((number: i, body: n.body)) <leadership-endnote>]
    }
  }
  let contains-note(c) = {
    if c.func() == footnote { true }
    else if c.has("children") { c.children.any(contains-note) }
    else if c.has("body") { contains-note(c.body) }
    else { false }
  }
  let strip-notes(c) = {
    if c.func() == footnote { note-show(c) }
    else if c.func() == [].func() { c.children.map(strip-notes).join() }
    else if not contains-note(c) { c }
    else if c.func() == par { par(strip-notes(c.body)) }
    else if c.func() == strong { strong(strip-notes(c.body)) }
    else if c.func() == emph { emph(strip-notes(c.body)) }
    else if c.func() == quote { quote(block: c.block, strip-notes(c.body)) }
    else if c.func() == link { link(c.dest, strip-notes(c.body)) }
    else if c.func() == list.item { list.item(strip-notes(c.body)) }
    else if c.func() == enum.item {
      if c.fields().at("number", default: none) == none { enum.item(strip-notes(c.body)) }
      else { enum.item(c.number, strip-notes(c.body)) }
    }
    else if c.func() == list { list(..c.children.map(strip-notes), tight: c.tight) }
    else if c.func() == enum { enum(..c.children.map(strip-notes), tight: c.tight) }
    else { c }
  }
  show footnote: n => note-show(n)
  show table.cell: c => if contains-note(c.body) { strip-notes(c.body) } else { c }
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  strip-notes(slot("body"))
  if has(slot("appendix")) {
    let app-label = [附录]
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
    strip-notes(app)
  }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    strip-notes(slot("acknowledgements"))
  }
  let end-head(x) = block(width: 100%, above: 25pt, below: 13pt, sticky: true, pad(left: 24pt, text(font: zh-fangsong, weight: "bold", size: 12pt, x)))
  context {
    let notes = query(<leadership-endnote>)
    if notes.len() > 0 {
      end-head([注释：])
      set text(font: zh-fangsong, size: 12pt)
      set par(first-line-indent: 0pt, hanging-indent: 1.5em, leading: 13pt, spacing: 13pt)
      for n in notes {
        let i = n.value.number
        [#metadata(none)#note-anchor(i)#link(n.location(), note-symbol(i)) #n.value.body]
        parbreak()
      }
    }
  }
  if has(slot("bib_manual")) or slots.at("bib_entries", default: ()).len() > 0 {
    end-head([参考文献：])
    set text(font: zh-fangsong, size: 12pt)
    set par(first-line-indent: 0pt, hanging-indent: 0pt, leading: 13pt, spacing: 13pt)
    if has(slot("bib_manual")) {
      render-bib(slot("bib_manual"), size: 12pt, leading: 13pt, entry-spacing: 13pt)
    }
    for e in slots.at("bib_entries", default: ()) {
      let line = par([#h(24pt)#if e.label != none { [#e.label ] }#e.body])
      if e.at("target", default: none) != none { [#line#label(e.target)] } else { line }
    }
  } else if has(slot("bibliography")) {
    end-head([参考文献：])
    set text(font: zh-fangsong, size: 12pt)
    render-bib(slot("bibliography"), size: 12pt, leading: 13pt, entry-spacing: 13pt)
  }
  if named and has(get("contact")) {
    v(13pt)
    front([联系方式], get("contact"))
  }
}
