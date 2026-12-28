#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    p.words
    if p.above {
      block(sticky: true, width: 100%, text(font: zh-sans, size: 9pt, weight: "bold", p.captions))
      p.body
    } else {
      p.body
      block(width: 100%, text(font: zh-kai, size: 8.5pt, p.captions))
    }
    if p.note != none {
      block(width: 100%, above: 3pt, text(font: zh-serif, size: 7.5pt, p.note))
    }
    p.footnotes
  })
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let names = affiliations.map(u => u.name).dedup()
  let english-unit(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let lead = 5.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 20mm, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead)
  let lined(c, size: 9pt, font: zh-serif, weight: "regular", position: left, gap: 3pt) = block(width: 100%, above: gap, below: gap, align(position, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: position == left)
    c
  }))
  let authors-line(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if names.len() > 1 and a.affiliation_list.len() > 0 {
      super(a.affiliation_list.map(u => str(names.position(n => n == u.name) + 1)).dedup().join(","))
    }
  ]).join(if en { [, ] } else { [，] })
  let affiliations-line(en: false) = names.enumerate().filter(((i,n)) => not en or english-unit(n) != none).map(((i,n)) => [
    #if names.len() > 1 { [#(i+1). ] }
    #if en { english-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let private-note = {
    for (k,l) in (("received_date", "收稿日期："), ("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_bio", "通信作者：")) {
      if value(k) != "" {
        [#text(font: zh-sans, weight: "bold")[#l]#value(k)]
        parbreak()
      }
    }
  }
  let has-private-note = not meta.is_blind and ("received_date", "funding", "author_bio", "corresponding_bio").any(k => value(k) != "")
  let front(with-note: false) = {
    lined([#meta.title#if with-note and has-private-note { footnote(numbering: _ => "", private-note) }], size: 22pt, weight: "bold", position: center, gap: 14pt)
    if authors.len() > 0 { lined(authors-line(), size: 10.5pt, font: zh-sans, position: center, gap: 7pt) }
    if names.len() > 0 { lined([(#affiliations-line())], font: zh-kai, position: center, gap: 6pt) }
    if has("abstract") { lined([#text(font: zh-sans, weight: "bold")[摘要：]#part("abstract")]) }
    if meta.keywords_list.len() > 0 { lined([#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
    if ("classification", "document_code", "article_number", "doi").any(k => value(k) != "") {
      lined([
        #if value("classification") != "" { [#text(font: zh-sans, weight: "bold")[中图分类号：]#value("classification")　] }
        #if value("document_code") != "" { [文献标志码：#value("document_code")　] }
        #if value("article_number") != "" { [文章编号：#value("article_number")　] }
        #if value("doi") != "" { [DOI: #value("doi")] }
      ])
    }
    if value("title_en") != "" { lined(value("title_en"), size: 14pt, font: latin-serif, weight: "bold", position: center, gap: 12pt) }
    if authors.any(a => a.at("name_en", default: "") != "") { lined(authors-line(en: true), size: 12pt, font: latin-serif, position: center, gap: 6pt) }
    if names.any(n => english-unit(n) != none) { lined([(#affiliations-line(en: true))], size: 10.5pt, font: latin-serif, position: center) }
    if has("abstract-en") { lined([#strong[Abstract: ]#part("abstract-en")], font: latin-serif, size: 10.5pt) }
    if meta.keywords_en_list.len() > 0 { lined([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 10.5pt) }
  }
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, clearance: 8pt, gap: 2.5pt)
  show footnote.entry: set text(size: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  context {
    if measure(front(), width: 170mm).height < 190mm {
      place(top, scope: "parent", float: true, clearance: 9pt, front())
      if has-private-note { footnote(numbering: _ => "", private-note) }
    } else {
      page(columns: 1, front(with-note: true))
    }
  }
  let body = part("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = heads.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro { n.at(0) -= 1 }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-sans, size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-sans, weight: "bold")
  show heading.where(level: 3): set text(font: zh-kai, weight: "regular")
  show heading: set block(above: 8pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: lead)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  show figure.where(kind: table): set figure.caption(separator: h(.6em))
  show figure.where(kind: image): set figure.caption(separator: h(.6em))
  show table: set text(size: 9pt)
  set table(align: left + top, stroke: (_,y) => if y == 0 { (top: 1pt, bottom: .25pt) })
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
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
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and has("acknowledgements") {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  if has("bibliography") or has("bib_manual") {
    block(sticky: true, align(center, text(font: zh-sans, size: 12pt, weight: "bold")[参考文献]))
    if has("bibliography") {
      render-bib(part("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    } else {
      render-bib(part("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
}
