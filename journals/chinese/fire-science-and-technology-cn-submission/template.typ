#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let unit-list = authors.map(units).flatten()
  let names = unit-list.map(u => u.name).dedup()
  let name-line(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let ids = units(a).map(u => names.position(x => x == u.name) + 1).dedup()
      [#a.at(k)#if names.len() > 1 and ids.len() > 0 { super(ids.map(str).join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let units-line(en: false) = {
    let result = ()
    for (i, n) in names.enumerate() {
      let u = unit-list.find(a => a.name == n and has(a.at("name_en", default: "")))
      let s = if en { if u != none { u.name_en } } else { n }
      if has(s) { result.push([#if names.len() > 1 { [#(i + 1). ] }#s]) }
    }
    result.join(if en { [; ] } else { [；] })
  }
  let ink = rgb("#155985")
  let size = 10pt
  let lead = 5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(
    paper: "a4",
    margin: 20mm,
    columns: 2,
    numbering: "1",
    number-align: bottom + center,
    header: {
      set text(font: zh-serif, size: 8pt, fill: black)
      set par(first-line-indent: 0pt)
      grid(columns: (1fr, 1fr), align(left, [消防科学与技术]), align(right, text(font: latin-serif)[Fire Science and Technology]))
      line(length: 100%, stroke: 0.4pt)
    },
  )
  set columns(gutter: 19pt)
  set text(font: zh-serif, size: size, lang: "zh", top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: (amount: 20pt, all: true), leading: lead, spacing: lead, justify: true)
  let center-row(body, en: false, weight: "regular", size: 10pt, color: black) = if has(body) {
    block(width: 100%, below: 4pt, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: size, weight: weight, fill: color)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      align(center, body)
    })
  }
  let labeled(label, body, en: false, size: 9pt) = if has(body) {
    block(width: 100%, below: 3pt, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: size)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
      [#strong(label)#body]
    })
  }
  let front = {
    if has(field("article_kind")) {
      block(width: 100%, align(right, text(size: 9pt)[#field("article_kind")]))
    }
    center-row(meta.title, size: 18pt, weight: "bold", color: ink)
    center-row(name-line(), size: 11pt)
    let cn = units-line()
    if has(cn) { center-row([（#cn）], size: 9pt) }
    labeled([摘　要：], slot("abstract"))
    if meta.keywords_list.len() > 0 {
      labeled([关键词：], meta.keywords_list.join("；"))
    }
    let codes = (
      if has(field("classification")) { [中图分类号：#field("classification")] },
      if has(field("document_code")) { [文献标志码：#field("document_code")] },
    ).filter(has)
    if codes.len() > 0 { labeled([], codes.join([　])) }
    if has(field("title_en")) or has(slot("abstract-en")) {
      v(4pt)
      center-row(field("title_en"), en: true, size: 13pt, weight: "bold", color: ink)
      center-row(name-line(en: true), en: true)
      let en = units-line(en: true)
      if has(en) { center-row([(#en)], en: true, size: 9pt) }
      labeled([Abstract: ], slot("abstract-en"), en: true)
      if meta.keywords_en_list.len() > 0 {
        labeled([Key words: ], meta.keywords_en_list.join("; "), en: true)
      }
    }
  }
  let email-line = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let notes = if not meta.is_blind {
    (
      if has(field("funding")) { [基金项目：#field("funding")] },
      if has(field("first_author_bio")) { [作者简介：#field("first_author_bio")] },
      if has(field("correspondence")) { [通信作者：#field("correspondence")] },
      if not has(field("correspondence")) and has(email-line) { [联系邮箱：#email-line] },
    ).filter(has)
  } else { () }
  let notes-block = if notes.len() > 0 {
    block(width: 100%, {
      line(length: 33%, stroke: 0.4pt)
      for n in notes { labeled([], n, size: 8pt) }
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notes-block, share: 0.85) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 7pt, notes-block) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 7pt, front)
      if notes.len() > 0 {
        place(bottom, scope: "parent", float: true, clearance: 7pt, notes-block)
      }
    }
  }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10pt, weight: "bold")
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set text(size: 11pt)
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading.where(level: 4): set text(font: zh-serif, weight: "regular")
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 8.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(stroke: 0.4pt, align: center + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 8pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(slot("body")) { slot("body") }
  if has(slot("appendix")) {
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
  if not meta.is_blind and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 6pt, below: 4pt, sticky: true, strong[参考文献：])
    render-bib(slot("bibliography"), size: 8.5pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 17pt)
  }
}
