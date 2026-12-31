#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let exists(v) = v not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let docpart(k) = slots.at(k, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let addresses = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let unique = addresses.map(a => a.name).filter(exists).dedup()
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 23mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5pt, spacing: 5pt, justify: true)
  let signature(person, english: false) = {
    let roman = person.at("name_en", default: "")
    if english and exists(roman) {
      let words = roman.split(" ").filter(x => x != "")
      if person.name.match(regex("[一-龥]")) != none and words.len() > 0 {
        (upper(words.first()), ..words.slice(1)).join(" ")
      } else {
        roman
      }
    } else {
      person.name
    }
    let own = person.at("affiliation_list", default: ()).map(x => x.name).filter(x => x in unique).dedup()
    if unique.len() > 1 and own.len() > 0 {
      super(own.map(x => str(unique.position(y => y == x) + 1)).join(","))
    }
  }
  let authors-row(english: false) = people.map(p => signature(p, english: english)).join(if english { ", " } else { "　" })
  let unit-list(english: false) = {
    let entries = ()
    for (i, name) in unique.enumerate() {
      let translated = addresses.find(a => a.name == name and exists(a.at("name_en", default: "")))
      let entry = if english { if translated != none { translated.name_en } else { none } } else { name }
      if exists(entry) {
        entries.push(if unique.len() > 1 { [#(i+1). #entry] } else { entry })
      }
    }
    entries.join(linebreak())
  }
  let headrow(value, font, size, weight: "regular", after: 5pt, keep: false) = block(width: 100%, above: 0pt, below: after, sticky: keep, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    align(left, value)
  })
  let metadata = ()
  if not meta.is_blind {
    for (key, label) in (("author_bio", "作者简介"), ("author_contributions", "作者贡献"), ("funding", "基金项目"), ("funding_en", "Funding"), ("corresponding_info", "通信作者"), ("contact_address", "通信地址")) {
      if exists(field(key)) { metadata.push([#text(font: zh-strong, weight: "bold", label)：#field(key)]) }
    }
  }
  
  set footnote.entry(separator: line(length: 100%, stroke: .45pt), indent: 0pt, clearance: 9pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  headrow(meta.title, zh-strong, 19pt, weight: "bold", after: 12pt, keep: true)
  if metadata.len() > 0 {
    footnote(numbering: _ => [], metadata.join(linebreak()))
  }
  if people.len() > 0 {
    headrow(authors-row(), zh-fangsong, 13pt, after: 5pt, keep: true)
    let units = unit-list()
    if exists(units) { headrow(units, zh-serif, 9pt, after: 15pt) }
  }
  if exists(docpart("abstract")) or meta.keywords_list.len() > 0 or exists(field("document_code")) or exists(field("clc")) {
    block(width: 100%, fill: luma(239), inset: (x: 7mm, y: 6pt), above: 8pt, below: 13pt, {
      set text(font: zh-kai, size: 10.5pt)
      set par(first-line-indent: (amount: 2em, all: true), leading: 5pt, spacing: 5pt, justify: true)
      if exists(docpart("abstract")) { par([#text(font: zh-strong, weight: "bold")[摘要：]#docpart("abstract")]) }
      if meta.keywords_list.len() > 0 { par([#text(font: zh-strong, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
      if exists(field("document_code")) or exists(field("clc")) {
        par([
          #if exists(field("document_code")) { [#text(font: zh-strong, weight: "bold")[文献标识码：]#field("document_code")] }
          #if exists(field("clc")) { [　#text(font: zh-strong, weight: "bold")[中图分类号：]#field("clc")] }
        ])
      }
    })
  }
  set heading(numbering: (..nums) => {
    let n = nums.pos()
    if n.len() == 1 {
      numbering("一、", n.first())
    } else if n.len() == 2 {
      [（#numbering("一", n.last())）]
    } else if n.len() == 3 {
      [#n.last().]
    } else {
      [(#n.last())]
    }
  })
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show heading: set block(above: 8pt, below: 7pt, sticky: true)
  show heading.where(level: 1): set text(size: 14.5pt)
  show heading.where(level: 2): set pad(left: 2em)
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading.where(level: 3): set pad(left: 2em)
  show heading.where(level: 4): set text(font: zh-serif, weight: "regular")
  show heading.where(level: 4): set pad(left: 2em)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 8.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  // An explicitly supplied translation is retained; it is not generated automatically.
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  docpart("body")
  if exists(docpart("appendix")) {
    render-appendix(docpart("appendix"))
  }
  let back-heading(title)={
    show heading.where(level:1):set text(size:10.5pt)
    show heading.where(level:1):set pad(left:2em)
    heading(numbering:none,level:1,title)
  }
  if not meta.is_blind and exists(docpart("acknowledgements")) {
    back-heading([致谢])
    docpart("acknowledgements")
  }
  if exists(docpart("bibliography")) {
    back-heading([参考文献：])
    set par(justify: false)
    render-bib(docpart("bibliography"), size: 9pt, leading: 5pt, entry-spacing: 5pt)
  }
  if exists(field("innovation")) {
    heading(numbering: none, level: 2)[创新点简介]
    field("innovation")
  }
  if exists(field("ai_disclosure")) {
    heading(numbering: none, level: 2)[AI使用声明]
    field("ai_disclosure")
  }
  // The English summary follows the references and all submission declarations.
  if exists(field("title_en")) or exists(docpart("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if exists(field("title_en")) {
      headrow(field("title_en"), latin-serif, 14pt, weight: "bold", after: 10pt, keep: true)
    }
    if people.len() > 0 {
      headrow(authors-row(english: true), latin-serif, 12pt, keep: true)
      let units = unit-list(english: true)
      if exists(units) { headrow(units, latin-serif, 9pt, keep: true) }
    }
    if exists(docpart("abstract-en")) {
      block(width: 100%, above: 8pt, below: 7pt, sticky: meta.keywords_en_list.len() > 0, {
        set text(font: latin-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
        grid(columns: (43pt, 1fr), align: left + top, strong[Summary], docpart("abstract-en"))
      })
    }
    if meta.keywords_en_list.len() > 0 {
      block(width: 100%, {
        set text(font: latin-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
        grid(columns: (43pt, 1fr), align: left + top, strong[Keywords], meta.keywords_en_list.join("; "))
      })
    }
  }
}
