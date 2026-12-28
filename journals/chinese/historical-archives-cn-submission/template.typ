#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: center + top)
  set footnote(numbering: page-footnotes("①"))
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm), numbering: "1", number-align: center + bottom)
  let lead = 6.9pt
  set text(font: zh-serif, size: 10.5pt, lang: "zh", tracking: -0.6pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote.entry(separator: line(length: 33%, stroke: .5pt), gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, tracking: 0pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  show footnote.entry: it => { show super: x => x.body; it }
  block(width: 100%, below: 14pt, sticky: true, {
    set text(font: zh-serif, size: 22pt, tracking: 0pt, top-edge: 22pt, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, justify: false)
    align(center, meta.title)
  })
  let abstract-row(tag, value) = if has(value) {
    block(width: 100%, inset: (x: 21pt), {
      set text(font: zh-kai, size: 10.5pt, tracking: 0pt)
      set par(first-line-indent: (amount: 21pt, all: true), justify: true)
      [#text(font: zh-strong, tag)#value]
    })
  }
  abstract-row([摘　要：], s("abstract"))
  if meta.keywords_list.len() > 0 {
    abstract-row([关键词：], meta.keywords_list.join("　"))
    v(17.4pt)
  }
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("一", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading.where(level: 1): h => context {
    let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
    block(sticky: true, width: 100%, above: 17.4pt, below: 17.4pt, {
      set text(font: zh-strong, size: 10.5pt)
      set par(first-line-indent: 0pt, justify: false)
      align(center, [#n#if n != [] { [　] }#h.body])
    })
  }
  show heading.where(level: 2): h => context {
    let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
    block(sticky: true, above: lead, below: lead, {
      set text(font: zh-serif, size: 10.5pt, weight: "regular")
      set par(first-line-indent: 21pt, justify: false)
      [#n#h.body]
    })
  }
  show heading.where(level: 3): h => context {
    let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
    text(font: zh-serif, size: 10.5pt, weight: "regular")[#n#h.body。]
  }
  show heading.where(level: 4): h => context {
    let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
    block(sticky: true, above: lead, below: lead, {
      set text(font: zh-serif, size: 10.5pt)
      set par(first-line-indent: 21pt, justify: false)
      [#n#h.body]
    })
  }
  show quote.where(block: true): q => block(inset: (left: 21pt), {
    set text(font: zh-kai, size: 10.5pt, tracking: 0pt)
    set par(first-line-indent: 0pt)
    q.body
  })
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    let caption = block(width: 100%, sticky: p.above, below: if p.above { 5pt } else { 0pt }, align(center, p.captions))
    if p.above { p.words; caption }
    p.body
    if not p.above { v(4pt); caption }
    if p.note != none { block(width: 100%, above: 4pt, align(left, text(size: 7.5pt, p.note))) }
    p.footnotes
  })
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt, tracking: 0pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show table: set table(stroke: 0.5pt)
  show table.cell: set text(font: zh-serif, size: 9pt, tracking: 0pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  oni-run-in-headings(slots.body, levels: (3,))
  if has(s("appendix")) {
    {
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
        oni-run-in-headings(run.join(), levels: (3,))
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
  let manual = s("bib_manual")
  if has(manual) { footnote(manual) }
}
