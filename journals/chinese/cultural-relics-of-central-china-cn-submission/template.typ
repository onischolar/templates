#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.at("affiliation_list", default: ()).map(u => u.name).filter(has)).flatten().dedup()
  let auto-targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if l.dest in auto-targets { l.body } else { l }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 26mm, numbering: "1", number-align: center)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: 9pt, spacing: 9pt, justify: true)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  block(width: 100%, below: 14pt, sticky: true, {
    set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
    text(font: zh-serif, size: 19pt, weight: "bold", meta.title)
    if authors.len() > 0 and has(get("funding")) {
      footnote(numbering: _ => text("*"), get("funding"))
    }
  })
  if authors.len() > 0 and has(get("funding")) { counter(footnote).update(0) }
  let front(body, font: zh-serif, size: 11pt, language: "zh", gap: 4pt, sticky: false, justify: false) = if has(body) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: size, lang: language)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: justify)
      body
    })
  }
  if authors.len() > 0 { front(authors.map(a => a.name).join([　]), font: zh-kai, size: 12pt, sticky: true) }
  if units.len() > 0 { front(units.join("；"), font: zh-kai, gap: 10pt) }
  if has(meta.at("title_en", default: "")) { front(strong(meta.title_en), font: latin-serif, language: "en", sticky: true) }
  if has(slot("abstract-en")) { front([*Abstract:* #slot("abstract-en")], font: latin-serif, language: "en", sticky: meta.keywords_en_list.len() > 0, justify: true) }
  if meta.keywords_en_list.len() > 0 { front([*Keywords:* #meta.keywords_en_list.join(", ")], font: latin-serif, language: "en", gap: 10pt) }
  if has(slot("abstract")) { front([#text(font: zh-strong, weight: "bold")[摘要：]#slot("abstract")], font: zh-kai, sticky: meta.keywords_list.len() > 0, justify: true) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-strong, weight: "bold")[关键词：]#meta.keywords_list.join("；")], font: zh-kai, gap: 13pt) }
  set heading(numbering: (..nums) => {
    let h = nums.pos()
    if h.len() == 1 { numbering("一", h.last()) + "　" }
    else if h.len() == 2 { numbering("（一）", h.last()) }
    else if h.len() == 3 { numbering("1.", h.last()) }
    else { numbering("（1）", h.last()) }
  }, supplement: [节])
  show heading: set text(size: 12pt, font: zh-strong, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 9pt, spacing: 9pt, justify: false)
  show heading: set block(above: 12pt, below: 9pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(font: zh-serif, weight: "bold")
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show: oni-figures
  set figure(numbering: "一", gap: 4pt)
  show figure: set block(above: 9pt, below: 9pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  // The journal requires every citation annotation at the end of the manuscript.
  let counts = counter("zyww-endnote")
  let dest(i) = label("zyww-note-" + str(i))
  let mark(i) = numbering("[1]", i)
  let endnote(n) = {
    counts.step()
    context {
      let i = counts.get().first()
      super(link(dest(i), mark(i)))
      [#metadata((i: i, text: n.body))<zyww-note>]
    }
  }
  let has-note(x) = {
    if x.func() == footnote { true }
    else if x.has("children") { x.children.any(has-note) }
    else if x.has("body") { has-note(x.body) }
    else { false }
  }
  let convert(x) = {
    if x.func() == footnote { endnote(x) }
    else if x.func() == [].func() { x.children.map(convert).join() }
    else if not has-note(x) { x }
    else if x.func() == par { par(convert(x.body)) }
    else if x.func() == strong { strong(convert(x.body)) }
    else if x.func() == emph { emph(convert(x.body)) }
    else if x.func() == link { link(x.dest, convert(x.body)) }
    else if x.func() == quote { quote(block: x.block, convert(x.body)) }
    else if x.func() == list { list(..x.children.map(convert), tight: x.tight) }
    else if x.func() == enum { enum(..x.children.map(convert), tight: x.tight) }
    else if x.func() == list.item { list.item(convert(x.body)) }
    else if x.func() == enum.item { if x.at("number", default: none) == none { enum.item(convert(x.body)) } else { enum.item(x.number, convert(x.body)) } }
    else { x }
  }
  {
    show footnote: endnote
    show table.cell: c => if has-note(c.body) { convert(c.body) } else { c }
    convert(slot("body"))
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
        convert(appendix-content)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
    if authors.len() > 0 and has(slot("acknowledgements")) {
      heading(numbering: none)[致谢]
      convert(slot("acknowledgements"))
    }
  }
  if authors.len() > 0 {
    if has(get("author_bio")) { front([*作者简介：*#get("author_bio")]) }
    if has(get("contact")) { front([*联系方式：*#get("contact")]) }
  }
  context {
    let notes = query(<zyww-note>)
    if notes.len() > 0 {
      v(13pt)
      set text(font: zh-serif, size: 10.5pt)
      set par(first-line-indent: 0pt, hanging-indent: 24pt, leading: 5pt, spacing: 5pt)
      for n in notes {
        [#metadata(none)#dest(n.value.i)#link(n.location(), mark(n.value.i)) #n.value.text]
        parbreak()
      }
    }
  }
  if has(slot("bib_manual")) {
    heading(numbering: none)[参考文献]
    render-bib(slot("bib_manual"), size: 10.5pt, leading: 5pt, entry-spacing: 5pt)
  }
}
