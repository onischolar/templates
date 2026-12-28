#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v not in (none, "", [], [ ])
  let m(key) = meta.at(key, default: "")
  let s(key) = slots.at(key, default: none)
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let unit-items = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = unit-items.map(a => a.name).filter(has).dedup()
  let unit-label(i) = numbering("①", i + 1)
  let author-name(a, english: false) = {
    let translated = a.at("name_en", default: "")
    let name = if english and has(translated) { translated } else { a.name }
    let nums = a.at("affiliation_list", default: ()).map(o => o.name).filter(x => x in units).dedup().map(x => unit-label(units.position(v => v == x)))
    [#name#if nums.len() > 0 { super(nums.join()) }]
  }
  let unit-lines(english: false) = {
    let out = ()
    for (i, u) in units.enumerate() {
      let record = unit-items.find(x => x.name == u and has(x.at("name_en", default: "")))
      let value = if english { if record != none { record.name_en } else { none } } else { u }
      if has(value) { out.push([#unit-label(i) #value]) }
    }
    out
  }
  // The editor's A4 DOC uses the 312 twip baseline grid, 21.2 pt
  // gutter and slightly differing section margins (82.2–90 pt).
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 85.1pt, top: 51.05pt, bottom: 52.4pt), columns: 2)
  set columns(gutter: 21.2pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.1pt, spacing: 5.1pt, justify: true)
  let line-item(c, font: zh-serif, size: 9pt, pitch: 15pt, at: left, weight: "regular", gap: 2pt, sticky: false) = block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: calc.max(0pt, pitch - size), spacing: calc.max(0pt, pitch - size), justify: at == left)
    align(at, c)
  })
  let front = block(width: 100%, {
    line-item(meta.title, font: zh-strong, size: 22pt, pitch: 30pt, at: center, gap: 12pt, sticky: true)
    if people.len() > 0 {
      line-item(people.map(a => author-name(a)).join(h(1em)), font: zh-kai, size: 10.5pt, at: center, gap: 4pt)
    }
    let orgs = unit-lines()
    if orgs.len() > 0 { line-item(orgs.join(h(1em)), font: zh-kai, size: 10.5pt, at: center, gap: 8pt) }
    if has(s("abstract")) { line-item([［摘　要］#s("abstract")]) }
    if meta.keywords_list.len() > 0 { line-item([［关键词］#meta.keywords_list.join("；")]) }
    if has(m("clc")) { line-item([［分类号］#m("clc")], gap: 5pt) }
  })
  let notes = ()
  if named {
    for (key, label) in (("received_date", "收稿日期"), ("funding", "基金项目"), ("author_bio", "作者简介"), ("corresponding_info", "通信作者")) {
      if has(m(key)) { notes.push([#strong[#label：]#m(key)]) }
    }
  }
  let note = notes.join(linebreak())
  let has-note = notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if has-note { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 2pt, clearance: 8pt, separator: line(length: 40%, stroke: .45pt))
  show footnote.entry: set text(font: zh-serif, size: 7.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: true)

  // The author's guide prescribes an unnumbered introductory heading;
  // other titles start with 1. Preserve the semantic heading/counter.
  set heading(numbering: (..args) => {
    let n = args.pos()
    let h = query(heading.where(level: 1)).filter(x => x.numbering != none)
    let intro = h.len() > 0 and h.first().body in ([引言], [绪论])
    if intro { n.at(0) = n.first() - 1 }
    if n == (0,) { [] } else { numbering("1.1.1", ..n) }
  })
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading: set par(first-line-indent: 0pt, leading: 5.1pt, spacing: 5.1pt, justify: false)
  show heading: set block(above: 5.1pt, below: 5.1pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.8em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))

  let main = {
    s("body")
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
    if named and has(s("acknowledgements")) {
      heading(numbering: none)[致谢]
      s("acknowledgements")
    }
    if has(s("bibliography")) {
      block(width: 100%, above: 6pt, below: 5.1pt, sticky: true, align(center, text(font: zh-strong, size: 10.5pt)[参考文献]))
      render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
  context {
    let width = 595.28pt - 2 * 85.1pt
    let height = 841.89pt - 51.05pt - 52.4pt
    let front-height = measure(front, width: width).height
    let note-height = measure(text(size: 7.5pt, note), width: width / 2).height
    if front-height + note-height + 35pt > height {
      set page(columns: 1)
      if has-note { footnote(numbering: _ => [], note) }
      front
      if has(s("body")) or has(s("appendix")) or has(s("bibliography")) or (named and has(s("acknowledgements"))) {
        pagebreak(weak: true)
        set page(columns: 2)
        main
      }
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, front)
      if has-note { footnote(numbering: _ => [], note) }
      main
    }
  }
  // The current posted submission DOC places the English counterpart after
  // the references. Use a paginable native one-column section, not a float.
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    pagebreak(weak: true)
    set page(columns: 1, margin: (x: 90pt, top: 51.05pt, bottom: 52.4pt))
    if has(m("title_en")) { line-item(m("title_en"), font: latin-serif, size: 10.5pt, weight: "bold", pitch: 16pt, at: center, gap: 8pt, sticky: true) }
    if people.len() > 0 { line-item(people.map(a => author-name(a, english: true)).join(", "), font: latin-serif, size: 10.5pt, at: center, gap: 4pt) }
    let en-units = unit-lines(english: true)
    if en-units.len() > 0 { line-item(en-units.join(linebreak()), font: latin-serif, size: 9pt, at: center, gap: 8pt) }
    if has(s("abstract-en")) { line-item([#strong[[ABSTRACT]] #s("abstract-en")], font: latin-serif, size: 9pt, pitch: 14.5pt) }
    if meta.keywords_en_list.len() > 0 { line-item([#strong[[KEY WORDS]] #meta.keywords_en_list.join("; ")], font: latin-serif, size: 9pt, pitch: 14.5pt) }
  }
}
