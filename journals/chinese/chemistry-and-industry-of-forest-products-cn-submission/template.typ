#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    if p.above { p.words; p.captions }
    p.body
    if p.kind == image and p.note != none { block(above: 3pt, align(center, text(size: 8pt, p.note))) }
    if not p.above { p.captions }
    if p.kind != image and p.note != none { block(above: 3pt, align(left, text(size: 8pt, p.note))) }
    p.footnotes
  })
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: [])
  let has(k) = part(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).dedup()
  let en-unit(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let correspondents = people.filter(a => a.at("corresponding", default: false))
  let emails = correspondents.map(a => a.at("email", default: "")).filter(s => s != "").join("; ")
  let lead = 5.1pt
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: 20mm, numbering: "1")
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let full(c, font: zh-serif, size: 9pt, weight: "regular", where: left, gap: 3pt) = block(width: 100%, above: gap, below: gap, align(where, {
    set text(font: font, size: size, top-edge: size, bottom-edge: 0pt, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: where == left)
    c
  }))
  let byline(en: false) = people.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if units.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(units.position(n => n == u.name) + 1)).dedup().join(",")) }
    #if a.at("corresponding", default: false) { super("*") }
  ]).join([, ])
  let orgs(en: false) = units.enumerate().filter(((i,n)) => not en or en-unit(n) != none).map(((i,n)) => [
    #if units.len() > 1 { [#(i+1). ] }
    #if en { en-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let foot-info = not meta.is_blind and (emails not in (none, "") or ("received_date", "funding", "author_bio", "corresponding_bio").any(k => val(k) != ""))
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 7.5pt, top-edge: 7.5pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  let info = {
    for (key, label) in (("received_date", "收稿日期："), ("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_bio", "通信作者：")) {
      if val(key) != "" { [#label#val(key)]; parbreak() }
    }
    if emails not in (none, "") { [E-mail: #emails] }
  }
  full(meta.title, font: zh-sans, size: 22pt, where: center, gap: 12pt)
  if people.len() > 0 { full([#byline()#if foot-info { footnote(numbering: _ => "", info) }], font: zh-kai, size: 12pt, where: center, gap: 6pt) }
  else if foot-info { footnote(numbering: _ => "", info) }
  if units.len() > 0 { full([(#orgs())], font: zh-kai, where: center) }
  if has("abstract") { full([#text(font: zh-sans, weight: "bold")[摘　要：]#part("abstract")], font: zh-kai) }
  if meta.keywords_list.len() > 0 { full([#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("；")], font: zh-kai) }
  if ("classification", "document_code", "article_number").any(k => val(k) != "") {
    full([
      #if val("classification") != "" { [#text(font: zh-sans, weight: "bold")[中图分类号：]#val("classification")　] }
      #if val("document_code") != "" { [文献标志码：#val("document_code")　] }
      #if val("article_number") != "" { [文章编号：#val("article_number")] }
    ])
  }
  if val("title_en") != "" { full(val("title_en"), font: latin-serif, size: 16pt, weight: "bold", where: center, gap: 10pt) }
  if people.any(a => a.at("name_en", default: "") != "") { full(byline(en: true), font: latin-serif, size: 10.5pt, where: center) }
  if units.any(n => en-unit(n) != none) { full([(#orgs(en: true))], font: latin-serif, where: center) }
  if has("abstract-en") { full([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { full([#strong[Key word: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  let body = part("body")
  let headings = body.fields().at("children", default: (body,)).filter(c => c.func() == heading)
  let first = headings.at(0, default: none)
  let next = headings.at(1, default: none)
  let intro = first != none and first.body in ([引言], [前言]) and (next == none or next.at("depth", default: 1) == 1)
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.len() == 1 and n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1", ..n)
  })
  show heading: set text(size: 10.5pt, weight: "regular")
  show heading.where(level: 1): set text(font: zh-serif, size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-sans, weight: "bold")
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): it => if intro and it.body in ([引言], [前言]) { [] } else { it }
  let runin(it, family) = context {
    h(-2em)
    text(font: family, size: 10.5pt, [#if it.numbering != none { counter(heading).display(it.numbering); h(.5em) }#it.body])
    h(.8em)
  }
  show heading.where(level: 3): it => runin(it, zh-kai)
  show heading.where(level: 4): it => runin(it, zh-fangsong)
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.6em))
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "bold")
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  show table: set text(size: 8pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  oni-run-in-headings(body, levels: (3,4))
  if has("appendix") {
    let appendix-content = part("appendix")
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
        oni-run-in-headings(appendix-content, levels: (3,4))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and has("acknowledgements") { full([#text(font: zh-sans, weight: "bold")[致谢：]#part("acknowledgements")], font: zh-kai) }
  if has("bibliography") or has("bib_manual") {
    block(sticky: true, text(font: zh-sans, size: 9pt, weight: "bold")[参考文献：])
    if has("bibliography") { render-bib(part("bibliography"), size: 7.5pt, leading: 4pt, entry-spacing: 4pt) }
    else { render-bib(part("bib_manual"), size: 7.5pt, leading: 4pt, entry-spacing: 4pt) }
  }
}
