#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let continued-mark = context {
    let figs = query(selector(figure.where(kind: table)).before(here()))
    if figs.len() > 0 {
      let t = figs.last()
      let n = numbering(t.numbering, ..t.counter.at(t.location()))
      block(width: 100%, align(center, text(font: zh-serif, size: 9pt)[表 #n（续）#linebreak()#text(font: latin-serif)[Tab. #n (Continued)]]))
    }
  }
  show: oni-academic-defaults.with(continued: (none, continued-mark, continued-mark))
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units-of(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let records = authors.map(units-of).flatten()
  let units = records.map(u => u.name).dedup()
  let people(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let nums = units-of(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let mark = if units.len() > 1 { nums.join(",") } else { "" }
      if has(get("corresponding_name")) and a.name == get("corresponding_name") { mark += "*" }
      [#a.at(k)#if has(mark) { super(mark) }]
    }).join(if en { [, ] } else { [　] })
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let rec = records.find(u => u.name == n and has(u.at("name_en", default: "")))
    let value = if en { if rec != none { rec.name_en } } else { n }
    if has(value) { [#if units.len() > 1 { [#(i + 1). ] }#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 5.1pt
  let body-lead = 14.5pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 89.85pt, y: 72pt), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: n => [#n)])
  set footnote.entry(separator: line(length: 30%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
  show footnote.entry: set par.line(numbering: none)
  let centered(c, size: 10.5pt, bold: false) = if has(c) {
    block(width: 100%, below: lead, sticky: true, {
      set text(font: zh-serif, size: size, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let field(label, c, en: false) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#strong(label)#c]
    })
  }
  let corr = authors.find(a => has(get("corresponding_name")) and a.name == get("corresponding_name"))
  let mail = if has(get("correspondence_en")) { get("correspondence_en") }
    else if corr != none { corr.at("email", default: "") }
    else { "" }
  let dates = (
    if has(get("received_date")) { [收稿日期 (submission date)：#get("received_date")] },
    if has(get("accepted_date")) { [接受日期 (acceptance date)：#get("accepted_date")] },
    if has(get("revised_date")) { [修订日期 (revision date)：#get("revised_date")] },
  ).filter(has)
  let notes = (
    if named and has(get("funding")) { [#get("funding")] },
    if named and has(get("first_author_bio")) { [第一作者：#get("first_author_bio")] },
    if named and (has(get("corresponding_bio")) or has(mail)) {
      [通信作者：#if has(get("corresponding_bio")) { get("corresponding_bio") } else { get("corresponding_name") }#if has(mail) { [　E-mail: #mail] }]
    },
    if named and dates.len() > 0 { dates.join([；]) },
  ).filter(has)
  centered([#meta.title#if notes.len() > 0 { footnote(notes.join(linebreak())) }], size: 16pt, bold: true)
  centered(people())
  let cn = addresses()
  if has(cn) { centered([（#cn）], size: 9pt) }
  field([摘要　], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词　], meta.keywords_list.join("；")) }
  field([分类号　], get("classification"))
  if has(get("title_en")) or has(slot("abstract-en")) {
    let en = addresses(en: true)
    let p = people(en: true)
    field([], [#strong(get("title_en"))#if has(p) { [#text("// ")#p] }#if has(en) { [ (#en)] }], en: true)
    field([], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1.1.1", supplement: [节])
  show heading: set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show heading: set block(above: 3.9pt, below: 3.9pt, sticky: true)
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
  show figure.caption: set par.line(numbering: none)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show table.cell: set par.line(numbering: none)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    set par(leading: body-lead, spacing: body-lead)
    show heading.where(level: 1, numbering: "1.1.1.1"): h => context {
      let earlier = query(selector(heading).before(h.location(), inclusive: false))
      let following = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and earlier.len() == 0 and (following.len() == 0 or following.first().level == 1) {
        counter(heading).update(0)
      } else { h }
    }
    if get("line_numbers") == true {
      set par.line(numbering: n => text(font: latin-serif, size: 7.5pt, str(n)), number-align: left)
      slot("body")
    } else { slot("body") }
    if has(slot("appendix")) {
    let appendix-content = slot("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  }
  if named { field([致谢　], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: lead, below: lead, sticky: true, align(center, text(font: zh-serif, weight: "bold", size: 14pt)[参考文献]))
    render-bib(slot("bibliography"), size: 9pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 18pt)
  }
}
