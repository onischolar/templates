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
    if p.len() == 1 { str(n) }
    else if p.len() == 2 { numbering("1.1", ..p) }
    else if p.len() == 3 { [（#n）] }
    else { [#n)] }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 30mm, y: 25mm))
  set text(font: zh-serif + latin-serif, lang: "zh", region: "CN", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 6pt, first-line-indent: (amount: 2em, all: true))
  set heading(numbering: serial)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 1): set text(size: 16pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 12pt, below: 36pt)
  show heading.where(level: 2): set text(size: 14pt, weight: "bold")
  show heading.where(level: 2): set block(above: 14pt, below: 14pt)
  show heading.where(level: 4): set text(font: zh-sans + latin-sans, size: 12pt)
  show table: set text(size: 10.5pt)
  show table: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show figure.caption: set par(first-line-indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  if named and g("cover_pdf") != "" {
    oni-embed-pdf-pages(g("cover_pdf"))
  } else {
    align(center, {
      set par(first-line-indent: 0pt)
      v(1fr)
      block(text(size: 22pt, weight: "bold", [岗位实习报告]))
      v(8mm)
      block(text(size: 16pt, weight: "bold", meta.title))
      v(16mm)
      if names.len() > 0 { block[学生姓名：#names.join("、")] }
      if named and g("student_no") != "" { block[学号：#g("student_no")] }
      if named and g("major") != "" { block[专业：#g("major")] }
      if named and g("placement") != "" { block[实习单位：#g("placement")] }
      if named and g("teacher") != "" { block[指导教师：#g("teacher")] }
      if named and g("period") != "" { block[#g("period")] }
      v(1fr)
    })
  }
  pagebreak(weak: true)
  {
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    slots.body
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) and "bibliography" in slots {
    pagebreak(weak: true)
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography)
  }
  if "appendix" in slots { pagebreak(weak: true); heading(numbering: none)[附录]; slots.appendix }
  if named and "acknowledgements" in slots {
    pagebreak(weak: true)
    heading(numbering: none)[致谢]
    slots.acknowledgements
  }
}
