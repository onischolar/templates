#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let p(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let filled(x) = x not in (none, "", [], [ ])
  let signed = not meta.is_blind
  let authors = if signed { meta.authors } else { () }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  let mark(n) = if n <= 50 { numbering("①", n) } else {
    box(baseline: 20%, circle(radius: .54em, stroke: .4pt, inset: 0pt, text(size: .72em, top-edge: "cap-height", bottom-edge: "baseline", str(n))))
  }
  let endnote-target(n) = label("yzj-review-note-" + str(n))
  let targets = slots.bib_entries.filter(e => e.target != none).map(e => label(e.target))
  show link: l => if l.dest in targets { l.body } else { l }
  set footnote(numbering: mark)
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    super(link(endnote-target(n), mark(n)))
  }
  let front(c, size: 12pt, font: zh-serif, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = block(width: 100%, above: above, below: below, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: where == left)
    align(where, c)
  })
  front([#meta.title#if signed and filled(p("funding")) {super("*")}], size: 20pt, weight: "bold", where: center, below: 8pt, sticky: true)
  if filled(p("subtitle")) { front([——#p("subtitle")], size: 16pt, where: center, below: 8pt, sticky: true) }
  if authors.len() > 0 { front(authors.map(a => a.name).join("　"), font: zh-kai, where: center, below: 12pt, sticky: true) }
  if signed and filled(p("funding")) {
    let fund = block(width: 100%, {
      line(length: 40%, stroke: .4pt)
      front([\* #p("funding")], size: 9pt)
    })
    context {
      if measure(fund, width: 160mm).height <= 150pt { place(bottom, float: true, clearance: 6pt, fund) } else { fund }
    }
  }
  if filled(s("abstract")) { front([#strong[摘　要：]#s("abstract")], size: 11pt, below: 4pt) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("；")], size: 11pt, below: 8pt) }
  let hnum(..nums) = {
    let ns = nums.pos()
    let n = ns.last()
    if ns.len() == 1 { numbering("一、", n) }
    else if ns.len() == 2 { numbering("（一）", n) }
    else if ns.len() == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set block(sticky: true, above: 8pt, below: 7pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(font: zh-strong, weight: "bold")
  show heading.where(level: 3): set text(font: zh-strong)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt)
  show figure.caption: set align(center)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  set math.equation(numbering: "(1)", supplement: [式])
  show quote.where(block: true): q => block(width: 100%, inset: (left: 2em, right: 2em), {
    set par(first-line-indent: 0pt)
    q.body
  })
  s("body")
  if filled(s("appendix")) {
    let appendix-content = s("appendix")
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
  if signed and filled(s("acknowledgements")) { front(s("acknowledgements"), above: 6pt) }
  context {
    let notes = query(footnote)
    let manual = slots.at("bib_manual", default: none)
    if notes.len() > 0 or filled(manual) {
      front([【注释】], size: 10.5pt, font: zh-strong, above: 12pt, below: 4pt, sticky: true)
      for f in notes {
        let n = counter(footnote).at(f.location()).first()
        block(width: 100%, {
          set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt)
          set par(first-line-indent: 0pt, hanging-indent: 1em, leading: 4pt, spacing: 4pt)
          [#mark(n)#endnote-target(n) #f.body]
        })
      }
      if filled(manual) {
        set text(size: 10.5pt)
        set par(first-line-indent: 0pt, hanging-indent: 1em, leading: 4pt, spacing: 4pt)
        manual
      }
    }
  }
  if signed {
    for a in authors {
      let units = a.affiliation_list.map(u => u.name).filter(filled).dedup()
      if units.len() > 0 { front([#a.name　#units.join("；")], size: 10.5pt, where: right, above: 6pt) }
    }
    if filled(p("author_bio")) { front(p("author_bio"), size: 10.5pt) }
    if filled(p("contact")) { front([联系方式：#p("contact")], size: 10.5pt) }
    let emails = authors.map(a => a.at("email", default: "")).filter(filled).dedup()
    if emails.len() > 0 { front([电子邮箱：#emails.join("；")], size: 10.5pt) }
  }
  if filled(p("title_en")) { front(p("title_en"), size: 14pt, font: latin-serif, weight: "bold", where: center, above: 8pt, sticky: true) }
  if filled(s("abstract-en")) { front([#strong[Abstract:] #s("abstract-en")], size: 11pt, font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Keywords:] #meta.keywords_en_list.join("; ")], size: 11pt, font: latin-serif) }
}
