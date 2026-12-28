#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.at("name", default: "")))
  let all = authors.map(units).flatten()
  let unit-names = all.map(u => u.name).dedup()
  let author-line(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = units(a).map(u => unit-names.position(n => n == u.name) + 1).dedup()
      [#a.at(key)#if unit-names.len() > 1 and ids.len() > 0 { super(ids.map(str).join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let affiliation-line(en: false) = {
    let values = ()
    for (i, n) in unit-names.enumerate() {
      let en-unit = all.find(u => u.name == n and has(u.at("name_en", default: "")))
      let s = if en { if en-unit != none { en-unit.name_en } } else { n }
      if has(s) { values.push([#if unit-names.len() > 1 { [#(i + 1). ] }#s]) }
    }
    values.join(if en { [; ] } else { [；] })
  }
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let centered(x, size: 10.5pt, font: zh-serif, en: false, weight: "regular", style: "normal") = if has(x) {
    block(width: 100%, below: lead, sticky: true, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: weight, style: style)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, x)
    })
  }
  let field(label, x, en: false) = if has(x) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label) #x]
    })
  }
  let corr = if has(get("correspondence")) { get("correspondence") }
    else { authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join("；") }
  let notes = if not meta.is_blind {
    (
      if has(get("first_author_bio")) { [【作者简介】#get("first_author_bio")] },
      if has(corr) { [【通信作者】#corr] },
      if has(get("funding")) { [【基金项目】#get("funding")] },
    ).filter(has)
  } else { () }
  centered([#meta.title#if notes.len() > 0 {
    footnote(numbering: n => [])[#notes.join(parbreak())]
    counter(footnote).update(0)
  }], size: 16pt, font: zh-strong, weight: "bold")
  centered(author-line(), size: 12pt)
  let cn = affiliation-line()
  if has(cn) { centered([（#cn）], size: 10.5pt) }
  field([【摘要】], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([【关键词】], meta.keywords_list.join("；")) }
  let codes = (
    if has(get("classification")) { [【中图分类号】#get("classification")] },
    if has(get("document_code")) { [【文献标识码】#get("document_code")] },
  ).filter(has)
  if codes.len() > 0 { field([], codes.join([　])) }
  if has(get("title_en")) or has(slot("abstract-en")) {
    v(lead)
    centered(get("title_en"), size: 14pt, font: latin-serif, en: true, weight: "bold")
    centered(author-line(en: true), size: 11pt, font: latin-serif, en: true, style: "italic")
    let en = affiliation-line(en: true)
    if has(en) { centered([(#en)], size: 10.5pt, font: latin-serif, en: true) }
    field([【Abstract】], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([【Keywords】], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  show: oni-caption-en-above
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(slot("body")) {
    show heading.where(level: 1, numbering: "1.1.1.1"): h => context {
      let earlier = query(selector(heading).before(h.location(), inclusive: false))
      let following = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and earlier.len() == 0 and (following.len() == 0 or following.first().level == 1) {
        counter(heading).update(0)
      } else { h }
    }
    slot("body")
  }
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
  if has(get("symbols")) {
    heading(numbering: none)[符号说明]
    block(width: 100%, {
      set par(first-line-indent: 0pt, leading: lead, spacing: lead)
      get("symbols")
    })
  }
  if not meta.is_blind and has(slot("acknowledgements")) { field([致谢：], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, align(center, text(font: zh-strong, size: 10.5pt)[参 考 文 献]))
    render-bib(slot("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
}
