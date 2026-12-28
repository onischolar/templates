#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let nonempty(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let affiliations-cn = affiliations.map(a => a.name).filter(nonempty).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25.4mm, y: 25.4mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 7pt, spacing: 7pt, justify: true)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let row(value, size: 10.5pt, face: zh-serif, weight: "regular", alignment: left, gap: 5pt, sticky: false) = block(
    width: 100%, below: gap, sticky: sticky, {
      set text(font: face, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: alignment == left)
      align(alignment, value)
    }
  )
  let foot = if meta.is_blind { () } else {
    (("author_bio", "作者简介："), ("funding", "基金项目："), ("corresponding_info", "通信作者："), ("contact_address", "联系方式：")).filter(x => nonempty(field(x.first())))
  }
  let foot-block() = block(width: 100%, {
    set text(font: zh-serif, size: 9pt)
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    line(length: 35%, stroke: .5pt)
    for (k, label) in foot { [#strong[#label]#field(k)]; parbreak() }
  })
  if foot.len() > 0 {
    // First-page author details are a separate text block, not floating nested footnotes.
    context {
      if measure(foot-block(), width: 159.2mm).height < 65mm {
        place(bottom, float: true, clearance: 7pt, foot-block())
      } else { foot-block() }
    }
  }
  row(meta.title, size: 20pt, face: zh-strong, weight: "bold", alignment: center, gap: 11pt, sticky: true)
  if nonempty(field("subtitle")) {
    row([——#field("subtitle")], size: 14pt, alignment: center, sticky: true)
  }
  if authors.len() > 0 {
    row(authors.map(a => a.name).join("　"), size: 12pt, alignment: center, sticky: true)
    if affiliations-cn.len() > 0 {
      row([（#affiliations-cn.join("；")）], alignment: center, sticky: nonempty(part("abstract")))
    }
  }
  if nonempty(part("abstract")) {
    row([#strong[摘要：]#part("abstract")], sticky: meta.keywords_list.len() > 0)
  }
  if meta.keywords_list.len() > 0 {
    row([#strong[关键词：]#meta.keywords_list.join("；")])
  }
  if nonempty(field("clc")) { row([中图分类号：#field("clc")]) }
  if not meta.is_blind and nonempty(field("rights_statement")) {
    row([#strong[特别说明：]#field("rights_statement")])
  }
  // The published submission guide explicitly requests an English translation of the title.
  if nonempty(field("title_en")) {
    row(field("title_en"), size: 14pt, face: latin-serif, weight: "bold", alignment: center, sticky: true)
  }
  if nonempty(part("abstract-en")) or meta.keywords_en_list.len() > 0 or authors.any(oni-a=>oni-a.at("name_en",default:"") not in (none,"")) {
    if authors.len() > 0 {
      if authors.any(oni-a=>oni-a.at("name_en",default:"") not in (none,"")) {row(authors.map(oni-a=>oni-a.at("name_en",default:"")).filter(oni-name=>oni-name not in (none,"")).join(", "), face: latin-serif, alignment: center, sticky: true)}
      let ens = affiliations.map(a => a.at("name_en", default: "")).filter(nonempty).dedup()
      if ens.len() > 0 { row(ens.join("; "), face: latin-serif, alignment: center) }
    }
    if nonempty(part("abstract-en")) {
      row([#strong[Abstract: ]#part("abstract-en")], face: latin-serif, sticky: meta.keywords_en_list.len() > 0)
    }
    if meta.keywords_en_list.len() > 0 {
      row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], face: latin-serif)
    }
  }

  set heading(numbering: (..nums) => {
    let all = nums.pos()
    if all.len() == 1 { numbering("一、", all.last()) }
    else if all.len() == 2 { [（#numbering("一", all.last())）] }
    else if all.len() == 3 { numbering("1.", all.last()) }
    else { [（#all.last()）] }
  })
  show heading: set text(font: zh-strong, weight: "bold", size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(font: zh-serif)
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
  show heading: set block(above: 8pt, below: 6pt, sticky: true)
  show heading: set align(left)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target, it.element.body)
  } else { it }
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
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
  if nonempty(part("body")) { part("body") }
  if nonempty(part("appendix")) {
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
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and nonempty(part("acknowledgements")) { heading(numbering: none)[致谢]; part("acknowledgements") }
  if nonempty(part("bibliography")) {
    row([参考文献], size: 12pt, weight: "bold", sticky: true)
    set par(justify: false)
    render-bib(part("bibliography"), size: 10.5pt, leading: 4.5pt, entry-spacing: 4.5pt)
  }
}
