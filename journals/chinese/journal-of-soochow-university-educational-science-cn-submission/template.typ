#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i, last) => if i == 0 { none } else { block({ [（续）]; v(4pt) }) }, repeat-caption: true)
  let has(v) = v not in ("", none, [])
  let get(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let names = affiliations.map(u => u.name).filter(has).dedup()
  let matching(n) = affiliations.find(u => u.name == n and has(u.at("name_en",default:"")))
  let author-line(en: false) = people.map(a => {
    let n = if en { a.at("name_en",default:"") } else { a.name }
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .'’-]+$")) != none { n = a.name }
    let ix = a.at("affiliation_list",default:()).map(u => names.position(x => x == u.name)).filter(x => x != none).map(i => str(i+1)).dedup()
    if has(n) { [#n#if names.len() > 1 and ix.len() > 0 { super(ix.join(",")) }] }
  }).filter(has).join(if en { [; ] } else { [　] })
  let affiliation-line(en: false) = names.enumerate().filter(((i,n)) => not en or matching(n) != none).map(((i,n))=>{
    let name = if en { matching(n).name_en } else { n }
    if names.len() > 1 { [#(i+1). #name] } else { name }
  }).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 27mm, y: 25mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let line-block(c, face: zh-serif, size: 11pt, weight: "regular", at: left, space: 5pt) = if has(c) {
    block(width: 100%, above: space, below: space, {
      set text(font: face, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: at == left)
      align(at, c)
    })
  }
  line-block(meta.title, face: zh-strong, size: 18pt, weight: "bold", at: center, space: 8pt)
  if people.len() > 0 { line-block(author-line(), size: 12pt, at: center) }
  if names.len() > 0 { line-block([（#affiliation-line()）], size: 10.5pt, at: center) }
  if has(part("abstract")) { line-block([#text(font: zh-strong,weight:"bold")[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { line-block([#text(font: zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")]) }
  if people.len() > 0 {
    if has(get("author_bio")) { line-block([作者简介：#get("author_bio")], size: 10.5pt) }
    if has(get("funding")) { line-block([基金项目：#get("funding")], size: 10.5pt) }
    if has(get("corresponding_bio")) { line-block([通信作者：#get("corresponding_bio")], size: 10.5pt) }
    let emails = people.filter(a => has(a.at("email",default:""))).map(a => [#a.name：#a.email])
    if emails.len() > 0 { line-block([电子邮箱：#emails.join("；")], size: 10.5pt) }
  }
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 3pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set heading(numbering: (..v) => {
    let nums = v.pos()
    let patterns = ("一、", "（一）", "1.", "（1）")
    numbering(patterns.at(calc.min(nums.len()-1,3)), nums.last())
  })
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level:1): set text(size: 14pt)
  show heading.where(level:1): set align(center)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show quote.where(block: true): q => block(inset: (left: 2em), {
    set text(font: zh-fangsong)
    set par(first-line-indent: (amount:2em,all:true))
    q.body
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(0.5em))
  show figure.caption: c => block(width: 100%, sticky: c.position == top, {
    set text(size: 10.5pt, font: zh-serif, weight: "bold")
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    align(center, c)
    if c.position == top { v(4pt) }
  })
  set table(align: center + top)
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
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
  if has(part("appendix")) { render-appendix(part("appendix")) }
  if people.len() > 0 and has(part("acknowledgements")) { heading(numbering: none)[致谢]; part("acknowledgements") }
  let refs = if has(part("bibliography")) { part("bibliography") } else { part("bib_manual") }
  if has(refs) {
    heading(numbering: none)[参考文献]
    set par(first-line-indent: 0pt, justify: false)
    render-bib(refs, size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
  }
  let has-english-content = (has(get("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(get("title_en")) { line-block(get("title_en"), face: latin-serif, size: 15pt, weight: "bold", at: center, space: 8pt) }
    if has(author-line(en:true)) { line-block(author-line(en:true), face: latin-serif, size: 12pt, at: center) }
    if has(affiliation-line(en:true)) { line-block([(#affiliation-line(en:true))], face: latin-serif, size: 10.5pt, at: center) }
    if has(part("abstract-en")) { line-block([#strong[Abstract:] #part("abstract-en")], face: latin-serif) }
    if meta.keywords_en_list.len() > 0 { line-block([#strong[Key words:] #meta.keywords_en_list.join("; ")], face: latin-serif) }
  }
}
