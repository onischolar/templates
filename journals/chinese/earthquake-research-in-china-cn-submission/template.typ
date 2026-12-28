#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let authors-line(en: false) = authors.map(a => {
    let n = a.at(if en { "name_en" } else { "name" }, default: "")
    if has(n) {
      let indexes = units(a).map(u => str(names.position(x => x == u.name) + 1)).dedup()
      let mark = if names.len() > 1 { indexes.join(",") } else { "" }
      let corresponding = a.at("corresponding", default: false) == true
      [#n#if mark != "" or corresponding { super(mark + if corresponding { "*" } else { "" }) }]
    }
  }).filter(has).join([, ])
  let affiliations(en: false) = names.enumerate().map(((i, n)) => {
    let matching = all-units.find(u => u.name == n and has(u.at("name_en", default: "")))
    let text = if en { if matching != none { matching.name_en } } else { n }
    if has(text) {
      [#if names.len() > 1 { [#(i + 1). ] }#text]
    }
  }).filter(has).join(linebreak())
  let sz = 10.5pt
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: sz, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 21pt, all: true), justify: true)
  let center-line(value, size: sz, bold: false, en: false) = if has(value) {
    block(width: 100%, above: lead, below: lead, {
      set text(font: if en { latin-serif } else { if bold { zh-strong } else { zh-serif } }, size: size,
        weight: if bold { "bold" } else { "regular" }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, value)
    })
  }
  let item(name, value, en: false) = if has(value) {
    block(width: 100%, below: lead, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(name)#value]
    })
  }
  let email = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let editorial = (
    if has(field("received")) { [收稿日期：#field("received")] },
    if has(field("revision")) { [修定日期：#field("revision")] },
    if has(field("funding")) { [项目类别：#field("funding")] },
    if has(field("first_author_bio")) { [作者简介：#field("first_author_bio")] },
    if has(field("correspondence")) { [通讯作者：#field("correspondence")] },
    if has(email) and not has(field("first_author_bio")) and not has(field("correspondence")) { [E-mail：#email] },
  ).filter(has)
  center-line(meta.title, size: 18pt, bold: true)
  center-line(authors-line(), size: 12pt)
  center-line(affiliations())
  if not meta.is_blind and editorial.len() > 0 {
    block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      editorial.join(linebreak())
    })
  }
  item([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { item([关键词：], meta.keywords_list.join("；")) }
  if has(field("title_en")) or has(slot("abstract-en")) {
    center-line(field("title_en"), size: 14pt, bold: true, en: true)
    center-line(authors-line(en: true), en: true)
    center-line(affiliations(en: true), en: true)
    item([Abstract: ], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { item([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: sz, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: lead)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1"): h => context {
      let after = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and not (after.len() > 0 and after.first().level > 1) {
        counter(heading).update(0)
        [0　#h.body]
      } else { h }
    }
    slot("body")
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(slot("appendix")) { render-appendix(slot("appendix")) }
  if not meta.is_blind and has(slot("acknowledgements")) { item([致谢：], slot("acknowledgements")) }
  let entries = slots.at("bib_entries", default: ())
  let manual = slot("bib_manual")
  if entries.len() > 0 or has(manual) {
    block(width: 100%, above: lead, below: lead, sticky: true, strong[参考文献])
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    if has(manual) { manual }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, hanging-indent: 21pt, leading: lead, entry-spacing: lead)
    }else{
      let ordered = entries.sorted(key: e => (if e.lang == "zh" { 0 } else { 1 }, e.order))
      if ordered.len() > 0 {
        oni-bib-default(mode: "hanging", entries: ordered, hanging-indent: 21pt, leading: lead, entry-spacing: lead)
      }
    }
  }
}
