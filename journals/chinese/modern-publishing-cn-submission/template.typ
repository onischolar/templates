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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/GB-T-7714%E2%80%942015%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%8C%E5%8D%8A%E8%A7%92%E7%AC%A6%E5%8F%B7%EF%BC%8C%E5%A7%93%E5%90%8D%E4%B8%8D%E5%A4%A7%E5%86%99%EF%BC%8C%E6%97%A0URL%EF%BC%8C%E6%97%A0DOI%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%89/GB-T-7714%E2%80%942015%EF%BC%88%E6%B3%A8%E9%87%8A%EF%BC%8C%E5%8F%8C%E8%AF%AD%EF%BC%8C%E5%8D%8A%E8%A7%92%E7%AC%A6%E5%8F%B7%EF%BC%8C%E5%A7%93%E5%90%8D%E4%B8%8D%E5%A4%A7%E5%86%99%EF%BC%8C%E6%97%A0URL%EF%BC%8C%E6%97%A0DOI%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%89.csl")
  let emit-auto = other-style and slots.bib_entries.len()>0
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let people = authors.map(a => {
    let units = a.at("affiliation_list", default: ()).map(u => u.name).filter(has)
    let role = a.at("title", default: "")
    let info = (a.name, units.join("、"), role).filter(has)
    info.join("，")
  }).join("；")
  let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let lead = 6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  block(width: 100%, below: 12pt, {
    set text(font: zh-strong, size: 16pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    align(center, meta.title)
  })
  if has(people) {
    block(width: 100%, below: lead, {
      set text(font: zh-kai, size: 12pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, [（#people）])
    })
  }
  let field(label, t, family: zh-serif) = if has(t) {
    block(width: 100%, {
      set text(font: family, size: 12pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#text(font: zh-strong, weight: "bold", label)#t]
    })
  }
  field([内容摘要：], slot("abstract"))
  if named and has(get("funding")) { field([项目信息：], get("funding")) }
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  v(8pt)
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): it => pad(left: 24pt, it)
  show heading.where(level: 3): set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 3): it => pad(left: 24pt, it)
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-kai, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  let notes = counter("modern-publishing-note")
  let anchor(i) = label("mp-note-" + str(i))
  let mark(i) = if i <= 9 { numbering("①", i) } else { str(i) }
  let note(n) = {
    notes.step()
    context {
      let i = notes.get().first()
      super(link(anchor(i), mark(i)))
      [#metadata((index: i, content: n.body))<mp-note>]
    }
  }
  let contains-note(c) = {
    if c.func() == footnote { true }
    else if c.has("children") { c.children.any(contains-note) }
    else if c.has("body") { contains-note(c.body) }
    else { false }
  }
  let rewrite(c) = {
    if c.func() == footnote { note(c) }
    else if c.func() == [].func() { c.children.map(rewrite).join() }
    else if not contains-note(c) { c }
    else if c.func() == par { par(rewrite(c.body)) }
    else if c.func() == strong { strong(rewrite(c.body)) }
    else if c.func() == emph { emph(rewrite(c.body)) }
    else if c.func() == link { link(c.dest, rewrite(c.body)) }
    else if c.func() == quote { quote(block: c.block, rewrite(c.body)) }
    else if c.func() == list.item { list.item(rewrite(c.body)) }
    else if c.func() == enum.item {
      if c.at("number", default: none) == none { enum.item(rewrite(c.body)) }
      else { enum.item(c.number, rewrite(c.body)) }
    }
    else if c.func() == list { list(..c.children.map(rewrite), tight: c.tight) }
    else if c.func() == enum { enum(..c.children.map(rewrite), tight: c.tight) }
    else { c }
  }
  {
    show footnote: note
    show table.cell: c => if contains-note(c.body) { rewrite(c.body) } else { c }
    rewrite(slot("body"))
    if has(slot("appendix")) {
      render-appendix(rewrite(slot("appendix")))
    }
    if named and has(slot("acknowledgements")) {
      heading(numbering: none)[致谢]
      rewrite(slot("acknowledgements"))
    }
  }
  let head(t) = block(width: 100%, above: 12pt, below: lead, sticky: true, text(font: zh-strong, weight: "bold", t))
  context {
    let collected = query(<mp-note>)
    if collected.len() > 0 or (not emit-auto and has(slot("bib_manual"))) {
      head([注释：])
      set text(font: zh-serif, size: 10.5pt)
      set par(first-line-indent: 0pt, hanging-indent: 18pt, leading: 5pt, spacing: 5pt)
      for n in collected {
        let i = n.value.index
        [#metadata(none)#anchor(i)#link(n.location(), mark(i)) #n.value.content]
        parbreak()
      }
      if not emit-auto and has(slot("bib_manual")) { render-bib(slot("bib_manual"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt) }
    }
  }
  if emit-auto { parbreak(); slots.at("bibliography", default: none) }
  if named {
    field([作者简介：], get("author_bio"), family: zh-kai)
    if has(get("contact")) { field([联系方式：], get("contact")) }
    else if has(emails) { field([电子邮箱：], emails) }
  }
}
