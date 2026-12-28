#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let names = affiliations.map(u => u.name).dedup()
  let english-unit(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let first = authors.at(0, default: (:))
  let corresponding = authors.filter(a => a.at("corresponding", default: false))
  let lead = 6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead)
  let line-item(body, size: 10.5pt, font: zh-serif, weight: "regular", position: left, distance: 4pt) = block(width: 100%, above: distance, below: distance, align(position, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: position == left)
    body
  }))
  let writer-line(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if names.len() > 1 and a.affiliation_list.len() > 0 {
      super(a.affiliation_list.map(u => str(names.position(n => n == u.name) + 1)).dedup().join(","))
    }
    #if a.at("corresponding", default: false) { super(text("*")) }
  ]).join(if en { [, ] } else { h(1em) })
  let unit-line(en: false) = names.enumerate().filter(((i,n)) => not en or english-unit(n) != none).map(((i,n)) => [
    #if names.len() > 1 { [#(i+1). ] }
    #if en { english-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let first-email = first.at("email", default: "")
  let corresponding-email = corresponding.map(a => a.at("email", default: "")).filter(e => e not in ("", none)).join("；")
  let contact = {
    if value("funding") != "" { [基金项目：#value("funding")]; parbreak() }
    if value("author_bio") != "" or value("contact_phone") != "" or first-email not in ("", none) {
      [第一作者：#value("author_bio")]
      if value("contact_phone") != "" { [　电话：#value("contact_phone")] }
      if first-email not in ("", none) { [　E-mail：#first-email] }
      parbreak()
    }
    if value("corresponding_bio") != "" or corresponding-email not in ("", none) or value("corresponding_phone") != "" {
      [通信作者：#value("corresponding_bio")]
      if value("corresponding_phone") != "" { [　电话：#value("corresponding_phone")] }
      if corresponding-email not in ("", none) { [　E-mail：#corresponding-email] }
    }
  }
  let show-contact = not meta.is_blind and (
    ("funding", "author_bio", "contact_phone", "corresponding_bio", "corresponding_phone").any(k => value(k) != "") or first-email not in ("", none) or corresponding-email not in ("", none)
  )
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 9pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  line-item([
    #meta.title
    #if show-contact { footnote(numbering: _ => "", contact) }
  ], size: 18pt, weight: "bold", position: center, distance: 8pt)
  if show-contact { counter(footnote).update(0) }
  if authors.len() > 0 { line-item(writer-line(), size: 12pt, position: center) }
  if names.len() > 0 { line-item([（#unit-line()）], position: center) }
  if has("abstract") { line-item([#strong[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { line-item([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if value("title_en") != "" { line-item(value("title_en"), size: 14pt, font: latin-serif, weight: "bold", position: center, distance: 6pt) }
  if authors.any(a => a.at("name_en", default: "") != "") { line-item(writer-line(en: true), font: latin-serif, position: center) }
  if names.any(n => english-unit(n) != none) { line-item([(#unit-line(en: true))], font: latin-serif, position: center) }
  if has("abstract-en") { line-item([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { line-item([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  set heading(numbering: "1.1")
  show heading: set text(font: zh-sans, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set block(above: 9pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 5pt)
  set math.equation(numbering: "(1)", supplement: [式])
  part("body")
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
    heading(numbering: none)[参考文献]
    if has("bibliography") {
      render-bib(part("bibliography"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
    } else {
      render-bib(part("bib_manual"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
    }
  }
}
