#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let present(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let person-units(a) = a.at("affiliation_list", default: ()).filter(x => present(x.name))
  let unit-list = people.map(person-units).flatten()
  let institutions = unit-list.map(u => u.name).dedup()
  let display-authors(en: false) = people.filter(a => present(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let name = if en { a.name_en } else { a.name }
    let numbers = person-units(a).map(u => str(institutions.position(n => n == u.name) + 1)).dedup()
    let cn = field("correspondence")
    let en-contact = field("correspondence_en")
    let cn-marked = cn.starts-with(a.name + "：") or cn.starts-with(a.name + ":")
    let en-name = a.at("name_en", default: "")
    let en-marked = present(en-name) and (en-contact.starts-with(en-name + ":") or en-contact.starts-with(en-name + "："))
    let marked = a.at("corresponding", default: false) == true or cn-marked or en-marked
    [#name#if institutions.len() > 1 and numbers.len() > 0 { super(numbers.join(",")) }#if marked { super("*") }]
  }).join(if en { [, ] } else { [，] })
  let display-units(en: false) = institutions.enumerate().map(((i, n)) => {
    let u = unit-list.find(x => x.name == n and present(x.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if present(value) { [#if institutions.len() > 1 { [#(i + 1). ] }#value] }
  }).filter(present).join(if en { [; ] } else { [；] })
  let pitch = 18pt
  let lead = 6pt
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 25.4mm, y: 25.4mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 30%, stroke: 0.5pt), clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  let centered(body, size: 12pt, family: zh-serif, lang: "zh", weight: "regular", gap: 6pt) = if present(body) {
    block(width: 100%, below: gap, {
      set text(font: family, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, body)
    })
  }
  let labeled(label, body, size: 10.5pt, family: zh-serif, lang: "zh") = if present(body) {
    block(width: 100%, {
      set text(font: family, size: size, lang: lang)
      set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#body]
    })
  }
  let english-front = present(field("title_en")) or present(part("abstract-en"))
  let contacts = people.filter(a => present(a.at("email", default: ""))).map(a => [#a.name（#a.email）]).join([；])
  let notes = if named {
    (
      if present(field("received")) { [Received: #field("received")] },
      if present(field("revised")) { [Revised: #field("revised")] },
      if present(field("correspondence_en")) { [Corresponding author: #field("correspondence_en")] },
      if present(field("correspondence")) { [通信作者：#field("correspondence")] },
      if present(field("funding")) { [基金项目：#field("funding")] },
      if present(field("author_bio")) { [作者简介：#field("author_bio")] },
      if present(field("contact")) { [通信信息：#field("contact")] } else if present(contacts) { [电子邮箱：#contacts] },
    ).filter(present)
  } else { () }
  let front-notes = {
    if notes.len() > 0 {
      footnote(numbering: n => [], notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  if english-front {
    if present(field("doi")) { labeled([DOI: ], field("doi"), family: latin-serif, lang: "en") }
    centered(field("title_en"), size: 16pt, family: latin-serif, lang: "en", weight: "bold", gap: 12pt)
    centered(display-authors(en: true), family: latin-serif, lang: "en")
    let en-units = display-units(en: true)
    if present(en-units) { centered([(#en-units)], size: 10.5pt, family: latin-serif, lang: "en") }
    front-notes
    labeled([Abstract: ], part("abstract-en"), family: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 {
      labeled([Key words: ], meta.keywords_en_list.join("; "), family: latin-serif, lang: "en")
    }
    pagebreak(weak: true)
  }
  if present(field("article_kind")) {
    block(width: 100%, align(right, text(font: zh-strong, weight: "bold", field("article_kind"))))
  }
  if not english-front and present(field("doi")) { labeled([DOI：], field("doi")) }
  centered(meta.title, size: 18pt, weight: "bold", gap: 12pt)
  centered(display-authors(), size: 12pt, family: zh-kai)
  let zh-units = display-units()
  if present(zh-units) { centered([（#zh-units）], size: 10.5pt) }
  if not english-front { front-notes }
  labeled([摘要：], part("abstract"))
  if meta.keywords_list.len() > 0 { labeled([关键词：], meta.keywords_list.join("；")) }
  let index-fields = (
    if present(field("classification")) { [中图分类号：#field("classification")] },
    if present(field("document_code")) { [文献标志码：#field("document_code")] },
    if present(field("article_number")) { [文章编号：#field("article_number")] },
  ).filter(present)
  if index-fields.len() > 0 { labeled([], index-fields.join([　])) }
  v(8pt)
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1"): h => context {
      let later = query(selector(heading).after(h.location(), inclusive: false))
      let sub = later.len() > 0 and later.first().level > 1
      if h.body in ([前言], [引言]) and not sub {
        counter(heading).update(0)
        block(sticky: true, h.body)
      } else { h }
    }
    part("body")
  }
  if present(part("appendix")) {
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
  if named and present(part("acknowledgements")) { labeled([致谢：], part("acknowledgements")) }
  if present(part("bibliography")) or present(part("bib_manual")) {
    block(width: 100%, above: 12pt, below: lead, sticky: true, align(left, text(font: zh-strong, weight: "bold")[参考文献：]))
    render-bib(part("bibliography"), size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 21pt)
  }
}
