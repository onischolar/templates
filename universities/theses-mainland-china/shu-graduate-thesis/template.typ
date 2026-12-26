#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let continuation(page, last) = if page > 0 {
    context {
      let f = query(selector(figure.where(kind: table)).before(here())).last(default: none)
      if f != none and f.caption != none {
        let n = numbering(f.numbering, ..f.counter.at(f.location()))
        let parts = oni-parts(f)
        block(width: 100%, below: 4pt, {
          set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
          align(center, text(font: zh-serif, size: 10.5pt, [续表#n #f.caption.body]))
          if parts != none and parts.translated not in (none, []) {
            align(center, text(font: latin-serif, size: 10.5pt, [Table #n #parts.translated (Continued)]))
          }
          v(6pt)
        })
      }
    }
  }
  show: oni-academic-defaults.with(continued: continuation)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let doctor = m("degree") == "doctor"
  let degree = if doctor { "博士" } else { "硕士" }
  let candidate = if meta.is_blind { "" } else { meta.authors.map(a => a.name).first(default: "") }
  let title = meta.at("title", default: "")
  let privacy(k) = if meta.is_blind { "" } else { m(k) }
  let candidate-en = if meta.is_blind { "" } else if m("author_en") != "" { m("author_en") } else { candidate }
  let sheet = (paper: "a4", margin: (top: 30mm, bottom: 30mm, x: 31.7mm))
  let seq(c) = if c.has("children") { c.children } else { (c,) }
  let body = slots.body
  let parts = seq(body)
  let has-chapter = parts.any(x => x.func() == heading)
  let has-body = body not in (none, [])
  let front-title(body, font: zh-sans, size: 18pt, weight: "bold") = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 0pt)
    align(center, text(font: font, size: size, weight: weight, body))
  })
  let field(value) = block(width: 100%, stroke: (bottom: .6pt), inset: (x: 2pt, bottom: 2pt), align(left, value))
  let cover-fields(rows, width: 115mm, font: zh-serif, size: 15pt) = align(center, block(width: width, {
    set text(font: font, size: size)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 0pt)
    grid(columns: (auto, 1fr), column-gutter: 6pt, row-gutter: 9pt, align: left + top, ..rows.map(((k,v)) => (k, field(v))).flatten())
  }))
  let head = block(width: 100%, {
    set text(font: zh-serif, size: 9pt)
    set par(first-line-indent: 0pt, spacing: 0pt, leading: 2pt)
    align(left, "上海大学" + degree + "学位论文")
    v(1pt)
    line(length: 100%, stroke: .5pt)
  })
  set document(title: title, author: if candidate == "" { () } else { (candidate,) })
  set text(font: zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt)
  page(..sheet, numbering: none, header: none, footer: none, {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
    grid(columns: (auto, 1fr, auto, 1fr), column-gutter: 4pt, row-gutter: 10pt, align: left + top,
      [中图分类号：], m("clc"), [单位代号：], [10280],
      [密　级：], m("classification"), [学　号：], privacy("student_id"))
    v(16mm)
    align(center, grid(columns: (95mm, 24mm), column-gutter: 1mm, align: center + horizon,
      image("assets/wordmark.png", width: 95mm, alt: "上海大学校名"),
      image("assets/emblem.png", width: 24mm, alt: "上海大学校徽")))
    v(12mm)
    front-title(degree + "学位论文", size: 48pt)
    v(7pt)
    line(length: 100%, stroke: .75pt)
    front-title([SHANGHAI UNIVERSITY], font: latin-serif, size: 22pt)
    front-title([DISSERTATION], font: latin-serif, size: 22pt)
    v(13mm)
    align(center, block(width: 110mm, grid(columns: (13mm, 1fr), stroke: .6pt, inset: 6pt, align: center + horizon,
      text(size: 18pt, weight: "bold", [题#linebreak()目]),
      text(font: zh-sans, size: 22pt, weight: "bold", title))))
    v(15mm)
    cover-fields((
      ([作　　者：], candidate),
      ([学科专业：], m("major")),
      ([导　　师：], privacy("supervisor")),
      ([完成日期：], m("date")),
    ))
  })
  if not meta.is_blind and candidate != "" {
    page(..sheet, header: none, footer: none, numbering: none, {
      set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
      grid(columns: (1fr, 55mm), align: left + top, [姓　名：#candidate], [学号：#m("student_id")])
      [论文题目：#title]
      v(18mm)
      front-title([上海大学], size: 22pt, weight: "regular")
      v(12mm)
      block(width: 100%, {
        set text(size: 22pt)
        set par(first-line-indent: (amount: 2em, all: true), leading: 12pt, spacing: 12pt)
        [本论文经答辩委员会全体委员审查，确认符合上海大学#(degree)学位论文质量要求。]
      })
      v(15mm)
      set text(size: 18pt)
      [答辩委员会签名：]
      v(13mm)
      [主　席：]
      v(15mm)
      [委　员：]
      v(37mm)
      [导　师：]
      v(12mm)
      [答辩日期：#m("defense_date")]
    })
    page(..sheet, header: none, footer: none, numbering: none, {
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
      grid(columns: (1fr, 55mm), align: left + top, [姓　名：#candidate], [学号：#m("student_id")])
      [论文题目：#title]
      v(12mm)
      front-title([上海大学学位论文原创性声明], size: 16pt)
      v(6pt)
      set text(size: 14pt)
      set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt)
      if has("declaration") { s("declaration") } else {
        [本人郑重声明：所呈交的学位论文是本人在导师指导下，独立进行研究工作所取得的成果。除了文中特别加以标注和致谢的内容外，论文中不包含其他人已发表或撰写过的研究成果。参与同一工作的其他研究者对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      }
      v(14mm)
      align(right, [学位论文作者签名：　　　　　])
      align(right, [日　期：　　年　月　日])
      v(12mm)
      front-title([上海大学学位论文使用授权说明], size: 16pt)
      v(6pt)
      if has("authorization") { s("authorization") } else {
        [本人完全了解上海大学有关保留、使用学位论文的规定，即：学校有权保留论文及送交论文复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容。]
        [（保密论文在解密后应遵守此规定）]
      }
      v(14mm)
      grid(columns: (1fr, 1fr), column-gutter: 2pt, row-gutter: 6pt, align: left + top,
        [学位论文作者签名：], [导师签名：],
        [日　期：　年　月　日], [日　期：　年　月　日])
    })
  }
  if has-chapter or has("abstract") or has("abstract-en") {
    page(..sheet, header: head, header-ascent: 15mm, footer: none, numbering: none, {
      set par(first-line-indent: 0pt, leading: 8pt, spacing: 0pt)
      v(24mm)
      front-title("上海大学" + m("degree_category") + degree + "学位论文", size: 22pt)
      v(26mm)
      front-title(title, font: zh-sans, size: 26pt)
      v(28mm)
      cover-fields((
        ([作　　者：], candidate),
        ([学科专业：], m("major")),
        ([导　　师：], privacy("supervisor")),
      ), width: 108mm, size: 16pt)
      v(24mm)
      front-title("上海大学" + m("department"), font: zh-serif, size: 16pt, weight: "regular")
      front-title(m("date"), font: zh-serif, size: 16pt, weight: "regular")
    })
    page(..sheet, header: head, header-ascent: 15mm, footer: none, numbering: none, {
      set par(first-line-indent: 0pt, leading: 8pt, spacing: 0pt)
      front-title("A Dissertation Submitted to Shanghai University for the Degree of " + if doctor {"Doctor of Philosophy"} else {"Master of Philosophy"}, font: latin-serif, size: 16pt, weight: "regular")
      if m("major_en") != "" { front-title("in " + m("major_en"), font: latin-serif, size: 16pt, weight: "regular") }
      v(27mm)
      front-title(m("title_en"), font: latin-serif, size: 26pt)
      v(32mm)
      cover-fields((
        ([Candidate:], candidate-en),
        ([Major:], if m("major_en") == "" { m("major") } else {m("major_en")}),
        ([Supervisor:], privacy("supervisor_en")),
      ), width: 105mm, font: latin-serif, size: 16pt)
      v(22mm)
      front-title(if m("department_en") == "" { [Shanghai University] } else { m("department_en") + ", Shanghai University" }, font: latin-serif, size: 16pt, weight: "regular")
      front-title(m("date_en"), font: latin-serif, size: 16pt, weight: "regular")
    })
    set page(..sheet, header: head, header-ascent: 15mm, numbering: "I", number-align: center + bottom, footer-descent: 12.5mm)
    counter(page).update(1)
    let short-heading(t, font: zh-sans, listed: true) = {
      show heading: it => front-title(it.body, font: font)
      heading(t, numbering: none, outlined: listed)
    }
    if has("abstract") {
      short-heading([摘　要])
      s("abstract")
      if meta.keywords_list.len() > 0 {
        block(above: 18pt, text(weight: "bold", [关键词：]) + meta.keywords_list.join("；"))
      }
      pagebreak(weak: true)
    }
    if has("abstract-en") {
      short-heading([ABSTRACT], font: latin-serif)
      {
        set text(font: latin-serif)
        s("abstract-en")
        if meta.keywords_en_list.len() > 0 {
          block(above: 18pt, text(weight: "bold", [Keywords: ]) + meta.keywords_en_list.join("; "))
        }
      }
      pagebreak(weak: true)
    }
    if has-chapter {
      short-heading([目　录], listed: false)
      show outline.entry: e => {
        set text(font: if e.level == 1 { zh-sans } else { zh-serif }, size: 12pt, weight: if e.level == 1 { "bold" } else { "regular" })
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 5pt)
        block(width: 100%, above: if e.level == 1 { 6pt } else { 0pt }, below: 3pt, e)
      }
      outline(title: none, depth: 3, indent: 1em)
      pagebreak(weak: true)
    }
    if has("symbols") {
      short-heading([主要符号表])
      s("symbols")
      pagebreak(weak: true)
    }
  }

  set page(..sheet, header: if has-body {head} else {none}, header-ascent: 15mm, numbering: if has-body {"1"} else {none}, number-align: center + bottom, footer-descent: 12.5mm)
  if has-body { counter(page).update(1) }

  let hn(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { [第#numbering("一", n.first())章] } else { numbering("1.1", ..n) }
  }
  set heading(numbering: hn)
  show heading: set text(font: zh-sans, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 5pt, spacing: 0pt)
  show heading: set block(above: 12pt, below: 9pt, sticky: true)
  show heading.where(level: 1): set text(size: 18pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(width: 100%, above: 18pt, below: 17pt, sticky: true)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 3): set text(size: 12pt)
  let num(n) = numbering("1.1", calc.max(1, counter(heading).get().first()), n)
  show figure.where(kind: image): set figure(supplement: [图], numbering: num, gap: 6pt)
  show figure.where(kind: table): set figure(supplement: [表], numbering: num, gap: 6pt)
  show figure: set block(above: 8pt, below: 8pt)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 0pt)
  show figure.caption: it => block(width: 100%, sticky: it.kind == table, align(center, it))
  show figure.where(kind: table): set figure.caption(position: top)
  set table(inset: 4pt, align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set math.equation(numbering: n => [(#num(n))], number-align: right)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let reset() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
  }
  let first = true
  for x in parts {
    if x.func() == heading and x.at("depth", default: 1) == 1 {
      if not first { pagebreak(weak: true) }
      first = false
      reset()
    }
    x
  }
  let ending(t) = {
    pagebreak(weak: true)
    heading(t, numbering: none, outlined: true)
  }
  if has("bibliography") {
    ending([参考文献])
    render-bib(slots.bibliography, size: 12pt, leading: 8pt, entry-spacing: 8pt)
  }
  if has("appendix") {
    pagebreak(weak: true)
    counter(heading).update(0)
    set heading(numbering: (..ns) => {
      let n = ns.pos()
      if n.len() == 1 { [附录 #numbering("A", n.first())] } else { numbering("A.1", ..n) }
    })
    let appnum(n) = numbering("A.1", calc.max(1, counter(heading).get().first()), n)
    show figure.where(kind: image): set figure(numbering: appnum)
    show figure.where(kind: table): set figure(numbering: appnum)
    set math.equation(numbering: n => [(#appnum(n))])
    let ap = seq(s("appendix"))
    let ap-first = true
    reset()
    if not ap.any(x => x.func() == heading and x.at("depth", default: 1) == 1) {
      heading([附录], numbering: none, outlined: true)
    }
    for x in ap {
      if x.func() == heading and x.at("depth", default: 1) == 1 {
        if not ap-first { pagebreak(weak: true) }
        ap-first = false
        reset()
      }
      x
    }
  }
  if not meta.is_blind and has("publications") {
    ending([攻读学位期间取得的成果])
    s("publications")
  }
  if not meta.is_blind and has("acknowledgements") {
    ending([致　谢])
    s("acknowledgements")
  }
}
