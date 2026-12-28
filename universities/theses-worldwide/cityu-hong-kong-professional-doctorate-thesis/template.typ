#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let en = meta.lang_code == "en"
  let tr(a, b) = if en { b } else { a }
  let z(t) = text(font: zh-serif, lang: "zh", region: "HK", t)
  let e(t) = text(font: latin-serif, lang: "en", t)
  let eb(t) = text(font: latin-serif, lang: "en", weight: "bold", t)
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(a => a != "" and a != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let other = if named { g("author-translation") } else { "" }
  let author-zh = if en { other } else { author }
  let author-en = if en { author } else { other }
  let title-zh = if en { g("title-translation") } else { meta.title }
  let title-en = if en { meta.title } else { g("title-translation") }
  let degree = g("degree", default: "dba")
  let degree-en = if degree == "engd" { [Engineering Doctorate] } else if degree == "jsd" { [Doctor of Juridical Science] } else { [Doctor of Business Administration] }
  let degree-zh = if degree == "engd" { [工程學博士學位] } else if degree == "jsd" { [法學博士學位] } else { [工商管理學博士學位] }
  let months = ("January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December")
  let d = g("approval-date")
  let ds = d.split("-")
  let valid = ds.len() == 2 and ds.first().match(regex("^\\d{4}$")) != none and ds.last().match(regex("^(0?[1-9]|1[0-2])$")) != none
  let edate = if valid { months.at(int(ds.last()) - 1) + " " + ds.first() } else { d }
  let digits = ("零","一","二","三","四","五","六","七","八","九")
  let zdate = if valid { [#ds.first().clusters().map(x => digits.at(int(x))).join()年#numbering("一", int(ds.last()))月] } else { d }
  let lead = if g("line-spacing") == "one-half" { 8.7pt } else { 15.6pt }
  let baseline = 12pt + lead
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  set document(title: meta.title, author: if author == "" { () } else { (author,) })
  set page(paper: "a4", margin: (x: 45mm, y: 50mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), lang: tr("zh","en"), region: tr("HK","GB"), size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: 12.7mm, all: true))
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    c(text(size: 18pt, eb([CITY UNIVERSITY OF HONG KONG])))
    c(text(size: 18pt, z([香港城市大學])))
    v(65pt)
    if title-en != "" { c(text(size: 18pt, eb(title-en))) }
    if title-zh != "" { v(5pt); c(text(size: 18pt, z(title-zh))) }
    v(1fr)
    c(eb([Submitted to]))
    if g("department-en") != "" { c(eb(g("department-en"))) }
    if g("department-zh") != "" { c(z(g("department-zh"))) }
    v(1pt)
    c(eb([in Partial Fulfillment of the Requirements]))
    c(eb([for the Degree of #degree-en]))
    c(z(degree-zh))
    if named and (author-en != "" or author-zh != "") {
      v(18pt)
      c(eb([by]))
      if author-en != "" { c(eb(author-en)) }
      if author-zh != "" { c(z(author-zh)) }
    }
    v(1fr)
    if d != "" {
      c(eb(edate))
      c(z(zdate))
    }
  }
  next()
  if named and has("acceptance") { s("acceptance"); next() }
  let front-folio() = context {
    let mark = query(metadata.where(value: "cityu-pd-front"))
    if mark.len() > 0 { numbering("i", calc.max(1, here().page() - mark.first().location().page() + 1)) }
  }
  set page(margin: (left: 40mm, right: 20mm, top: 20mm, bottom: 20mm), numbering: "i", header: align(right, front-folio()), footer: none)
  counter(page).update(1)
  metadata("cityu-pd-front")
  set heading(numbering: "1.1", supplement: tr([節], [Section]))
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set align(center)
  let h0(t) = heading(level: 1, numbering: none, t)
  let front(t, body) = { h0(t); body; next() }
  let primary-parts=(s("abstract"),s(if en{"abstract-en"}else{"abstract-zh"})).filter(x=>x not in (none,[],[ ])).dedup()
  if primary-parts.len()>0 {
    front(tr([摘要], [Abstract]), {
      primary-parts.join(parbreak())
      if meta.keywords != "" { parbreak(); [#strong(tr([關鍵詞：], [Keywords:])) #meta.keywords] }
    })
  }
  if en and has("abstract-zh") { front([中文摘要], z(s("abstract-zh"))) }
  if not en and has("abstract-en") { front([Abstract], e(s("abstract-en"))) }
  if named and has("acknowledgements") { front(tr([致謝], [Acknowledgment]), s("acknowledgements")) }
  let ap = state("cityu-pd-ap", "")
  let num(n) = {
    let a = ap.get()
    if a == "" { [#counter(heading).get().first().#n] } else { a + "." + str(n) }
  }
  show figure.where(kind: image): set figure(numbering: num, supplement: tr([圖], [Figure]))
  show figure.where(kind: table): set figure(numbering: num, supplement: tr([表], [Table]))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set block(width: 100%, sticky: true)
  context if query(heading.where(outlined: true)).len() > 0 {
    front(tr([目錄], [Table of Contents]), outline(title: none, depth: 4, indent: 18pt))
  }
  if has("abbreviations") { front(tr([縮略語], [List of Abbreviations]), s("abbreviations")) }
  context if query(figure.where(kind: image, outlined: true)).len() > 0 {
    front(tr([圖目錄], [List of Figures]), outline(title: none, target: figure.where(kind: image, outlined: true)))
  }
  context if query(figure.where(kind: table, outlined: true)).len() > 0 {
    front(tr([表目錄], [List of Tables]), outline(title: none, target: figure.where(kind: table, outlined: true)))
  }
  let folio() = context {
    let mark = query(metadata.where(value: "cityu-pd-body"))
    if mark.len() > 0 { str(here().page() - mark.first().location().page() + 1) }
  }
  set page(numbering: "1", header: align(right, folio()), footer: none)
  counter(page).update(1)
  metadata("cityu-pd-body")
  counter(heading).update(0)
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  set math.equation(numbering: n => [(#num(n))], supplement: tr([式], [Equation]))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt)
  {
    show heading.where(level: 1): hd => {
      next()
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      hd
    }
    s("body")
  }
  if has("bibliography") {
    next()
    h0(tr([參考文獻], [Bibliography]))
    render-bib(s("bibliography"), size: 12pt, leading: lead, hanging-indent: 12.7mm)
  }
  if has("appendix") {
    next()
    counter(heading).update(0)
    {
      set heading(numbering: (..ns) => if ns.pos().len() == 1 { tr([附錄 #numbering("A", ns.pos().first())], [Appendix #numbering("A", ns.pos().first())]) } else { numbering("A.1", ..ns.pos()) }, supplement: tr([附錄], [Appendix]))
      show heading.where(level: 1): hd => context {
        next()
        ap.update(numbering("A", counter(heading).get().first()))
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        hd
      }
      s("appendix")
    }
  }
}
