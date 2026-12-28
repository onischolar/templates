#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v not in (none, "", [], [ ])
  let val(k) = meta.at(k, default: "")
  let body(k) = slots.at(k, default: none)
  let academic = meta.at("article_kind", default: "research") != "application"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let aunits(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(aunits).flatten()
  let unit-names = all-units.map(u => u.name).dedup()
  let byline(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let n = if en { a.name_en } else { a.name }
    let nums = aunits(a).map(u => str(unit-names.position(x => x == u.name) + 1)).dedup()
    let star = a.at("corresponding", default: false) == true or val("correspondence").starts-with(a.name + "：") or val("correspondence").starts-with(a.name + ":")
    let mark = if academic or unit-names.len() > 1 { nums.join(",") } else { "" }
    [#n#if mark != "" or star { super(mark + (if star { "*" } else { "" })) }]
  }).join(if en { [, ] } else { [，] })
  let unitline(en: false) = unit-names.enumerate().map(((i, n)) => {
    let u = all-units.find(a => a.name == n and has(a.at("name_en", default: "")))
    let v = if en { if u != none { u.name_en } } else { n }
    if has(v) {
      if academic or unit-names.len() > 1 { super(str(i + 1)) }
      v
    }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let centered(t, size: 10.5pt, font: zh-serif, en: false, bold: false, gap: 5.25pt) = if has(t) {
    block(width: 100%, below: gap, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, justify: false, leading: size * 0.5, spacing: size * 0.5)
      align(center, t)
    })
  }
  let row(label, value, en: false) = if has(value) {
    block(width: 100%, below: lead, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#value]
    })
  }
  let mails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let notes = (
    if named and has(val("received")) { [收稿日期：#val("received")] },
    if named and has(val("funding")) { [基金项目：#val("funding")] },
    if named and has(val("author_info")) { [第一作者：#val("author_info")] },
    if named and has(val("correspondence")) { [通信作者：#val("correspondence")] },
    if named and not has(val("correspondence")) and has(mails) { [E-mail：#mails] },
  ).filter(has)
  if notes.len() > 0 {
    place(bottom, float: true, clearance: 6pt, block(width: 100%, {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      line(length: 30%, stroke: 0.5pt)
      notes.join(linebreak())
    }))
  }
  centered(meta.title, size: 18pt, font: zh-strong, bold: true, gap: 10pt)
  centered(byline(), size: 14pt, font: zh-kai)
  if has(unitline()) { centered([（#unitline()）], gap: 8pt) }
  row([摘要：], body("abstract"))
  if meta.keywords_list.len() > 0 { row([关键词：], meta.keywords_list.join("；")) }
  if academic and (has(val("title_en")) or has(body("abstract-en"))) {
    centered(val("title_en"), size: 14pt, font: latin-serif, en: true, bold: true, gap: 8pt)
    centered(byline(en: true), font: latin-serif, en: true)
    let u = unitline(en: true)
    if has(u) { centered([(#u)], font: latin-serif, en: true, gap: 8pt) }
    row([Abstract: ], body("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { row([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: lead)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  body("body")
  if has(body("appendix")) {
    {
      let ap-content=body("appendix")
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
  if named and has(body("acknowledgements")) { row([致谢：], body("acknowledgements")) }
  let entries = slots.at("bib_entries", default: ())
  let manual = body("bib_manual")
  if has(manual) or entries.len() > 0 {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, size: 12pt)[参考文献])
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    if has(manual) { manual }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, hanging-indent: 21pt, leading: lead, entry-spacing: lead)
    }else{
      let ordered = entries.filter(e => e.lang == "zh").sorted(key: e => e.order) + entries.filter(e => e.lang != "zh").sorted(key: e => e.order)
      if ordered.len() > 0 { oni-bib-default(mode: "hanging", entries: ordered, hanging-indent: 21pt, leading: lead, entry-spacing: lead) }
    }
  }
}
