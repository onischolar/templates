#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let reverse = meta.lang_code == "ar"
  let cn = meta.lang_code == "zh"
  let copy = meta.at("abstract_copy", default: false)
  let g(k) = meta.at(k, default: "")
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let main = if cn { meta.title } else { g("title_zh") }
  let foreign = if cn { g("title_en") } else { meta.title }
  let margin = (top: 25mm, bottom: 25mm, left: if reverse { 25mm } else { 30mm },
    right: if reverse { 30mm } else { 25mm })
  let next() = pagebreak(weak: true)
  let mid(c, n: 16pt, w: "bold", direction: ltr) = align(center, {
    set text(font: zh-serif, size: n, weight: w, top-edge: n, bottom-edge: 0pt, dir: direction)
    set par(first-line-indent: 0pt, justify: false, leading: 8pt, spacing: 8pt)
    c
  })
  let sig(c) = pad(left: 13.5pt, text(font: zh-serif, size: 12pt, dir: ltr, c))
  let cover-row(k, value, step, w: 72pt, n: 16pt, f: zh-fangsong) = block(width: 100%, height: auto, above: 0pt, below: 0pt, {
    {
      grid(columns: (w, 1fr), column-gutter: 0pt, align: left + top,
        text(font: f, size: n, k),
        block(width: 100%, stroke: (bottom: .55pt), inset: (bottom: 3pt, x: 2pt), align(center, if value == "" { [#box(height: 13pt)] } else { value })))
      v(step - 19pt)
    }
  })
  let sheet(file, x, y) = place(top + left, dx: -x, dy: -y,
    image("/" + file, width: 210mm, height: 297mm, fit: "contain"))
  let folio(p) = context align(center, text(font: latin-serif, size: 10pt, counter(page).display(p)))
  set document(title: meta.title, author: names)
  set text(font: if meta.is_cjk { zh-serif } else { latin-serif + zh-serif }, size: 12pt,
    top-edge: 12pt, bottom-edge: 0pt, lang: meta.lang_code)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: 9.5pt, spacing: 9.5pt)
  if not blind {
    page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm), numbering: none, {
      set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
      set text(font: zh-serif, size: 16pt, dir: ltr, top-edge: 16pt, bottom-edge: 0pt)
      if g("cover_pdf") != "" {
        sheet(g("cover_pdf"), 31.75mm, 25.4mm)
      } else {
        v(171pt)
        block(width: 408pt, {
          cover-row([中文题目], main, 62.4pt, n: 18pt, f: zh-sans)
          cover-row([外文题目], if foreign == "" { "" } else { text(dir: if reverse { rtl } else { ltr }, foreign) },
            62.4pt, n: 18pt, f: zh-sans)
        })
        v(39pt)
        pad(left: 10.5pt, block(width: 379pt, {
          let fields = (([姓　名], names.join("、")), ([学　号], g("student_id")),
            ([导　师], g("advisor")), ([研究方向], g("research_direction")),
            ([专　业], g("major")), ([系　别], g("department")))
          for (k, x) in fields { cover-row(k, x, 31.2pt, w: 70pt) }
        }))
        v(18pt); block(width: 360pt, mid(if g("submitted")==""{[年　　月　　日]}else{g("submitted")}, n: 12pt, w:"regular"))
      }
    })
  }
  set page(paper: "a4", margin: margin, numbering: "i", footer: folio("i"))
  counter(page).update(1)
  let has-cn = "abstract" in slots
  let has-for = "abstract-en" in slots
  if not blind and not copy {
    if g("statement_pdf") != "" {
      sheet(g("statement_pdf"), margin.left, margin.top)
      v(1pt)
    } else {
      set text(font: zh-serif, lang: "zh", dir: ltr)
      mid([北京外国语大学学位论文原创性声明和使用授权说明])
      v(17pt)
      mid([学位论文原创性声明], n: 15pt)
      v(12pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果，也不包含为获得北京外国语大学或其他教育机构的学位或证书撰写的或使用过的材料。对本文的研究做出重要贡献的个人和集体，均已在论文中以明确方式标明。本声明的法律结果由本人承担。]
      v(16pt)
      sig([论文作者签名：　　　　　　　　日期：　　年　月　日])
      v(25pt)
      mid([学位论文使用授权说明], n: 15pt)
      v(12pt)
      [本人完全了解北京外国语大学关于收集、保存、使用学位论文的规定，即：]
      for c in (
        [按照学校要求提交学位论文的印刷本和电子版本；],
        [学校有权保存学位论文的印刷本和电子版，并提供目录检索与阅览服务；],
        [学校可以采用影印、缩印、数字化或其它复制手段保存论文;],
        [学校可以公开论文的全部或部分内容。],
      ) { block(width: 100%, inset: (left: 2em), c) }
      v(22pt)
      sig([论文作者签名：　　　　　　　　导师签名：　　　　　　　])
      sig([日期：　　　年　月　日　　　　日期：　　　年　月　日])
    }
    next()
  }
  if not blind and not copy and "acknowledgements" in slots {
    mid([致谢])
    v(13pt)
    slots.acknowledgements
    next()
  }
  if has-cn {
    mid([摘要])
    v(13pt)
    { set text(font: zh-serif, lang: "zh", dir: ltr); slots.abstract }
    if meta.keywords_list.len() > 0 {
      v(1fr)
      block(above: 10pt, text(font: zh-serif, dir: ltr)[*关键词：*#meta.keywords_list.join("；")])
    }
    next()
  }
  if has-for {
    if foreign != "" { mid(foreign, direction: if reverse { rtl } else { ltr }) }
    if foreign != "" { v(9pt) }
    mid(if reverse { [الملخص] } else { [Abstract] }, direction: if reverse { rtl } else { ltr })
    v(13pt)
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 {
      v(1fr)
      block(above: 10pt)[#strong(if reverse { [الكلمات المفتاحية:] } else { [Keywords:] }) #meta.keywords_en_list.join("; ")]
    }
    next()
  }
  if not copy {
    set heading(numbering: "1.1.1")
    show heading: set block(sticky: true, above: 12pt, below: 9pt)
    show heading: set text(font: if meta.is_cjk { zh-serif } else { latin-serif }, size: 12pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 6pt)
    let parts = if slots.body.func() == [].func() { slots.body.children } else { (slots.body,) }
    if parts.any(x => x.func() == heading) or has-cn or has-for or slots.bibliography != none {
      outline(title: mid(if cn { [目录] } else if reverse { [المحتويات] } else { [Contents] }, direction: if reverse { rtl } else { ltr }), depth: 3, indent: auto)
      next()
    }
    set page(footer: folio("1"), numbering: "1")
    counter(page).update(1)
    show figure.where(kind: image): set figure(supplement: if cn { [图] } else { [Figure] })
    show figure.where(kind: table): set figure(supplement: if cn { [表] } else { [Table] })
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: table): set block(breakable: true)
    show figure.caption: set text(size: 10.5pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    show footnote.entry: set text(size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    set table(inset: (x: 3pt, y: 3pt))
    slots.body
    if slots.bibliography != none {
      next()
      heading(numbering: none, if cn { [参考文献] } else if reverse { [المراجع] } else { [References] })
      render-bib(slots.bibliography, size: 12pt, leading: 7pt, entry-spacing: 7pt)
    }
    if "appendix" in slots {
      next()
      heading(numbering: none, if cn { [附录] } else if reverse { [الملحق] } else { [Appendix] })
      set heading(numbering: "A.1.1")
      counter(heading).update(0)
      slots.appendix
    }
    if not blind and "biography" in slots {
      next()
      heading(numbering: none, if cn { [后记] } else { [Afterword] })
      slots.biography
    }
  }
  if not blind and g("backcover_pdf")!="" { oni-embed-pdf-pages(g("backcover_pdf"),pages:(1,)) }
}
