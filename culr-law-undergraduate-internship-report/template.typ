#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let serial(..numbers) = {
    let p = numbers.pos()
    let n = p.last()
    if p.len() == 1 { [#numbering("一", n)、] }
    else if p.len() == 2 { [（#numbering("一", n)）] }
    else if p.len() == 3 { [#n、] }
    else { [（#n）] }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: 20mm)
  set text(font: zh-serif + latin-serif, lang: "zh", region: "CN", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 6pt, first-line-indent: (amount: 2em, all: true))
  set heading(numbering: serial)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show table: set text(size: 10.5pt)
  show table: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show figure.caption: set par(first-line-indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  align(center, {
    set par(first-line-indent: 0pt)
    block(text(font: zh-sans + latin-sans, size: 16pt, meta.title))
    if names.len() > 0 { names.join("、") }
    if named and g("student_no") != "" { [　学号：#g("student_no")] }
    if named and g("internship_unit") != "" { block[实习单位：#g("internship_unit")] }
    if named and g("period") != "" { block[#g("period")] }
  })
  v(9pt)
  slots.body
  if slots.at("bibliography",default:none) not in (none,[]) and "bibliography" in slots {
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography)
  }
  if "appendix" in slots { heading(numbering: none)[附录]; slots.appendix }
}
