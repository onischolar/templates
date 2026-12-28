#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let key = if en { "name_en" } else { "name" }
    let indexes = units(a).map(u => names.position(x => x == u.name) + 1).dedup()
    [#a.at(key)#if names.len() > 1 and indexes.len() > 0 { super(indexes.map(str).join(",")) }]
  }).join([　])
  let addresses(en: false) = {
    let out = ()
    for (i, name) in names.enumerate() {
      let e = all-units.find(u => u.name == name and has(u.at("name_en", default: "")))
      let value = if en { if e != none { e.name_en } } else { name }
      if has(value) {
        out.push(if names.len() > 1 { [#(i + 1). #value] } else { [#value] })
      }
    }
    out.join(if en { [;#linebreak()] } else { [；#linebreak()] })
  }
  let identity = if named {
    if has(get("author_bio")) {
      get("author_bio")
    } else {
      authors.map(a => {
        let u = units(a).map(x => x.name)
        [#a.name#if u.len() > 0 { [，#u.join("、")] }]
      }).join([；])
    }
  } else { [] }
  let contact = if named {
    let m = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email])
    let manual = get("contact")
    if has(manual) { [#manual#if m.len() > 0 { [；#m.join([；])] }] } else { m.join([；]) }
  } else { [] }
  let pitch = 16.5pt
  let lead = 6pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 23.7mm, y: 25mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let row(body, size: 10.5pt, font: zh-serif, lang: "zh", weight: "regular", gap: 5pt, line: pitch) = if has(body) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: line - size, spacing: line - size, justify: false)
      align(center, body)
    })
  }
  let field(label, body, size: 9pt, font: zh-fangsong, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(size: size, font: font, lang: lang)
      set par(first-line-indent: 0pt, leading: 15pt - size, spacing: 15pt - size, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#body]
    })
  }
  row(meta.title, size: 24pt, font: zh-kai, weight: "bold", gap: 26pt, line: 34.5pt)
  if authors.len() > 0 {
    row(author-line(), size: 14pt, font: zh-kai, gap: 19pt, line: 20pt)
    let a = addresses()
    if has(a) { row([（#a）], gap: 14pt, line: 17.4pt) }
  }
  field([【摘　要】], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([【关键词】], meta.keywords_list.join("；")) }
  let line-one = (
    if has(get("classification")) { [#text(font: zh-strong, weight: "bold")[【中图分类号】]#get("classification")] },
    if has(get("document_code")) { [#text(font: zh-strong, weight: "bold")[【文献标识码】]#get("document_code")] },
    if has(get("doi")) { [DOI: #get("doi")] },
  ).filter(has)
  if line-one.len() > 0 {
    block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
      line-one.join([　　])
    })
  }
  field([【文章编号】], get("article_number"), font: zh-serif)
  field([【收稿日期】], get("received_date"), font: zh-serif)
  if named { field([【基金项目】], get("funding")) }
  field([【作者简介】], identity)
  field([【联系方式】], contact)
  v(10pt)
  let hnum(..ns) = {
    let n = ns.pos()
    if n.first() == 0 { [] }
    else if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): it => if it.body in ([引言], [前言]) {
    counter(heading).update(0)
    block(width: 100%, sticky: true, align(center, [引　言]))
  } else { it }
  show heading.where(level: 2): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading.where(level: 2): it => pad(left: 21pt, it)
  show heading.where(level: 3): it => pad(left: 21pt, it)
  show heading.where(level: 4): it => pad(left: 21pt, it)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  show: oni-figures.with(layout: p => {
    let captions = { p.words; p.captions }
    if p.above {
      captions
      if p.kind == table { v(3pt) }
      p.body
    } else {
      p.body
      captions
    }
    if p.note != none {
      block(above: 0.35em, align(left, text(size: 0.85em, p.note)))
    }
    p.footnotes
  })
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 4pt, below: 4pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 8.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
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
  if named and has(slot("acknowledgements")) { field([致谢：], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 10pt, below: 5pt, sticky: true, text(font: zh-strong, size: 9pt, weight: "bold")[参考文献：])
    render-bib(slot("bibliography"), size: 9pt, leading: 6pt, entry-spacing: 6pt, hanging-indent: 18pt)
  }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(12pt)
    row(meta.at("title_en", default: ""), size: 12pt, font: latin-serif, lang: "en", weight: "bold", line: 18pt)
    let a = author-line(en: true)
    let u = addresses(en: true)
    if has(a) { row(a, font: latin-serif, lang: "en", gap: 4pt) }
    if has(u) { row([(#u)], font: latin-serif, lang: "en", size: 9pt, line: 15pt) }
    field([Abstract: ], slot("abstract-en"), font: latin-serif, lang: "en", size: 10.5pt)
    if meta.keywords_en_list.len() > 0 {
      field([Key Words: ], meta.keywords_en_list.join("; "), font: latin-serif, lang: "en", size: 10.5pt)
    }
  }
}
