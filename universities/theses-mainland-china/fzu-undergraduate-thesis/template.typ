#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let continuation(page, last) = if page > 0 {
    context {
      let f = query(selector(figure.where(kind: table)).before(here())).last(default: none)
      if f != none {
        let n = numbering(f.numbering, ..f.counter.at(f.location()))
        block(width: 100%, {
          set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 0pt)
          align(right, text(font: zh-serif, size: 10.5pt, [续表#n]))
          v(6pt)
        })
      }
    }
  }
  show: oni-academic-defaults.with(continued: continuation)
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let arts = m("discipline") == "arts"
  let name = if meta.is_blind {""} else {meta.authors.map(a => a.name).first(default: "")}
  let private(k) = if meta.is_blind {""} else {m(k)}
  let sheet = (paper: "a4", margin: (top: 25mm, bottom: 20mm, left: 25mm, right: 20mm))
  let cover-sheet = (paper: "a4", margin: (top: 25mm, bottom: 20mm, x: 25mm))
  let center-title(t, size: 18pt, font: zh-sans, bold: true) = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
    align(center, text(size: size, font: font, weight: if bold {"bold"} else {"regular"}, t))
  })
  let heading-text(c) = if c.has("text") {c.text} else if c.has("children") {c.children.map(heading-text).join()} else if c.has("body") {heading-text(c.body)} else {""}
  let seq(c) = if c.has("children") {c.children} else {(c,)}
  let body = slots.body
  let has-heads = seq(body).any(x => x.func() == heading)
  let work = body not in (none, [])
  let next() = pagebreak(weak: true)
  let head = context block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 0pt)
    let start = query(<fzu-body-start>).first(default: none)
    let folio = if start != none { here().page() - start.location().page() + 1 } else { counter(page).get().first() }
    center-title(if calc.odd(folio) {meta.title} else {[福州大学本科生毕业设计（论文）]}, size: 10.5pt, font: zh-serif, bold: false)
    v(1pt)
    line(length: 100%, stroke: .5pt)
  })
  set document(title: meta.title, author: if name == "" {()} else {(name,)})
  set text(font: zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 8pt, spacing: 8pt)
  page(..cover-sheet, header: none, footer: none, numbering: none, {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
    v(21mm)
    align(center, image("assets/wordmark.png", width: 76.5mm, alt: "福州大学"))
    v(24mm)
    center-title([本科生毕业设计（论文）], size: 26pt)
    v(20mm)
    set text(font: zh-serif, size: 14pt)
    align(center, block(width: 134mm, {
      grid(columns: (29mm, 1fr), column-gutter: 4pt, align: left + top,
        [题　目：], text(font: zh-sans, size: 16pt, meta.title))
      v(12mm)
      grid(columns: (29mm, 1fr), column-gutter: 4pt, row-gutter: 12pt, align: left + top,
        [姓　名：], name,
        [学　号：], private("student_id"),
        [学　院：], m("department"),
        [专　业：], m("major"),
        [年　级：], m("grade"))
      v(10pt)
      grid(columns: (auto, 1fr, auto), column-gutter: 5pt, row-gutter: 12pt, align: left + top,
        [校内指导教师：], private("supervisor"), [（签名）],
        [校外指导教师：], private("co_supervisor"), [（签名）])
      v(10mm)
      align(right, if m("date") != "" {m("date")} else {[　　年　　月　　日]})
    }))
  })
  if not meta.is_blind and (name != "" or has("declaration")) {
    page(paper: "a4", margin: (top: 25mm, bottom: 25mm, left: 20mm, right: 25mm), header: none, footer: none, numbering: none, {
      set text(size: 12pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 0pt)
      center-title([福州大学本科生毕业设计（论文）诚信承诺书], size: 16pt)
      v(10mm)
      let pledge(t, c, signer) = block(width: 100%, {
        center-title(t, size: 14pt)
        v(8pt)
        {
          set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt, justify: true)
          c
        }
        v(15mm)
        align(right, [#signer（签名）：　　　　　])
        v(6pt)
        align(right, [年　　月　　日])
      })
      table(
        columns: (22mm, 1fr, 17mm, 1fr, 24mm, 1fr),
        align: left + top,
        inset: 6pt,
        stroke: .5pt,
        [学生姓名], name, [年级], m("grade"), [学号], m("student_id"),
        [所在学院], table.cell(colspan: 3, m("department")), [所学专业], m("major"),
        table.cell(colspan: 2, rowspan: 2, align: left + horizon, [毕业设计（论文）题目]),
        table.cell(colspan: 4, [中文：#meta.title]),
        table.cell(colspan: 4, [外文：#m("title_en")]),
        table.cell(colspan: 6, align: left + top,
          pledge([学生承诺],
            if has("declaration") {s("declaration")} else {[我承诺在毕业设计（论文）活动中遵守学校有关规定，恪守学术规范，在本人的毕业设计（论文）中未剽窃、抄袭他人的学术观点、思想和成果，未篡改实验数据，如有违规行为发生我愿承担一切责任，接受学校的处理。]},
            [学生])),
        table.cell(colspan: 6, align: left + top,
          pledge([指导教师承诺],
            if has("declaration-teacher") {s("declaration-teacher")} else {[我承诺在指导学生毕业设计（论文）活动中遵守学校有关规定，恪守学术规范，经过本人认真的核查，该同学的毕业设计（论文）中未发现有剽窃、抄袭他人的学术观点、思想和成果的现象，未发现篡改实验数据。]},
            [指导教师])))
    })
  }

  if has("abstract") or has("abstract-en") or has-heads {
    set page(..sheet, header: none, numbering: "I", number-align: center + bottom, footer-descent: 8mm)
    counter(page).update(1)
    let short-heading(t, font: zh-sans, size: 14pt, listed: true) = {
      show heading: it => center-title(it.body, size: size, font: font)
      heading(t, numbering: none, outlined: listed)
    }
    if has("abstract") {
      center-title(meta.title, size: 18pt)
      v(12pt)
      short-heading([中文摘要])
      v(8pt)
      s("abstract")
      if meta.keywords_list.len() > 0 {block(above: 12pt, text(font: zh-sans, weight: "bold", [关键词：#meta.keywords_list.join("，")]))}
      next()
    }
    if has("abstract-en") {
      let en-heading-font = ("Arial Black",) + latin-sans
      center-title(m("title_en"), size: 15pt, font: en-heading-font)
      v(12pt)
      short-heading([Abstract], font: en-heading-font)
      v(8pt)
      {
        set text(font: latin-serif)
        set par(first-line-indent: (amount: 2em, all: true), leading: 4pt, spacing: 4pt)
        s("abstract-en")
        if meta.keywords_en_list.len() > 0 {block(above: 12pt, text(font: en-heading-font, weight: "bold", [Key words: ]) + meta.keywords_en_list.join(", "))}
      }
      next()
    }
    if has-heads {
      short-heading([目　录], size: 18pt, listed: false)
      show outline.entry: e => block(width: 100%, above: if e.level == 1 {8pt} else {0pt}, below: 5pt, e)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
      outline(title: none, depth: 4, indent: 1em)
      next()
    }
  }
  set page(..sheet, header: if work {head} else {none}, header-ascent: 10mm, numbering: if work {"1"} else {none}, number-align: center + bottom, footer-descent: 8mm)
  if work {counter(page).update(1); [#metadata(none) <fzu-body-start>]}
  let hn(..ns) = {
    let n = ns.pos()
    let k = n.last()
    if arts {
      if n.len() == 1 {numbering("一、", k)} else if n.len() == 2 {numbering("（一）", k)} else if n.len() == 3 {numbering("1．", k)} else if n.len() == 4 {numbering("（1）", k)} else {numbering("1.1", ..n)}
    } else if n.len() == 1 {[第#(k)章]} else {numbering("1.1", ..n)}
  }
  set heading(numbering: hn)
  show heading: set text(font: zh-sans, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 3pt, spacing: 0pt, justify: false)
  show heading: set block(above: 8pt, below: 8pt, sticky: true)
  show heading.where(level: 1): set text(size: 18pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(width: 100%, above: 0pt, below: 33pt, sticky: true)
  show heading.where(level: 2): set text(size: 16pt)
  show heading.where(level: 2): set block(above: 12pt, below: 21pt, sticky: true)
  show heading.where(level: 3): set text(size: 15pt)
  show heading.where(level: 3): set block(above: 8pt, below: 13.5pt, sticky: true)
  show heading.where(level: 3): it => pad(left: 2em, it)
  show heading.where(level: 4): it => pad(left: 2em, it)
  show heading.where(level: 5): it => pad(left: 2em, it)
  show heading.where(level: 6): it => pad(left: 2em, it)
  let num(n) = numbering("1-1", calc.max(1, counter(heading).get().first()), n)
  show figure.where(kind: image): set figure(supplement: [图], numbering: num, gap: 6pt)
  show figure.where(kind: table): set figure(supplement: [表], numbering: num, gap: 6pt)
  show figure: set block(above: 20pt, below: 20pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 0pt)
  show figure.caption: it => block(width: 100%, sticky: it.kind == table, align(center, it))
  show figure.where(kind: table): set figure.caption(position: top)
  set table(align: left + top, inset: 4pt)
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set math.equation(numbering: n => [(#num(n))], number-align: right)
  show math.equation.where(block: true): set block(above: 20pt, below: 20pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let reset() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
  }
  let first = true
  for x in seq(body) {
    if x.func() == heading and x.at("depth", default: 1) == 1 {
      if not first {next()}
      first = false
      reset()
      if heading-text(x.body).replace(" ", "") in ("结论", "结语", "结束语") {
        set heading(numbering: none)
        x
      } else {x}
    } else {x}
  }
  if has("bibliography") {
    next()
    heading([参考文献], numbering: none)
    render-bib(slots.bibliography, size: 10.5pt, leading: 6.5pt, entry-spacing: 9.5pt)
  }
  if has("appendix") {
    next()
    counter(heading).update(0)
    set heading(numbering: (..ns) => {
      let n = ns.pos()
      if n.len() == 1 {[附录#if arts {numbering("一", n.first())} else {str(n.first())}]} else {numbering("1.1", ..n)}
    })
    let appnum(n) = numbering("1-1", calc.max(1, counter(heading).get().first()), n)
    show figure.where(kind: image): set figure(supplement: [附图], numbering: appnum)
    show figure.where(kind: table): set figure(supplement: [附表], numbering: appnum)
    set math.equation(numbering: n => [(附#appnum(n))])
    let ap = seq(s("appendix"))
    let first-ap = true
    reset()
    if not ap.any(x => x.func() == heading and x.at("depth", default: 1) == 1) {heading([附录], numbering: none)}
    for x in ap {
      if x.func() == heading and x.at("depth", default: 1) == 1 {
        if not first-ap {next()}
        first-ap = false
        reset()
      }
      x
    }
  }
  if not meta.is_blind and has("acknowledgements") {
    next()
    heading([致谢], numbering: none)
    s("acknowledgements")
  }
}
