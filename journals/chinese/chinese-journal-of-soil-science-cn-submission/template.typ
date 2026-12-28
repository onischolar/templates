#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x) = x not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affiliations(a) = a.at("affiliation_list", default: ()).filter(u => filled(u.name))
  let listed = authors.map(affiliations).flatten()
  let names = listed.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => filled(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let title = if en { a.name_en } else { a.name }
    let ids = affiliations(a).map(u => str(names.position(x => x == u.name) + 1)).dedup()
    let contact = value("correspondence")
    let is-contact = a.at("corresponding", default: false) == true or contact.starts-with(a.name + ":") or contact.starts-with(a.name + "：")
    [#title#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if is-contact { super("*") }]
  }).join(if en { [, ] } else { [，] })
  let unit-line(en: false) = names.enumerate().map(((i, n)) => {
    let unit = listed.find(u => u.name == n and filled(u.at("name_en", default: "")))
    let address = if en { if unit != none { unit.name_en } } else { n }
    if filled(address) { [#if names.len() > 1 { [#(i + 1). ] }#address] }
  }).filter(filled).join(if en { [; ] } else { [；] })
  let lead = 6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, fill: black, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 30%, stroke: 0.5pt), clearance: 7pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  let centered(body, size: 12pt, family: zh-serif, weight: "regular", lang: "zh", gap: 6pt) = if filled(body) {
    block(width: 100%, below: gap, {
      set text(font: family, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, body)
    })
  }
  let label-row(label, content, size: 10.5pt, family: zh-serif, lang: "zh") = if filled(content) {
    block(width: 100%, {
      set text(font: family, size: size, lang: lang)
      set par(first-line-indent: 0pt, leading: 18pt - size, spacing: 18pt - size, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#content]
    })
  }
  if filled(value("article_kind")) {
    block(width: 100%, align(right, text(font: zh-strong, weight: "bold", value("article_kind"))))
  }
  centered(meta.title, size: 18pt, weight: "bold", gap: 6pt)
  if filled(value("subtitle")) {
    centered([——#value("subtitle")], size: 14pt, weight: "bold")
  }
  centered(author-line(), family: zh-kai)
  let u = unit-line()
  if filled(u) { centered([（#u）], size: 10.5pt) }
  let authors-email = authors.filter(a => filled(a.at("email", default: ""))).map(a => [#a.name（#a.email）]).join([；])
  let first-page = (
    if filled(value("received")) { [收稿日期：#value("received")] },
    if filled(value("revised")) { [修订日期：#value("revised")] },
    if named and filled(value("funding")) { [基金项目：#value("funding")] },
    if named and filled(value("first_author_bio")) { [作者简介：#value("first_author_bio")] },
    if named and filled(value("correspondence")) { [通信作者：#value("correspondence")] },
    if named and not filled(value("correspondence")) and filled(authors-email) { [电子邮箱：#authors-email] },
  ).filter(filled)
  if first-page.len() > 0 {
    footnote(numbering: n => [], first-page.join(linebreak()))
    counter(footnote).update(0)
  }
  label-row([摘　要：], section("abstract"))
  if meta.keywords_list.len() > 0 { label-row([关 键 词：], meta.keywords_list.join("；")) }
  let labels = (
    if filled(value("classification")) { [中图分类号：#value("classification")] },
    if filled(value("document_code")) { [文献标识码：#value("document_code")] },
    if filled(value("article_number")) { [文章编号：#value("article_number")] },
  ).filter(filled)
  if labels.len() > 0 { label-row([], labels.join([　])) }
  if filled(value("doi")) { label-row([DOI：], value("doi")) }
  v(10pt)
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1"): h => context {
      let later = query(selector(heading).after(h.location(), inclusive: false))
      let sub = later.len() > 0 and later.first().level > 1
      if h.body in ([引言], [前言]) and not sub {
        counter(heading).update(0)
        block(sticky: true, h.body)
      } else { h }
    }
    section("body")
  }
  if filled(section("appendix")) {
    let appendix-content = section("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and filled(section("acknowledgements")) { label-row([致谢：], section("acknowledgements")) }
  if filled(section("bibliography")) or filled(section("bib_manual")) {
    block(width: 100%, above: 12pt, below: lead, sticky: true, align(left, text(font: zh-strong, weight: "bold")[参考文献：]))
    render-bib(section("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 21pt)
  }
  if filled(value("title_en")) or filled(section("abstract-en")) {
    pagebreak(weak: true)
    centered(value("title_en"), size: 16pt, family: latin-serif, lang: "en", weight: "bold", gap: 12pt)
    centered(author-line(en: true), family: latin-serif, lang: "en")
    let a = unit-line(en: true)
    if filled(a) { centered([(#a)], size: 10.5pt, family: latin-serif, lang: "en") }
    label-row([Abstract: ], section("abstract-en"), size: 11pt, family: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 {
      label-row([Key words: ], meta.keywords_en_list.join("; "), family: latin-serif, lang: "en")
    }
  }
}
