#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let ready(x) = x not in (none, "", [], [ ])
  let info(k) = meta.at(k, default: "")
  let content(k) = slots.at(k, default: none)
  let writers = if meta.is_blind { () } else { meta.authors }
  let organizations = writers.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = organizations.map(a => a.name).filter(ready).dedup()
  set document(title: meta.title, author: writers.map(a => a.name))
  set page(paper: "a4", margin: (left: 27mm, right: 25mm, top: 28mm, bottom: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.8pt, spacing: 3.8pt, justify: false)
  let line-item(c, font: zh-serif, size: 12pt, weight: "regular", position: left, after: 6pt, sticky: false) = block(width: 100%, below: after, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: position == left)
    align(position,c)
  })
  let names(en: false) = writers.map(a => {
    let translated = a.at("name_en", default: "")
    if en and ready(translated) { translated } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(o => o.name).filter(n => n in units).dedup()
    if units.len() > 1 and ids.len() > 0 { super(ids.map(n => str(units.position(x => x == n) + 1)).join(",")) }
  }).join(if en { ", " } else { "　" })
  let addresses(en: false) = {
    let out = ()
    for (i,u) in units.enumerate() {
      let o = organizations.find(a => a.name == u and ready(a.at("name_en", default: "")))
      let name = if en { if o != none { o.name_en } } else { u }
      if ready(name) {
        out.push(if units.len() > 1 { [#(i+1). #name] } else { name })
      }
    }
    if out.len() > 0 { [(#out.join(if en { "; " } else { "；" }))] }
  }
  if ready(meta.title) { line-item(meta.title, font: zh-strong, size: 21pt, weight: "bold", after: 9pt, sticky: ready(info("subtitle")) or writers.len()>0) }
  if ready(info("subtitle")) { line-item([——#info("subtitle")], size: 15pt, sticky: writers.len()>0) }
  if writers.len() > 0 { line-item([#names() #addresses()], size: 11pt, after: 10pt) }
  if ready(content("abstract")) { line-item([#strong[【摘要】]#content("abstract")], font: zh-kai, size: 11pt) }
  if meta.keywords_list.len()>0 { line-item([#strong[【关键词】]#meta.keywords_list.join("；")], font: zh-kai, size: 11pt) }
  if not meta.is_blind {
    for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_info","通信作者"),("contact_address","联系方式")) {
      if ready(info(k)) { line-item([#strong[【#l】]#info(k)], font: zh-kai, size: 10.5pt, after: 3pt) }
    }
  }
  for (k,l) in (("clc","中图分类号"),("document_code","文献标识码")) {
    if ready(info(k)) { line-item([#strong[【#l】]#info(k)], size: 10.5pt, after: 3pt) }
  }
  set heading(numbering: (..nums) => {
    let n = nums.pos()
    if n.len()==1 { numbering("一、",n.last()) }
    else if n.len()==2 { [（#numbering("一",n.last())）] }
    else if n.len()==3 { numbering("1.",n.last()) }
    else if n.len()==4 { [（#n.last()）] }
    else { numbering("①",n.last()) }
  })
  show heading: set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 1): set text(font: zh-strong, size: 15pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 7pt, below: 6pt, sticky: true)
  show heading: set align(left)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set block(inset: (left: 2em))
  show heading.where(level:3): set block(inset: (left: 2em))
  show ref: it => if it.element != none and it.element.func()==heading and it.element.numbering==none { link(it.target,it.element.body) } else { it }
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show: oni-figures.with(layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 7pt, align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note != none { block(width: 100%, above: 4pt, align(left,text(size:9.5pt,p.note))) }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  if ready(content("body")) { content("body") }
  if ready(content("appendix")) {
    let appendix-content = content("appendix")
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
  if not meta.is_blind and ready(content("acknowledgements")) { heading(numbering: none)[致谢]; content("acknowledgements") }
  // Official citations are page footnotes; retain expressly supplied extra material.
  if ready(content("bib_manual")) { heading(numbering: none)[补充文献]; content("bib_manual") }
  if ready(info("title_en")) or ready(content("abstract-en")) or meta.keywords_en_list.len()>0 {
    if ready(info("title_en")) { line-item(info("title_en"), font: latin-serif, size: 15pt, weight: "bold", position: center, sticky: writers.len()>0) }
    if writers.len()>0 {
      line-item(names(en:true),font:latin-serif,size:11pt,position:center,sticky:ready(addresses(en:true)))
      if ready(addresses(en:true)) { line-item(addresses(en:true),font:latin-serif,size:10pt,position:center) }
    }
    if ready(content("abstract-en")) { line-item([#strong[Abstract: ]#content("abstract-en")],font:latin-serif) }
    if meta.keywords_en_list.len()>0 { line-item([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif) }
  }
}
