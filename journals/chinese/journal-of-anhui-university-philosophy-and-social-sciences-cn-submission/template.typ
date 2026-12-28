#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let filled(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let persons = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: persons.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 26mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  // Both citations and author's explanatory notes restart from ① on each page.
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 9pt, separator: line(length: 35%, stroke: 0.5pt))
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)

  let paragraph(c, size: 10.5pt, font: zh-serif, weight: "regular", alignment: left, gap: 5pt, stick: false) = block(
    width: 100%, below: gap, sticky: stick, {
      set text(size: size, font: font, weight: weight)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: alignment == left)
      align(alignment, c)
    }
  )
  let byline(en: false) = persons.map(a => {
    let tr = a.at("name_en", default: "")
    if en and filled(tr) { tr } else { a.name }
  }).join(if en { ", " } else { "　" })
  let units = persons.map(a => a.at("affiliation_list", default: ())).flatten()
  let institute(en: false) = units.map(a => if en { a.at("name_en", default: "") } else { a.name }).filter(filled).dedup().join(if en { "; " } else { "；" })

  paragraph(meta.title, size: 20pt, weight: "bold", alignment: center, gap: 10pt, stick: true)
  if filled(field("subtitle")) {
    paragraph([——#field("subtitle")], size: 15pt, alignment: center, stick: true)
  }
  if not meta.is_blind and filled(field("exclusive_statement")) {
    paragraph(field("exclusive_statement"), weight: "bold", alignment: center)
  }
  if not meta.is_blind and filled(field("rights_statement")) {
    paragraph(field("rights_statement"), size: 12pt, weight: "bold")
  }
  if persons.len() > 0 {
    paragraph(byline(), size: 13pt, alignment: center, stick: true)
    if filled(institute()) { paragraph([（#institute()）], alignment: center, stick: filled(slot("abstract"))) }
  }
  if filled(slot("abstract")) {
    paragraph([#strong[内容提要：]#slot("abstract")], stick: meta.keywords_list.len() > 0)
  }
  if meta.keywords_list.len() > 0 {
    paragraph([#strong[关键词：]#meta.keywords_list.join("；")])
  }
  if not meta.is_blind {
    for (k, label) in (("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_info", "通信作者："), ("contact_address", "联系信息：")) {
      if filled(field(k)) { paragraph([#strong[#label]#field(k)]) }
    }
  }
  if filled(field("clc")) { paragraph([中图分类号：#field("clc")]) }
  if filled(field("title_en")) or filled(slot("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if filled(field("title_en")) {
      paragraph(field("title_en"), size: 14pt, font: latin-serif, weight: "bold", alignment: center, stick: true)
    }
    if persons.len() > 0 {
      paragraph(byline(en: true), font: latin-serif, alignment: center, stick: true)
      if filled(institute(en: true)) { paragraph(institute(en: true), font: latin-serif, alignment: center) }
    }
    if filled(slot("abstract-en")) {
      paragraph([#strong[Abstract: ]#slot("abstract-en")], font: latin-serif, stick: meta.keywords_en_list.len() > 0)
    }
    if meta.keywords_en_list.len() > 0 {
      paragraph([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif)
    }
  }

  set heading(numbering: (..nums) => {
    let levels = nums.pos()
    let n = levels.last()
    if levels.len() == 1 { numbering("一、", n) }
    else if levels.len() == 2 { [（#numbering("一", n)）] }
    else if levels.len() == 3 { numbering("1.", n) }
    else { [（#n）] }
  })
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(font: zh-serif)
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 9pt, below: 6pt, sticky: true)
  show heading: set align(left)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target, it.element.body)
  } else { it }
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(0.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show: oni-figures.with(layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 7pt, align(center, p.captions))
      align(center, p.body)
    } else {
      align(center, p.body)
      align(center, p.captions)
    }
    if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: 9pt, p.note))) }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  if filled(slot("body")) { slot("body") }
  if filled(slot("appendix")) {
    let appendix-content = slot("appendix")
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
  if not meta.is_blind and filled(slot("acknowledgements")) { heading(numbering: none)[致谢]; slot("acknowledgements") }
  // The journal uses citations as footnotes; a separate manual supplement is retained only as entered.
  if filled(slot("bib_manual")) { heading(numbering: none)[补充文献]; slot("bib_manual") }
}
