#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let content(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let institutions(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all = authors.map(institutions).flatten()
  let unique = all.map(u => u.name).dedup()
  let byline(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let n = if en { a.name_en } else { a.name }
    let indices = institutions(a).map(u => str(unique.position(x => x == u.name) + 1)).dedup()
    let star = a.at("corresponding", default: false) == true or get("correspondence").starts-with(a.name + "：") or get("correspondence").starts-with(a.name + ":")
    let num = if unique.len() > 1 { indices.join(",") } else { "" }
    [#n#if num != "" or star { super(num + (if star { "*" } else { "" })) }]
  }).join(if en { [, ] } else { [，] })
  let affiliation(en: false) = unique.enumerate().map(((i, n)) => {
    let u = all.find(a => a.name == n and has(a.at("name_en", default: "")))
    let v = if en { if u != none { u.name_en } } else { n }
    if has(v) {
      if unique.len() > 1 { [#(i + 1). ] }
      v
    }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25.4mm, y: 25.4mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let top-line(t, size: 10.5pt, font: zh-serif, en: false, bold: false, space: 5.25pt) = if has(t) {
    block(width: 100%, below: space, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: size * 0.5, spacing: size * 0.5, justify: false)
      align(center, t)
    })
  }
  let abstract-line(label, t, en: false) = if has(t) {
    block(width: 100%, below: lead, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#t]
    })
  }
  let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let notes = (
    if named and has(get("received")) { [收稿日期：#get("received")] },
    if named and has(get("revised")) { [修回日期：#get("revised")] },
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("first_author_bio")) { [第一作者简介：#get("first_author_bio")] },
    if named and has(get("correspondence")) { [通信作者：#get("correspondence")] },
    if named and not has(get("correspondence")) and has(emails) { [E-mail：#emails] },
  ).filter(has)
  if notes.len() > 0 {
    place(bottom, float: true, clearance: 7pt, block(width: 100%, {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      line(length: 30%, stroke: 0.5pt)
      notes.join(linebreak())
    }))
  }
  top-line(meta.title, size: 18pt, font: zh-strong, bold: true, space: 10pt)
  top-line(byline(), size: 14pt, font: zh-kai)
  if has(affiliation()) { top-line([（#affiliation()）], size: 10.5pt, space: 8pt) }
  abstract-line([摘要：], content("abstract"))
  if meta.keywords_list.len() > 0 { abstract-line([关键词：], meta.keywords_list.join("；")) }
  if has(get("classification")) { abstract-line([中图分类号：], get("classification")) }
  if has(get("title_en")) or has(content("abstract-en")) {
    top-line(get("title_en"), size: 14pt, font: latin-serif, en: true, bold: true, space: 8pt)
    top-line(byline(en: true), font: latin-serif, en: true)
    let u = affiliation(en: true)
    if has(u) { top-line([(#u)], size: 10.5pt, font: latin-serif, en: true, space: 8pt) }
    abstract-line([Abstract: ], content("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { abstract-line([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, weight: "bold", size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: lead)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  content("body")
  if has(content("appendix")) {
    let appendix-content = content("appendix")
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
  if named and has(content("acknowledgements")) {
    heading(numbering: none)[致谢]
    content("acknowledgements")
  }
  if has(content("bibliography")) or has(content("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, size: 12pt)[参考文献])
    render-bib(content("bibliography"), size: 10.5pt, leading: lead, entry-spacing: lead, hanging-indent: 21pt)
  }
}
