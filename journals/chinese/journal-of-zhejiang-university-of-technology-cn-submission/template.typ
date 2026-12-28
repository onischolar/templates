#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(v) = v not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = affiliations.map(a => a.name).filter(present).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  // The journal's submission FAQ specifically requests a single-column manuscript.
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom+center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let line-row(body, fs: 10.5pt, face: zh-serif, weight: "regular", al: left, gap: 6pt, stick: false) = block(width: 100%, below: gap, sticky: stick, {
    set text(font: face, size: fs, weight: weight)
    set par(first-line-indent: 0pt, leading: fs/2, spacing: fs/2, justify: al == left)
    align(al, body)
  })
  let name(a, en: false) = {
    let trans = a.at("name_en", default: "")
    if en and present(trans) { trans } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(x => x in units).dedup()
    if units.len() > 1 and ids.len() > 0 {
      super(ids.map(x => str(units.position(n => n == x) + 1)).join(","))
    }
    if a.at("corresponding", default: false) { super("*") }
  }
  let orgs(en: false) = {
    let data = ()
    for (i, label) in units.enumerate() {
      let source = affiliations.find(x => x.name == label and present(x.at("name_en", default: "")))
      let printed = if en { if source != none { source.name_en } } else { label }
      if present(printed) {
        data.push(if units.len() > 1 { [#(i+1). #printed] } else { printed })
      }
    }
    data.join(if en { "; " } else { "；" })
  }
  line-row(meta.title, fs: 18pt, face: zh-strong, weight: "bold", al: center, gap: 12pt, stick: true)
  if present(value("subtitle")) {
    line-row([——#value("subtitle")], fs: 13pt, al: center, stick: true)
  }
  if authors.len() > 0 {
    line-row(authors.map(a => name(a)).join("，"), fs: 12pt, face: zh-kai, al: center, stick: true)
    if units.len() > 0 {
      line-row([（#orgs()）], al: center, gap: 9pt)
    }
  }
  if present(section("abstract")) {
    line-row([#strong[摘要：]#section("abstract")])
  }
  if meta.keywords_list.len() > 0 {
    line-row([#strong[关键词：]#meta.keywords_list.join("；")])
  }
  if present(value("clc")) {
    line-row([#strong[中图分类号：]#value("clc")], gap: 12pt)
  }
  if present(value("title_en")) or present(section("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if present(value("title_en")) {
      line-row(value("title_en"), fs: 14pt, face: latin-serif, weight: "bold", al: center, stick: true)
    }
    if authors.len() > 0 {
      line-row(authors.map(a => name(a, en: true)).join(", "), fs: 11pt, face: latin-serif, al: center)
      let affiliation = orgs(en: true)
      if present(affiliation) { line-row(affiliation, face: latin-serif, al: center) }
    }
    if present(section("abstract-en")) {
      line-row([#strong[Abstract: ]#section("abstract-en")], face: latin-serif)
    }
    if meta.keywords_en_list.len() > 0 {
      line-row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], face: latin-serif, gap: 12pt)
    }
  }
  let note-items = ()
  if not meta.is_blind {
    for (k, label) in (("funding","基金项目："), ("author_bio","第一作者简介："), ("corresponding_info","联系人："), ("contact_address","联系信息：")) {
      if present(value(k)) { note-items.push([#label#value(k)]) }
    }
  }
  if note-items.len() > 0 {
    context {
      let notes = block(width: 100%, {
        line(length: 45%, stroke: .5pt)
        for n in note-items { line-row(n, fs: 9pt, gap: 3pt) }
      })
      if measure(notes, width: 160mm).height < 60mm {
        place(bottom, float: true, clearance: 8pt, notes)
      } else { notes }
    }
  }
  // Decimal headings, all flush left, as prescribed by the current call.
  set heading(numbering: "1.1")
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 3): set text(font: zh-serif, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 7pt, below: 7pt, sticky: true)
  show heading: set align(left)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 5pt, align(center, p.captions))
      align(center, p.body)
    } else {
      align(center, p.body)
      align(center, p.captions)
    }
    if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: .85em, p.note))) }
    p.footnotes
  })
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if present(section("body")) { section("body") }
  if present(section("appendix")) {
    let appendix-content = section("appendix")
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
  if not meta.is_blind and present(section("acknowledgements")) {
    heading(numbering: none)[致谢]
    section("acknowledgements")
  }
  if present(section("bibliography")) {
    heading(numbering: none)[参考文献]
    set par(justify: false)
    render-bib(section("bibliography"), size: 10.5pt, leading: 3pt, entry-spacing: 3pt)
  }
}
