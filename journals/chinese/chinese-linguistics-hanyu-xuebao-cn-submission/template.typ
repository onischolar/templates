#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  // The editorial office requires every submitted manuscript to be anonymous.
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  block(width: 100%, below: 14pt, sticky: true, {
    set text(font: zh-serif, size: 16pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
    align(center, meta.title)
  })
  let front(label, value) = if has(value) {
    block(width: 100%, below: 4.5pt, {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
      [#text(font: zh-strong, weight: "bold", label)　　#value]
    })
  }
  front([提　　要], slot("abstract"))
  if has(slot("abstract-en")) { block(width:100%,above:4.5pt,below:4.5pt,[官方投稿模板未列英文摘要，本稿未排入该项。]) }
  if meta.keywords_list.len() > 0 { front([关键词], meta.keywords_list.join("　　")) }
  let num(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { [#numbering("一", n.first())　　] } else { [#numbering("1.1", ..n)　　] }
  }
  set heading(numbering: num, supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show heading: set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): h => context {
    if h.numbering != none and h.body == [引言] {
      [〇　　引　言]
      counter(heading).update(0)
    } else if h.numbering != none and h.body == [结语] {
      [#numbering(h.numbering, ..counter(heading).get())结　语]
    } else { h }
  }
  show heading.where(level: 2): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 2): h => block(width: 100%, above: 5.25pt, below: 5.25pt, sticky: true, pad(left: 21pt, h))
  show heading.where(level: 3): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 4): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show: oni-figures
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5.25pt, below: 5.25pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  // Scholarly explanatory notes are collected at the end under 附注.
  let note-count = counter("hanyu-annotation")
  let note-label(i) = label("hanyu-annotation-" + str(i))
  let note-mark(i) = if i <= 20 {
    str.from-unicode(9311 + i)
  } else if i <= 35 {
    str.from-unicode(12860 + i)
  } else if i <= 50 {
    str.from-unicode(12941 + i)
  } else { "(" + str(i) + ")" }
  let annotate(n) = {
    note-count.step()
    context {
      let i = note-count.get().first()
      super(link(note-label(i), note-mark(i)))
      [#metadata((index: i, content: n.body))<hanyu-annotation-data>]
    }
  }
  let has-note(x) = {
    if x.func() == footnote { true }
    else if x.has("children") { x.children.any(has-note) }
    else if x.has("body") { has-note(x.body) }
    else { false }
  }
  let endnoted(content) = {
    if content.func() == footnote { annotate(content) }
    else if content.func() == [].func() { content.children.map(endnoted).join() }
    else if not has-note(content) { content }
    else if content.func() == par { par(endnoted(content.body)) }
    else if content.func() == strong { strong(endnoted(content.body)) }
    else if content.func() == emph { emph(endnoted(content.body)) }
    else if content.func() == link { link(content.dest, endnoted(content.body)) }
    else if content.func() == quote { quote(block: content.block, endnoted(content.body)) }
    else if content.func() == list { list(..content.children.map(endnoted), tight: content.tight) }
    else if content.func() == enum { enum(..content.children.map(endnoted), tight: content.tight) }
    else if content.func() == list.item { list.item(endnoted(content.body)) }
    else if content.func() == enum.item {
      if content.at("number", default: none) == none { enum.item(endnoted(content.body)) } else { enum.item(content.number, endnoted(content.body)) }
    } else { content }
  }
  {
    show footnote: annotate
    show table.cell: c => if has-note(c.body) { endnoted(c.body) } else { c }
    endnoted(slot("body"))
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
        endnoted(appendix-content)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  }
  context {
    let annotations = query(<hanyu-annotation-data>)
    if annotations.len() > 0 {
      block(width: 100%, above: 8pt, below: 4.5pt, sticky: true, text(font: zh-strong, size: 9pt, weight: "bold")[附　注])
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, hanging-indent: 18pt, leading: 4.5pt, spacing: 4.5pt)
      for n in annotations {
        [#metadata(none)#note-label(n.value.index)#link(n.location(), note-mark(n.value.index)) #n.value.content]
        parbreak()
      }
    }
  }
  let manual = slot("bib_manual")
  let refs = slots.at("bib_entries", default: ())
  if has(manual) or refs.len() > 0 {
    block(width: 100%, above: 8pt, below: 4.5pt, sticky: true, text(font: zh-strong, size: 9pt, weight: "bold")[参考文献])
    set text(font: zh-serif, size: 9pt)
    set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
    if has(manual) { manual }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, leading: 4.5pt, entry-spacing: 4.5pt)
    }else{
      let ordered = refs.sorted(key: e => e.order)
      if ordered.len() > 0 {
        oni-bib-default(mode: "hanging", entries: ordered, leading: 4.5pt, entry-spacing: 4.5pt)
      }
    }
  }
}
