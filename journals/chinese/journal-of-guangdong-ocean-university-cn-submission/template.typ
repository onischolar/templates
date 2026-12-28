#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(v) = v not in (none, "", [], [ ])
  let m(key) = meta.at(key, default: "")
  let s(key) = slots.at(key, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let items = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let unit-names = items.map(a => a.name).filter(filled).dedup()
  let author(a, en: false) = {
    let alias = a.at("name_en", default: "")
    let label = if en and filled(alias) { alias } else { a.name }
    let unit-ids = a.at("affiliation_list", default: ()).map(x => x.name).filter(x => x in unit-names).dedup().map(x => str(unit-names.position(u => u == x) + 1))
    [#label#if unit-names.len() > 1 and unit-ids.len() > 0 { super(unit-ids.join(",")) }]
  }
  let affiliations(en: false) = {
    let out = ()
    for (i, u) in unit-names.enumerate() {
      let item = items.find(x => x.name == u and filled(x.at("name_en", default: "")))
      let value = if en { if item != none { item.name_en } else { none } } else { u }
      if filled(value) { out.push(if unit-names.len() > 1 { [#(i + 1). #value] } else { value }) }
    }
    out
  }
  // Current 2024 December official layout DOC: A4 manuscript, single column,
  // 15.5 pt fixed prose baseline and 10.5 pt Song body; unlike the final issue.
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 56.7pt, y: 73.7pt), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5pt, spacing: 5pt, justify: true)
  let row(c, font: zh-serif, size: 10.5pt, pitch: 15.5pt, at: left, bold: false, italic: false, after: 5pt, sticky: false) = block(width: 100%, above: 0pt, below: after, sticky: sticky, {
    set text(font: font, size: size, weight: if bold { "bold" } else { "regular" }, style: if italic { "italic" } else { "normal" })
    set par(first-line-indent: 0pt, leading: calc.max(0pt, pitch - size), spacing: calc.max(0pt, pitch - size), justify: at == left)
    align(at, c)
  })
  let note-items = ()
  if named {
    for (key, label) in (("received_date", "收稿日期"), ("funding", "基金项目"), ("author_bio", "第一作者"), ("corresponding_info", "通信作者")) {
      if filled(m(key)) { note-items.push([#strong[#label：]#m(key)]) }
    }
  }
  let notes = note-items.join(linebreak())
  let has-note = note-items.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if has-note { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 8pt, separator: line(length: 35%, stroke: .45pt))
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)

  row(meta.title, font: zh-strong, size: 18pt, pitch: 22pt, at: center, after: 10pt, sticky: true)
  if has-note { footnote(numbering: _ => [], notes) }
  if authors.len() > 0 { row(authors.map(a => author(a)).join("，"), size: 12pt, pitch: 17pt, at: center, after: 3pt) }
  let cn = affiliations()
  if cn.len() > 0 { row([（#cn.join("；")）], size: 9pt, pitch: 14pt, at: center, after: 8pt) }
  // The author supplies the four structured labels directly in the abstract
  // slot (【目的】【方法】【结果】【结论】), without truncating or inventing content.
  if filled(s("abstract")) { row([#strong[摘　要：]#s("abstract")]) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  let codes = ()
  if filled(m("clc")) { codes.push([#strong[中图分类号：]#m("clc")]) }
  if filled(m("document_code")) { codes.push([#strong[文献标志码：]#m("document_code")]) }
  if filled(m("article_number")) { codes.push([#strong[文章编号：]#m("article_number")]) }
  if codes.len() > 0 { row(codes.join(h(2em)), size: 9pt, pitch: 15.5pt) }
  if filled(m("doi")) { row([#strong[doi：]#m("doi")], size: 9pt, pitch: 15.5pt) }
  if filled(m("title_en")) {
    row(m("title_en"), font: latin-serif, size: 14pt, pitch: 19pt, bold: true, at: center, after: 8pt, sticky: true)
    if authors.len() > 0 { row(authors.map(a => author(a, en: true)).join(", "), font: latin-serif, size: 10.5pt, pitch: 15.5pt, at: center, after: 3pt) }
    let en = affiliations(en: true)
    if en.len() > 0 { row([(#en.join("; "))], font: latin-serif, size: 9pt, pitch: 14pt, at: center, italic: true, after: 6pt) }
  }
  if filled(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], font: latin-serif, pitch: 15.5pt) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, pitch: 15.5pt, after: 10pt) }

  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-kai, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-fangsong, size: 14pt)
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt)
  show heading: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show heading.where(level: 1): set par(leading: 1.5pt, spacing: 5pt)
  show heading: set block(above: 5pt, below: 5pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.7em))
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  let caption-line(content, face, bold: false, sticky: false) = block(width: 100%, above: 0pt, below: 1pt, sticky: sticky, {
    set text(font: face, size: 9pt, weight: if bold { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
    align(center, content)
  })
  // Official Chinese table captions use Hei, translated captions use the
  // regular Latin serif stack; the parts API retains native table pagination.
  show: oni-figures.with(layout: p => {
    let titles = {
      p.words
      if p.caption != none { caption-line(p.caption, if p.kind == table { zh-strong } else { zh-serif }, sticky: p.above) }
      if filled(p.translated) {
        let label = if p.kind == table { [Table] } else { [Fig.] }
        caption-line([#label #counter(figure.where(kind: p.kind)).display("1") #p.translated], latin-serif, bold: p.kind == table, sticky: p.above)
      }
    }
    if p.above { titles; p.body } else { p.body; titles }
    if filled(p.note) { row(p.note, size: 8.5pt, pitch: 12pt, after: 0pt) }
    p.footnotes
  })
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 5pt, below: 5pt)

  s("body")
  if filled(s("appendix")) { {
      let ap-content=s("appendix")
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
  if named and filled(s("acknowledgements")) { heading(numbering: none)[致谢]; s("acknowledgements") }
  if filled(s("bibliography")) {
    block(width: 100%, above: 6pt, below: 5pt, sticky: true, align(center, text(font: zh-strong, size: 10.5pt)[参考文献]))
    render-bib(s("bibliography"), size: 9pt, leading: 6.5pt, entry-spacing: 6.5pt)
  }
}
