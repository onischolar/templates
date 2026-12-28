#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let institutions = all-units.map(u => u.name).dedup()
  let author-names(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let indexes = units(a).map(u => str(institutions.position(x => x == u.name) + 1)).dedup()
      [#a.at(key)#if institutions.len() > 1 and indexes.len() > 0 { super(indexes.join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let unit-line(en: false) = institutions.enumerate().map(((i, n)) => {
    let u = all-units.find(x => x.name == n and has(x.at("name_en", default: "")))
    let v = if en { if u != none { u.name_en } } else { n }
    if has(v) { [#if institutions.len() > 1 { [#(i + 1). ] }#v] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let leading = 6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25.4mm, y: 25.4mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: leading, spacing: leading, justify: true)
  let middle(content, size: 12pt, family: zh-serif, weight: "regular", lang: "zh", gap: 6pt) = if has(content) {
    block(width: 100%, below: gap, {
      set text(font: family, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
      align(center, content)
    })
  }
  let row(label, value, size: 10.5pt, family: zh-serif, lang: "zh") = if has(value) {
    block(width: 100%, {
      set text(font: family, size: size, lang: lang)
      set par(first-line-indent: 0pt, leading: 18pt - size, spacing: 18pt - size)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#value]
    })
  }
  if has(get("doi")) { row([DOI：], get("doi")) }
  middle(meta.title, size: 18pt, weight: "bold", gap: 12pt)
  if authors.len() > 0 {
    middle(author-names(), size: 12pt, family: zh-kai)
    let addresses = unit-line()
    if has(addresses) { middle([（#addresses）], size: 10.5pt) }
  }
  row([摘要：], part("abstract"))
  if meta.keywords_list.len() > 0 { row([关键词：], meta.keywords_list.join("；")) }
  let codes = (
    if has(get("classification")) { [中图分类号：#get("classification")] },
    if has(get("document_code")) { [文献标志码：#get("document_code")] },
    if has(get("article_number")) { [文章编号：#get("article_number")] },
  ).filter(has)
  if codes.len() > 0 { row([], codes.join([　])) }
  if has(get("title_en")) or has(part("abstract-en")) {
    v(10pt)
    middle(get("title_en"), size: 14pt, family: latin-serif, weight: "bold", lang: "en")
    middle(author-names(en: true), family: latin-serif, lang: "en")
    let addresses = unit-line(en: true)
    if has(addresses) { middle([(#addresses)], size: 10.5pt, family: latin-serif, lang: "en") }
    row([Abstract: ], part("abstract-en"), family: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 {
      row([Key words: ], meta.keywords_en_list.join("; "), family: latin-serif, lang: "en")
    }
  }
  v(10pt)
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: leading, spacing: leading, justify: false)
  show heading.where(level: 1): set block(above: leading, below: leading, sticky: true)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: leading, spacing: leading, justify: false)
  show heading.where(level: 2): set block(above: leading, below: leading, sticky: true)
  show heading.where(level: 3): set par(first-line-indent: 0pt, leading: leading, spacing: leading, justify: false)
  show heading.where(level: 3): set block(above: leading, below: leading, sticky: true)
  show heading.where(level: 4): it => [#numbering("(1)", counter(heading).get().last())　#it.body　]
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: leading, below: leading)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(part("body")) { oni-run-in-headings(part("body"), levels: (4,)) }
  if has(part("appendix")) {
    let appendix-content = part("appendix")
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
        oni-run-in-headings(appendix-content, levels: (4,))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and has(part("acknowledgements")) { row([致谢：], part("acknowledgements")) }
  if has(part("bibliography")) or has(part("bib_manual")) {
    block(width: 100%, above: 12pt, below: leading, sticky: true, align(left, text(font: zh-strong, weight: "bold")[参考文献（References）]))
    render-bib(part("bibliography"), size: 10.5pt, leading: 6pt, entry-spacing: 6pt, hanging-indent: 21pt)
  }
  if not meta.is_blind {
    row([基金项目：], get("funding"))
    row([Funding: ], get("funding_en"), family: latin-serif, lang: "en")
    row([作者简介：], get("author_bio"))
    let contacts = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name（#a.email）]).join([；])
    row([通信信息：], if has(get("contact")) { get("contact") } else { contacts })
  }
}
