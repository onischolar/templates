#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let val(k) = meta.at(k, default: "")
  let authors = if meta.is_blind {()} else {meta.authors}
  let units = authors.map(a => a.affiliation_list).flatten().map(u => u.name).filter(has).dedup()
  set document(title: meta.title, author: authors.map(a=>a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  let line(value, size: 10.5pt, font: zh-serif, where: left, bold: false, gap: 5.25pt, sticky: false) = if has(value) {
    block(width: 100%, above: gap, below: gap, sticky: sticky, {
      set text(font: font, size: size, weight: if bold {"bold"} else {"regular"})
      set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: where == left)
      align(where, value)
    })
  }
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  let title-note = if not meta.is_blind {
    (val("title_note"), val("funding")).filter(has).join("；")
  } else {""}
  line([#meta.title#if has(title-note){footnote(numbering: _=>text("*"), title-note)}], size: 22pt, where: center, sticky: true, gap: 8pt)
  line(val("subtitle"), size: 16pt, where: center, sticky: true)
  if authors.len()>0 {
    let name-list = authors.map(a=>{
      let ids = a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
      [#a.name#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
    })
    line(name-list.join("　"), size: 14pt, font: zh-kai, where: center, sticky: units.len()>0)
  }
  if units.len()>0 {
    let numbered = units.enumerate().map(((i,u))=>if units.len()>1 {[#(i+1). #u]} else {u})
    line([（#numbered.join("；")）], size: 9pt, where: center)
  }
  if has(slot("abstract")) {line([#strong[摘要：]#slot("abstract")], size: 9pt)}
  if meta.keywords_list.len()>0 {line([#strong[关键词：]#meta.keywords_list.join("；")], size: 9pt)}

  let num(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { [#numbering("一", n.first())　　] } else { [#numbering("1.1", ..n)　　] }
  }
  set heading(numbering: num, supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show heading: set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set align(left)
  show heading.where(level: 2): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 3): set text(font: zh-serif, size: 10.5pt, weight: "regular")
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
  let note-count = counter("linguistic-research-note")
  let note-label(i) = label("linguistic-research-note-" + str(i))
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
      [#metadata((index: i, content: n.body))<linguistic-research-note-data>]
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
    if not meta.is_blind and has(slot("acknowledgements")) {line([#strong[致谢：]#endnoted(slot("acknowledgements"))])}
    if has(slot("appendix")) {
      render-appendix(endnoted(slot("appendix")))
    }
  }
  context {
    let annotations = query(<linguistic-research-note-data>)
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
  line(val("title_en"), font: latin-serif, sticky: true)
  if has(slot("abstract-en")) {line([#strong[Abstract: ]#slot("abstract-en")], font: latin-serif)}
  if meta.keywords_en_list.len()>0 {line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif)}
  if not meta.is_blind {
    if has(val("author_bio")) {line([#strong[作者简介：]#val("author_bio")])}
    if has(val("contact")) {line([#strong[作者联系方式：]#val("contact")])}
    if has(slot("biography")) {slot("biography")}
  }
}
