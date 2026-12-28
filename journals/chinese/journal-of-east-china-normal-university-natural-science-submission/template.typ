#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let english = meta.lang_code == "en"
  show: oni-academic-defaults
  show: oni-figures.with(translated: if english { (:) } else { (image: [Fig.], table: [Tab.]) }, layout: p => {
    let cap = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {6pt} else {0pt}, {
      set text(font: zh-serif, size: 9pt, weight: "regular", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none { block(width: 100%, above: 3pt, align(left, text(size: 8.5pt, p.note))) }
    if p.above { p.words; cap; align(center, p.body); note } else { align(center, p.body); cap; note }
    p.footnotes
  })
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let identity = english and get("document_part") == "author-info"
  let people = if meta.is_blind or (english and not identity) {()} else {meta.authors}
  let raw = people.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = raw.dedup(key: u => u.name)
  let en-unit(u) = raw.find(x => x.name == u.name and has(x.at("name_en", default: "")))
  let names(en: false) = people.map(a => {
    let name = a.at(if en {"name_en"} else {"name"}, default: "")
    let ids = a.affiliation_list.filter(u => has(u.name) and (not en or en-unit(u) != none)).map(u => str(units.position(v => v.name == u.name) + 1)).dedup()
    if has(name) { [#name#if units.len() > 1 and ids.len() > 0 {super(ids.join(","))}] }
  }).filter(has).join(if en or english {[, ]} else {[，]})
  let address(en: false) = units.enumerate().filter(((i, u)) => not en or en-unit(u) != none).map(((i, u)) => [
    #if units.len() > 1 { [#(i+1). ] }
    #if en {en-unit(u).name_en} else {u.name}
  ]).join(if en or english {[; ]} else {[；]})
  set document(title: meta.title, author: people.map(a => a.name))
  let frame = (paper: "a4", margin: (x: 89.85pt, y: 99.25pt), numbering: "-1-", number-align: center, header: align(center,text(font:zh-serif,size:9pt,[华东师范大学学报（自然科学版）])))
  set page(..frame)
  set text(font: if english {latin-serif.slice(0,3)+zh-serif} else {zh-serif}, size: 10.5pt, lang: meta.lang_code, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: if english {1.5em} else {2em}, all: true), leading: 8pt, spacing: 8pt, justify: true)
  set footnote.entry(separator: line(length: 55%, stroke: .5pt), clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(font: if english {latin-serif.slice(0,3)+zh-serif} else {zh-serif}, size: 8.5pt, top-edge: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let notes = ()
  if not meta.is_blind and (not english or identity) {
    for (k, label) in (("received", if english and not identity {"Received: "} else {"收稿日期："}), ("funding", if english and not identity {"Funding: "} else {"基金项目："}), ("author_bio", if english and not identity {"First author: "} else {"第一作者："})) {
      if has(get(k)) { notes.push([#strong(label)#get(k)]) }
    }
    let mails = people.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(has).dedup()
    let contact = (get("correspondence"), get("contact"), mails.join("；")).filter(has).join("；")
    if has(contact) { notes.push([#strong(if english and not identity {[Correspondence: ]} else {[通信作者：]})#contact]) }
  }
  let front-note = if notes.len() > 0 and not identity { footnote(numbering: _ => [], { for n in notes { n; parbreak() } }) }
  let row(c, fs: 10.5pt, face: zh-serif, where: left, pitch: 16.5pt, gap: 3pt, weight: "regular", inset: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: gap, below: gap, inset: (x: inset), sticky: sticky, {
      set text(font: face, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  let marks = ()
  for (k, l) in (("clc", if english {"CLC number: "} else {"中图分类号："}), ("document_code", if english {"Document code: "} else {"文献标志码："})) {
    if has(get(k)) { marks.push([#strong(l)#get(k)]) }
  }
  let front() = {
    if english {
      row(meta.title,fs:22pt,face:latin-serif,pitch:28pt,where:center,gap:12pt,sticky:true,weight:"bold")
      if has(slot("abstract")) {row([#strong[Abstract: ]#slot("abstract")],fs:9pt,face:latin-serif,pitch:15pt,gap:5pt)}
      if meta.keywords_list.len()>0 {row([#strong[Key words: ]#meta.keywords_list.join("; ")],fs:10pt,face:latin-serif,pitch:15pt)}
      if marks.len()>0 {row(marks.join(h(1.5em)),fs:9.5pt,face:latin-serif,pitch:15pt)}
      row(get("title_zh"),fs:12pt,face:zh-strong,pitch:18pt,where:center,weight:"bold",gap:10pt,sticky:true)
      if has(get("abstract_zh")) {row([#strong[摘 要：]#get("abstract_zh")],fs:9pt,face:zh-serif,pitch:15pt)}
      if has(get("keywords_zh")) {row([#strong[关键词：]#get("keywords_zh")],fs:9pt,face:zh-serif,pitch:15pt)}
    } else {
      row([#meta.title#front-note],fs:18pt,face:zh-strong,pitch:24pt,where:center,gap:8pt,sticky:true,weight:"bold")
      row(names(),fs:12pt,face:zh-fangsong,pitch:17pt,where:center,gap:4pt,sticky:true)
      if has(address()) {row([（#address()）],fs:9pt,face:zh-serif,pitch:14pt,where:center)}
      if has(slot("abstract")) {row([#text(font:zh-strong)[摘要：]#slot("abstract")],fs:10.5pt,face:zh-kai,pitch:18.5pt,gap:4pt)}
      if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,face:zh-kai,pitch:18.5pt)}
      if marks.len()>0 {row(marks.join(h(1.5em)),fs:10pt,face:zh-kai,pitch:15pt)}
      row(get("title_en"),fs:12pt,face:latin-sans,pitch:17pt,where:center,weight:"bold",gap:8pt,sticky:true)
      row(names(en:true),fs:10.5pt,face:latin-serif,pitch:15pt,where:center,sticky:true)
      if has(address(en:true)) {row(emph([(#address(en:true))]),fs:9pt,face:latin-serif,pitch:14pt,where:center,sticky:true)}
      if has(slot("abstract-en")) {row([#strong[Abstract: ]#slot("abstract-en")],fs:10.5pt,face:latin-serif,pitch:18.5pt,gap:5pt)}
      if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,face:latin-serif,pitch:18.5pt)}
      if notes.len()>0 {counter(footnote).update(0)}
    }
  }
  if identity {
    row(meta.title,fs:18pt,face:latin-serif,pitch:24pt,where:center,gap:14pt,weight:"bold")
    row(names(),fs:12pt,face:latin-serif,pitch:18pt,where:center)
    if has(address()) {row([(#address())],fs:10.5pt,face:latin-serif,pitch:16pt,where:center)}
    row(get("title_zh"),fs:18pt,face:zh-strong,pitch:24pt,where:center,gap:14pt,weight:"bold")
    if not meta.is_blind {
      row(get("authors_zh"),fs:12pt,face:zh-serif,pitch:18pt,where:center)
      row(get("affiliations_zh"),fs:10.5pt,face:zh-serif,pitch:16pt,where:left)
    }
    for n in notes {row(n,fs:10.5pt,face:zh-serif,pitch:18.5pt)}
    if not meta.is_blind and has(slot("acknowledgements")) {row([#strong[致谢：]#slot("acknowledgements")],fs:10.5pt,face:zh-serif,pitch:18.5pt)}
  } else {
  front()
  set heading(numbering: "1.1", supplement: if english {[Section]} else {[节]})
  show heading: set text(font: if english {latin-serif} else {zh-strong}, size: 10.5pt, weight: "bold", top-edge: 10.5pt)
  show heading.where(level: 1): set text(size: 14pt, top-edge: 14pt)
  show heading.where(level: 2): set text(size:12pt,top-edge:12pt)
  show heading: set par(first-line-indent: 0pt, leading: 8pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 1): h => {
    if h.numbering != none and h.body in ([引言], [前言], [序言], [Introduction]) {
      counter(heading).update(0)
      block(width:100%,sticky:true,[0 #h.body])
    } else { h }
  }
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: if english {[Fig.]} else {[图]})
  show figure.where(kind: table): set figure(supplement: if english {[Tab.]} else {[表]})
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 7pt, below: 7pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  if has(slot("body")) { slot("body") }
  if not meta.is_blind and not english and has(slot("acknowledgements")) { row([#strong(if english {[Acknowledgements: ]} else {[致谢：]})#slot("acknowledgements")]) }
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if has(slot("appendix")) {
    render-appendix(slot("appendix"),lab:if english{"Appendix"}else{"附录"},formula-label:if english{[Equation]}else{[式]})
  }
  if has(slot("bibliography")) {
    block(width: 100%, sticky: true, above: 8pt, below: 5pt, align(center,text(font: if english {latin-serif} else {zh-strong}, size: 10.5pt, if english {[References]} else {[参考文献]})))
    render-bib(slot("bibliography"), size: 9pt, leading: 5pt, hanging-indent: 1.5em)
  }
  }
}
