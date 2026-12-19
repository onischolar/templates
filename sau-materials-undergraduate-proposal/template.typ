#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let val(k) = meta.at(k, default: "")
  let label(n, name) = [#name：#n]
  let enc(..ns) = {
    let parts = ns.pos()
    let n = parts.last()
    if parts.len() == 1 { [#numbering("一", n)、] }
    else if parts.len() == 2 { [（#numbering("一", n)）] }
    else if parts.len() == 3 { [#n.] }
    else { [(#n)] }
  }
  let body-title = text(size: 16pt, meta.title)
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 25mm, y: 20mm))
  set text(font: latin-serif.slice(0, 2) + zh-serif + latin-serif, size: 12pt, lang: "zh", region: "CN", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3.6pt, spacing: 3.6pt, first-line-indent: (amount: 2em, all: true))
  set heading(numbering: enc)
  show heading: set par(first-line-indent: 0pt)
  show heading: set text(weight: "regular", size: 12pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set block(above: 12pt, below: 7pt)
  show table: set text(size: 10.5pt)
  show table: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show figure.caption: set par(first-line-indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  align(center, {
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
    v(1fr)
    block(text(size: 36pt, [开 题 报 告]))
    v(1.1fr)
    set text(size: 16pt)
    block(label([材料科学与工程学院], [院 系]))
    block(label(val("major"), [专 业]))
    if named { block(label(val("supervisor"), [指导教师])) }
    if names.len() > 0 { block(label(names.join("、"), [学生姓名])) }
    v(14pt)
    block[#if val("date") != "" { val("date") } else [年　　月　　日]]
    v(1fr)
  })
  pagebreak(weak: true)
  align(center, body-title)
  v(10pt)
  slots.body
  if "appendix" in slots { heading(numbering: none)[附录]; slots.appendix }
  if slots.at("bib_entries", default: ()).len() > 0 and "bibliography" in slots {
    heading[参考文献]
    render-bib(slots.bibliography, size: 10.5pt, leading: 3.15pt, entry-spacing: 3.15pt)
  }
  if named and val("approval_pdf") == "" {
    block(breakable: false, above: 20pt, {
      set par(first-line-indent: 0pt)
      if "supervisor-approval" in slots { slots.at("supervisor-approval"); parbreak() }
      [指导教师签字：#box(line(length: 34mm, stroke: .4pt))　日期：#box(line(length: 28mm, stroke: .4pt))]
    })
  } else if named { oni-embed-pdf-pages(val("approval_pdf")) }
}
