#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let good(v) = v not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).filter(good).dedup()
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a => {
    let ids = a.affiliation_list.map(u => u.name).filter(n => n in units).dedup().map(n => str(units.position(x => x == n) + 1))
    let name = if en and good(a.at("name_en", default: "")) { a.name_en } else { a.name }
    [#name#if units.len() > 1 and ids.len() > 0 { super(ids.join(",")) }#if a.at("corresponding", default: false) { super(text("*")) }]
  }).join(if en { ", " } else { [　] })
  let addresses(en: false) = units.enumerate().map(((i,u)) => {
    let x = affiliations.find(r => r.name == u and good(r.at("name_en", default: "")))
    [#if units.len() > 1 [#(i + 1). ]#if en and x != none { x.name_en } else { u }]
  }).join(linebreak())
  set document(title: meta.title, author: authors.map(a => a.name))
  let frame = (paper: "a4", margin: (x: 23mm, top: 29mm, bottom: 25mm), numbering: none,
    header: context {
      set text(font: zh-serif, size: 9pt)
      if counter(page).get().first() == 1 {
        grid(columns: (1fr, auto, 1fr), align: (left, center, right), [], [绝缘材料#linebreak()#text(font: latin-serif)[Insulating Materials]], counter(page).display("1"))
      } else if calc.odd(counter(page).get().first()) {
        grid(columns: (1fr, auto), align: (left, right),
          if authors.len() > 0 { [#authors.first().name 等：#meta.title] } else { meta.title },
          counter(page).display("1"))
      } else {
        grid(columns: (auto, 1fr), align: (left, center), counter(page).display("1"), [绝缘材料])
      }
      line(length: 100%, stroke: .55pt)
    })
  set page(..frame, columns: 2)
  set columns(gutter: 6mm)
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let row(c, size: 10.5pt, font: zh-serif, pos: left, weight: "regular", above: 0pt, below: 5.25pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: pos == left)
    align(pos, c)
  })
  let front = {
    
    let ids = ()
    if good(m("doi")) { ids.push([DOI：#m("doi")]) }
    if good(m("classification")) { ids.push([中图分类号：#m("classification")]) }
    if ids.len() > 0 { row(ids.join(h(2em)), size: 9pt, below: 9pt) }
    row(meta.title, size: 18pt, font: zh-strong, pos: center, below: 9pt, sticky: true)
    if authors.len() > 0 { row(byline(), size: 13pt, font: zh-kai, pos: center, below: 6pt, sticky: true) }
    if units.len() > 0 { row([（#addresses()）], font: zh-serif, pos: center, below: 8pt) }
    if good(s("abstract")) { row([#text(font: zh-strong)[摘 要：]#s("abstract")], size: 9pt) }
    if meta.keywords_list.len() > 0 { row([#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")], size: 9pt) }
    if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len() > 0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
      if good(m("title_en")) { row(m("title_en"), size: 14pt, font: latin-serif, weight: "bold", pos: center, above: 5pt, below: 9pt, sticky: true) }
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) { row(byline(en: true), size: 12pt, font: latin-serif, pos: center, below: 6pt, sticky: true) }
      if units.len() > 0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) { row([(#addresses(en: true))], size: 10pt, font: latin-serif, weight: "regular", pos: center, below: 8pt) }
      if good(s("abstract-en")) { row([*Abstract:* #s("abstract-en")], size: 9pt, font: latin-serif) }
      if meta.keywords_en_list.len() > 0 { row([*Key words:* #meta.keywords_en_list.join("; ")], size: 9pt, font: latin-serif) }
    }
  }
  let first-notes = {
    if signed and good(m("funding")) {
      row(line(length: 25%, stroke: .45pt), below: 4pt)
      if good(m("funding")) { row([#text(font: zh-strong)[基金项目：]#m("funding")], size: 9pt, below: 3pt) }
    }
  }
  let body = s("body")
  context {
    let front-height = measure(front, width: 160mm).height
    let note-height = measure(first-notes, width: 160mm).height
    if not good(body) {
      set page(..frame, columns: 1)
      front
      first-notes
    } else if front-height + note-height > 600pt {
      set page(..frame, columns: 1)
      if note-height > 0pt and note-height < 170pt {
        place(bottom, float: true, clearance: 7pt, first-notes)
        front
      } else {
        front
        first-notes
      }
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, front)
      if note-height > 0pt { place(bottom, scope: "parent", float: true, clearance: 7pt, first-notes) }
    }
  }
  let first = if body == none { none } else { body.at("children", default: (body,)).find(v => v.func() == heading and v.depth == 1) }
  let intro = first != none and first.body in ([引言], [前言], [绪论], [Introduction])
  set heading(numbering: (..ns) => {
    let n = ns.pos()
    numbering("1.1.1", ..(if intro { (n.first() - 1,) + n.slice(1) } else { n }))
  }, supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt)
  show heading.where(level: 2): set text(font: zh-strong)
  show heading.where(level: 3): set text(font: zh-serif)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 6pt, below: 5.25pt, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: table): set figure(supplement: [表], gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show figure.caption: set align(center)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if good(s("appendix")) { {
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
  if signed and good(s("acknowledgements")) { row([致谢：#s("acknowledgements")]) }
  if good(s("bibliography")) {
    row([参考文献　#text(font: latin-serif, weight: "bold")[References]], font: zh-strong, pos: center, above: 6pt, sticky: true)
    render-bib(s("bibliography"), size: 8pt, leading: 5pt, entry-spacing: 5pt)
  }
  if signed {
    let dates = ()
    for (k, label) in (("received_date", "收稿日期"), ("revised_date", "修回日期")) {
      if good(m(k)) { dates.push([#label：#m(k)]) }
    }
    if dates.len() > 0 { row(dates.join("；"), size: 9pt) }
    if good(m("author_bio")) { row([#text(font: zh-strong)[作者简介：]#text(font: zh-kai, m("author_bio"))], above: 6pt) }
    if good(m("corresponding_bio")) { row([#text(font: zh-strong)[通信作者简介：]#text(font: zh-kai, m("corresponding_bio"))]) }
    for (k, label) in (("postal_contact", "通信地址"), ("postal_code", "邮编"), ("contact_phone", "联系电话"), ("mobile_phone", "手机")) {
      if good(m(k)) { row([#label：#m(k)]) }
    }
    let contacts = authors.filter(a => good(a.at("email", default: "")))
    if contacts.len() > 0 { row([电子邮箱：#contacts.map(a => [#a.name，#a.email]).join("；")]) }
  }
}
