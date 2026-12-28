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
  let author-row(en: false) = authors.map(a => {
    let n = a.at(if en { "name_en" } else { "name" }, default: "")
    if has(n) {
      let indexes = units(a).map(u => str(names.position(x => x == u.name) + 1) + ")").dedup()
      let mark = if names.len() > 1 { indexes.join(",") } else { "" }
      [#n#if mark != "" { super(mark) }]
    }
  }).filter(has).join(if en { [, ] } else { [　] })
  let unit-row(en: false) = names.enumerate().map(((i, n)) => {
    let u = all-units.find(x => x.name == n and has(x.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) {
      [#if names.len() > 1 { [#(i + 1)) ] }#value]
    }
  }).filter(has).join(linebreak())
  let sz = 11pt
  let lead = 5.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  let note-label(n) = label("georev-note-" + str(n))
  let note-mark(n) = if n <= 10 {
    ("❶", "❷", "❸", "❹", "❺", "❻", "❼", "❽", "❾", "❿").at(n - 1)
  } else { "YQM" + str(n) }
  set footnote(numbering: note-mark)
  set footnote.entry(separator: [], gap: 0pt, clearance: 0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    super(link(note-label(n), note-mark(n)))
  }
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: sz, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 22pt, all: true), justify: true)
  let row(value, size: sz, bold: false, en: false, pos: left, sticky: false) = if has(value) {
    block(width: 100%, above: lead, below: lead, sticky: sticky, {
      set text(font: if en { latin-serif } else { if bold { zh-strong } else { zh-serif } }, size: size,
        lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: pos == left)
      align(pos, value)
    })
  }
  let email = authors.filter(a => has(a.at("email", default: ""))).map(a => [#a.name：#a.email]).join([；])
  let editorial = (
    if has(field("funding")) { [注：#field("funding")] },
    if has(field("received")) { [收稿日期：#field("received")] },
    if has(field("revision")) { [改回日期：#field("revision")] },
    if has(field("online")) { [网络首发：#field("online")] },
    if has(field("editor")) { [责任编辑：#field("editor")] },
    if has(field("doi")) { [Doi：#field("doi")] },
    if has(field("first_author_bio")) { [作者简介：#field("first_author_bio")] },
    if has(field("correspondence")) { [通讯作者：#field("correspondence")] },
    if has(email) and not has(field("first_author_bio")) and not has(field("correspondence")) { [Email：#email] },
  ).filter(has)
  if not meta.is_blind and editorial.len() > 0 {
    let info = row(editorial.join(linebreak()), size: 9pt)
    context {
      if measure(info, width: 159mm).height < 160pt {
        place(bottom, float: true, clearance: lead, block(width: 100%, {
          line(length: 35%, stroke: 0.5pt)
          info
        }))
      } else { info }
    }
  }
  row(meta.title, size: 18pt, bold: true, pos: center, sticky: true)
  if has(field("subtitle")) { row(field("subtitle"), size: 14pt, pos: center, sticky: true) }
  row(author-row(), size: 12pt, pos: center)
  row(unit-row(), size: 10.5pt, pos: center)
  if has(slot("abstract")) { row([#strong[内容提要：]#slot("abstract")]) }
  if meta.keywords_list.len() > 0 {
    row([#strong[关键词：]#meta.keywords_list.join("；")])
  }
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: sz, weight: "bold")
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
  show figure.caption: set text(font: zh-serif, size: 10pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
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
  if not meta.is_blind and has(slot("acknowledgements")) {
    row([#strong[致谢：]#slot("acknowledgements")])
  }
  context {
    let notes = query(footnote)
    if notes.len() > 0 {
      row([注释], bold: true, sticky: true)
      for f in notes {
        let n = counter(footnote).at(f.location()).first()
        set par(first-line-indent: 0pt, hanging-indent: 2em, leading: lead, spacing: lead)
        [#note-mark(n)#note-label(n) #f.body]
        parbreak()
      }
    }
  }
  let entries = slots.at("bib_entries", default: ())
  let manual = slot("bib_manual")
  if entries.len() > 0 or has(manual) {
    row([参考文献/References], bold: true, sticky: true)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    if has(manual) {
      if entries.len() == 0 {
        row([（The literature whose publishing year followed by a “&” is in Chinese with English abstract; the literature whose publishing year followed by a “\#” is in Chinese without English abstract.）], en: true, size: 9pt)
      }
      manual
    }
    let group(e) = if e.lang == "zh" { 0 } else if e.lang == "ja" { 1 } else if e.lang == "en" { 2 } else if e.lang == "ru" { 3 } else { 4 }
    let sorted = if entries.any(e=>e.label!=none){entries}else{entries.sorted(key: e => (group(e), e.order))}
    if sorted.len() > 0 {
      oni-bib-default(mode: "hanging", entries: sorted, hanging-indent: 2em, leading: lead, entry-spacing: lead)
    }
  }
  if has(field("title_en")) or has(slot("abstract-en")) {
    v(lead)
    row(field("title_en"), size: 14pt, bold: true, en: true, pos: center, sticky: true)
    row(author-row(en: true), en: true, pos: center, sticky: true)
    row(unit-row(en: true), size: 10.5pt, en: true, pos: center, sticky: true)
    if has(slot("abstract-en")) {
      if field("abstract_format") == "unstructured" {
        row([#strong[Abstract:] #slot("abstract-en")], en: true)
      } else {
        row(slot("abstract-en"), en: true)
      }
    }
    if meta.keywords_en_list.len() > 0 {
      row([#strong[Keywords:] #meta.keywords_en_list.join("; ")], en: true)
    }
    if not meta.is_blind {
      let acknowledgements = (field("funding_en"), field("acknowledgements_en")).filter(has)
      if acknowledgements.len() > 0 { row([#strong[Acknowledgements:] #acknowledgements.join(". ")], en: true) }
      if has(field("first_author_bio_en")) { row([#strong[First author:] #field("first_author_bio_en")], en: true) }
      if has(field("correspondence_en")) { row([#strong[Corresponding author:] #field("correspondence_en")], en: true) }
      let dates = (
        if has(field("received")) { [Manuscript received on: #field("received")] },
        if has(field("revision")) { [Accepted on: #field("revision")] },
        if has(field("online")) { [Published online on: #field("online")] },
        if has(field("editor")) { [Edited by: #field("editor")] },
      ).filter(has)
      if dates.len() > 0 { row(dates.join([; ]), en: true) }
      if has(field("doi")) { row([Doi: #field("doi")], en: true) }
    }
  }
}
