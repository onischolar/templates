#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let author-text(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let name = if en { a.name_en } else { a.name }
    let ids = units(a).map(u => str(names.position(n => n == u.name) + 1)).dedup()
    let star = a.at("corresponding", default: false) == true or field("correspondence").starts-with(a.name + "：") or field("correspondence").starts-with(a.name + ":")
    let marker = if names.len() > 1 { ids.join(",") } else { "" }
    [#name#if marker != "" or star { super(marker + (if star { "*" } else { "" })) }]
  }).join([，])
  let unit-text(en: false) = names.enumerate().map(((i, name)) => {
    let u = all-units.find(x => x.name == name and has(x.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { name }
    if has(value) {
      if names.len() > 1 { [#(i + 1). ] }
      value
    }
  }).filter(has).join([；])
  let sz = 10.5pt
  let lead = 2.1pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25.4mm, y: 25.4mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: sz, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let centered(t, bold: false, en: false) = if has(t) {
    block(width: 100%, below: lead, {
      set text(font: if en { latin-serif } else { zh-serif }, weight: if bold { "bold" } else { "regular" }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, t)
    })
  }
  let front-row(label, t, en: false) = if has(t) {
    block(width: 100%, below: lead, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#t]
    })
  }
  let email = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let info = (
    if not meta.is_blind and has(field("received")) { [收稿日期：#field("received")] },
    if not meta.is_blind and has(field("accepted")) { [接受日期：#field("accepted")] },
    if not meta.is_blind and has(field("funding")) { [基金项目：#field("funding")] },
    if not meta.is_blind and has(field("first_author_bio")) { [作者简介：#field("first_author_bio")] },
    if not meta.is_blind and has(field("correspondence")) { [\* 通信作者 Corresponding author：#field("correspondence")] },
    if not meta.is_blind and not has(field("correspondence")) and has(email) { [E-mail：#email] },
  ).filter(has)
  if info.len() > 0 {
    place(bottom, float: true, clearance: 5pt, block(width: 100%, {
      set text(font: zh-serif, size: sz)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead)
      line(length: 30%, stroke: 0.5pt)
      info.join(linebreak())
    }))
  }
  if has(field("doi")) { front-row([DOI：], field("doi")) }
  centered(meta.title, bold: true)
  centered(author-text())
  if has(unit-text()) { centered([（#unit-text()）]) }
  front-row([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { front-row([关键词：], meta.keywords_list.join("；")) }
  let ids = (
    if has(field("classification")) { [中图分类号：#field("classification")] },
    if has(field("document_code")) { [文献标志码：#field("document_code")] },
    if has(field("article_number")) { [文章编号：#field("article_number")] },
  ).filter(has)
  if ids.len() > 0 { front-row([], ids.join([　])) }
  if has(field("title_en")) or has(slot("abstract-en")) {
    centered(field("title_en"), bold: true, en: true)
    centered(author-text(en: true), en: true)
    let u = unit-text(en: true)
    if has(u) { centered([( #u )], en: true) }
    front-row([Abstract: ], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { front-row([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-serif, size: sz, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  set figure(numbering: "1", gap: lead)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: sz, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show figure.caption.where(kind: table): it => block(width: 100%, above: 0pt, below: 0pt, sticky: true, inset: (bottom: 4pt), it)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1"): h => context {
      let after = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and not (after.len() > 0 and after.first().level > 1) {
        counter(heading).update(0)
      } else { h }
    }
    slot("body")
  }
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
  if not meta.is_blind and has(slot("acknowledgements")) { front-row([致谢：], slot("acknowledgements")) }
  let entries = slots.at("bib_entries", default: ())
  let manual = slot("bib_manual")
  if entries.len() > 0 or has(manual) {
    block(width: 100%, above: lead, below: lead, sticky: true, strong[参考文献：])
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    if has(manual) { manual }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, hanging-indent: 21pt, leading: lead, entry-spacing: lead)
    }else{
      let group(e) = if e.lang == "zh" { 0 } else if e.lang == "ja" { 1 } else if e.lang in ("en", "de", "fr", "it", "es", "pt", "nl", "sv", "da", "no") { 2 } else if e.lang == "ru" { 3 } else { 4 }
      let ordered = entries.sorted(key: e => (group(e), e.order))
      if ordered.len() > 0 { oni-bib-default(mode: "hanging", entries: ordered, hanging-indent: 21pt, leading: lead, entry-spacing: lead) }
    }
  }
}
