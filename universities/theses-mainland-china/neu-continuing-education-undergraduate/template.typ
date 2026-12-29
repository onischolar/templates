#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let g(k) = meta.at(k, default: "")
  let paper-margins = (top: 3cm, bottom: 2cm, left: 2.2cm, right: 1.8cm)
  let fresh() = pagebreak(weak: true)
  let pieces(c) = if c.func() == [].func() { c.children } else { (c,) }
  let at-top(c, size: 16pt, weight: "regular") = align(center, {
    set text(font: zh-serif, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 7pt, spacing: 0pt, justify: false)
    c
  })
  let folio(pattern) = context align(center, text(font: latin-serif, size: 10.5pt,
    top-edge: 10.5pt, bottom-edge: 0pt, counter(page).display(pattern)))
  set document(title: meta.title, author: names)
  set text(font: zh-fangsong, size: 14pt, top-edge: 14pt, bottom-edge: 0pt, lang: "zh")
  set par(first-line-indent: (amount: 2em, all: true), leading: 25pt, spacing: 25pt, justify: true)
  if not blind {
    page(paper: "a4", margin: paper-margins, numbering: none, {
      set par(first-line-indent: 0pt, leading: 7pt, spacing: 0pt, justify: false)
      v(.62fr)
      at-top([东北大学继续教育学院], size: 22pt, weight: "bold")
      v(15pt)
      at-top([本科毕业设计（论文）], size: 22pt, weight: "bold")
      v(22pt)
      align(center, image("emblem.jpeg", width: 39.58mm, alt: "东北大学校徽"))
      v(.73fr)
      let entries = (([题　　目], meta.title), ([学习中心], g("learning_center")),
        ([专　　业], g("major")), ([学生姓名], if names.len() == 0 { "" } else { names.join("、") }),
        ([学　　号], g("student_id")), ([指导教师], g("advisor"))).filter(x => x.last() != "")
      set text(font: zh-serif, size: 14pt, weight: "bold", top-edge: 14pt, bottom-edge: 0pt)
      align(center, block(width: 132mm, grid(columns: (4.3em, 1fr), column-gutter: .8em,
        row-gutter: 14pt, align: left + top,
        ..entries.map(((label, value)) => (label, block(width: 100%, stroke: (bottom: .65pt),
          inset: (bottom: 3pt), value))).flatten())))
      v(.56fr)
      if g("completed") != "" { at-top(g("completed"), size: 15pt, weight: "bold") }
      v(.28fr)
    })
  }
  set page(paper: "a4", margin: paper-margins, numbering: "I", footer: folio("I"), footer-descent: .6cm)
  counter(page).update(1)
  set heading(numbering: "1.1.1")
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 7pt, spacing: 0pt)
  show heading: set block(above: 13pt, below: 13pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-serif, size: 16pt, top-edge: 16pt, bottom-edge: 0pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(font: zh-sans, size: 14pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-kai, size: 14pt, weight: "regular")
  show heading: h => if h.level > 3 { block(sticky: true, above: 10pt, below: 8pt, strong(h.body)) } else { h }
  if "abstract" in slots or meta.keywords_list.len() > 0 {
    heading(numbering: none)[摘　要]
    slots.at("abstract", default: [])
    if meta.keywords_list.len() > 0 {
      block(above: 15pt, {
        set par(first-line-indent: 0pt, justify: false, leading: 7pt, spacing: 0pt)
        [*关键词：*#meta.keywords_list.join("；")]
      })
    }
  }
  if "abstract-en" in slots {
    fresh()
    {
      set text(font: latin-serif, lang: "en")
      heading(numbering: none)[Abstract]
      slots.at("abstract-en")
      if meta.keywords_en_list.len() > 0 {
        block(above: 15pt, {
          set par(first-line-indent: 0pt, justify: false, leading: 7pt, spacing: 0pt)
          [*Keywords:* #meta.keywords_en_list.join("; ")]
        })
      }
    }
  }
  let doc = pieces(slots.body)
  let root(c) = c.func() == heading and c.at("depth", default: 1) == 1 and c.at("outlined", default: true)
  if doc.any(root) or "abstract" in slots or slots.bibliography != none {
    fresh()
    {
      show outline.entry: e => link(e.element.location(), block(above: 4pt, below: 4pt, {
        set text(font: zh-fangsong, size: 14pt)
        set par(first-line-indent: 0pt, leading: 5pt, spacing: 0pt, justify: false)
        e.indented(e.prefix(), [#e.body()#h(.2em)#box(width: 1fr, e.fill)#h(.2em)#e.page()])
      }))
      outline(title: at-top([目　录]), depth: 3, indent: 2em)
    }
    fresh()
  }
  set page(footer: folio("1"), numbering: "1")
  counter(page).update(1)
  show figure.caption: set text(font: zh-sans, size: 10.5pt, weight: "bold", top-edge: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 0pt, justify: false)
  show figure.caption: set align(center)
  set figure.caption(separator: h(.7em))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show table: set text(font: zh-fangsong, size: 10.5pt, top-edge: 10.5pt)
  set table(inset: (x: 3pt, y: 3pt))
  show footnote.entry: set text(size: 9pt, top-edge: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 3pt, justify: false)
  set footnote.entry(gap: 5pt)
  let chapter-run(body) = context {
    let chapter = counter(heading).get().first()
    let num(n) = if chapter > 0 { numbering("1.1", chapter, n) } else { str(n) }
    show figure.where(kind: image): set figure(numbering: num, supplement: [图])
    show figure.where(kind: table): set figure(numbering: num, supplement: [表])
    set math.equation(numbering: n => [(#num(n))])
    body
  }
  let run = ()
  for c in doc {
    if root(c) {
      if run.len() > 0 { chapter-run(run.join()) }
      run = ()
      fresh()
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      c
    } else { run.push(c) }
  }
  if run.len() > 0 { chapter-run(run.join()) }
  if not blind and "acknowledgements" in slots {
    fresh()
    heading(numbering: none)[结束语]
    slots.acknowledgements
  }
  if slots.bibliography != none {
    fresh()
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography, size: 14pt,
      leading: 6pt, entry-spacing: 4pt, hanging-indent: 20pt)
  }
  if "appendix" in slots {
    fresh()
    heading(numbering: none)[附录]
    {
      set heading(numbering: none)
      slots.appendix
    }
  }
}
