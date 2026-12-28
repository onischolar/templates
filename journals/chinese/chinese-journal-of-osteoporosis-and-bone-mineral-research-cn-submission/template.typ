#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let list-units = authors.map(units).flatten()
  let names = list-units.map(u => u.name).dedup()
  let author-line(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let ids = units(a).map(u => names.position(x => x == u.name) + 1).dedup()
      [#a.at(k)#if names.len() > 1 and ids.len() > 0 { super(ids.map(str).join(",")) }]
    }).join(if en { [, ] } else { [　] })
  }
  let addresses(en: false) = {
    let out = ()
    for (i, n) in names.enumerate() {
      let u = list-units.find(x => x.name == n and has(x.at("name_en", default: "")))
      let s = if en { if u != none { u.name_en } } else { n }
      if has(s) {
        out.push([#if names.len() > 1 { [#(i + 1). ] }#s])
      }
    }
    out.join(if en { [; ] } else { [；] })
  }
  let identity = if not meta.is_blind {
    let contact = field("correspondence")
    if has(contact) { contact }
    else {
      authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
    }
  } else { [] }
  let size = 10.5pt
  let lead = 10.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: size, lang: "zh", top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 7pt, gap: 4pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show footnote.entry: set text(size: 9pt)
  let center-line(body, en: false, bold: false) = if has(body) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, body)
    })
  }
  let labeled(label, body, en: false) = if has(body) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#body]
    })
  }
  let notes = if not meta.is_blind {
    (
      if has(field("funding")) { [基金项目：#field("funding")] },
      if has(addresses()) { [作者单位：#addresses()] },
      if has(addresses(en: true)) { [Affiliations: #addresses(en: true)] },
      if has(identity) { [通信作者：#identity] },
      if has(field("author_bio")) { [作者简介：#field("author_bio")] },
    ).filter(has)
  } else { () }
  if has(field("article_kind")) {
    block(width: 100%, align(right, [·#field("article_kind")·]))
  }
  center-line([#meta.title#if notes.len() > 0 {
    footnote(numbering: n => [])[#notes.join(parbreak())]
    counter(footnote).update(0)
  }], bold: true)
  center-line(author-line())
  labeled([摘要　], slot("abstract"))
  if meta.keywords_list.len() > 0 {
    labeled([关键词　], meta.keywords_list.join("；"))
  }
  if has(field("title_en")) or has(slot("abstract-en")) {
    center-line(field("title_en"), en: true, bold: true)
    center-line(author-line(en: true), en: true)
    labeled([Abstract　], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 {
      labeled([Keywords　], meta.keywords_en_list.join("; "), en: true)
    }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: size, weight: "bold")
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: size, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set text(font: zh-serif, size: size)
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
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
    labeled([致谢　], slot("acknowledgements"))
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, align(center, strong[参考文献]))
    render-bib(slot("bibliography"), size: size, leading: lead, entry-spacing: lead, hanging-indent: 21pt)
  }
}
