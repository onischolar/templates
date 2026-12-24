#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let blind = meta.is_blind
  let p(k) = if blind { "" } else { g(k) }
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let art = g("discipline", d: "humanities") == "humanities"
  let cn = zh-serif
  let en = latin-serif
  let base = (paper: "a4", margin: (left: 41.7mm, right: 31.7mm, top: 25.4mm, bottom: 25.4mm))
  let title(y, font: cn, size: 16pt) = align(center, block(width: 100%, sticky: true, inset: (bottom: 9pt),
    text(y,font: font, size:size, weight: "bold")))
  let format(..n) = {
    let s = n.pos()
    let i = s.last()
    if s.len() == 4 { numbering("（1）", i) }
    else if s.len() >= 5 { numbering("①", i) }
    else if art and s.len() == 1 { numbering("一、", i) }
    else if art and s.len() == 2 { numbering("（一）", i) }
    else if art and s.len() == 3 { numbering("1.", i) }
    else { numbering("1.1", ..s) }
  }
  let rule(x) = block({
    set par(first-line-indent: 0pt, justify: false)
    x
  })
  set document(title: meta.title, author: names)
  set text(font: cn, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 9pt, spacing: 9pt, justify: true)
  page(paper: "a4", margin:(top: 35mm, left: 28mm, right: 28mm, bottom: 29mm), header: none, footer: none, numbering: none, {
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    title([海南大学自学考试本科毕业论文（设计）], font: zh-sans)
    v(26mm)
    title(meta.title, font: zh-sans, size: 22pt)
    v(1fr)
    let fields = (([作　　者：], names.join("、")), ([准考证号：],p("exam_id")),
      ([专　　业：],g("major")), ([指导教师：],p("supervisor")))
    align(center, grid(columns: (29mm, 88mm), row-gutter: 18pt, align: left+horizon,
      ..fields.map(((k,v)) => (
        text(k,font: zh-sans,size: 16pt), block(width: 100%, stroke:(bottom: .5pt),
          inset:(bottom:3pt),text(v,font: zh-sans,size:16pt))
      )).flatten()))
    v(28mm)
    align(center, text(p("date"),font:zh-sans,size:16pt))
    v(9mm)
  })
  set page(..base, numbering: "1", number-align: bottom+center,
    header: align(center, text(meta.title, size: 9pt)))
  counter(page).update(1)
  let head(y, entry: true) = heading(y, numbering: none, outlined: entry)
  let prefix(it) = if it.numbering == none { [] } else {
    [#numbering(it.numbering, ..counter(heading).at(it.location()))#h(.8em)]
  }
  let go() = pagebreak(weak: true)
  set heading(numbering: format)
  show heading: it => context {
    let n = (16pt, 14pt, 12pt).at(it.level - 1, default: 12pt)
    if it.numbering == none { title(it.body, size: n) }
    else { block(width: 100%, above: 10pt, below: 7pt, sticky: true, rule(pad(
      left: if art { 2em } else { 0pt }, text([#prefix(it)#it.body], size:n, weight:"bold")))) }
  }
  if "abstract" in slots {
    head([摘　　要], entry: false)
    slots.abstract
    if meta.keywords_list.len() > 0 { rule([#strong[关键词：]#meta.keywords_list.join("；")]) }
    go()
  }
  if "abstract-en" in slots {
    set text(font: en, lang: "en")
    title([Abstract], font: en); slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { rule([#strong[Keywords: ]#meta.keywords_en_list.join("; ")]) }
    go()
  }
  if "abstract" in slots or "abstract-en" in slots {
    head([目　　录], entry: false)
    context for it in query(heading).filter(h => h.outlined and h.level <= 2) {
      let pnum = counter(page).at(it.location()).first()
      block(rule(link(it.location(), pad(left: if it.level == 2 { 2em } else { 0pt },
        [#prefix(it)#it.body#box(width: 1fr, repeat[.])#pnum]))))
    }
    go()
  }
  counter(heading).update(0)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set align(center)
  show figure.caption: set text(font: cn, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set figure.caption(separator: [　])
  slots.body
  if art and "notes" in slots {
    go(); heading([注释], numbering: none)
    {
      set text(size: 10.5pt)
      set enum(numbering: "①")
      slots.notes
    }
  }
  if not blind and "acknowledgements" in slots { go(); head([致谢]); slots.acknowledgements }
  if slots.bibliography not in (none, []) {
    go(); head([参考文献])
    render-bib(slots.bibliography, size: 10.5pt, leading: 7.8pt, entry-spacing: 7.8pt, hanging-indent: 2em)
  }
  if "appendix" in slots { go(); head([附件]); { set heading(numbering: none); slots.appendix } }
}
