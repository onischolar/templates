#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: [])
  let blind = meta.is_blind
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let degree = g("degree", default: "academic_master")
  let doctoral = degree.ends-with("doctor")
  let professional = degree.starts-with("professional")
  let level = if doctoral { "博士" } else { "硕士" }
  let degree-cn = "重庆大学" + level + "学位论文"
  let title = meta.title
  let duplex = g("duplex", default: false)
  let single = (left: 35mm, right: 25mm, top: 30mm, bottom: 25mm)
  let geo = if duplex { (inside: 35mm, outside: 25mm, top: 30mm, bottom: 25mm) } else { single }
  let mid(c, n: 16pt, f: zh-sans, step: 30pt) = block(width: 100%, {
    set par(first-line-indent: 0pt, spacing: step - n, leading: step - n, justify: false)
    align(center, text(size: n, top-edge: n, font: f, weight: "bold", c))
  })
  let no-folio(c) = page(paper: "a4", margin: single, header: none, footer: none, numbering: none, c)
  let new() = [#metadata(none)<cqu-chapter-tail>#pagebreak(weak: true)]
  let update(c) = [#metadata(c)<cqu-section-marker>]
  let boundary() = [#metadata(none)<cqu-chapter-tail>#pagebreak(to: "odd", weak: true)]
  let filler(pn) = duplex and query(<cqu-chapter-tail>).any(m => m.location().page() == pn - 1) and query(<cqu-section-marker>).any(m => m.location().page() == pn + 1) and not query(<cqu-section-marker>).any(m => m.location().page() == pn)
  let head = context {
    set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt)
    set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt, justify: false)
    let pn = here().page()
    if filler(pn) { return }
    let marks = query(<cqu-section-marker>).filter(m => m.location().page() <= pn)
    let current = if marks.len() > 0 { marks.last().value } else { [] }
    grid(columns: (auto, 1fr), column-gutter: 12pt, align: (left, right),
      degree-cn, current)
    line(length: 100%, stroke: .45pt)
  }
  let foot(pat) = context if not filler(here().page()) { align(center, text(font: latin-serif, size: 9pt, counter(page).display(pat))) }
  set document(title: title, author: names)
  set text(font: zh-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "zh")
  set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt, justify: true)
  if not blind and g("cover_pdf") != "" { oni-embed-pdf-pages(g("cover_pdf"), pages: (1,)) }
  no-folio({
    v(24pt)
    mid(title, n: 22pt)
    v(26pt)
    mid(degree-cn, n: 26pt)
    mid(if professional { [（专业学位）] } else { [（学术学位）] })
    v(24pt)
    set text(size: 16pt, font: zh-sans, top-edge: 16pt)
    set par(leading: 24pt, spacing: 24pt, first-line-indent: 0pt)
    let row(k, v) = if v != "" { [#k：#v] }
    align(left, pad(left: 35mm, stack(spacing: 13pt,
      if names.len() > 0 { row([学生姓名], names.join("、")) },
      if not blind { row([指导教师], g("supervisor")) },
      if not blind { row([副导师], g("co_supervisor")) },
      if not professional { row([学科门类], g("discipline")) },
      row(if professional { [专业学位类别] } else { [学科名称] }, g("programme")),
      if professional { row([领域], g("specialisation")) },
      row([研究方向], g("research_field")),
      if not blind { row([答辩委员会主席], g("chair")) },
      row([授位时间], g("award_date")),
    )))
  })
  if g("title_en") != "" {
    no-folio({
      v(42pt)
      mid(g("title_en"), n: 22pt, f: latin-serif, step: 28pt)
      v(33pt)
      let form = if doctoral { "Dissertation" } else { "Thesis" }
      let degree-en = if doctoral { if professional { "Doctor of" } else { "Doctor of Philosophy" } } else if professional { "" } else { g("masters_designation_en", default: "Master of Science") }
      set text(font: latin-serif, lang: "en", size: 15pt, top-edge: 15pt)
      set par(first-line-indent: 0pt, leading: 15pt, spacing: 15pt)
      align(center, [
        #form submitted to Chongqing University
        #parbreak()
        for the #if professional { [professional ] }degree of #degree-en
        #if g("programme_en") != "" { if not professional { [ in ] } else if doctoral { [ ] }; g("programme_en") }
        #if not blind and names.len() > 0 {
          parbreak()
          [by #if g("author_en") != "" { g("author_en") } else { names.join(", ") }]
        }
        #if not blind and g("supervisor_en") != "" { parbreak(); [Supervised by #g("supervisor_en")] }
        #if g("award_date_en") != "" { v(22pt); g("award_date_en") }
      ])
    })
  }
  if not blind and g("declaration_pdf") != "" {
    oni-embed-pdf-pages(g("declaration_pdf"), pages: range(1, int(g("declaration_pages", default: 1)) + 1))
  }
  set page(paper: "a4", margin: geo, header: head, header-ascent: 27pt, footer: foot("I"), footer-descent: 8pt, numbering: "I")
  counter(page).update(1)
  if s("abstract") != [] {
    update([摘　要])
    mid([摘　要], step: 20pt)
    v(20pt)
    s("abstract")
    if meta.keywords_list.len() > 0 {
      parbreak()
      set par(first-line-indent: 0pt)
      [*关键词：*#meta.keywords_list.join("；")]
    }
    new()
  }
  if s("abstract-en") != [] {
    update([Abstract])
    mid([Abstract], f: latin-serif, step: 20pt)
    v(20pt)
    set text(font: latin-serif, lang: "en")
    s("abstract-en")
    if meta.keywords_en_list.len() > 0 {
      parbreak()
      set par(first-line-indent: 0pt)
      [*Keywords:* #meta.keywords_en_list.join("; ")]
    }
    new()
  }
  set heading(numbering: "1.1")
  show heading: set text(font: zh-sans, size: 12pt, top-edge: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
  show heading: set block(sticky: true, above: 8pt, below: 6pt)
  show heading.where(level: 1): set text(size: 16pt, top-edge: 16pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 20pt, below: 20pt, sticky: true)
  show heading.where(level: 2): set text(size: 15pt, top-edge: 15pt)
  show heading.where(level: 2): set block(above: 20pt, below: 6pt, sticky: true)
  show heading.where(level: 3): set text(size: 14pt, top-edge: 14pt)
  let parts(c) = if c.func() == [].func() { c.children } else { (c,) }
  let chapter(c) = c.func() == heading and c.at("depth", default: 1) == 1
  let body = parts(slots.body)
  if body.any(chapter) {
    update([目　录]); mid([目　录], step: 20pt); v(20pt)
    show outline.entry: set par(first-line-indent: 0pt, justify: true, leading: 9.5pt, spacing: 9.5pt)
    show outline.entry: set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt)
    show outline.entry.where(level: 1): set par(leading: 6pt, spacing: 6pt)
    show outline.entry.where(level: 1): set text(size: 14pt, top-edge: 14pt, weight: "bold")
    show outline.entry.where(level: 2): set text(weight: "bold")
    outline(title: none, depth: 3, indent: n => (n - 1) * 10.5pt)
    new()
  }
  let list(k, label, kind) = if g(k, default: false) {
    update(label); mid(label, step: 20pt); v(20pt)
    outline(title: none, target: figure.where(kind: kind))
    new()
  }
  list("list_figures", [插图清单], image)
  list("list_tables", [附表清单], table)
  if s("notation") != [] { update([符号说明]); mid([符号说明]); s("notation"); new() }
  if duplex { pagebreak(to: "odd", weak: true) }
  set page(footer: foot("1"), numbering: "1")
  counter(page).update(1)
  set figure.caption(separator: h(.5em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  show figure.where(kind: table): f => {
    let token=("cqu-grad-table-start",f.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table: t => {
      let h = t.children.at(0, default: none)
      if h != none and h.func() == table.header and f.numbering != none and not t.children.any(x => x.func() == table.hline) {
        let label = context {
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page(){
            let n=counter(figure.where(kind:table)).at(f.location()).first()
            align(center,[表 #numbering(f.numbering,n)（续）]);v(4pt)
          }
        }
        table(columns: t.columns, align: t.align, stroke: none,
          table.header(table.cell(colspan: t.columns.len(), inset: 0pt, label),table.hline(stroke: 1pt),..h.children,table.hline(stroke: .5pt)),
          ..t.children.slice(1),table.hline(stroke: 1pt))
      } else { t }
    }
    f
  }
  show table: set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt)
  let render(c,k,pat:"1.1") = {
    set figure(numbering:n=>numbering(pat, calc.max(1,k), n))
    set math.equation(numbering:n=>[(#numbering(pat,calc.max(1,k),n))],supplement:[])
    c
  }
  let reset() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let k = 0
  for c in body {
    if chapter(c) {
      if k > 0 { if duplex { boundary() } else { new() } }
      k += 1
      update([#k #c.body])
      reset()
      c
    } else { render(c,k) }
  }
  let section(label, c) = { new(); update(label); heading(label, numbering: none); c }
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 9.5pt, entry-spacing: 9.5pt))
  }
  if s("appendix") != [] {
    section([附录], {
      set text(size: 10.5pt, top-edge: 10.5pt)
      set par(leading: 9.5pt, spacing: 9.5pt)
      let k = 0
      for c in parts(s("appendix")) {
        if chapter(c) { if k > 0 { new() }; k += 1; reset(); labelled-heading(c,heading(level: 2, numbering: none)[附录 #numbering("A",k)　#c.body]) }
        else { render(c,k,pat:"A1") }
      }
    })
  }
  if not blind and s("publications") != [] { section([攻读学位期间取得的创新成果], s("publications")) }
  if not blind and s("dataset") != [] { section([学位论文数据集], s("dataset")) }
  if not blind and s("acknowledgements") != [] { section([致谢], s("acknowledgements")) }
}
