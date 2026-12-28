#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(v) = v not in (none, "", [], [ ])
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let writers = if meta.is_blind { () } else { meta.authors }
  let records = writers.map(a => a.at("affiliation_list", default: ())).flatten()
  let unit-names = records.map(u => u.name).filter(filled).dedup()
  set document(title: meta.title, author: writers.map(p => p.name))
  // The author draft uses ordinary single-column pages, leaving issue numbers,
  // publication DOI and journal folios to the editor.
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 10.5pt, spacing: 10.5pt, justify: true)
  let row(body, font: zh-serif, size: 10.5pt, alignment: left, weight: "regular", gap: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: size * .6, spacing: size * .6, justify: alignment == left)
    align(alignment, body)
  })
  let writer(p, english: false) = {
    let translated = p.at("name_en", default: "")
    let nm = if english and filled(translated) { translated } else { p.name }
    let set-units = p.at("affiliation_list", default: ()).map(a => a.name).filter(x => x in unit-names).dedup()
    let indices = set-units.map(n => str(unit-names.position(x => x == n) + 1))
    let marks = if unit-names.len() > 1 { indices.join(",") } else { "" }
    [#nm#if marks != "" { super(marks) }#if p.at("corresponding", default: false) { super[\*] }]
  }
  let affiliation(english: false) = {
    let result = ()
    for (i, nm) in unit-names.enumerate() {
      let r = records.find(a => a.name == nm and filled(a.at("name_en", default: "")))
      let label = if english { if r != none { r.name_en } else { none } } else { nm }
      if filled(label) { result.push(if unit-names.len() > 1 { [#(i + 1). #label] } else { label }) }
    }
    result.join(if english { "; " } else { "；" })
  }
  let notes = ()
  if not meta.is_blind {
    for (key, label) in (("funding", "基金项目"), ("funding_en", "Funding"), ("author_bio", "作者简介"), ("corresponding_info", "通信作者"), ("contact_address", "通信地址")) {
      if filled(m(key)) { notes.push([#strong[#label：]#m(key)]) }
    }
  }
  let has-note = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if has-note { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 9pt, separator: line(length: 34%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5.4pt, spacing: 5.4pt, justify: true)
  row(meta.title, font: zh-strong, size: 18pt, weight: "bold", alignment: center, gap: 13pt, sticky: true)
  if has-note { footnote(numbering: _ => [], notes.join(linebreak())) }
  if writers.len() > 0 { row(writers.map(p => writer(p)).join("，"), font: zh-fangsong, size: 12pt, alignment: center, gap: 5pt) }
  let cn = affiliation()
  if filled(cn) { row([（#cn）], size: 10.5pt, alignment: center, gap: 10pt) }
  if filled(s("abstract")) { row([#strong[摘　要：]#s("abstract")], size: 10.5pt) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")], size: 10.5pt) }
  let indices = ()
  if filled(m("clc")) { indices.push([#strong[中图分类号：]#m("clc")]) }
  if filled(m("document_code")) { indices.push([#strong[文献标识码：]#m("document_code")]) }
  if indices.len() > 0 { row(indices.join(h(1.5em)), size: 9pt, gap: 10.5pt) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 10.5pt, spacing: 10.5pt, justify: false)
  show heading.where(level: 1): set par(leading: 9pt)
  show heading: set block(above: 9pt, below: 9pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 10.5pt, below: 10.5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 9pt, below: 9pt)
  s("body")
  if filled(s("appendix")) {
    {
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
    }
  }
  if not meta.is_blind and filled(s("acknowledgements")) {
    heading(numbering: none)[致谢]
    s("acknowledgements")
  }
  if filled(s("bibliography")) {
    heading(numbering: none)[参考文献：]
    set par(justify: false)
    render-bib(s("bibliography"), size: 9pt, leading: 6pt, entry-spacing: 6pt)
  }
  // English title, names and abstract follow the reference list in the journal.
  if filled(m("title_en")) {
    row(m("title_en"), font: latin-serif, size: 13pt, weight: "bold", alignment: center, gap: 9pt, sticky: true)
    if writers.len() > 0 { row(writers.map(p => writer(p, english: true)).join(", "), font: latin-serif, size: 10.5pt, alignment: center, gap: 4pt) }
    let en = affiliation(english: true)
    if filled(en) { row([(#en)], font: latin-serif, size: 9pt, alignment: center, gap: 8pt) }
  }
  if filled(s("abstract-en")) { row([#strong[Abstract: ]#s("abstract-en")], font: latin-serif, size: 10.5pt) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 10.5pt) }
}
