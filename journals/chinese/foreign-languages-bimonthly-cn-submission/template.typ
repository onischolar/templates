#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: [])
  let filled(k) = part(k) not in (none, [])
  let contributors = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: contributors.map(a => a.name))
  set page(paper: "a4", margin: (x: 28mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let title-line(body, size: 18pt, family: zh-sans, weight: "bold", before: 5pt, after: 7pt) = block(width: 100%, above: before, below: after, align(center,{
    set text(font: family, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: .5em, spacing: .5em, justify: false)
    body
  }))
  if not meta.is_blind and (contributors.len() > 0 or val("author_info") != "" or val("funding") != "") {
    title-line(meta.title, size: 18pt, after: 15pt)
    title-line([作者信息], family: zh-sans, size: 14pt, before: 9pt, after: 12pt)
    for a in contributors {
      block(width: 100%, above: 6pt, below: 6pt, {
        set par(first-line-indent: 0pt, justify: false)
        strong(a.name)
        if a.at("name_en", default: "") != "" { [　#a.name_en] }
        if a.affiliation_list.len() > 0 {
          linebreak()
          a.affiliation_list.map(u => u.name).dedup().join("；")
        }
        if a.at("email", default: "") != "" {
          linebreak()
          [E-mail: #a.email]
        }
      })
    }
    if val("author_info") != "" {
      block(width: 100%, above: 12pt, below: 8pt, {
        set par(first-line-indent: 0pt, justify: false)
        val("author_info")
      })
    }
    if val("funding") != "" {
      block(width: 100%, above: 8pt, {
        set par(first-line-indent: 0pt, justify: false)
        [#strong[基金项目：]#val("funding")]
      })
    }
    pagebreak()
  }
  title-line(meta.title, size: 20pt, before: 8pt, after: 12pt)
  let abstract-block(body) = block(width: 100%, inset: (x: 1.5em), above: 5pt, below: 5pt, {
    set text(size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
    set par(first-line-indent: 2em, leading: 6pt, spacing: 6pt, justify: true)
    body
  })
  if filled("abstract") { abstract-block([#strong[摘　要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { abstract-block([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if val("classification") != "" or val("document_code") != "" {
    abstract-block([
      #if val("classification") != "" { [#strong[中图分类号：]#val("classification")] }
      #if val("classification") != "" and val("document_code") != "" { h(2em) }
      #if val("document_code") != "" { [#strong[文献标识码：]#val("document_code")] }
    ])
  }
  if val("title_en") != "" { title-line(val("title_en"), family: latin-serif, size: 15pt, before: 10pt, after: 6pt) }
  if filled("abstract-en") {
    abstract-block([
      #set text(font: latin-serif)
      #strong[Abstract: ]#part("abstract-en")
    ])
  }
  if meta.keywords_en_list.len() > 0 {
    abstract-block([
      #set text(font: latin-serif)
      #strong[Key words: ]#meta.keywords_en_list.join("; ")
    ])
  }
  let body = part("body")
  let first = body.fields().at("children", default: (body,)).find(c => c.func() == heading and c.at("depth", default: 1) == 1)
  let begins-with-intro = first != none and first.body == [引言]
  set heading(numbering: (..args) => {
    let n = args.pos()
    if begins-with-intro { n.at(0) -= 1 }
    if n.len() == 1 { numbering("1.", ..n) }
    else { numbering("1.1", ..n) }
  })
  show heading: set text(font: zh-sans, weight: "regular", size: 12pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading: h => pad(left: 2em, h)
  set figure(numbering: "1", gap: 7pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show footnote.entry: set text(size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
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
  if filled("appendix") { render-appendix(part("appendix")) }
  if not meta.is_blind and filled("acknowledgements") {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  let entries = slots.at("bib_entries", default: ())
  if entries.len() > 0 or filled("bib_manual") {
    heading(numbering: none)[参考文献：]
    if filled("bib_manual") { render-bib(part("bib_manual"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt) }
    let ordered = if entries.any(e=>e.label!=none){entries}else{entries.sorted(key: e => e.order).enumerate().map(((i,e)) => (
      ..e,
      label: text("[" + str(i+1) + "]"),
    ))}
    set text(size: 10.5pt)
    oni-bib-default(mode: "grid", entries: ordered, leading: 5pt, entry-spacing: 5pt)
  }
}
