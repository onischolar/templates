#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list).flatten()
  let org-names = units.map(u => u.name).dedup()
  let english-unit(n) = units.find(u => u.name == n and u.at("name_en", default: "") != "")
  let lead = 7pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: lead, spacing: lead)
  let front(c, font: zh-serif, size: 10.5pt, weight: "regular", position: left, gap: 4pt, sticky: false) = block(width: 100%, above: gap, below: gap, sticky: sticky, align(position, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: position == left)
    c
  }))
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if org-names.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(org-names.position(n => n == u.name) + 1)).dedup().join(",")) }
  ]).join(if en { [, ] } else { [，] })
  let affiliations-line(en: false) = org-names.enumerate().filter(((i,n)) => not en or english-unit(n) != none).map(((i,n)) => [
    #if org-names.len() > 1 { [#(i+1). ] }
    #if en { english-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let first-email = authors.at(0, default: (:)).at("email", default: "")
  let corresponding-email = authors.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(e => e not in ("", none)).join("; ")
  let has-note = not meta.is_blind and value("funding") != ""
  let note = [#strong[基金项目：]#value("funding")]
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  front([#meta.title#if has-note { footnote(numbering: _ => "", note) }], font: zh-sans, size: 20pt, weight: "bold", position: center, gap: 10pt, sticky: true)
  if has-note { counter(footnote).update(0) }
  if authors.len() > 0 { front(byline(), font: zh-serif, size: 12pt, position: center, sticky: true) }
  if org-names.len() > 0 { front([（#affiliations-line()）], size: 9pt, position: center, sticky: true) }
  if has("abstract") { front([#text(font: zh-sans, weight: "bold")[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
  if value("classification") != "" or value("document_code") != "" {
    front([
      #if value("classification") != "" { [#text(font: zh-sans, weight: "bold")[中图分类号：]#value("classification")　] }
      #if value("document_code") != "" { [文献标志码：#value("document_code")] }
    ], size: 10pt)
  }
  if value("title_en") != "" { front(value("title_en"), font: latin-serif, size: 14pt, weight: "bold", position: center, gap: 8pt, sticky: true) }
  if authors.any(a => a.at("name_en", default: "") != "") { front(byline(en: true), font: latin-serif, size: 11pt, position: center, sticky: true) }
  if org-names.any(n => english-unit(n) != none) { front([(#affiliations-line(en: true))], font: latin-serif, size: 9pt, position: center, sticky: true) }
  if has("abstract-en") { front([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  let body = part("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = heads.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro { n.at(0) -= 1 }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-sans, size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(font: zh-serif, size: 13pt, weight: "bold")
  show heading: set block(above: 8pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.75em))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4.5pt)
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
    heading(numbering: none)[参考文献：]
    if has("bibliography") {
      render-bib(part("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    } else {
      render-bib(part("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
  if not meta.is_blind and (authors.len() > 0 or ("author_bio", "corresponding_bio", "contact", "contact_phone").any(k => value(k) != "")) {
    block(width: 100%, above: 10pt, {
      set text(size: 10pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      if value("author_bio") != "" or first-email not in ("", none) {
        [#strong[作者简介：]#value("author_bio")]
        if first-email not in ("", none) { [　E-mail: #first-email] }
        parbreak()
      }
      if value("corresponding_bio") != "" or corresponding-email not in ("", none) {
        [#strong[通讯作者：]#value("corresponding_bio")]
        if corresponding-email not in ("", none) { [　E-mail: #corresponding-email] }
        parbreak()
      }
      if value("contact") != "" { [#strong[联系信息：]#value("contact")]; parbreak() }
      if value("contact_phone") != "" { [#strong[联系电话：]#value("contact_phone")] }
    })
  }

}
