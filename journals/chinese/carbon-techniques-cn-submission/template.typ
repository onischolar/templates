#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let p(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let orgs = authors.map(a => a.affiliation_list).flatten().map(u => u.name).filter(has).dedup()
  let unit-en(n) = {
    let u = authors.map(a => a.affiliation_list).flatten().find(u => u.name == n and has(u.at("name_en", default: "")))
    if u != none { u.name_en } else { n }
  }
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a => {
    let units = a.affiliation_list.map(u => u.name).filter(n => n in orgs).dedup()
    let nums = units.map(n => str(orgs.position(x => x == n) + 1))
    [#if en and has(a.at("name_en", default: "")) { a.name_en } else { a.name }#if orgs.len() > 1 and nums.len() > 0 { super(nums.join(",")) }#if a.at("corresponding", default: false) { super("*") }]
  }).join(if en { ", " } else { "，" })
  let affiliation(en: false) = orgs.enumerate().map(((i, n)) => {
    [#if orgs.len() > 1 { [#(i + 1). ] }#if en { unit-en(n) } else { n }]
  }).join(if en { "; " } else { "；" })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: .4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, justify: true)
  let row(c, size: 12pt, font: zh-serif, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: where == left)
    align(where, c)
  })
  let notices = if named {
    (
      if has(p("received_date")) { [收稿日期：#p("received_date")] },
      if has(p("funding")) { [基金项目：#p("funding")] },
      if has(p("author_bio")) { [作者简介：#p("author_bio")] },
      if has(p("corresponding_bio")) { [通讯作者：#p("corresponding_bio")] },
    ).filter(has)
  } else { () }
  row([#meta.title#if notices.len() > 0 { footnote(numbering: _ => [], notices.join(linebreak())) }], size: 18pt, font: zh-strong, weight: "bold", where: center, below: 8pt, sticky: true)
  if notices.len() > 0 { counter(footnote).update(0) }
  if authors.len() > 0 { row(byline(), size: 12pt, where: center, sticky: true) }
  if orgs.len() > 0 { row([（#affiliation()）], size: 10.5pt, where: center, below: 6pt) }
  if has(s("abstract")) { row([#strong[摘要：]#s("abstract")], size: 10.5pt) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")], size: 10.5pt) }
  let codes = (
    if has(p("classification")) { [中图分类号：#p("classification")] },
    if has(p("document_code")) { [文献标志码：#p("document_code")] },
  ).filter(has)
  if codes.len() > 0 { row(codes.join("　"), size: 10.5pt) }
  if has(p("title_en")) { row(p("title_en"), size: 15pt, font: latin-serif, weight: "bold", where: center, above: 8pt, below: 5pt, sticky: true) }
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(byline(en: true), size: 11pt, font: latin-serif, where: center, sticky: true) }
  if orgs.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row([(#affiliation(en: true))], size: 10.5pt, font: latin-serif, where: center, below: 5pt) }
  if has(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], size: 10.5pt, font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], size: 10.5pt, font: latin-serif, below: 7pt) }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(sticky: true, above: 7pt, below: 7pt)
  set math.equation(numbering: "(1)", supplement: [式])
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 10.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  s("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")) {render-appendix(s("appendix"), bare:{heading(numbering: none)[附录]})}
  if named and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")], above: 6pt) }
  let refs = if has(s("bibliography")) { s("bibliography") } else { s("bib_manual") }
  if has(refs) {
    row([参考文献], size: 12pt, font: zh-strong, weight: "bold", sticky: true, above: 8pt, below: 3pt)
    set par(justify: false)
    render-bib(refs, size: 10.5pt, leading: 4pt, entry-spacing: 4pt)
  }
  if has(s("graphical-abstract")) or has(p("graphical_abstract_text")) {
    pagebreak(weak: true)
    row([图文摘要], size: 16pt, font: zh-strong, weight: "bold", where: center, below: 10pt, sticky: true)
    row(meta.title, size: 14pt, weight: "bold", where: center, sticky: true)
    if authors.len() > 0 { row(authors.map(a => a.name).join("，"), where: center, below: 8pt) }
    if has(s("graphical-abstract")) { s("graphical-abstract") }
    if has(p("graphical_abstract_text")) { row(p("graphical_abstract_text"), where: left, above: 6pt) }
  }
  if has(s("supporting-information")) or has(s("supporting-contents")) {
    pagebreak(weak: true)
    counter(page).update(1)
    set heading(numbering: none)
    row([炭素技术　支持信息 / Supporting Information], size: 16pt, font: zh-strong, weight: "bold", where: center, below: 9pt, sticky: true)
    row(meta.title, size: 14pt, weight: "bold", where: center, sticky: true)
    if authors.len() > 0 { row(authors.map(a => a.name).join("，"), where: center, below: 8pt) }
    if has(s("supporting-contents")) {
      row([目录], size: 12pt, font: zh-strong, weight: "bold", sticky: true, above: 6pt)
      s("supporting-contents")
    }
    if has(s("supporting-information")) { s("supporting-information") }
  }
}
