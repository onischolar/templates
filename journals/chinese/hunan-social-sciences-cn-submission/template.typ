#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let valid(x) = x not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let names = affiliations.map(u => u.name).filter(valid).dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  set footnote(numbering: "①")
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: e => none
  let note-target(n) = label("hunan-explanation-" + str(n))
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    super(link(note-target(n), numbering("①", n)))
  }
  let line-item(c, face: zh-serif, size: 10.5pt, pos: left, weight: "regular", gap: 5pt, sticky: false) = block(width: 100%, below: gap, sticky: sticky, {
    set text(font: face, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: pos == left)
    align(pos, c)
  })
  let persons(en: false) = authors.map(a => {
    let e = a.at("name_en", default: "")
    if en and valid(e) { e } else { a.name }
    let indices = a.at("affiliation_list", default: ()).map(u => u.name).filter(x => x in names).dedup()
    if names.len() > 1 and indices.len() > 0 { super(indices.map(x => str(names.position(y => y == x) + 1)).join(",")) }
  }).join(if en { ", " } else { "　" })
  let units(en: false) = {
    let output = ()
    for (i, n) in names.enumerate() {
      let org = affiliations.find(x => x.name == n and valid(x.at("name_en", default: "")))
      let wording = if en { if org != none { org.name_en } } else { n }
      if valid(wording) { output.push(if names.len() > 1 { [#(i + 1). #wording] } else { wording }) }
    }
    output.join(if en { "; " } else { "；" })
  }
  let metadata = if meta.is_blind { () } else {
    (("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_info", "通信作者："), ("contact_address", "联系信息：")).filter(x => valid(value(x.first())))
  }
  let note-box = block(width: 100%, {
    set text(size: 9.5pt)
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    line(length: 32%, stroke: .5pt)
    for (k, title) in metadata { [#strong[#title]#value(k)]; parbreak() }
  })
  if metadata.len() > 0 {
    context { if measure(note-box, width: 160mm).height < 55mm { place(bottom, float: true, clearance: 8pt, note-box) } }
  }
  if valid(meta.title) { line-item(meta.title, face: zh-strong, size: 21pt, pos: center, gap: 12pt, sticky: authors.len() > 0) }
  if authors.len() > 0 {
    line-item(persons(), size: 12pt, pos: center, sticky: valid(units()))
    if valid(units()) { line-item([( #units() )], size: 10pt, pos: center, sticky: valid(part("abstract"))) }
  }
  if valid(part("abstract")) { line-item([#strong[摘　要：]#part("abstract")], sticky: meta.keywords_list.len() > 0) }
  if meta.keywords_list.len() > 0 { line-item([#strong[关键词：]#meta.keywords_list.join("；")]) }
  let tags = ()
  for (k, l) in (("clc", "中图分类号："), ("document_code", "文献标识码："), ("article_number", "文章编号：")) {
    if valid(value(k)) { tags.push([#strong[#l]#value(k)]) }
  }
  if tags.len() > 0 { line-item(tags.join(h(1.5em)), size: 9pt, gap: 8pt) }
  if metadata.len() > 0 {
    context { if measure(note-box, width: 160mm).height >= 55mm { note-box } }
  }
  set heading(numbering: (..ns) => {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { [(#numbering("一", n.last()))] }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("(1)", n.last()) }
  })
  show heading: set text(font: zh-strong, size: 12pt)
  show heading.where(level: 1): set text(size: 13pt)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 8pt, below: 6pt, sticky: true)
  show heading: set align(left)
  show heading.where(body: [引言]): set heading(numbering: none)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none { link(it.target, it.element.body) } else { it }
  set math.equation(numbering: "(1)", number-align: end)
  set figure(numbering: "1")
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表], gap: 4pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show table.cell: set text(size: 9.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show: oni-figures.with(layout: p => {
    p.words
    if p.kind == table {
      block(width: 100%, sticky: true, below: 7pt, align(center, p.captions))
      align(center, p.body)
    } else {
      align(center, p.body)
      align(center, p.captions)
    }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 9.5pt, p.note))) }
    // Footnotes are rendered once as the journal's separately numbered endnotes.
  })
  if valid(part("body")) { part("body") }
  if valid(part("appendix")) { {
      let ap-content=part("appendix")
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
  if not meta.is_blind and valid(part("acknowledgements")) { heading(numbering: none)[致谢]; part("acknowledgements") }
  context {
    let explanations = query(footnote)
    if explanations.len() > 0 {
      line-item([注释：], face: zh-strong, sticky: true)
      for f in explanations {
        let n = counter(footnote).at(f.location()).first()
        block(width: 100%, {
          set text(size: 10pt)
          set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
          [#numbering("①", n)#note-target(n) #f.body]
        })
      }
    }
  }
  if valid(part("bibliography")) {
    line-item([参考文献：], face: zh-strong, sticky: true)
    { set par(justify: false); render-bib(part("bibliography"), size: 10pt, leading: 5pt, entry-spacing: 5pt) }
  }
  if valid(value("title_en")) or valid(part("abstract-en")) or meta.keywords_en_list.len() > 0 {
    v(8pt)
    if valid(value("title_en")) { line-item(value("title_en"), face: latin-serif, size: 15pt, weight: "bold", pos: center, sticky: authors.len() > 0) }
    if authors.len() > 0 {
      line-item(persons(en: true), face: latin-serif, size: 11pt, pos: center, sticky: valid(units(en: true)))
      if valid(units(en: true)) { line-item([( #units(en: true) )], face: latin-serif, size: 10pt, pos: center, sticky: valid(part("abstract-en"))) }
    }
    if valid(part("abstract-en")) { line-item([#strong[Abstract: ]#part("abstract-en")], face: latin-serif, sticky: meta.keywords_en_list.len() > 0) }
    if meta.keywords_en_list.len() > 0 { line-item([#strong[Key words: ]#meta.keywords_en_list.join("; ")], face: latin-serif) }
  }
}
