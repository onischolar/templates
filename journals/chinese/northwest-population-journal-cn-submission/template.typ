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
  let author-line(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let indexes = units(a).map(u => names.position(x => x == u.name) + 1).dedup()
      [#a.at(key)#if names.len() > 1 and indexes.len() > 0 { super(indexes.map(str).join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = {
    let out = ()
    for (i, n) in names.enumerate() {
      let u = all-units.find(x => x.name == n and has(x.at("name_en", default: "")))
      let value = if en { if u != none { u.name_en } } else { n }
      if has(value) {
        out.push([#if names.len() > 1 { [#(i + 1). ] }#value])
      }
    }
    out.join(if en { [; ] } else { [；] })
  }
  let pitch = 16.8pt
  let lead = 6.3pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let centered(body, size: 10.5pt, font: zh-kai, lang: "zh", weight: "regular", gap: 5pt) = if has(body) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
      align(center, body)
    })
  }
  let field(label, body, size: 9pt, font: zh-kai, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(size: size, font: font, lang: lang)
      set par(first-line-indent: 0pt, leading: 6.3pt, spacing: 6.3pt, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#body]
    })
  }
  centered(meta.title, size: 21pt, font: zh-serif, weight: "bold", gap: 15pt)
  if named and authors.len() > 0 {
    centered(author-line(), size: 14pt)
    let a = addresses()
    if has(a) { centered([（#a）], size: 9pt, gap: 10pt) }
  }
  field([〖摘　要〗], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([〖关键词〗], meta.keywords_list.join("；")) }
  let marks = (
    if has(get("classification")) { [#text(font: zh-strong, weight: "bold")[〖中图分类号〗]#get("classification")] },
    if has(get("document_code")) { [#text(font: zh-strong, weight: "bold")[〖文献标志码〗]#get("document_code")] },
    if has(get("received_date")) { [#text(font: zh-strong, weight: "bold")[〖收稿日期〗]#get("received_date")] },
    if has(get("doi")) { [#text(font: zh-strong, weight: "bold")[〖DOI〗]#get("doi")] },
    if has(get("article_number")) { [#text(font: zh-strong, weight: "bold")[〖文章编号〗]#get("article_number")] },
  ).filter(has)
  if marks.len() > 0 {
    block(width: 100%, {
      set text(size: 9pt, font: zh-kai)
      set par(first-line-indent: 0pt, leading: 6.3pt, spacing: 6.3pt)
      marks.join([　　])
    })
  }
  if named {
    field([〖基金项目〗], get("funding"))
    field([〖作者简介〗], get("author_bio"))
  }
  v(12pt)
  set footnote(numbering: n => if n <= 20 { str.from-unicode(9311 + n) } else if n <= 35 { str.from-unicode(12860 + n) } else if n <= 50 { str.from-unicode(12941 + n) } else { str(n) })
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 6.3pt, spacing: 6.3pt, justify: true)
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else if n.len() == 4 { numbering("（1）", n.last()) }
    else { numbering("1)", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): it => block(width: 100%, sticky: true, align(center, it))
  show heading.where(level: 2): it => pad(left: 21pt, it)
  show heading.where(level: 3): it => pad(left: 21pt, it)
  show heading.where(level: 4): it => pad(left: 21pt, it)
  show: oni-figures
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 6.3pt, spacing: 6.3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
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
    block(width: 100%, above: 10pt, below: 6.3pt, sticky: true, text(font: zh-strong, size: 9pt, weight: "bold")[参考文献：])
    set text(font: zh-kai)
    render-bib(slot("bibliography"), size: 9pt, leading: 6.3pt, entry-spacing: 6.3pt, hanging-indent: 18pt)
  }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(10pt)
    centered(meta.at("title_en", default: ""), size: 10.5pt, font: latin-serif, lang: "en", weight: "bold")
    let a = author-line(en: true)
    let u = addresses(en: true)
    if has(a) { centered(a, size: 9pt, font: latin-serif, lang: "en") }
    if has(u) { centered([(#u)], size: 9pt, font: latin-serif, lang: "en") }
    field([〖Abstract〗], slot("abstract-en"), font: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 {
      field([〖Key words〗], meta.keywords_en_list.join("; "), font: latin-serif, lang: "en")
    }
  }
  if named {
    let c = get("contact")
    let m = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email])
    if has(c) or m.len() > 0 {
      field([〖联系方式〗], (if has(c) { (c,) } else { () } + m).join([；]))
    }
  }
}
