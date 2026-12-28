#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%89.csl")
  let emit-auto = other-style and slots.bib_entries.len() > 0
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let lead = 6pt
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: it => if not other-style and it.dest in targets { it.body } else { it }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 28mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "[1]")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let line-title(c, size: 12pt, weight: "regular", en: false, below: lead) = if has(c) {
    block(width: 100%, below: below, sticky: true, {
      set text(font: if en { latin-serif } else { zh-serif }, size: size, weight: weight, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let field(label, c, en: false) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: 10.5pt, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
      [#strong(label)#c]
    })
  }
  let name-note = if named {
    authors.map(a => {
      let units = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
      let mail = a.at("email", default: "")
      let fields = (a.name, if units.len() > 0 { units.join("；") }, mail).filter(has)
      fields.join([，])
    }).filter(has).join(linebreak())
  }
  let info = (
    if named and has(name-note) { name-note },
    if named and has(get("author_info")) { [作者简介：#get("author_info")] },
    if named and has(get("author_contributions")) { [作者分工：#get("author_contributions")] },
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("contact")) { [联系方式：#get("contact")] },
  ).filter(has)
  line-title(meta.title, size: 20pt, weight: "bold", below: 10pt)
  if has(get("subtitle")) { line-title([——#get("subtitle")], size: 14pt, below: 10pt) }
  if authors.len() > 0 {
    line-title([#authors.map(a => a.name).join([　])#if info.len() > 0 { footnote(numbering: n => text("*"), info.join(linebreak())) }], size: 14pt)
    if info.len() > 0 { counter(footnote).update(0) }
  } else if info.len() > 0 {
    field([作者信息：], info.join(linebreak()))
  }
  field([内容提要：], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("　")) }
  let hnum(..args) = {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 { numbering("一、", n) }
    else if ns.len() == 2 { numbering("（一）", n) }
    else if ns.len() == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures
  set figure(numbering: "1", gap: 6pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  s("body")
  if has(s("appendix")) {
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
  if emit-auto { parbreak(); slots.at("bibliography", default: none) } else if has(s("bib_manual")) { footnote(s("bib_manual")) }
  if named { field([致谢：], s("acknowledgements")) }
  if has(get("title_en")) or has(s("abstract-en")) {
    line-title(get("title_en"), size: 14pt, en: true, weight: "bold")
    if named {
      let en = authors.map(a => a.at("name_en", default: "")).filter(has)
      if en.len() > 0 { line-title(en.join(", "), en: true) }
    }
    field([Abstract: ], s("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
}
