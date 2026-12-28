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
  let unit-names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let key = if en { "name_en" } else { "name" }
    let indexes = units(a).map(u => unit-names.position(x => x == u.name) + 1).dedup()
    [#a.at(key)#if indexes.len() > 0 { super(indexes.map(str).join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let addresses(en: false) = {
    let results = ()
    for (i, name) in unit-names.enumerate() {
      let unit = if en { all-units.find(u => u.name == name and has(u.at("name_en", default: ""))) } else { none }
      let value = if en { if unit != none { unit.name_en } else { "" } } else { name }
      if has(value) { results.push([#(i + 1). #value]) }
    }
    results.join(if en { [; ] } else { [；] })
  }
  let notes = if named {
    (
      if has(get("funding")) { [*基金项目：* #get("funding")] },
      if has(get("funding_en")) { [*Foundation item:* #get("funding_en")] },
      if has(get("author_bio")) { [*作者简介：* #get("author_bio")] },
      if has(get("correspondence")) { [*通信作者：* #get("correspondence")] },
    ).filter(has)
  } else { () }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  set footnote.entry(separator: line(length: 30%, stroke: 0.4pt), clearance: 7pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let row(content, size: 10.5pt, font: zh-serif, language: "zh", weight: "regular", alignment: center, gap: 6pt, sticky: false) = if has(content) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: size, lang: language, weight: weight)
      set par(first-line-indent: 0pt, leading: size * 0.5, spacing: size * 0.5, justify: alignment == left)
      align(alignment, content)
    })
  }
  row([#meta.title#if notes.len() > 0 { footnote(numbering: _ => "*", notes.join(linebreak())) }], font: zh-strong, size: 18pt, weight: "bold", gap: 12pt, sticky: true)
  if notes.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 {
    row(author-line(), font: zh-kai, size: 12pt, gap: 6pt, sticky: true)
    let addr = addresses()
    if has(addr) { row([（#addr）], size: 9pt, gap: 10pt) }
  }
  if has(slot("abstract")) { row([*摘　要：* #slot("abstract")], alignment: left) }
  if meta.keywords_list.len() > 0 { row([*关键词：* #meta.keywords_list.join("；")], alignment: left) }
  if has(get("classification")) { row([*中图分类号：* #get("classification")], alignment: left) }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(8pt)
    row(meta.at("title_en", default: ""), font: latin-serif, size: 16pt, weight: "bold", language: "en", gap: 8pt, sticky: true)
    if authors.len() > 0 {
      row(author-line(en: true), font: latin-serif, size: 11pt, language: "en", sticky: true)
      let addr = addresses(en: true)
      if has(addr) { row([(#addr)], font: latin-serif, size: 9pt, language: "en", gap: 10pt) }
    }
    if has(slot("abstract-en")) { row([*Abstract:* #slot("abstract-en")], font: latin-serif, language: "en", alignment: left) }
    if meta.keywords_en_list.len() > 0 { row([*Key words:* #meta.keywords_en_list.join("; ")], font: latin-serif, language: "en", alignment: left) }
  }
  if has(slot("abstract")) or has(slot("abstract-en")) { v(6pt) }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show heading: set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-serif, size: 10.5pt, weight: "bold")
  if has(slot("symbols")) {
    heading(numbering: none)[参数符号表]
    slot("symbols")
  }
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5.25pt, below: 5.25pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: [　])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
  if has(slot("appendix")) {
    {
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }
  }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering: none)[参考文献]
    render-bib(slot("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 2em)
  }
}
