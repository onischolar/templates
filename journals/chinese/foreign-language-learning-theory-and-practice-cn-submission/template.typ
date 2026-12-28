#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let sz = 11pt
  let lead = 5.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set text(font: zh-serif, size: sz, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 22pt, all: true), justify: true)
  let row(value, font: zh-serif, size: sz, bold: false, pos: left, en: false, sticky: false) = if has(value) {
    block(width: 100%, above: lead, below: lead, sticky: sticky, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: pos == left)
      align(pos, value)
    })
  }
  let side-info = (
    if has(field("author_education")) { [学历：#field("author_education")] },
    if has(field("phone")) { [联系电话：#field("phone")] },
    if has(field("correspondence")) { [通信地址：#field("correspondence")] },
    if has(field("author_bio")) { [作者简介：#field("author_bio")] },
    if has(field("funding")) { [基金项目：#field("funding")] },
  ).filter(has)
  if not meta.is_blind and (authors.len() > 0 or side-info.len() > 0 or has(slot("acknowledgements"))) {
    {
      set page(paper: "a4", margin: 25.4mm, numbering: none)
      row([作者信息页], font: zh-strong, size: 14pt, bold: true, pos: center, sticky: true)
      row(meta.title, font: zh-kai, size: 18pt, pos: center, sticky: true)
      if has(field("title_en")) {
        row(field("title_en"), font: latin-serif, size: 14pt, en: true, pos: center, sticky: true)
      }
      for a in authors {
        let orgs = units(a)
        row([#strong[姓名：]#a.name#if has(a.at("name_en", default: "")) { [（#a.name_en）] }], sticky: true)
        if orgs.len() > 0 {
          row([#strong[单位：]#orgs.map(u => u.name).join([；])])
          let translated = orgs.map(u => u.at("name_en", default: "")).filter(has)
          if translated.len() > 0 {
            row([#strong[Affiliation: ]#translated.join([; ])], font: latin-serif, en: true, size: 10pt)
          }
        }
        if has(a.at("email", default: "")) {
          row([#strong[Email: ]#a.email])
        }
      }
      for item in side-info { row(item) }
      if has(slot("acknowledgements")) { row([#strong[致谢：]#slot("acknowledgements")]) }
    }
  }
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  counter(page).update(1)
  row(meta.title, font: zh-kai, size: 20pt, pos: center, sticky: true)
  if has(field("subtitle")) { row(field("subtitle"), font: zh-kai, size: 14pt, pos: center, sticky: true) }
  if has(slot("abstract")) {
    block(width: 100%, inset: (left: 11pt, right: 11pt), below: lead, {
      set text(size: 10.5pt, font: zh-serif)
      set par(first-line-indent: 21pt, leading: 5.25pt, spacing: 5.25pt, justify: true)
      [#strong[提　要：]#slot("abstract")]
    })
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, inset: (left: 11pt, right: 11pt), below: lead, {
      set text(size: 10.5pt)
      set par(first-line-indent: 21pt, leading: 5.25pt, spacing: 5.25pt)
      [#strong[关键词：]#meta.keywords_list.join("；")]
    })
  }
  set heading(numbering: (..args) => {
    let ns = args.pos()
    if ns.len() == 1 { numbering("1.", ns.last()) }
    else if ns.len() == 2 { numbering("1)", ns.last()) }
    else if ns.len() == 3 { numbering("(1)", ns.last()) }
    else { ns.map(str).join(".") }
  }, supplement: [节])
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set text(font: zh-serif, size: sz, weight: "regular")
  show heading.where(level: 1): set text(font: zh-strong, weight: "bold")
  show heading.where(level: 2): set par(first-line-indent: 2em)
  show: oni-figures
  set figure(numbering: "1", gap: lead)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set text(font: zh-serif, size: 10pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  set footnote(numbering: n => if n <= 20 { numbering("①", n) } else { str(n) })
  show footnote.entry: set text(size: 9pt, font: zh-serif)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  slot("body")
  if has(slot("appendix")) {
    {
      let ap-content=slot("appendix")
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
  let entries = slots.at("bib_entries", default: ())
  let manual = slot("bib_manual")
  if entries.len() > 0 or has(manual) {
    row([参 考 文 献], bold: true, pos: center, sticky: true)
    set text(size: 10pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
    if has(manual) { manual }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, hanging-indent: 2em, leading: 5pt, entry-spacing: 5pt)
    }else{
      let ordered = entries.sorted(key: e => (if e.lang == "zh" { 1 } else { 0 }, e.order))
      if ordered.len() > 0 {
        oni-bib-default(mode: "hanging", entries: ordered, hanging-indent: 2em, leading: 5pt, entry-spacing: 5pt)
      }
    }
  }
  if has(field("title_en")) or has(slot("abstract-en")) {
    row(field("title_en"), font: latin-serif, size: 14pt, bold: true, pos: center, en: true, sticky: true)
    if has(slot("abstract-en")) {
      row([#strong[Abstract:] #slot("abstract-en")], font: latin-serif, en: true, size: 10.5pt)
    }
    if meta.keywords_en_list.len() > 0 {
      row([#strong[Keywords:] #meta.keywords_en_list.join("; ")], font: latin-serif, en: true, size: 10.5pt)
    }
  }
}
