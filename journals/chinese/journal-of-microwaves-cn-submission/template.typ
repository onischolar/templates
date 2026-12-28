#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let all-units = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let distinct-units = all-units.map(a => a.name).filter(has).dedup()
  set document(title: meta.title, author: people.map(a => a.name))
  let geom = (paper: "a4", margin: (x: 18mm, y: 22mm), numbering: "1", number-align: bottom + center)
  set page(..geom, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: .85em, bottom-edge: .15em)
  set par(first-line-indent: (amount: 2em, all: true), leading: 4.5pt, spacing: 4.5pt, justify: true)
  let author(a, english: false) = {
    let english-name = a.at("name_en", default: "")
    if english and has(english-name) { english-name } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in distinct-units).dedup()
    if ids.len() > 0 and distinct-units.len() > 1 { super(ids.map(n => str(distinct-units.position(x => x == n) + 1)).join(",")) }
    if a.at("corresponding", default: false) { super([\*]) }
  }
  let unit-line(english: false) = {
    let out = ()
    for (i, name) in distinct-units.enumerate() {
      let u = all-units.find(x => x.name == name and has(x.at("name_en", default: "")))
      let value = if english { if u != none { u.name_en } } else { name }
      if has(value) { out.push(if distinct-units.len() > 1 { [#(i+1). #value] } else { value }) }
    }
    out.join(if english { "; " } else { "；" })
  }
  let centered(body, face: zh-serif, size: 10.5pt, weight: "regular", ital: false, after: 5pt, keep: true) = block(width: 100%, above: 0pt, below: after, sticky: keep, {
    set text(font: face, size: size, weight: weight, style: if ital { "italic" } else { "normal" })
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    align(center, body)
  })
  let summary(name, body, english: false) = block(width: 100%, above: 0pt, below: 4pt, {
    set text(font: if english { latin-serif } else { zh-serif }, size: 9.5pt)
    set par(first-line-indent: (amount: 2em, all: true), leading: 4.5pt, spacing: 4.5pt, justify: true)
    text(font: if english { latin-serif } else { zh-strong }, weight: "bold", name)
    body
  })
  let first-notes = ()
  if not meta.is_blind {
    for (key, title) in (("received_date","收稿日期："),("revised_date","修订日期："),("funding","基金项目：")) {
      if has(get(key)) { first-notes.push([#title#get(key)]) }
    }
  }
  let notes-present = first-notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if notes-present { 1 } else { 0 })))
  set footnote.entry(separator: line(length: 40%, stroke: .5pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let front() = {
    if has(get("article_number")) or has(get("doi")) {
      block(width: 100%, below: 5pt, {
        set text(size: 9pt)
        set par(first-line-indent: 0pt, leading: 4pt)
        if has(get("article_number")) { [文章编号：#get("article_number")] }
        h(1fr)
        if has(get("doi")) { [#text(weight:"bold")[DOI:] #get("doi")] }
      })
    }
    centered(meta.title, face: zh-strong, size: 18pt, weight: "bold", after: 8pt)
    if people.len() > 0 {
      centered(people.map(a => author(a)).join("，"), face: zh-kai, size: 12pt)
      if distinct-units.len() > 0 { centered([( #unit-line() )], size: 10pt, keep: false) }
    }
    if has(slot("abstract")) { summary("摘要：", slot("abstract")) }
    if meta.keywords_list.len() > 0 { summary("关键词：", meta.keywords_list.join("；")) }
    let codes = ()
    for (key,label) in (("clc","中图分类号："),("document_code","文献标志码：")) {
      if has(get(key)) { codes.push([#text(weight:"bold",label)#get(key)]) }
    }
    if codes.len() > 0 { summary("", codes.join(h(2em))) }
    if has(get("title_en")) {
      centered(get("title_en"), face: latin-serif, size: 14pt, weight: "bold", after: 6pt)
      if people.len() > 0 {
        centered(people.map(a => author(a, english:true)).join(", "), face: latin-serif, size: 10.5pt)
        let units-en = unit-line(english:true)
        if has(units-en) { centered([( #units-en )], face: latin-serif, size: 10pt, ital: true, keep: false) }
      }
    }
    if has(slot("abstract-en")) { summary("Abstract: ", slot("abstract-en"), english:true) }
    if meta.keywords_en_list.len() > 0 { summary("Key words: ", meta.keywords_en_list.join("; "), english:true) }
  }
  let body = slot("body")
  let first = if has(body) { body.at("children", default: (body,)).find(v => v.func() == heading and v.at("depth",default:1)==1) } else { none }
  let start = if first != none and first.body in ([引言],[前言],[绪论]) { 1 } else { 0 }
  set heading(numbering: (..n) => {
    let v = n.pos()
    if v.len() > 0 { (v.first()-start, ..v.slice(1)).map(str).join(".") }
  })
  show heading: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level:1): set text(size: 12pt)
  show heading: set block(above: 6pt, below: 4.5pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind:image): set figure(supplement: [图])
  show figure.where(kind:table): set figure(supplement: [表])
  show figure.where(kind:image): set figure.caption(position: bottom)
  show figure.where(kind:table): set figure.caption(position: top)
  set figure.caption(separator: h(.6em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  context {
    let height = measure(block(width: 100%, front()), width: 174mm).height
    let nh = if notes-present { measure(text(size:8pt, first-notes.join(linebreak())), width:84mm).height } else { 0pt }
    if height + nh + 35pt > 249mm {
      set page(..geom, columns: 1)
      if notes-present { footnote(numbering: _ => [], first-notes.join(linebreak())) }
      front()
      set page(..geom, columns: 2)
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, block(width: 100%, front()))
      if notes-present { footnote(numbering: _ => [], first-notes.join(linebreak())) }
    }
    if has(body) { body }
    if has(slot("appendix")) {
    let appendix-content = slot("appendix")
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
    if not meta.is_blind and has(slot("acknowledgements")) { heading(numbering: none)[致谢]; slot("acknowledgements") }
    if has(slot("bibliography")) {
      block(width: 100%, above: 6pt, below: 4.5pt, sticky: true, align(center, text(font: zh-strong, size: 12pt, weight: "bold")[参 考 文 献]))
      set par(justify: false)
      render-bib(slot("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
    if not meta.is_blind {
      for (key,label) in (("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通讯地址：")) {
        if has(get(key)) {
          block(width: 100%, above: 5pt, {
            set text(size: 9pt)
            set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
            text(font: zh-strong, weight: "bold",label)
            get(key)
          })
        }
      }
    }
  }
}
