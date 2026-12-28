#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(v) = v not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let affs = authors.map(a => a.affiliation_list).flatten()
  let units = affs.map(u => u.name).filter(good).dedup()
  let names(en: false) = authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ids = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup().map(n => str(units.position(x => x == n) + 1))
    let name = if en and good(a.at("name_en", default: "")) { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if a.at("corresponding", default: false) { super(text("*")) }]
  }).join(if en { ", " } else { [　] })
  let addresses(en: false) = units.enumerate().map(((i,u)) => {
    let tr = affs.find(a => a.name == u and good(a.at("name_en", default: "")))
    [#if units.len() > 1 [#(i + 1). ]#if en and tr != none { tr.name_en } else { u }]
  }).join(linebreak())
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 20mm, y: 24mm), numbering: "1", number-align: bottom + right)
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.1pt, spacing: 5.1pt, justify: true)
  let row(c, size: 10.5pt, font: zh-serif, pos: left, weight: "regular", above: 0pt, below: 6pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: pos == left)
    align(pos, c)
  })
  let notes = ()
  if signed {
    if good(m("received_date")) { notes.push([收稿日期：#m("received_date")]) }
    if good(m("revised_date")) { notes.push([改回日期：#m("revised_date")]) }
    if good(m("funding")) { notes.push([基金项目：#m("funding")]) }
    if good(m("author_bio")) { notes.push([第一作者简介：#m("author_bio")]) }
    if good(m("corresponding_bio")) { notes.push([通信作者：#m("corresponding_bio")]) }
    let emails = authors.filter(a => good(a.at("email", default: "")))
    if emails.len() > 0 { notes.push([电子邮箱：#emails.map(a => [#a.name，#a.email]).join("；")]) }
  }
  let front-note = if notes.len() > 0 {
    footnote(numbering: n => [], {
      set text(font: zh-serif, size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      notes.join(linebreak())
    })
  }
  row([#meta.title#front-note], size: 20pt, font: zh-strong, weight: "regular", pos: left, below: 14pt, sticky: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 { row(names(), font: zh-fangsong, size: 13pt, pos: left, below: 8pt, sticky: true) }
  if units.len() > 0 { row(addresses(), font: zh-kai, size: 10pt, pos: left, below: 10pt) }
  let codes = ()
  for (k,label) in (("classification", "中图分类号"), ("document_type", "文献标志码"), ("article_id", "文章编号")) {
    if good(m(k)) and (signed or k != "article_id") { codes.push([*#label：*#m(k)]) }
  }
  if codes.len() > 0 { row(codes.join(h(2em)), size: 10pt) }
  if signed and good(m("doi")) { row([DOI：#m("doi")], size: 8.25pt) }
  if signed and good(m("online_url")) { row([网络首发地址：#m("online_url")], size: 8pt) }
  if signed and good(m("citation_text")) { row([引用格式：#m("citation_text")], size: 8pt) }
  if good(s("abstract")) { row([*【摘 要】*#s("abstract")], size: 10pt, above: 6pt) }
  if meta.keywords_list.len() > 0 { row([*【关键词】*#meta.keywords_list.join("；")], size: 10pt, below: 13pt) }
  let body = s("body")
  let first = if body == none { none } else { body.at("children", default: (body,)).find(v => v.func() == heading and v.depth == 1) }
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  set heading(numbering: (..args) => {
    let n = args.pos()
    numbering("1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n }))
  }, supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 1): set text(size: 14pt, font: zh-serif)
  show heading.where(level: 2): set text(font: zh-strong)
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 8pt, below: 7pt, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 7pt, below: 7pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  s("body")
  if good(s("appendix")) { {
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    } }
  if signed and good(s("acknowledgements")) { row([志谢：#s("acknowledgements")]) }
  if good(s("bibliography")) {
    row([参考文献], size: 10.5pt, font: zh-strong, above: 8pt, sticky: true)
    render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
  }
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len() > 0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if good(m("title_en")) { row(upper(m("title_en")), size: 14pt, font: latin-serif, weight: "bold", pos: left, above: 8pt, below: 9pt, sticky: true) }
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(names(en: true), font: latin-serif, size: 10.5pt, pos: left, below: 6pt, sticky: true) }
    if units.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row(text(style:"italic",[(#addresses(en: true))]), font: latin-serif, size: 9pt, pos: left) }
    if good(s("abstract-en")) { row([*Abstract:* #s("abstract-en")], font: latin-serif, size: 10.5pt) }
    if meta.keywords_en_list.len() > 0 { row([*Keywords:* #meta.keywords_en_list.join("; ")], font: latin-serif, size: 10.5pt, below: 10pt) }
  }
  if signed and good(m("author_bio_en")) {
    footnote(numbering: n => [], {
      set text(size: 8pt, font: latin-serif)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
      [*Synopsis of the first author:* #m("author_bio_en")]
    })
  }
}
