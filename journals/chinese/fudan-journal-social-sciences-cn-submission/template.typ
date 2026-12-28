#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let given(x) = x not in (none, "", [], [ ])
  let info(k) = meta.at(k, default: "")
  let content(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let unique = units.map(u => u.name).filter(given).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 11pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let names(english: false) = authors.map(a => {
    let en = a.at("name_en", default: "")
    if english and given(en) { en } else { a.name }
    let aff = a.at("affiliation_list", default: ()).map(u => u.name).filter(n => n in unique).dedup()
    if unique.len() > 1 and aff.len() > 0 {
      super(aff.map(n => str(unique.position(x => x == n) + 1)).join(","))
    }
  }).join(if english { ", " } else { "　" })
  let affiliations(english: false) = {
    let vals = ()
    for (i,n) in unique.enumerate() {
      let translated = units.find(u => u.name == n and given(u.at("name_en", default: "")))
      let name = if english { if translated != none { translated.name_en } else { none } } else { n }
      if given(name) { vals.push(if unique.len() > 1 { [#(i + 1). #name] } else { name }) }
    }
    vals.join(if english { [; ] } else { "；" })
  }
  let middle(x, size, family: zh-serif, weight: "regular", after: 6pt, style: "normal", keep: false) = block(width: 100%, above: 0pt, below: after, sticky: keep, {
    set text(font: family, size: size, weight: weight, style: style)
    set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
    align(center,x)
  })
  let summary(label, x, english: false, keep: false) = block(width: 100%, inset: (x: 5mm), above: 0pt, below: 5pt, sticky: keep, {
    set text(font: if english { latin-serif } else { zh-kai }, size: 10pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
    text(weight: "bold", label)
    x
  })
  let metadata-notes = ()
  if not meta.is_blind {
    for (k,label) in (("author_bio","作者简介："),("funding","◎ "),("funding_en","Funding: "),("corresponding_info","通信作者："),("contact_address","联系地址：")) {
      if given(info(k)) { metadata-notes.push([#label#info(k)]) }
    }
  }
  // The original has its own note series on each printed page; the initial
  // unnumbered author/funding note is not part of the series.
  set footnote.entry(separator: line(length: 100%, stroke: .45pt), indent: 0pt, gap: 4pt, clearance: 9pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  middle(meta.title, 20pt, family: zh-serif, weight: "bold", after: 10pt)
  if metadata-notes.len() > 0 { footnote(numbering: _ => [], metadata-notes.join(linebreak())) }
  counter(footnote).update(0)
  if authors.len() > 0 {
    middle(names(), 12pt)
    if unique.len() > 0 { middle([（#affiliations()）], 11pt, family: zh-fangsong) }
  }
  if given(content("abstract")) { summary("【摘 要】",content("abstract")) }
  if meta.keywords_list.len() > 0 { summary("【关键词】", meta.keywords_list.join("　")) }
  if given(info("clc")) { summary("【中图分类号】", info("clc")) }
  v(7pt)
  set heading(numbering: (..numbers) => {
    let n = numbers.pos()
    if n.len() == 1 { [#numbering("一、", n.first())] }
    else if n.len() == 2 { [（#numbering("一",n.last())）] }
    else if n.len() == 3 { [#n.last().] }
    else { [(#n.last())] }
  })
  show heading: set text(font: zh-strong, size: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 7pt, below: 7pt, sticky: true)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set pad(left: 2em)
  show heading.where(level: 3): set pad(left: 2em)
  show figure: set block(above: 7pt, below: 7pt)
  set figure(numbering: "1")
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-strong, size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 6pt, below: 6pt)
  content("body")
  if given(content("appendix")) {
    {
      let ap-content=content("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }
  }
  if not meta.is_blind and given(content("acknowledgements")) {
    heading(numbering: none)[致谢]
    content("acknowledgements")
  }
  // The journal's actual citation list consists of page footnotes. An optional
  // explicit manual list remains author content; do not create an automatic duplicate.
  if given(content("bib_manual")) {
    heading(numbering: none)[参考文献]
    content("bib_manual")
  }
  if given(info("title_en")) {
    middle(info("title_en"), 13pt, family: latin-serif, weight: "bold", keep: true)
    if authors.len() > 0 {
      middle(names(english: true), 11pt, family: latin-serif, style: "italic", keep: true)
      let au = affiliations(english: true)
      if given(au) { middle([(#au)], 10pt, family: latin-serif, style: "italic", keep: true) }
    }
  }
  if given(content("abstract-en")) { summary("Abstract: ",content("abstract-en"), english: true, keep: meta.keywords_en_list.len() > 0) }
  if meta.keywords_en_list.len() > 0 { summary("Keywords: ",meta.keywords_en_list.join("; "), english: true) }
}
