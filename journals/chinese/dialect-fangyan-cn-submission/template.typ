#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let names = units.map(u => u.name).filter(present).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let centered(body, font: zh-serif, size: 12pt, weight: "regular", gap: 7pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, body)
  })
  let person(a, en: false) = {
    let translated = a.at("name_en", default: "")
    if en and present(translated) { translated } else { a.name }
    if not en {
      let linked = a.at("affiliation_list", default: ()).map(u => u.name).filter(u => u in names).dedup()
      if names.len() > 1 and linked.len() > 0 { super(linked.map(u => str(names.position(x => x == u) + 1)).join(",")) }
    }
  }
  let labeled(label, data, en: false) = block(width: 100%, inset: (x: 4mm), above: 0pt, below: 6pt, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 11pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
    [#text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)#h(.8em)#data]
  })
  let title-notes = ()
  if not meta.is_blind {
    if present(field("funding")) { title-notes.push(field("funding")) }
    if present(field("author_contact")) { title-notes.push([联系地址：#field("author_contact")]) }
    if present(field("author_bio")) { title-notes.push([作者简介：#field("author_bio")]) }
    if present(section("acknowledgements")) { title-notes.push(section("acknowledgements")) }
  }
  let has-note = title-notes.len() > 0
  set footnote(numbering: n => numbering("①", calc.max(1, n - if has-note { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 4pt, clearance: 10pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  centered(if has-note { [#meta.title#footnote(numbering: _ => "*", title-notes.join(linebreak()))] } else { meta.title }, font: zh-strong, size: 19pt, weight: "bold", gap: 11pt, sticky: true)
  if authors.len() > 0 {
    centered(authors.map(a => person(a)).join(h(1em)), size: 14pt, gap: 5pt)
    if names.len() > 0 {
      centered([（#names.enumerate().map(((i, name)) => if names.len() > 1 { [#(i + 1)，#name] } else { name }).join("；")）], size: 10.5pt)
    }
  }
  if present(section("abstract")) { labeled("提要", section("abstract")) }
  if meta.keywords_list.len() > 0 { labeled("关键词", meta.keywords_list.join(h(1em))) }
  if present(field("phonetic_note")) { labeled("音标说明", field("phonetic_note")) }
  // Primary section labels use traditional editorial financial numerals,
  // followed by the ordinary decimal hierarchy from the current exemplar.
  set heading(numbering: (..numbers) => {
    let n = numbers.pos()
    if n.len() == 1 {
      let forms = ("零", "壹", "贰", "叁", "肆", "伍", "陆", "柒", "捌", "玖", "拾")
      if n.first() < forms.len() { forms.at(n.first()) } else { numbering("一", n.first()) }
    } else { numbering("1.1.1", ..n) }
  })
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 8pt, below: 8pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 11pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 11pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  section("body")
  if present(section("appendix")) {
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
  let manual = section("bib_manual")
  let entries = slots.at("bib_entries", default: ())
  if present(manual) or entries.len() > 0 {
    heading(numbering: none)[参考文献]
    {
      set par(justify: false)
      if present(manual) { render-bib(manual, size: 10.5pt, leading: 6pt, entry-spacing: 6pt) }
      // The printed bibliography lists Chinese entries before foreign ones.
      // Preserve the citation processor order inside each group.
      let chinese = entries.filter(e => e.at("lang", default: "") == "zh")
      let foreign = entries.filter(e => e.at("lang", default: "") != "zh")
      render-bib(oni-bib-default(mode: "hanging", entries: chinese + foreign), size: 10.5pt, leading: 6pt, entry-spacing: 6pt)
    }
  }
  if present(field("title_en")) {
    centered(field("title_en"), font: latin-serif, size: 15pt, weight: "bold", gap: 6pt, sticky: true)
    if authors.len() > 0 { centered(authors.map(a => person(a, en: true)).join(", "), font: latin-serif, size: 12pt) }
  }
  if present(section("abstract-en")) { labeled("Abstract", section("abstract-en"), en: true) }
  if meta.keywords_en_list.len() > 0 { labeled("Key words", meta.keywords_en_list.join("; "), en: true) }
}
