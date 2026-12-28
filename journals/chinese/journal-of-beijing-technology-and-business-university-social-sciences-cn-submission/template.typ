#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let k = if en { "name_en" } else { "name" }
    let indexes = units(a).map(u => names.position(x => x == u.name) + 1).dedup()
    [#a.at(k)#if names.len() > 1 and indexes.len() > 0 { super(indexes.map(str).join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let addr-line(en: false) = {
    let out = ()
    for (i, name) in names.enumerate() {
      let e = if en { all-units.find(u => u.name == name and has(u.at("name_en", default: ""))) } else { none }
      let value = if en { if e == none { "" } else { e.name_en } } else { name }
      if has(value) { out.push(if names.len() > 1 { [#(i + 1). #value] } else { [#value] }) }
    }
    out.join(if en { [; ] } else { [；] })
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 28mm, y: 25mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let center-row(body, font: zh-serif, size: 12pt, lang: "zh", weight: "regular", gap: 6pt) = if has(body) {
    block(width: 100%, sticky: true, below: gap, {
      set text(font: font, size: size, lang: lang, weight: weight)
      set par(first-line-indent: 0pt, leading: 0.3 * size, spacing: 0.3 * size, justify: false)
      align(center, body)
    })
  }
  let labeled(label, body, font: zh-kai, size: 10.5pt, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(font: font, size: size, lang: lang)
      set par(first-line-indent: (amount: 2em, all: true), leading: 0.5 * size, spacing: 0.5 * size)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#body]
    })
  }
  center-row(meta.title, font: zh-strong, size: 18pt, weight: "bold", gap: 8pt)
  if has(get("subtitle")) { center-row([——#get("subtitle")], font: zh-strong, size: 14pt, gap: 6pt) }
  if authors.len() > 0 {
    center-row(author-line(), size: 13pt)
    let addr = addr-line()
    if has(addr) { center-row([(#addr)], size: 10.5pt, gap: 10pt) }
  }
  labeled([摘　要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { labeled([关键词：], meta.keywords_list.join("；")) }
  if has(get("classification")) { labeled([中图分类号：], get("classification"), font: zh-serif) }
  if named {
    labeled([基金项目：], get("funding"), font: zh-serif, size: 10pt)
    labeled([作者简介：], get("author_bio"), font: zh-serif, size: 10pt)
    labeled([通信作者：], get("correspondence"), font: zh-serif, size: 10pt)
  }
  v(8pt)
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    center-row([#meta.at("title_en", default: "")#if has(get("subtitle_en")) { [: #get("subtitle_en")] }], font: latin-serif, size: 14pt, lang: "en", weight: "bold")
    let en-authors = author-line(en: true)
    if has(en-authors) {
      center-row(en-authors, font: latin-serif, lang: "en", size: 12pt)
      let en-addr = addr-line(en: true)
      if has(en-addr) { center-row([(#en-addr)], font: latin-serif, lang: "en", size: 10.5pt) }
    }
    labeled([Abstract: ], slot("abstract-en"), font: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 { labeled([Key words: ], meta.keywords_en_list.join("; "), font: latin-serif, lang: "en") }
    v(8pt)
  }
  set heading(numbering: (..ns) => {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): h => block(width: 100%, sticky: true, pad(left: 24pt, h))
  show heading.where(level: 3): set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 3): h => block(width: 100%, sticky: true, pad(left: 24pt, h))
  show heading.where(level: 4): set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 4): h => block(width: 100%, sticky: true, pad(left: 24pt, h))
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 10.5pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: left + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  set footnote(numbering: "1")
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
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
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 8pt, below: 4pt, sticky: true, text(font: zh-strong, size: 11pt, weight: "bold")[参考文献：])
    render-bib(slot("bibliography"), size: 10pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 20pt)
  }
}
