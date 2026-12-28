#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  set document(title: meta.title, author: authors.map(a=>a.name))
  set page(paper: "a4", margin: 25mm)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  let lead = 6pt
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  let centerline(c, size: 12pt, bold: false, en: false, below: 10pt) = if has(c) {
    block(width: 100%, sticky: true, below: below, {
      set text(font: if en { latin-serif } else if bold { zh-strong } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let field(label, c, en: false, size: 10.5pt) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: size)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
      [#strong(label)#c]
    })
  }
  set page(numbering: "1", number-align: bottom + center)
  counter(page).update(1)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  centerline(meta.title, size: 20pt, bold: true)
  if has(get("subtitle")) { centerline([——#get("subtitle")], size: 14pt) }
  if has(get("title_en")) {centerline(get("title_en"), size: 14pt, en: true, bold: true, below: 6pt)}
  if authors.len()>0 {
    let notes=()
    for a in authors {
      let units=a.affiliation_list.map(u=>u.name).filter(has)
      if units.len()>0 { notes.push([#a.name：#units.join("；")]) }
    }
    if has(get("author_bio")) {notes.push(get("author_bio"))}
    if has(get("funding")) {notes.push([基金项目：#get("funding")])}
    centerline([#authors.map(a=>a.name).join("　")#if notes.len()>0{footnote(numbering:"*",notes.join(linebreak()));counter(footnote).update(0)}],size:12pt,below:6pt)
  }
  if named and authors.len()==0 {
    let notes=()
    if has(get("author_bio")) {notes.push(get("author_bio"))}
    if has(get("funding")) {notes.push([基金项目：#get("funding")])}
    if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
  }
  field([内容提要：], s("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("　")) }
  field([Abstract: ], s("abstract-en"), en: true)
  if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), en: true) }
  let hnum(..args) = {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 { numbering("一、", n) }
    else if ns.len() == 2 { numbering("（一）", n) }
    else if ns.len() == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    if p.above {p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(width:100%,above:4pt,align(left,p.note))}
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: left + top, inset: (x: 4pt, top:3pt,bottom:6pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  s("body")
  if has(s("appendix")) {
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
  if has(s("bib_manual")) { footnote(s("bib_manual")) }
  if named and has(s("acknowledgements")) { field([致谢：],s("acknowledgements")) }
}
