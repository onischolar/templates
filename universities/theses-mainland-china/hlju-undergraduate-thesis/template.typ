#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures.with(layout: parts => {
    if parts.above { parts.captions; parts.body } else {
      parts.body
      if parts.note != none { block(above: 3pt, align(center, text(size: 10.5pt, parts.note))) }
      parts.captions
    }
    if parts.above and parts.note != none { block(above: 3pt, align(left, text(size: 10.5pt, parts.note))) }
    parts.footnotes
  })
  set footnote(numbering: page-footnotes("①"))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let visible = not meta.is_blind
  let private(k) = if visible { m(k) } else { "" }
  let name = if visible { meta.authors.map(a => a.name).first(default: "") } else { "" }
  let lang = meta.lang_code
  let zh = lang == "zh"
  let en = lang == "en"
  let humanities = m("discipline") != "science"
  let title = m("title")
  let cn-title = if zh { title } else { m("title_zh") }
  let en-title = if en { title } else { m("title_en") }
  let face = if zh { zh-serif } else { latin-serif }
  let margins = (inside: 35mm, outside: 30mm, top: 40mm, bottom: 35mm)
  let front-margins = (left: 30mm, right: 26mm, top: 35mm, bottom: 26mm)
  let centered(c, size: 18pt, font: zh-strong, weight: "bold") = block(width: 100%, {
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 0pt)
    align(center, text(font: font, size: size, weight: weight, c))
  })
  let header = context block(width: 100%, {
    set text(font: zh-kai, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 0pt, justify: false)
    let origins = query(<hlju-body-first>)
    let logical = if origins.len() > 0 { here().page() - origins.first().location().page() + 1 } else { 1 }
    align(center, if calc.odd(logical) { [黑龙江大学本科毕业论文（设计）] } else {
      if cn-title != "" { cn-title } else { title }
    })
    v(2pt)
    line(length: 100%, stroke: .5pt)
  })
  let footer(pattern, size: 10pt) = context align(center, text(font: latin-serif, size: size, counter(page).display(pattern)))
  set document(title: title, author: if name != "" { (name,) } else { () })
  set text(font: face, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 10pt, spacing: 10pt, justify: true)
  page(paper: "a4", margin: front-margins, numbering: none, header: none, footer: none, {
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 0pt, justify: false)
    place(top + left, image("assets/logo.jpg", width: 31.3mm, alt: "黑龙江大学校徽"))
    v(28mm)
    align(center, image("assets/wordmark.png", width: 69.2mm, alt: "黑龙江大学校名"))
    v(18mm)
    centered([本科毕业论文（设计）], size: 26pt)
    v(12pt)
    if cn-title != "" { centered(cn-title, size: 22pt) }
    if en-title != "" { v(6pt); centered(en-title, size: 16pt, font: latin-serif) }
    v(1fr)
    set text(font: zh-serif, size: 16pt)
    let blank(c) = block(width: 100%, stroke: (bottom: .5pt), inset: (bottom: 2pt), align(left, c))
    align(center, block(width: 117mm, grid(columns: (33mm, 1fr), column-gutter: 4mm, row-gutter: 9pt, align: left + bottom,
      [学　　院：], blank(m("college")),
      [专　　业：], blank(m("major")),
      [班　　级：], blank(private("class_id")),
      [学生姓名：], blank(name),
      [学　　号：], blank(private("student_id")),
      [指导教师：], blank(private("supervisor")),
    )))
    v(14pt)
    align(center, if m("date") != "" { m("date") } else { [　　　 年　　月　　日] })
  })
  let work = has("body") or has("abstract") or has("abstract-en") or has("conclusion") or has("bibliography") or has("appendix") or has("acknowledgements")
  if visible and (name != "" or has("declaration")) {
    page(paper: "a4", margin: front-margins, numbering: none, header: none, footer: footer("1", size: 9pt), {
      counter(page).update(2)
      set text(font: zh-serif, size: 12pt)
      set par(first-line-indent: (amount: 2em, all: true), leading: 10pt, spacing: 10pt)
      if has("declaration") { s("declaration") } else {
        centered([原创性声明], size: 18pt)
        v(12pt)
        [本人郑重声明：所呈交的毕业论文，是本人在指导老师的指导下独立进行研究所取得的成果。除文中已经注明引用的内容外，本文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。]
        [特此申明。]
        v(18mm)
        align(center, [本人签名：　　　　　　日　期：　　年　月　日])
        v(20mm)
        centered([关于使用授权的声明], size: 18pt)
        v(12pt)
        [本人完全了解黑龙江大学有关保管、使用毕业论文的规定，其中包括：①学校有权保管、并向有关部门送交本毕业论文的原件与复印件；②学校可以采用影印、缩印或其它复制手段复制并保存本毕业论文；③学校可允许本毕业论文被查阅或借阅；④学校可以学术交流为目的，复制赠送和交换本毕业论文；⑤学校可以公布本毕业论文的全部或部分内容。]
        v(16mm)
        align(center, [本人签名：　　　　　　日　期：　　年　月　日])
        v(10mm)
        align(center, [指导老师签名：　　　　日　期：　　年　月　日])
      }
    })
  }
  if work {
    pagebreak(weak: true)
    set page(paper: "a4", margin: front-margins, numbering: "I", number-align: center + bottom, header: none, footer: footer("I", size: 10.5pt))
    counter(page).update(1)
    let front-abstract(k, label, language, keywords) = {
      let cn = language == "zh"
      set text(font: if cn { zh-serif } else { latin-serif }, size: 12pt, lang: language)
      set par(first-line-indent: (amount: 2em, all: true), leading: 10pt, spacing: 10pt, justify: true)
      show heading: set text(font: if cn { zh-strong } else { latin-serif }, size: if cn { 18pt } else { 15pt }, weight: "bold")
      show heading: set align(center)
      show heading: set block(width: 100%, above: 0pt, below: 12pt, sticky: true)
      show heading: set par(first-line-indent: 0pt)
      heading(numbering: none, outlined: true, label)
      s(k)
      if keywords not in (none, "", [], [ ]) {
        v(if cn { 22pt } else { 12pt })
        set par(first-line-indent: 0pt)
        text(font: if cn { zh-strong } else { latin-serif }, weight: "bold", if cn { [关键词：] } else { [Key Words: ] })
        keywords
      }
      pagebreak(weak: true)
    }
    if en and has("abstract-en") {
      front-abstract("abstract-en", [Abstract], "en", meta.keywords_en_list.join("; "))
      if has("abstract") { front-abstract("abstract", [中文摘要], "zh", if m("keywords_zh") != "" { m("keywords_zh") } else { meta.keywords_list.join("；") }) }
    } else {
      if has("abstract") { front-abstract("abstract", if zh { [中文摘要] } else { [Abstract] }, lang, meta.keywords_list.join(if zh { "；" } else { "; " })) }
      if not en and has("abstract-en") { front-abstract("abstract-en", [Abstract], "en", meta.keywords_en_list.join("; ")) }
    }
    if has("body") or has("conclusion") or has("bibliography") or has("appendix") or has("acknowledgements") {
      centered([目　录], size: 18pt)
      v(14pt)
      show outline.entry: set text(font: face, size: 12pt)
      show outline.entry: set par(first-line-indent: 0pt, leading: 10pt, spacing: 10pt, justify: false)
      outline(title: none, depth: 3, indent: 1.5em)
      pagebreak(weak: true)
    }
    set page(paper: "a4", binding: left, margin: margins, numbering: "1", number-align: center + bottom, header: header, footer: footer("1"), header-ascent: 11mm, footer-descent: 15mm)
    counter(page).update(1)
    [#metadata(none)<hlju-body-first>]
    counter(heading).update(0)
    set text(font: face, size: 12pt)
    set par(first-line-indent: (amount: 2em, all: true), leading: 10pt, spacing: 10pt, justify: true)
    let heading-num(..ns) = {
      let n = ns.pos()
      let i = n.last()
      if humanities {
        if n.len() == 1 { numbering("一、", i) }
        else if n.len() == 2 { numbering("（一）", i) }
        else if n.len() == 3 { numbering("1.", i) }
        else if n.len() == 4 { numbering("（1）", i) }
        else if n.len() == 5 { numbering("1）", i) }
        else { numbering("1.1", ..n) }
      } else {
        if n.len() == 1 { [第 #i 章] }
        else if n.len() == 5 { numbering("（1）", i) }
        else { numbering("1.1", ..n) }
      }
    }
    set heading(numbering: heading-num, supplement: [章])
    show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
    let display-headings = heading.where(level: 1).or(heading.where(level: 2)).or(heading.where(level: 3)).or(heading.where(level: 6))
    show display-headings: set par(first-line-indent: 0pt, leading: 10pt, spacing: 10pt)
    show display-headings: set block(width: 100%, above: 10pt, below: 10pt, sticky: true)
    show heading.where(level: 1): set text(size: 16pt)
    show heading.where(level: 1): set align(center)
    show heading.where(level: 2): set text(size: 14pt)
    show heading.where(level: 2): set align(left)
    show heading.where(level: 3): set align(left)
    show heading.where(level: 4): hd => [#h(-2em)#if hd.numbering != none { context counter(heading).display(hd.numbering); h(.5em) }#hd.body #h(.5em)]
    show heading.where(level: 5): hd => [#if hd.numbering != none { context counter(heading).display(hd.numbering); h(.5em) }#hd.body #h(.5em)]
    show heading.where(level: 6): set align(left)
    show footnote.entry: set text(font: face, size: 9pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    set footnote.entry(separator: line(length: 50%, stroke: .5pt), clearance: 6pt, gap: 3pt)
    let chap-num(n) = [#calc.max(1, counter(heading).get().first())-#n]
    show figure.where(kind: image): set figure(supplement: [图], numbering: chap-num, gap: 7pt)
    show figure.where(kind: table): set figure(supplement: [表], numbering: chap-num, gap: 7pt)
    show figure.where(kind: table): set figure.caption(position: top)
    set figure.caption(separator: h(.5em))
    show figure.caption: set text(font: face, size: 10.5pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    show figure.caption: set block(width: 100%, sticky: true)
    show figure.caption: set align(center)
    show figure: set block(above: 22pt, below: 22pt)
    set table(align: left + top, inset: (x: 4pt, y: 4pt), stroke: (_, y) => if y == 0 { (top: 1.5pt, bottom: 1pt) })
    show table: it => align(center, block(breakable: true, stroke: (bottom: 1.5pt), it))
    show table.cell: set text(font: face, size: 10.5pt)
    show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    set math.equation(numbering: n => [(#chap-num(n))], number-align: right)
    let reset() = {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    let seq(c) = if c.has("children") { c.children } else { (c,) }
    let headtext(c) = if c.has("text") { c.text } else if c.has("children") { c.children.map(headtext).join("") } else if c.has("body") { headtext(c.body) } else { "" }
    if has("body") {
      let parts = seq(s("body"))
      let chapters = parts.enumerate().filter(pair => pair.last().func() == heading and pair.last().at("depth", default: 1) == 1).map(pair => pair.first())
      if chapters.len() == 0 { oni-run-in-headings(s("body")) } else {
        for (i, k) in chapters.enumerate() {
          let lo = if i == 0 { 0 } else { k }
          let hi = chapters.at(i + 1, default: parts.len())
          let title-text = headtext(parts.at(k).body).replace(" ", "").replace("　", "")
          let intro = humanities and title-text in ("前言", "绪论", "引言", "Preface", "Introduction")
          let concl = title-text in ("结论", "结束语", "Conclusion", "Conclusions")
          if not humanities or concl { pagebreak(weak: true) }
          reset()
          let section = parts.slice(lo, hi).join()
          if intro or concl {
            show heading.where(level: 1): set heading(numbering: none)
            oni-run-in-headings(section)
          } else { oni-run-in-headings(section) }
        }
      }
    }
    let ending(c) = {
      pagebreak(weak: true)
      heading(numbering: none, outlined: true, c)
    }
    if has("conclusion") { ending([结　论]); s("conclusion") }
    if has("bibliography") {
      ending([参考文献])
      render-bib(s("bibliography"), size: 10.5pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 2em)
    }
    if has("appendix") {
      pagebreak(weak: true)
      counter(heading).update(0)
      set heading(numbering: (..ns) => {
        let n = ns.pos()
        if n.len() == 1 { [附录 #numbering("A",n.first()) ] } else { numbering("A.1", ..n) }
      }, supplement: [节])
      show heading.where(level: 1): set align(left)
      let app-num(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
      show figure.where(kind: image): set figure(numbering: app-num)
      show figure.where(kind: table): set figure(numbering: app-num)
      set math.equation(numbering:n=>[(#app-num(n))])
      reset()
      let initial = true
      for el in seq(s("appendix")) {
        if el.func() == heading and el.at("depth", default: 1) == 1 {
          if not initial { pagebreak(weak: true) }
          reset()
          initial = false
        }
        el
      }
    }
    if visible and has("acknowledgements") { ending([致　谢]); s("acknowledgements") }
  }
}
