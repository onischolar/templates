#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89.csl")
  show: oni-academic-defaults
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: [])
  let has(k) = part(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let body-size = 12pt
  let lead = 7pt
  let margin-x = 28mm
  let margin-y = 24mm
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: margin-x, y: margin-y), numbering: "1")
  set text(font: zh-serif, size: body-size, lang: "zh", top-edge: body-size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let c-title(c, size: 16pt, font: zh-serif, weight: "bold") = block(width: 100%, above: 8pt, below: 8pt, sticky: true, align(center, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, justify: false)
    c
  }))
  let front(c, font: zh-serif) = block(width: 100%, above: lead, below: lead, {
    set text(font: font, size: body-size)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    c
  })
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and (l.dest in targets) { l.body } else { l }
  c-title(meta.title, size: 20pt)
  if people.len() > 0 {
    c-title(people.map(a => a.name).join("　"), size: 13pt, weight: "regular")
  }
  if has("abstract") { front([#strong[摘　要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("　")]) }
  set heading(numbering: (..args) => {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 { [#numbering("一", n)、] }
    else if ns.len() == 2 { [（#numbering("一", n)）] }
    else if ns.len() == 3 { numbering("1.", n) }
    else { [(#n)] }
  })
  show heading: set text(font: zh-serif, size: body-size, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set align(left)
  show heading: set par(first-line-indent: 0pt, leading: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  if meta.at("show_contents", default: true) {
    context {
      let contents = query(heading).filter(it => it.level <= 2 and it.numbering != none and it.outlined)
      if contents.len() > 0 {
        c-title([目　次], size: 12pt)
        block(width: 100%, above: lead, below: lead, {
          set text(size: 11pt)
          set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
          for item in contents {
            let loc = item.location()
            let nums = counter(heading).at(loc)
            let mark = numbering(item.numbering, ..nums)
            block(width: 100%, inset: (left: (item.level - 1) * 1em), link(loc, [#mark #item.body]))
          }
        })
      }
    }
  }
  part("body")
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
  if has("appendix") { render-appendix(part("appendix")) }
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();bibliography}
  if not meta.is_blind {
    if has("acknowledgements") { front([#strong[致谢：]#part("acknowledgements")]) }
    if people.len() > 0 or val("author_bio") != "" or val("funding") != "" or val("contact") != "" {
      block(width: 100%, above: 12pt, {
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        [#strong[作者信息：]]
        if people.len() > 0 {
          for a in people {
            parbreak()
            a.name
            if a.affiliation_list.len() > 0 { [，#a.affiliation_list.map(u => u.name).dedup().join("；")] }
            if a.at("email", default: "") != "" { [，#a.email] }
          }
        }
        if val("author_bio") != "" { parbreak(); val("author_bio") }
        if val("contact") != "" { parbreak(); val("contact") }
        if val("funding") != "" { parbreak(); [#strong[基金项目：]#val("funding")] }
      })
    }
  }
  if val("title_en") != "" { c-title(val("title_en"), font: latin-serif, size: 14pt) }
  if not meta.is_blind and people.any(a => a.at("name_en", default: "") != "") {
    c-title(people.filter(a => a.at("name_en", default: "") != "").map(a => a.name_en).join(", "), font: latin-serif, size: 11pt, weight: "regular")
  }
  if has("abstract-en") { front([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }

}
