#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let filled(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let content(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let organisations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = organisations.map(x => x.name).filter(filled).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 90pt, y: 72pt), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 8pt, spacing: 8pt, justify: true)
  
  show footnote.entry: set text(font: zh-serif, size: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  let row(c, fs: 12pt, face: zh-serif, wt: "regular", pos: left, below: 8pt, sticky: false, indent: 0pt, lead: 8pt) = block(width: 100%, below: below, sticky: sticky, {
    set text(font: face, size: fs, weight: wt)
    set par(first-line-indent: indent, leading: lead, spacing: lead, justify: pos == left)
    align(pos, c)
  })
  let author-line(en: false) = authors.map(a => {
    let name = a.at("name_en", default: "")
    if en and filled(name) { name } else { a.name }
    let ix = a.at("affiliation_list", default: ()).map(u => u.name).filter(x => x in units).dedup()
    if units.len() > 1 and ix.len() > 0 { super(ix.map(n => str(units.position(y => y == n) + 1)).join(",")) }
  }).join(if en { ", " } else { "　" })
  let addresses(en: false) = {
    let result = ()
    for (i, n) in units.enumerate() {
      let found = organisations.find(u => u.name == n and filled(u.at("name_en", default: "")))
      let org = if en { if found != none { found.name_en } } else { n }
      if filled(org) { result.push(if units.len() > 1 { [#(i + 1). #org] } else { org }) }
    }
    result.join(if en { "; " } else { "；" })
  }
  let metadata = if meta.is_blind { () } else {
    (("received_date", "收稿日期："), ("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_info", "通信作者："), ("contact_address", "联系信息：")).filter(x => filled(get(x.first())))
  }
  let notes = block(width: 100%, {
    set text(font: zh-serif, size: 7.5pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    line(length: 34%, stroke: .5pt)
    for (k, name) in metadata { [#text(font: zh-strong)[#name]#get(k)]; parbreak() }
  })
  if metadata.len() > 0 {
    context { if measure(notes, width: 415pt).height < 50mm { place(bottom, float: true, clearance: 8pt, notes) } }
  }
  if filled(meta.title) { row(meta.title, fs: 22pt, face: zh-strong, pos: center, sticky: filled(get("subtitle")) or authors.len() > 0, below: if filled(get("subtitle")) { 8pt } else { 40pt }, lead: 6pt) }
  if filled(get("subtitle")) { row([——#get("subtitle")], fs: 16pt, face: zh-fangsong, pos: center, below: 40pt, sticky: authors.len() > 0) }
  if authors.len() > 0 {
    row(author-line(), fs: 14pt, face: zh-fangsong, pos: center, sticky: filled(addresses()))
    if filled(addresses()) { row([（#addresses()）], fs: 10.5pt, face: zh-kai, pos: center, below: 28pt, sticky: false) }
  }
  if filled(content("abstract")) {
    row([#text(font: zh-strong)[摘要：]#content("abstract")], face: zh-kai, indent: 2em, sticky: false)
  }
  if meta.keywords_list.len() > 0 {
    row([#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")], face: zh-kai, indent: 2em)
  }
  let codes = ()
  for (k, title) in (("clc", "中图分类号："), ("document_code", "文献标志码："), ("article_number", "文章编号：")) {
    if filled(get(k)) { codes.push([#text(font: zh-strong)[#title]#get(k)]) }
  }
  if codes.len() > 0 { row(codes.join(h(1.5em)), face: zh-strong, below: 28pt, indent: 2em) }
  else if meta.keywords_list.len() > 0 { v(20pt) }
  if metadata.len() > 0 {
    context { if measure(notes, width: 415pt).height >= 50mm { notes } }
  }
  set heading(numbering: (..ns) => {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { [(#numbering("一", n.last()))] }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("(1)", n.last()) }
  })
  show heading: set text(font: zh-strong, size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
  show heading: set block(above: 8pt, below: 8pt, sticky: true, inset: (left: 24pt))
  show heading.where(level: 1): set block(above: 18pt, below: 18pt)
  show heading: set align(left)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) } else { it }
  set math.equation(numbering: "(1)", number-align: end)
  set figure(numbering: "1")
  show figure: set block(above: 10pt, below: 10pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-strong, size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show: oni-figures.with(layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 9pt, align(center, p.captions))
      align(center, p.body)
    } else {
      align(center, p.body)
      align(center, p.captions)
    }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 10.5pt, p.note))) }
    p.footnotes
  })
  if filled(content("body")) { content("body") }
  if filled(content("appendix")) { {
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
    } }
  if not meta.is_blind and filled(content("acknowledgements")) { heading(numbering: none)[致谢]; content("acknowledgements") }
  if filled(content("bibliography")) {
    v(20pt)
    row([参考文献：], face: zh-strong, sticky: true)
    {
      set text(font: zh-kai)
      set par(justify: false)
      render-bib(content("bibliography"), size: 10.5pt, leading: 7.5pt, entry-spacing: 7.5pt)
    }
  }
  if filled(get("title_en")) or filled(content("abstract-en")) or meta.keywords_en_list.len() > 0 {
    v(12pt)
    if filled(get("title_en")) { row(get("title_en"), face: latin-serif, fs: 18pt, wt: "bold", pos: center, sticky: authors.len() > 0, lead: 4pt) }
    if authors.len() > 0 {
      row(author-line(en: true), face: latin-serif, fs: 14pt, pos: center, sticky: filled(addresses(en: true)))
      if filled(addresses(en: true)) { row([( #addresses(en: true) )], face: latin-serif, fs: 10.5pt, pos: center, sticky: false) }
    }
    if filled(content("abstract-en")) { row([#strong[Abstract: ]#content("abstract-en")], face: latin-serif, fs: 10.5pt, indent: 2em, lead: 9.5pt, sticky: false) }
    if meta.keywords_en_list.len() > 0 { row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], face: latin-serif, fs: 10.5pt, indent: 2em, lead: 9.5pt) }
  }
}
