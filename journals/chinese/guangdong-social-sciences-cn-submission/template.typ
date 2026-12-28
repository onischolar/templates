#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures.with(layout: p => {
    let caps = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {4pt}, below: if p.above {6pt} else {0pt}, {
      set text(font: zh-serif, size: 9pt, weight: "regular", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none {
      block(width: 100%, above: 3pt, below: 3pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
        align(left, p.note)
      })
    }
    if p.above {p.words; caps; align(center,p.body); note}
    else {align(center,p.body); caps; note}
    p.footnotes
  })
  let has(v) = v not in (none, [], [ ], "", ())
  let s(k) = slots.at(k, default: none)
  let f(k) = meta.at(k, default: "")
  let people = if meta.is_blind {()} else {meta.authors}
  let all = people.map(a => a.affiliation_list).flatten()
  let units = all.map(a => a.name).filter(has).dedup()
  let names = people.map(a=>a.name).filter(has).join("，")
  let aff = units.join("；")
  let email = people.map(a => a.at("email", default: "")).filter(has).dedup()
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (left: 65pt, right: 65pt, top: 72pt, bottom: 72pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6.5pt, spacing: 6.5pt, justify: true)
  let row(c, font: zh-serif, size: 10.5pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: where == left)
      align(where, c)
    })
  }
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), gap: 3pt, clearance: 8pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  show footnote.entry: it => {show super: sub => sub.body; it}
  let info = if meta.is_blind {()} else {
    let fields = (
      ("基金项目", f("funding")),
      ("作者简介", (f("author_bio"),aff).filter(has).join("；")),
      ("通信信息", (f("correspondence"),f("contact"),f("address"),email.join("；")).filter(has).join("；")),
      ("收稿日期", f("received")),
    )
    fields.filter(x => has(x.last())).map(x => if x.first()=="基金项目" {x.last()} else {[#text(font:zh-strong)[#x.first()：]#x.last()]})
  }
  let title-note = if info.len() > 0 {
    [#footnote(numbering: _ => if has(f("funding")) {"*"} else {[]}, info.join(parbreak()))]
  }
  if has(f("column")){row(f("column"),font:zh-strong,size:10.5pt,below:6pt,sticky:true)}
  row([#meta.title#title-note], font: zh-serif, size: 22pt, weight: "bold", where: center, above: 15pt, below: 15pt, sticky: true)
  counter(footnote).update(0)
  if has(f("subtitle")) {
    row([——#f("subtitle")], font: zh-serif, size: 14pt, where: center, below: 10pt, sticky: true)
  }
  row(names,font:zh-kai,size:14pt,where:center,above:14pt,below:14pt,sticky:true)
  
  let label(title, value) = if has(value) {
    row([#text(font:zh-strong,weight:"bold")[［#title］]#value],font:zh-serif,size:10.5pt,above:3pt,below:3pt)
  }
  let has-summary=has(s("abstract")) or meta.keywords_list.len()>0 or has(f("clc")) or has(f("document_code")) or has(f("article_number")) or has(f("doi"))
  pad(x:12pt,{
    if has-summary {line(length:100%,stroke:.5pt)}
    if has(s("abstract")) {label("摘　要",s("abstract"))}
    if meta.keywords_list.len()>0 {label("关键词",meta.keywords_list.join("　"))}
    let items=(("中图分类号",f("clc")),("文献标识码",f("document_code")),("文章编号",f("article_number"))).filter(p=>has(p.last()))
    if items.len()>0{
      row(items.map(p=>[#text(font:zh-strong,weight:"bold")[［#p.first()］]#p.last()]).join("  "),font:zh-serif,size:9pt,above:3pt,below:4pt)
    }
    if has(f("doi")) {row([DOI: #f("doi")],font:latin-serif,size:9pt,below:6pt)}
    if has-summary {line(length:100%,stroke:.5pt)}
  })
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 {numbering("一、", n.last())}
    else if n.len() == 2 {numbering("（一）", n.last())}
    else if n.len() == 3 {numbering("1.", n.last())}
    else if n.len() == 4 {numbering("（1）", n.last())}
    else {numbering("a.", n.last())}
  }
  set heading(numbering: hnum, supplement: [节])
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
  show heading.where(level: 1): set block(above: 5pt, below: 5pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 2): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 2): it => pad(left: 24pt, it)
  show heading.where(level: 3): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 3): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 3): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 3): it => pad(left: 24pt, it)
  show heading.where(level: 1): it=>{
    if it.numbering!=none and it.body in ([引言],[前言]){
      counter(heading).update(0)
    }else{it}
  }
  show quote.where(block: true): it => block(width: 100%, {
    set text(font: zh-kai, size: 10.5pt)
    set par(first-line-indent: (amount: 2em, all: true), leading: 7.3pt, spacing: 7.3pt)
    pad(left: 21pt, it.body)
  })
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: h(.5em))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: 5.25pt, below: 5.25pt)
  set table(align: left + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  if has(s("body")) {s("body")}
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
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if not meta.is_blind and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")])}
  // The editorial guide requires all citations in per-page footnotes.
  // An expressly supplied bibliography remains available rather than being discarded.
  let manual = s("bib_manual")
  if has(manual) {
    heading(numbering: none)[参考文献]
    manual
  }
  if has(f("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    v(10.5pt)
    row(f("title_en"), font: latin-serif, size: 14pt, weight: "bold", where: center, below: 5.25pt, sticky: true)
    if has(f("subtitle_en")) {row([— #f("subtitle_en")],font:latin-serif,size:12pt,where:center,sticky:true)}
    row(people.map(a => a.at("name_en",default:"")).filter(has).join(", "), font:latin-serif, size:10.5pt, where:center, below:4pt, sticky:has(s("abstract-en")))
    let en-units = all.map(a=>a.at("name_en",default:"")).filter(has).dedup()
    if en-units.len()>0 {row([(#en-units.join("; "))],font:latin-serif,size:9pt,where:center,below:4pt,sticky:has(s("abstract-en")))}
    if has(s("abstract-en")) {
      context {
        let short=measure(s("abstract-en"),width:140mm).height < 90pt
        row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:short and meta.keywords_en_list.len() > 0)
      }
    }
    if meta.keywords_en_list.len() > 0 {row([#strong[Key Words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, above: 5.25pt)}
  }
}
