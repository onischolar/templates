#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let notes = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: it => if it.dest in notes { it.body } else { it }
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: 30mm)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  let lead = 4.5pt
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  let centerline(c, size: 12pt, bold: false, en: false, below: 10pt) = if has(c) {
    block(width: 100%, sticky: true, below: below, {
      set text(font: if en { latin-serif } else if bold { zh-strong } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let field(label, c, en: false, size: 10.5pt) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: size)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
      [#strong(label)#c]
    })
  }
  if named {
    let info = (
      if authors.len() > 0 {
        authors.map(a => {
          let units = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
          let mail = a.at("email", default: "")
          [#a.name#if has(a.at("name_en", default: "")) { [（#a.name_en）] }#if units.len() > 0 { [　#units.join("；")] }#if has(mail) { [　#mail] }]
        }).join(linebreak())
      },
      get("author_info"),
      get("contact"),
      get("phone"),
      get("correspondence_en"),
      get("funding"),
      s("acknowledgements"),
    ).filter(has)
    if info.len() > 0 {
      centerline([作者信息（编辑部专用）], size: 18pt, bold: true)
      field([文章题目：], meta.title, size: 12pt)
      if has(get("title_en")) { field([Title: ], get("title_en"), en: true) }
      if authors.len() > 0 { field([作者及单位：], info.first(), size: 12pt) }
      field([作者简介：], get("author_info"), size: 12pt)
      field([通讯地址：], get("contact"), size: 12pt)
      field([联系电话：], get("phone"), size: 12pt)
      field([联系邮箱：], get("correspondence_en"), size: 12pt)
      field([基金项目：], get("funding"), size: 12pt)
      field([致谢：], s("acknowledgements"), size: 12pt)
      pagebreak()
    }
  }
  set page(numbering: "1", number-align: bottom + center)
  counter(page).update(1)
  set footnote(numbering: n => [〔#n〕])
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  centerline(meta.title, size: 22pt, bold: true)
  if has(get("subtitle")) { centerline([——#get("subtitle")], size: 14pt) }
  field([摘要　], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词　], meta.keywords_list.join("　")) }

  let hnum(..args) = {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 { numbering("一、", n) }
    else if ns.len() == 2 { numbering("（一）", n) }
    else if ns.len() == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(layout: p => {
    if p.above { p.words; p.captions; v(3pt); p.body }
    else { p.body; p.captions }
    if p.note != none { block(above: 0.35em, align(left, text(size: 0.85em, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 8pt)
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
  if meta.at("show_toc", default: true) {
    context {
      if query(heading.where(level: 1)).len() > 0 {
        centerline([目次], size: 13pt, bold: true, below: 6pt)
        show outline.entry: set text(size: 11pt)
        outline(title: none, depth: 2)
      }
    }
  }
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
  if has(s("bib_manual")) { footnote(s("bib_manual")) }
  if has(get("title_en")) { centerline(get("title_en"), size: 14pt, en: true, bold: true, below: 6pt) }
  field([Abstract　], s("abstract-en"), en: true)
  if meta.keywords_en_list.len() > 0 { field([Keywords　], meta.keywords_en_list.join("; "), en: true) }
}
