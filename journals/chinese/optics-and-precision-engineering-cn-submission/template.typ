#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(key) = meta.at(key, default: "")
  let slot(key) = slots.at(key, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).filter(u => has(u.at("name", default: "")))
  let all = authors.map(affiliations).flatten()
  let names = all.map(u => u.name).dedup()
  let author-row(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let ids = affiliations(a).map(u => names.position(n => n == u.name) + 1).dedup()
      let mark = a.name == get("corresponding_name") and has(get("corresponding_name"))
      let numbers = if names.len() > 1 { ids.map(str).join(",") } else { "" }
      let marks = numbers + if mark { "*" } else { "" }
      [#a.at(key)#if has(marks) { super(marks) }]
    }).join(if en { [, ] } else { [，] })
  }
  let unit-row(en: false) = {
    let out = ()
    for (i, n) in names.enumerate() {
      let u = all.find(a => a.name == n and has(a.at("name_en", default: "")))
      let value = if en { if u != none { u.name_en } } else { n }
      if has(value) { out.push([#if names.len() > 1 { [#(i + 1). ] }#value]) }
    }
    out.join(if en { [; ] } else { [；] })
  }
  let lead = 5.25pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 20mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let centered(x, size: 10.5pt, font: zh-serif, en: false, weight: "regular", style: "normal") = if has(x) {
    block(width: 100%, below: lead, sticky: true, {
      set text(font: font, size: size, lang: if en { "en" } else { "zh" }, weight: weight, style: style)
      set par(first-line-indent: 0pt, leading: 0.5 * size, spacing: 0.5 * size, justify: false)
      align(center, x)
    })
  }
  let field(label, x, en: false, size: 10.5pt) = if has(x) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: 0.5 * size, spacing: 0.5 * size, justify: true)
      [#strong(label)#x]
    })
  }
  centered([#meta.title#if not meta.is_blind and has(get("funding")) {
    footnote(numbering: n => [])[基金项目：#get("funding")]
    counter(footnote).update(0)
  }], size: 18pt, font: zh-strong, weight: "bold")
  centered(author-row(), size: 12pt, font: zh-kai)
  let cn = unit-row()
  if has(cn) { centered([（#cn）], font: zh-kai) }
  field([摘要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关 键 词：], meta.keywords_list.join("；")) }
  let codes = (
    if has(get("classification")) { [中图分类号：#get("classification")] },
    if has(get("document_code")) { [文献标识码：#get("document_code")] },
  ).filter(has)
  if codes.len() > 0 { field([], codes.join([　])) }
  if has(get("title_en")) or has(slot("abstract-en")) {
    v(lead)
    centered(get("title_en"), size: 14pt, font: latin-serif, en: true, weight: "bold")
    centered(author-row(en: true), size: 11pt, font: latin-serif, en: true)
    let en = unit-row(en: true)
    if has(en) { centered([(#en)], font: latin-serif, en: true, style: "italic") }
    if not meta.is_blind {
      let corr = authors.find(a => a.name == get("corresponding_name"))
      let mail = if has(get("correspondence_en")) { get("correspondence_en") }
      else if corr != none { corr.at("email", default: "") }
      else { "" }
      if has(mail) { centered([#text("*") Corresponding author, E-mail: #mail], font: latin-serif, en: true, style: "italic") }
    }
    field([Abstract: ], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  show: oni-caption-en-above
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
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
  if not meta.is_blind {
    field([作者贡献：], get("author_contributions"))
    field([致谢：], slot("acknowledgements"))
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, text(font: zh-strong, size: 10.5pt)[参考文献：])
    render-bib(slot("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt, hanging-indent: 18pt)
  }
  if not meta.is_blind {
    field([作者简介：], get("first_author_bio"), size: 9pt)
    field([通信作者简介：], get("corresponding_bio"), size: 9pt)
  }
}
