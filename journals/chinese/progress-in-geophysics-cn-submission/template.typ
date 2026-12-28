#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let v(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let all-orgs = authors.map(a => a.affiliation_list).flatten()
  let units = all-orgs.map(u => u.name).dedup()
  let en-unit(n) = all-orgs.find(u => u.name == n and u.at("name_en", default: "") != "")
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25.4mm, y: 25.4mm), numbering: "1", header: none)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let field(c, font: zh-serif, size: 10.5pt, pitch: 16pt, where: left, weight: "regular", gap: 3pt) = block(width: 100%, above: gap, below: gap, align(where, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: where == left)
    c
  }))
  let names(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if (units.len() > 1 and a.affiliation_list.len() > 0) or a.at("corresponding", default: false) {
      super([#if units.len() > 1 { a.affiliation_list.map(u => str(units.position(n => n == u.name) + 1)).dedup().join(",") }#if a.at("corresponding", default: false) { text("*") }])
    }
  ]).join(if en { [, ] } else { [，] })
  let orgs(en: false) = units.enumerate().filter(((i,n)) => not en or en-unit(n) != none).map(((i,n)) => [
    #if units.len() > 1 { [#(i+1). ] }#if en { en-unit(n).name_en } else { n }
  ]).join(linebreak())
  let note-info = not meta.is_blind and (v("funding") != "" or v("author_bio") != "" or v("corresponding_bio") != "" or v("received_date") != "")
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, clearance: 10pt, gap: 3pt)
  show footnote.entry: set text(size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let info = {
    for (k, lab) in (("received_date", "收稿日期："), ("funding", "基金项目："), ("author_bio", "第一作者简介："), ("corresponding_bio", "通信作者：")) {
      if v(k) != "" { [#strong(lab)#v(k)]; parbreak() }
    }
  }
  field([#meta.title#if note-info { footnote(numbering: _ => "", info) }], font: zh-sans, size: 18pt, weight: "bold", where: center, pitch: 24pt, gap: 7pt)
  if note-info { counter(footnote).update(0) }
  if v("title_en") != "" { field(v("title_en"), font: latin-serif, size: 14pt, weight: "bold", pitch: 20pt, where: center, gap: 6pt) }
  if authors.len() > 0 { field(names(), font: zh-kai, size: 12pt, where: center, pitch: 18pt) }
  if authors.any(a => a.at("name_en", default: "") != "") { field(names(en: true), font: latin-serif, size: 12pt, where: center, pitch: 18pt) }
  if units.len() > 0 { field(orgs(), size: 9pt, where: center, pitch: 14pt) }
  if units.any(n => en-unit(n) != none) { field(orgs(en: true), font: latin-serif, size: 9pt, where: center, pitch: 14pt) }
  if has("abstract") { field([#strong[摘　要 ]#s("abstract")], size: 9.5pt, pitch: 14pt, gap: 7pt) }
  if meta.keywords_list.len() > 0 { field([#strong[关键词 ]#meta.keywords_list.join("；")], size: 9.5pt, pitch: 14pt) }
  if v("classification") != "" { field([#strong[中图分类号 ]#v("classification")], size: 9.5pt, pitch: 14pt) }
  if v("document_code") != "" { field([#strong[文献标志码 ]#v("document_code")], size: 9.5pt, pitch: 14pt) }
  if v("doi") != "" { field([#strong[doi: ]#v("doi")], size: 9.5pt, pitch: 14pt) }
  if has("abstract-en") { field([#strong[Abstract ]#s("abstract-en")], font: latin-serif, size: 9.5pt, pitch: 14pt, gap: 7pt) }
  if meta.keywords_en_list.len() > 0 { field([#strong[Keywords ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 9.5pt, pitch: 14pt) }
  let body = s("body")
  let first = body.fields().at("children", default: (body,)).find(x => x.func() == heading and x.at("depth", default: 1) == 1)
  let intro = first != none and first.body == [引言]
  set heading(numbering: (..args) => {
    let nums = args.pos()
    if intro { nums.at(0) -= 1 }
    numbering("1.1", ..nums)
  })
  show heading: set text(font: zh-sans, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, justify: false)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(0.75em))
  show figure.caption: set text(size: 9pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if has("appendix") {
    let appendix-content = s("appendix")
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
  if not meta.is_blind and has("acknowledgements") { heading(numbering: none)[致谢]; s("acknowledgements") }
  let entries = slots.at("bib_entries", default: ())
  let western = entries.filter(e => e.lang != "zh")
  let chinese = entries.filter(e => e.lang == "zh")
  let translations = v("english_references").split("\n").filter(t => t != "")
  let plain(c) = {
    if c.has("text") { c.text }
    else if c.has("children") { c.children.map(plain).join() }
    else if c.has("body") { plain(c.body) }
    else { "" }
  }
  if entries.any(e=>e.label!=none){
    heading(numbering: none)[References]
    set text(font: latin-serif + zh-serif, size: 9pt)
    if has("bib_manual") { render-bib(s("bib_manual"), size: 9pt, leading: 4pt, entry-spacing: 4pt) }
    oni-bib-default(mode: "hanging", entries: entries, hanging-indent: 2em, leading: 4pt, entry-spacing: 4pt)
    oni-bib-default(mode: "hanging", entries: translations.map(t => (body: text(t), target: none, label: none)), hanging-indent: 2em, leading: 4pt, entry-spacing: 4pt)
  }else{
    if western.len() > 0 or translations.len() > 0 or has("bib_manual") {
      heading(numbering: none)[References]
      set text(font: latin-serif + zh-serif, size: 9pt)
      if has("bib_manual") { render-bib(s("bib_manual"), size: 9pt, leading: 4pt, entry-spacing: 4pt) }
      let combined = western + translations.map(t => (body: text(t), target: none, label: none))
      let ordered = combined.sorted(key: e => lower(plain(e.body)))
      oni-bib-default(mode: "hanging", entries: ordered, hanging-indent: 2em, leading: 4pt, entry-spacing: 4pt)
    }
    if chinese.len() > 0 {
      heading(numbering: none)[附中文参考文献]
      set text(size: 9pt)
      oni-bib-default(mode: "hanging", entries: chinese.sorted(key: e => e.order), hanging-indent: 2em, leading: 4pt, entry-spacing: 4pt)
    }
  }
}
