#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: [])
  let has(k) = part(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let units = people.map(a => a.affiliation_list).flatten().map(u => u.name).dedup()
  let lead = 7pt
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 29mm, y: 26mm), numbering: "1")
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let centered(body, font: zh-serif, size: 12pt, weight: "regular", gap: 5pt) = block(width: 100%, above: gap, below: gap, align(center, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 7pt, justify: false)
    body
  }))
  let meta-line(body) = block(width: 100%, above: 4pt, below: 4pt, {
    set text(size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
    body
  })
  let author-info = not meta.is_blind and (val("funding") != "" or val("author_bio") != "")
  centered([#meta.title#if author-info { footnote(numbering: _ => "*", {
    if val("funding") != "" { [#strong[基金项目：]#val("funding")]; parbreak() }
    if val("author_bio") != "" { [#strong[作者简介：]#val("author_bio")] }
  }) }], font: zh-sans, size: 20pt, weight: "bold", gap: 10pt)
  if people.len() > 0 {
    centered(people.map(a => [#a.name#if units.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(units.position(n => n == u.name) + 1)).dedup().join(",")) }]).join([　]), size: 12pt)
  }
  if units.len() > 0 {
    centered(units.enumerate().map(((i,n)) => [#if units.len() > 1 { [#(i+1). ] }#n]).join([；]), size: 10.5pt)
  }
  if has("abstract") { meta-line([#strong[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { meta-line([#strong[关键词：]#meta.keywords_list.join("；")]) }
  let body = part("body")
  let first = body.fields().at("children", default: (body,)).find(c => c.func() == heading and c.at("depth", default: 1) == 1)
  let intro = first != none and first.body == [引言]
  set heading(numbering: (..args) => {
    let nums = args.pos()
    if intro {
      if nums.len() == 1 and nums.first() == 1 { return [] }
      nums.at(0) -= 1
    }
    let n = nums.last()
    if nums.len() == 1 { [#numbering("一", n)、] }
    else if nums.len() == 2 { [（#numbering("一", n)）] }
    else if nums.len() == 3 { numbering("1.", n) }
    else { [(#n)] }
  })
  show heading: set text(font: zh-sans, weight: "bold", size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: h => pad(left: 2em, h)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  show footnote.entry: set text(size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if has("appendix") { heading(numbering: none)[附录]; part("appendix") }
  if not meta.is_blind and has("acknowledgements") { heading(numbering: none)[致谢]; part("acknowledgements") }
  if has("bibliography") or has("bib_manual") {
    block(sticky: true, text(font: zh-sans, weight: "bold")[参考文献：])
    if has("bibliography") { render-bib(part("bibliography"), size: 10pt, leading: 5pt, entry-spacing: 5pt) }
    else { render-bib(part("bib_manual"), size: 10pt, leading: 5pt, entry-spacing: 5pt) }
  }
  if val("title_en") != "" { centered(val("title_en"), font: latin-serif, size: 14pt, weight: "bold", gap: 10pt) }
  let en-people = people.filter(a => a.at("name_en", default: "") != "")
  if en-people.len() > 0 { centered(en-people.map(a => a.name_en).join(", "), font: latin-serif, size: 11pt) }
  if has("abstract-en") { meta-line([#set text(font: latin-serif); #strong[Abstract: ]#part("abstract-en")]) }
  if meta.keywords_en_list.len() > 0 { meta-line([#set text(font: latin-serif); #strong[Keywords: ]#meta.keywords_en_list.join("; ")]) }
}
