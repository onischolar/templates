#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(v) = v not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let institutions = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = institutions.map(u => u.name).filter(filled).dedup()
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 24mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.5pt, spacing: 5.5pt, justify: true)
  let front-row(c, size: 10.5pt, font: zh-serif, weight: "regular", pos: left, gap: 4pt, sticky: false) = block(width: 100%, below: gap, sticky: sticky, {
    set text(size: size, font: font, weight: weight)
    set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: pos == left)
    align(pos, c)
  })
  let author-line(english: false) = people.map(a => {
    let e = a.at("name_en", default: "")
    if english and filled(e) { e } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(x => x.name).filter(n => n in units).dedup()
    if units.len() > 1 and ids.len() > 0 {
      super(ids.map(n => str(units.position(x => x == n) + 1)).join(","))
    }
    if a.at("corresponding", default: false) { super("*") }
  }).join(if english { ", " } else { "，" })
  let affiliations(english: false) = {
    let result = ()
    for (i, name) in units.enumerate() {
      let org = institutions.find(x => x.name == name and filled(x.at("name_en", default: "")))
      let value = if english { if org != none { org.name_en } } else { name }
      if filled(value) { result.push(if units.len() > 1 { [#(i + 1). #value] } else { value }) }
    }
    result.join(if english { "; " } else { "；" })
  }
  let notes = if meta.is_blind { () } else {
    (("received_date", "收稿日期："), ("funding", "基金项目："), ("author_bio", "第一作者简介："), ("corresponding_info", "通信作者："), ("contact_address", "联系信息：")).filter(x => filled(field(x.first())))
  }
  let footer = block(width: 100%, {
    set text(size: 9pt)
    set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
    line(length: 30%, stroke: .5pt)
    for (k, title) in notes { [#strong[#title]#field(k)]; parbreak() }
  })
  if notes.len() > 0 {
    context { if measure(footer, width: 160mm).height < 55mm { place(bottom, float: true, clearance: 8pt, footer) } }
  }
  if filled(field("doi")) { front-row([DOI: #field("doi")], size: 9pt) }
  if filled(meta.title) { front-row(meta.title, font: zh-strong, size: 20pt, pos: center, gap: 9pt, sticky: people.len() > 0) }
  if people.len() > 0 {
    front-row(author-line(), font: zh-kai, size: 12pt, pos: center, sticky: filled(affiliations()))
    if filled(affiliations()) { front-row([( #affiliations() )], size: 9.5pt, pos: center, sticky: filled(section("abstract"))) }
  }
  if filled(section("abstract")) { front-row([#strong[摘要：]#section("abstract")], sticky: meta.keywords_list.len() > 0) }
  if meta.keywords_list.len() > 0 { front-row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  let classification = ()
  for (k, title) in (("clc", "中图分类号："), ("document_code", "文献标志码："), ("article_number", "文章编号：")) {
    if filled(field(k)) { classification.push([#strong[#title]#field(k)]) }
  }
  if classification.len() > 0 { front-row(classification.join(h(1.5em)), size: 9pt, gap: 9pt) }
  let translated = filled(field("title_en")) or filled(section("abstract-en")) or meta.keywords_en_list.len() > 0
  if translated {
    if filled(field("title_en")) { front-row(field("title_en"), font: latin-serif, size: 15pt, weight: "bold", pos: center, gap: 7pt, sticky: people.len() > 0) }
    if people.len() > 0 {
      front-row(author-line(english: true), font: latin-serif, size: 11pt, weight: "bold", pos: center, sticky: filled(affiliations(english: true)))
      if filled(affiliations(english: true)) { front-row([( #affiliations(english: true) )], font: latin-serif, size: 9.5pt, pos: center, sticky: filled(section("abstract-en"))) }
    }
    if filled(section("abstract-en")) { front-row([#strong[Abstract: ]#section("abstract-en")], font: latin-serif, sticky: meta.keywords_en_list.len() > 0) }
    if meta.keywords_en_list.len() > 0 { front-row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, gap: 8pt) }
  }
  if notes.len() > 0 {
    context { if measure(footer, width: 160mm).height >= 55mm { footer } }
  }
  set heading(numbering: "1.1")
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  show heading: set block(above: 8pt, below: 6pt, sticky: true)
  show heading: set align(left)
  show heading.where(body: [引言]): set heading(numbering: none)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) } else { it }
  set math.equation(numbering: "(1)", number-align: end)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 9.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]), layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 7pt, align(center, p.captions))
      align(center, p.body)
    } else {
      align(center, p.body)
      align(center, p.captions)
    }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9pt, p.note))) }
    p.footnotes
  })
  if filled(section("body")) { section("body") }
  if filled(section("appendix")) { {
      let ap-content=section("appendix")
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
    } }
  if not meta.is_blind and filled(section("acknowledgements")) { heading(numbering: none)[致谢]; section("acknowledgements") }
  if filled(section("bibliography")) {
    front-row([参考文献：], font: zh-strong, size: 10.5pt, sticky: true)
    { set par(justify: false); render-bib(section("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
  }
}
