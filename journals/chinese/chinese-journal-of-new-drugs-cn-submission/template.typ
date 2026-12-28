#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let kind = meta.at("article_kind", default: "general")
  let clinical = kind == "clinical"
  let pharm = kind == "pharmacology"
  let new-review = kind == "new-drug-review"
  let prep = kind == "pharmaceutics"
  let pitch = if pharm { 22pt } else { 15.75pt }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let unit-names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let key = if en { "name_en" } else { "name" }
    let indexes = if unit-names.len() > 1 { units(a).map(u => unit-names.position(x => x == u.name) + 1).dedup() } else { () }
    [#a.at(key)#if indexes.len() > 0 { super(indexes.map(str).join(",")) }#if a.at("corresponding", default: false) { super("*") }]
  }).join(if en { [, ] } else { [，] })
  let addresses(en: false) = {
    let out = ()
    for (i, name) in unit-names.enumerate() {
      let unit = if en { all-units.find(u => u.name == name and has(u.at("name_en", default: ""))) } else { none }
      let value = if en { if unit != none { unit.name_en } else { "" } } else { name }
      if has(value) {
        out.push([#if unit-names.len() > 1 { [#(i + 1) ] }#value])
      }
    }
    out.join(if en { [; ] } else { [；] })
  }
  let notes = if named {
    (
      if has(get("funding")) { [*[基金项目]* #get("funding")] },
      if has(get("author_bio")) { [*[作者简介]* #get("author_bio")] },
      if has(get("corresponding_bio")) { [*[通讯作者]* #get("corresponding_bio")] },
    ).filter(has)
  } else { () }
  let margins = if clinical {
    (top: 20mm, bottom: 20mm, left: 20mm, right: 30mm)
  } else if new-review {
    (top: 25.4mm, bottom: 20mm, left: 20mm, right: 20mm)
  } else if pharm {
    (top: 25.4mm, bottom: 25.4mm, left: 25mm, right: 25mm)
  } else {
    (top: 25.4mm, bottom: 25.4mm, left: 31.75mm, right: 31.75mm)
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: if prep { "us-letter" } else { "a4" }, margin: margins, numbering: "1", number-align: right + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: pitch - 10.5pt, spacing: pitch - 10.5pt, justify: true)
  set footnote.entry(separator: line(length: 35%, stroke: 0.5pt), clearance: 7pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let row(content, size: 10.5pt, font: zh-serif, language: "zh", weight: "regular", alignment: center, gap: 6pt, sticky: false, italic: false) = if has(content) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: size, lang: language, weight: weight, style: if italic { "italic" } else { "normal" })
      set par(first-line-indent: if alignment == left { (amount: 21pt, all: true) } else { 0pt }, leading: calc.max(pitch - size, size * 0.5), spacing: calc.max(pitch - size, size * 0.5), justify: alignment == left)
      align(alignment, content)
    })
  }
  row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }], font: zh-strong, size: 14pt, weight: "bold", gap: 12pt, sticky: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 {
    row(author-line(), size: if clinical or pharm { 12pt } else { 10.5pt }, sticky: true, gap: 6pt)
    let addr = addresses()
    if has(addr) { row([（#addr）], gap: 12pt) }
  }
  if has(slot("abstract")) { row([*[摘要]* #slot("abstract")], alignment: left, gap: 7pt) }
  if meta.keywords_list.len() > 0 { row([*[关键词]* #meta.keywords_list.join("；")], alignment: left) }
  let indexing = (
    if has(get("classification")) { [*[中图分类号]* #get("classification")] },
    if has(get("document_code")) { [*[文献标志码]* #get("document_code")] },
  ).filter(has)
  if indexing.len() > 0 { row(indexing.join([　　]), alignment: left) }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(8pt)
    row(meta.at("title_en", default: ""), font: latin-serif, size: 14pt, weight: "bold", language: "en", gap: 10pt, sticky: true)
    if authors.len() > 0 {
      row(author-line(en: true), font: latin-serif, language: "en", sticky: true, gap: 6pt)
      let addr = addresses(en: true)
      if has(addr) { row([(#addr)], font: latin-serif, language: "en", italic: true, gap: 10pt) }
    }
    if has(slot("abstract-en")) { row([*[Abstract]* #slot("abstract-en")], font: latin-serif, language: "en", alignment: left, gap: 7pt) }
    if meta.keywords_en_list.len() > 0 { row([*[Key words]* #meta.keywords_en_list.join("; ")], font: latin-serif, language: "en", alignment: left) }
  }
  if has(slot("abstract")) or has(slot("abstract-en")) { v(8pt) }
  set heading(
    numbering: if clinical or pharm {
      (..n) => if n.pos().len() > 1 { n.pos().slice(1).map(str).join(".") } else { [] }
    } else { "1.1.1" },
    supplement: [节],
  )
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: pitch - 10.5pt, spacing: pitch - 10.5pt, justify: false)
  show heading.where(level: 1): set block(above: pitch - 10.5pt, below: pitch - 10.5pt, sticky: true)
  show heading.where(level: 1): set align(if clinical or pharm { center } else { left })
  show heading.where(level: 2): h => if not (clinical or pharm) {
    context [#if h.numbering != none { numbering(h.numbering, ..counter(heading).get()) }　#h.body　]
  } else {
    block(above: pitch - 10.5pt, below: pitch - 10.5pt, sticky: true, {
      set par(first-line-indent: 0pt, leading: pitch - 10.5pt, spacing: pitch - 10.5pt, justify: false)
      h
    })
  }
  show heading.where(level: 3): h => context [#if h.numbering != none { numbering(h.numbering, ..counter(heading).get()) }　#h.body　]
  show heading.where(level: 4): h => context [#if h.numbering != none { numbering(h.numbering, ..counter(heading).get()) }　#h.body　]
  show: oni-figures
  set figure(numbering: "1", gap: 5pt)
  show figure: set block(above: 5.25pt, below: 5.25pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: [　])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  let run-levels = if clinical or pharm { (3, 4) } else { (2, 3, 4) }
  oni-run-in-headings(slot("body"), levels: run-levels)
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
        oni-run-in-headings(appendix-content, levels: run-levels)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[志谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 7pt, below: 7pt, sticky: true, align(center, text(font: zh-strong, weight: "bold")[［参考文献］]))
    render-bib(slot("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 2em)
  }
}
