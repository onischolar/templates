#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let keys = all-units.map(u => u.name).dedup()
  let authors-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let ids = units(a).map(u => str(keys.position(n => n == u.name) + 1)).dedup()
    let n = if en { a.name_en } else { a.name }
    [#n#if keys.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if a.at("corresponding", default: false) == true { super("*") }]
  }).join(if en { [, ] } else { [，] })
  let unit-line(en: false) = keys.enumerate().map(((i, n)) => {
    let u = all-units.find(x => x.name == n and has(x.at("name_en", default: "")))
    let t = if en { if u != none { u.name_en } } else { n }
    if has(t) { [#if keys.len() > 1 { [#(i + 1). ] }#t] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, fill: black, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 30%, stroke: 0.5pt), clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  let centered(t, size: 12pt, family: zh-serif, lang: "zh", weight: "regular") = if has(t) {
    block(width: 100%, below: lead, {
      set text(font: family, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, t)
    })
  }
  let field(label, t, family: zh-serif, lang: "zh", size: 11pt) = if has(t) {
    block(width: 100%, {
      set text(font: family, lang: lang, size: size)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#t]
    })
  }
  centered(meta.title, size: 18pt, family: zh-strong, weight: "bold")
  centered(authors-line(), family: zh-kai)
  let u = unit-line()
  if has(u) { centered([（#u）], size: 10.5pt) }
  let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let notes = (
    if named and has(get("received")) { [收稿日期：#get("received")] },
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("first_author_bio")) { [第一作者简介：#get("first_author_bio")] },
    if named and has(get("correspondence")) { [通信作者：#get("correspondence")] },
    if named and not has(get("correspondence")) and has(emails) { [电子邮箱：#emails] },
  ).filter(has)
  if notes.len() > 0 {
    footnote(numbering: n => [], notes.join(linebreak()))
    counter(footnote).update(0)
  }
  field([摘　要　], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词　], meta.keywords_list.join("；")) }
  if has(get("title_en")) or has(slot("abstract-en")) {
    centered(get("title_en"), size: 14pt, family: latin-serif, lang: "en", weight: "bold")
    centered(emph(authors-line(en: true)), family: latin-serif, lang: "en")
    let ue = unit-line(en: true)
    if has(ue) { centered([(#ue)], size: 10.5pt, family: latin-serif, lang: "en") }
    field([Abstract: ], slot("abstract-en"), family: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), family: latin-serif, lang: "en") }
  }
  let codes = (
    if has(get("classification")) { [中图分类号：#get("classification")] },
    if has(get("document_code")) { [文献标识码：#get("document_code")] },
  ).filter(has)
  if codes.len() > 0 { field([], codes.join([　])) }
  v(8pt)
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("1.", n.last()) }
    else if n.len() == 3 { numbering("（1）", n.last()) }
    else { numbering("a)", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading.where(level: 1): set text(font: zh-strong, size: 13pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): it => pad(left: 24pt, it)
  show heading.where(level: 3): set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 3): it => [#counter(heading).display(it.numbering)#it.body　]
  show heading.where(level: 4): it => [#counter(heading).display(it.numbering)#it.body　]
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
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
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (3, 4)) }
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
        oni-run-in-headings(appendix-content, levels: (3, 4))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(slot("acknowledgements")) { field([致谢：], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 12pt, below: lead, sticky: true, align(center, text(font: zh-strong, weight: "bold")[参 考 文 献]))
    render-bib(slot("bibliography"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 21pt)
  }
  if has(get("innovation")) { field([创新点简介：], get("innovation")) }
}
