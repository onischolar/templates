#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict","anonymous_conflict"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let manual-labels = if has(get("affiliation_labels")) {
    str(get("affiliation_labels")).split(regex(" *[；;] *"))
  } else { () }
  let labels = if manual-labels.len() == names.len() and manual-labels.all(x => x != "") {
    manual-labels
  } else { names.enumerate().map(((i, n)) => str(i + 1)) }
  let co-names = if named and has(get("co_first")) {
    str(get("co_first")).split(regex(" *[；;] *")).filter(x => x != "")
  } else { () }
  let co-authors = authors.filter(a => a.name in co-names)
  let co-mark = str(1 + calc.max(0, ..labels.map(x => {
    let m = x.match(regex("^[0-9]+"))
    if m == none { 0 } else { int(m.text) }
  })))
  let author-line(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let indexes = units(a).map(u => labels.at(names.position(x => x == u.name))).dedup()
      let show-labels = if names.len() > 1 or co-authors.len() > 0 or manual-labels.len() > 0 { indexes } else { () }
      if a.name in co-names { show-labels.push(co-mark) }
      [#a.at(key)#if show-labels.len() > 0 { super(show-labels.join(",")) }]
    }).join(if en { [, ] } else { [　] })
  }
  let addresses(en: false) = {
    let custom = get(if en { "affiliation_display_en" } else { "affiliation_display" })
    let out = ()
    for (i, n) in names.enumerate() {
      let u = all-units.find(x => x.name == n and has(x.at("name_en", default: "")))
      let value = if en { if u != none { u.name_en } } else { n }
      if has(value) {
        out.push([#if names.len() > 1 or co-authors.len() > 0 or manual-labels.len() > 0 { [#labels.at(i) ] }#value])
      }
    }
    let base = if has(custom) { custom } else { out.join(if en { [; ] } else { [；] }) }
    let co = if co-authors.len() > 0 { if en { [#co-mark Co-first authors] } else { [#co-mark 共同第一作者] } } else { [] }
    (base, co).filter(has).join(if en { [; ] } else { [；] })
  }
  let corresponding(en: false) = if named {
    let k = if en { "correspondence_en" } else { "correspondence" }
    let manual = get(k)
    if has(manual) { manual } else {
      let emails = authors.filter(a => has(a.at("email", default: "")))
      let marked = emails.filter(a => a.at("corresponding", default: false) == true or a.at("is_corresponding", default: false) == true)
      let contact = if marked.len() > 0 { marked } else if emails.len() == 1 { emails } else { () }
      contact.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => [#a.at(if en { "name_en" } else { "name" })#if en { [, ] } else { [，] }email: #a.email]).join(if en { [; ] } else { [；] })
    }
  } else { [] }
  let pitch = 15.75pt
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  let center-row(body, size: 10.5pt, font: zh-serif, lang: "zh", weight: "regular", gap: 5pt) = if has(body) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
      align(center, body)
    })
  }
  let field(label, body, size: 10.5pt, font: zh-serif, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(font: font, size: size, lang: lang)
      set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label) #body]
    })
  }
  if has(get("article_kind")) {
    block(width: 100%, align(right, text(font: zh-strong, weight: "bold")[·#get("article_kind")·]))
  }
  if has(get("doi")) { field([DOI：], get("doi"), size: 9pt) }
  center-row(meta.title, size: 16pt, weight: "bold", gap: 8pt)
  if named and authors.len() > 0 { center-row(author-line(), font: zh-kai) }
  let note-lines = if named {
    (
      if has(addresses()) { [作者单位　#addresses()] },
      if has(corresponding()) { [通信作者　#corresponding()] },
      if has(get("funding")) { [基金项目　#get("funding")] },
      if has(get("group_members")) { [协作组成员　#get("group_members")] },
    ).filter(has)
  } else { () }
  if note-lines.len() > 0 {
    footnote(numbering: n => [], note-lines.join(linebreak()))
    counter(footnote).update(0)
  }
  field([摘　要], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词], meta.keywords_list.join("； ")) }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    v(6pt)
    center-row(meta.at("title_en", default: ""), font: latin-serif, lang: "en", size: 12pt, weight: "bold")
    let a = author-line(en: true)
    let u = if named { addresses(en: true) } else { [] }
    if has(a) or has(u) {
      center-row([#a#if has(u) { [ (#u)] }], size: 10.5pt, font: latin-serif, lang: "en")
    }
    if has(corresponding(en: true)) {
      field([Corresponding author:], corresponding(en: true), size: 9pt, font: latin-serif, lang: "en")
    }
    field([Abstract], slot("abstract-en"), font: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 { field([Key words], meta.keywords_en_list.join("; "), font: latin-serif, lang: "en") }
    if named { field([Funding:], get("funding_en"), font: latin-serif, lang: "en", size: 9pt) }
  }
  v(8pt)
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): it => [#counter(heading).display("1.1")　#it.body　]
  show heading.where(level: 3): it => [#counter(heading).display("1.1")　#it.body　]
  show heading.where(level: 4): it => [#counter(heading).display("1.1")　#it.body　]
  show: oni-figures
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (2, 3, 4)) }
  if has(slot("appendix")) {
    heading(numbering: none)[附录]
    oni-run-in-headings(slot("appendix"), levels: (2, 3, 4))
  }
  if named and has(slot("acknowledgements")) { field([致谢], slot("acknowledgements")) }
  field([利益冲突声明], get("conflict"))
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 10pt, below: lead, sticky: true, align(center, text(font: zh-strong, weight: "bold")[参考文献]))
    render-bib(slot("bibliography"), size: 9pt, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 18pt)
  }
}
