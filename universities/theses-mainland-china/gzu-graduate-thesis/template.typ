#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let m(k) = {
    let val = meta.at(k, default: "")
    if val == none { "" } else { str(val) }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let doctor = m("degree") == "doctor"
  let degree = if doctor { "博士" } else { "硕士" }
  let category = if m("degree_category") == "专业" { "专业" } else { "学术" }
  let title = m("title")
  let candidate = if meta.is_blind { "" } else { meta.authors.map(a => a.name).first(default: "") }
  let private(k) = if meta.is_blind { "" } else { m(k) }
  let sheet = (paper: "a4", margin: (top: 26mm, bottom: 27mm, left: 31.75mm, right: 31.75mm))
  let seq(c) = if c.has("children") { c.children } else { (c,) }
  let body = slots.body
  let sections = seq(body)
  let chaptered = sections.any(x => x.func() == heading)
  let has-body = body not in (none, [], [ ])
  let centerline(body, font: zh-serif, size: 14pt, weight: "regular") = block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
    align(center, text(font: font, size: size, weight: weight, body))
  })
  let continuation(page, last) = if page > 0 {
    context {
      let f = query(selector(figure.where(kind: table)).before(here())).last(default: none)
      if f != none {
        let n = numbering(f.numbering, ..f.counter.at(f.location()))
        block(width: 100%, below: 4pt, {
          centerline([表 #n（续）], font: zh-sans, size: 9pt)
          v(6pt)
        })
      }
    }
  }
  show: oni-academic-defaults.with(continued: continuation)
  show: oni-figures.with(
    translated: (image: [Figure], table: [Table]),
    layout: p => {
      p.words
      if p.kind == table {
        p.captions
        v(5pt)
        p.body
        p.note
      } else {
        p.body
        p.note
        v(4pt)
        p.captions
      }
      p.footnotes
    },
  )
  set document(title: title, author: if candidate == "" { () } else { (candidate,) })
  set text(font: zh-serif, size: 10.5pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt)
  page(..sheet, numbering: none, header: none, footer: none, {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 0pt)
    grid(columns: (auto, 1fr, auto, 1fr), column-gutter: 5pt, row-gutter: 5pt, align: left + top,
      [中图分类号], m("clc"), [学校代码], [10657],
      [UDC 分类号], m("udc"), [密　　级], m("classification"),
    )
    v(38mm)
    centerline([贵州大学], font: zh-kai, size: 29pt)
    v(24pt)
    centerline(degree + "学位论文", size: 20pt)
    v(20pt)
    centerline("(" + category + "学位)", size: 16.5pt)
    v(20pt)
    centerline(title, size: 20pt)
    if m("title_en") != "" {
      v(10pt)
      centerline(m("title_en"), font: latin-serif, size: 20pt)
    }
    v(1fr)
    align(center, block(width: 108mm, {
      set text(size: 14pt)
      grid(columns: (auto, 1fr), column-gutter: 5pt, row-gutter: 18pt, align: left + top,
        [学　生　姓　名：], candidate,
        [学　　　　　号：], private("student_id"),
        [导师姓名、职称：], private("supervisor"),
        [学　科　专　业：], m("major"),
        [研　究　方　向：], m("research_direction"),
        [培　养　单　位：], m("department"),
      )
    }))
    v(17mm)
    centerline([中国·贵州·贵阳], font: zh-sans, size: 14pt)
    centerline(m("date"), font: zh-sans, size: 14pt)
  })
  if candidate != "" or has("committee") or has("declaration") or has("authorization") or has("abstract") or has("abstract-en") or chaptered {
    set page(..sheet, numbering: "I", number-align: center + bottom, footer-descent: 7mm)
    counter(page).update(1)
    if not meta.is_blind and (candidate != "" or has("committee")) {
      v(24mm)
      centerline(degree + "学位论文答辩委员会名单", font: zh-sans, size: 22pt, weight: "bold")
      v(15mm)
      centerline(title, font: zh-sans, size: 18pt, weight: "bold")
      v(18mm)
      align(center, block(width: 108mm, {
        set text(size: 14pt)
        set par(first-line-indent: 0pt, leading: 8pt, spacing: 22pt)
        [答辩人：#candidate]
        parbreak()
        [答辩委员会委员：]
        parbreak()
        if has("committee") {
          s("committee")
        } else {
          if m("committee_chair") != "" {
            [#m("committee_chair")（主席）]
            parbreak()
          }
          for member in m("committee_members").replace("；", ";").split(";").filter(x => x != "") {
            member
            parbreak()
          }
        }
        [答辩秘书：#m("committee_secretary")]
        parbreak()
        [答辩时间：#m("defense_date")]
        parbreak()
        [答辩地点：#m("defense_location")]
      }))
      pagebreak(weak: true)
      {
        set text(size: 14pt)
        set par(first-line-indent: (amount: 2em, all: true), leading: 14pt, spacing: 14pt)
        v(7mm)
        centerline([原 创 性 声 明], size: 16pt, weight: "bold")
        if has("declaration") { s("declaration") } else {
          [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的科研成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人在导师指导下所完成的学位论文及相关的职务作品，知识产权归属贵州大学。本人完全意识到本声明的法律责任由本人承担。]
        }
        v(12mm)
        block(width: 100%, [论文作者签名：　　　　日　期：　　年　月　日])
        v(12mm)
        centerline([关于学位论文使用授权的声明], size: 16pt, weight: "bold")
        if has("authorization") { s("authorization") } else {
          [本人完全了解并遵守贵州大学有关保留、使用学位论文的相关规定，同意学校保留或向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅；本人并授权贵州大学可以将本学位论文的全部或部分内容编入有关数据库进行检索。可以采用影印、缩印或其他复制手段保存论文和汇编本学位论文。]
        }
        block(width: 100%, {
          set par(first-line-indent: 0pt, leading: 8pt, spacing: 16pt)
          [本学位论文属于：]
          parbreak()
          [不保密（　）]
          parbreak()
          [保　密（　），在 #m("embargo") 年解密后适用授权。]
          parbreak()
          [（请在以上相应方框内打“√”，请慎重勾选！）]
          v(9mm)
          grid(columns: (1fr, 1fr), align: left + top,
            [论文作者签名：], [导师签名：])
          align(right, [日　期：　年　月　日])
        })
      }
      pagebreak(weak: true)
    }
    let front(t, size: 12pt, listed: true) = {
      show heading: it => centerline(it.body, font: zh-sans, size: size, weight: "bold")
      heading(t, numbering: none, outlined: listed)
    }
    if not meta.is_blind and has("acknowledgements") {
      front([致谢], size: 10.5pt)
      {
        set text(font: zh-kai, size: 10.5pt)
        s("acknowledgements")
      }
      pagebreak(weak: true)
    }
    if has("abstract") {
      v(24mm)
      centerline(title, font: zh-sans, size: 18pt, weight: "bold")
      v(20mm)
      {
        set text(size: 14pt)
        set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
        show heading: it => block(width:100%, below: 5pt, it.body)
        heading([摘要：], numbering: none, outlined: true)
        s("abstract")
        if meta.keywords_list.len() > 0 {
          parbreak()
          [关键词：#meta.keywords_list.join("；")]
        }
      }
      pagebreak(weak: true)
    }
    if has("abstract-en") {
      v(26mm)
      if m("title_en") != "" {
        centerline(m("title_en"), font: ("Arial",) + latin-sans, size: 18pt, weight: "bold")
        v(20mm)
      }
      {
        set text(font: latin-serif, size: 14pt)
        set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
        show heading: it => block(width: 100%, below: 5pt, it.body)
        heading([Abstract:], numbering: none, outlined: true)
        s("abstract-en")
        if meta.keywords_en_list.len() > 0 {
          parbreak()
          [Key words: #meta.keywords_en_list.join(", ")]
        }
      }
      pagebreak(weak: true)
    }
    if has("preface") {
      front([序言])
      s("preface")
      pagebreak(weak: true)
    }
    if chaptered {
      front([目次])
      show outline.entry: e => {
        set text(size: 10.5pt, weight: "regular")
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
        block(width: 100%, above: if e.level == 1 { 5pt } else { 0pt }, below: 2pt, e)
      }
      outline(title: none, depth: 3, indent: 1em)
      pagebreak(weak: true)
    }
    if m("show_lists") == "yes" {
      front([插图清单], listed: false)
      outline(title: none, target: figure.where(kind: image))
      pagebreak(weak: true)
      front([附表清单], listed: false)
      outline(title: none, target: figure.where(kind: table))
      pagebreak(weak: true)
    }
    if has("symbols") {
      front([符号和缩略词清单])
      s("symbols")
      pagebreak(weak: true)
    }
  }
  if has-body or has("bibliography") or has("appendix") or has("biography") or has("publications") {
    if has-body {
      pagebreak(to: "odd", weak: true)
    }
    set page(..sheet, numbering: if has-body {"1"} else {none}, number-align: center + bottom, footer-descent: 7mm)
    if has-body { counter(page).update(1) }
    set heading(numbering: (..ns) => {
      let ns = ns.pos()
      if ns.len() == 1 { [第#ns.first()章] } else { numbering("1.1", ..ns) }
    })
    show heading: set text(font: zh-sans, size: 10.5pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 0pt)
    show heading: set block(width: 100%, above: 10pt, below: 6pt, sticky: true)
    show heading.where(level: 1): set text(size: 12pt)
    show heading.where(level: 1): set block(above: 8pt, below: 15pt)
    let num(n) = numbering("1-1", calc.max(1,counter(heading).get().first()), n)
    show figure.where(kind: image): set figure(supplement: [图], numbering: num, gap: 5pt)
    show figure.where(kind: table): set figure(supplement: [表], numbering: num, gap: 5pt)
    show figure: set block(above: 12pt, below: 12pt)
    show figure.caption: set text(font: zh-sans, size: 9pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 0pt)
    show figure.caption: it => block(width: 100%, sticky: it.kind == table, align(center, it))
    show figure.where(kind: table): set figure.caption(position: top)
    set figure.caption(separator: h(1em))
    set table(inset: 4pt, align: left + top)
    show table.cell: set text(font: zh-serif, size: 9pt)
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
    for x in sections {
      if x.func() == heading and x.at("depth", default: 1) == 1 {
        if not first { pagebreak(weak: true) }
        first = false
        reset()
      }
      x
    }
    let endhead(t) = {
      pagebreak(weak: true)
      heading(t, numbering: none, outlined: true)
    }
    if has("bibliography") {
      endhead([参考文献])
      render-bib(slots.bibliography, size: 9pt, leading: 5pt, entry-spacing: 5pt)
    }
    if has("appendix") {
      pagebreak(weak: true)
      counter(heading).update(0)
      set heading(numbering: (..ns) => {
        let n = ns.pos()
        if n.len() == 1 { [附录 #numbering("A", n.first())] } else { numbering("A.1", ..n) }
      })
      show heading.where(level: 1): it => block(width: 100%, above: 10pt, below: 12pt, sticky: true, {
        align(center, {
          if it.numbering != none { counter(heading).display(it.numbering) }
          linebreak()
          it.body
        })
      })
      let appnum(n) = numbering("A-1", calc.max(1, counter(heading).get().first()), n)
      show figure.where(kind: image): set figure(numbering: appnum)
      show figure.where(kind: table): set figure(numbering: appnum)
      set math.equation(numbering: n=> [(#appnum(n))])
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
    if not meta.is_blind and (has("biography") or has("publications")) {
      endhead([作者简历])
      if has("biography") { s("biography") }
      if has("publications") {
        parbreak()
        s("publications")
      }
    }
  }
}
