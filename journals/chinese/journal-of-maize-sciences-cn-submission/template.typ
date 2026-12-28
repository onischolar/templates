#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let continued-mark = context {
    let tables = query(selector(figure.where(kind: table)).before(here()))
    if tables.len() > 0 {
      let t = tables.last()
      let n = numbering(t.numbering, ..t.counter.at(t.location()))
      block(width: 100%, align(left, text(font: zh-serif, size: 9pt)[续表 #n　Continued #n]))
    }
  }
  show: oni-academic-defaults.with(continued: (none, continued-mark, continued-mark))
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let author-units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let unit-records = authors.map(author-units).flatten()
  let units = unit-records.map(u => u.name).dedup()
  let people(en: false) = authors.filter(a => has(a.at(if en { "name_en" } else { "name" }, default: ""))).map(a => {
    let ids = author-units(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
    let name = if en { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let addresses(en: false) = units.enumerate().map(((i, n)) => {
    let u = unit-records.find(a => a.name == n and has(a.at("name_en", default: "")))
    let v = if en { if u != none { u.name_en } } else { n }
    if has(v) { [#if units.len() > 1 { [#(i + 1). ] }#v] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 5.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 20mm, top: 22mm, bottom: 23mm), columns: 2, numbering: "1", number-align: bottom + center)
  set columns(gutter: 18pt)
  set text(font: zh-serif, size: 10.5pt, fill: black, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  let center-line(t, size: 10.5pt, family: zh-serif, lang: "zh", weight: "regular", gap: 5pt) = if has(t) {
    block(width: 100%, below: gap, {
      set text(font: family, lang: lang, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      align(center, t)
    })
  }
  let row(label, t, size: 10.5pt, family: zh-serif, lang: "zh") = if has(t) {
    block(width: 100%, below: 3pt, {
      set text(font: family, lang: lang, size: size)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#t]
    })
  }
  let front = {
    center-line(meta.title, size: 18pt, family: zh-strong, weight: "bold", gap: 10pt)
    center-line(people(), size: 12pt, gap: 6pt)
    let a = addresses()
    if has(a) { center-line([（#a）], size: 10pt, gap: 9pt) }
    row([摘　要：], section("abstract"))
    if meta.keywords_list.len() > 0 { row([关键词：], meta.keywords_list.join("；")) }
    let codes = (
      if has(get("classification")) { [中图分类号：#get("classification")] },
      if has(get("document_code")) { [文献标识码：#get("document_code")] },
    ).filter(has)
    if codes.len() > 0 { row([], codes.join([　])) }
    if has(get("title_en")) or has(section("abstract-en")) {
      center-line(get("title_en"), size: 14pt, family: latin-sans, lang: "en", weight: "bold", gap: 7pt)
      center-line(people(en: true), family: latin-serif, lang: "en")
      let en-units = addresses(en: true)
      if has(en-units) { center-line([(#en-units)], size: 10pt, family: latin-serif, lang: "en", gap: 8pt) }
      row([Abstract: ], section("abstract-en"), family: latin-serif, lang: "en")
      if meta.keywords_en_list.len() > 0 { row([Key words: ], meta.keywords_en_list.join("; "), family: latin-serif, lang: "en") }
    }
  }
  let emails = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name（#a.email）]).join([；])
  let notes = (
    if named and has(get("received")) { [收稿日期：#get("received")] },
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("first_author_bio")) { [作者简介：#get("first_author_bio")] },
    if named and has(get("correspondence")) { [通信作者：#get("correspondence")] },
    if named and not has(get("correspondence")) and has(emails) { [电子邮箱：#emails] },
  ).filter(has)
  let notes-block = if notes.len() > 0 {
    block(width: 100%, {
      line(length: 30%, stroke: 0.5pt)
      for n in notes { row([], n, size: 9pt) }
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notes-block, share: 0.86) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 6pt, notes-block) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 7pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 6pt, notes-block) }
    }
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 4): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    if p.above { p.captions }
    p.body
    if p.note != none {
      block(width: 100%, above: 2pt, {
        set text(font: zh-serif, size: 8pt)
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
        align(left, p.note)
      })
    }
    if not p.above { p.captions }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 3pt, y: 2pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1"): h => context {
      let later = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and not (later.len() > 0 and later.first().level > 1) {
        counter(heading).update(0)
        block(sticky: true, h.body)
      } else { h }
    }
    section("body")
  }
  if has(section("appendix")) {
    {
      let ap-content=section("appendix")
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
  if named and has(section("acknowledgements")) { row([致谢：], section("acknowledgements")) }
  if has(section("bibliography")) or has(section("bib_manual")) {
    block(width: 100%, above: 9pt, below: lead, sticky: true, align(left, text(font: zh-strong, size: 10pt)[参考文献：]))
    render-bib(section("bibliography"), size: 9pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 18pt)
  }
}
