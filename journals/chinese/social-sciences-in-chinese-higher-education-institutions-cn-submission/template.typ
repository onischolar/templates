#import "/__oni__/prelude.typ": *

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
  let has(x) = x not in (none, "", [], [ ])
  let param(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let names = affiliations.map(x => x.name).filter(has).dedup()
  set document(title: meta.title, author: people.map(x => x.name))
  set page(paper: "a4", margin: (x: 27mm, y: 25mm), numbering: "1", number-align: bottom+center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let line-block(b, face: zh-serif, fs: 12pt, weight: "regular", al: left, gap: 6pt, keep: false) = block(width: 100%, below: gap, sticky: keep, {
    set text(font: face, size: fs, weight: weight)
    set par(first-line-indent: 0pt, leading: fs/2, spacing: fs/2, justify: al == left)
    align(al, b)
  })
  let author-text(person, en: false) = {
    let translated = person.at("name_en", default: "")
    if en and has(translated) { translated } else { person.name }
    let used = person.at("affiliation_list", default: ()).map(x => x.name).filter(x => x in names).dedup()
    if names.len() > 1 and used.len() > 0 {
      super(used.map(x => str(names.position(n => n == x) + 1)).join(","))
    }
  }
  let unit-text(en: false) = {
    let parts = ()
    for (i, name) in names.enumerate() {
      let original = affiliations.find(x => x.name == name and has(x.at("name_en", default: "")))
      let display = if en { if original != none { original.name_en } } else { name }
      if has(display) {
        parts.push(if names.len() > 1 { [#(i+1). #display] } else { display })
      }
    }
    parts.join(if en { "; " } else { "；" })
  }
  line-block(meta.title, face: zh-strong, fs: 20pt, weight: "bold", al: center, gap: 15pt, keep: true)
  if has(param("subtitle")) {
    line-block([——#param("subtitle")], fs: 14pt, al: center, gap: 12pt, keep: true)
  }
  if people.len() > 0 {
    line-block(people.map(x => author-text(x)).join("　"), face: zh-kai, fs: 14pt, al: center, gap: 10pt)
    if names.len() > 0 {
      line-block([（#unit-text()）], fs: 10.5pt, al: center, gap: 10pt)
    }
  }
  if has(slot("abstract")) {
    line-block([#strong[摘　要：]#slot("abstract")], fs: 11pt, gap: 6pt)
  }
  if meta.keywords_list.len() > 0 {
    line-block([#strong[关键词：]#meta.keywords_list.join("；")], fs: 11pt, gap: 12pt)
  }
  let identities = ()
  if not meta.is_blind {
    for (k, title) in (("author_bio", "作者简介："), ("funding", "基金项目："), ("contact_address", "联系方式："), ("corresponding_info", "补充联系方式：")) {
      if has(param(k)) { identities.push([#title#param(k)]) }
    }
  }
  if identities.len() > 0 {
    context {
      let note = block(width: 100%, {
        line(length: 33%, stroke: .5pt)
        for item in identities { line-block(item, fs: 9pt, gap: 3pt) }
      })
      if measure(note, width: 156mm).height < 55mm {
        place(bottom, float: true, clearance: 8pt, note)
      } else { note }
    }
  }
  // The editor requires a fresh sequence on every page.
  set footnote.entry(separator: line(length: 33%, stroke: .5pt), clearance: 9pt, indent: 0pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set heading(numbering: (..args) => {
    let ns = args.pos()
    if ns.len() > 0 {
      let n = ns.last()
      if ns.len() == 1 { numbering("一、", n) }
      else if ns.len() == 2 { [（#numbering("一",n)）] }
      else if ns.len() == 3 { [#n.] }
      else { [(#n)] }
    }
  })
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 8pt, below: 8pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set block(inset: (left: 2em))
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show: oni-figures.with(layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 5pt, align(center, p.captions))
      align(center, p.body)
    } else {
      align(center, p.body)
      align(center, p.captions)
    }
    if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: .85em, p.note))) }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  if has(slot("body")) { slot("body") }
  if has(slot("appendix")) {
    render-appendix(slot("appendix"))
  }
  if not meta.is_blind and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bib_manual")) {
    heading(numbering: none)[参考文献]
    slot("bib_manual")
  }
  if has(param("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if has(param("title_en")) {
      line-block(param("title_en"), face: latin-serif, fs: 14pt, weight: "bold", al: center, keep: true, gap: 8pt)
    }
    if people.len() > 0 {
      line-block(people.map(x => author-text(x, en: true)).join(", "), face: latin-serif, fs: 11pt, al: center)
      let org = unit-text(en: true)
      if has(org) { line-block(org, face: latin-serif, fs: 10.5pt, al: center) }
    }
    if has(slot("abstract-en")) {
      line-block([#strong[Abstract: ]#slot("abstract-en")], face: latin-serif, fs: 11pt)
    }
    if meta.keywords_en_list.len() > 0 {
      line-block([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], face: latin-serif, fs: 11pt)
    }
  }
}
