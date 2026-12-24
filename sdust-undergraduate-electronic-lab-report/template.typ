#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let f(k, d: "") = meta.at(k, default: d)
  let kai = f("paper_size", d: "B5") == "16开"
  let style(..parts) = {
    let s = parts.pos()
    let n = s.last()
    if s.len() == 1 { [#numbering("一", n)、] }
    else if s.len() == 2 { [（#numbering("一", n)）] }
    else if s.len() == 3 { [#n.] }
    else { [(#n)] }
  }
  set document(title: meta.title, author: names)
  set page(width: if kai { 184mm } else { 176mm }, height: if kai { 260mm } else { 250mm },
    margin: (top: 20mm, bottom: 10mm, x: 10mm), header-ascent: 5mm, footer-descent: 0pt)
  set text(font: latin-serif.slice(0, 2) + zh-serif + latin-serif, lang: "zh", region: "CN",
    size: 10.5pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 5.25pt, spacing: 5.25pt, first-line-indent: (amount: 2em, all: true))
  set heading(numbering: style)
  show heading: set text(size: 10.5pt)
  show heading: set par(first-line-indent: 0pt)
  show table: set text(size: 9.5pt)
  show table: set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt)
  align(center, {
    set par(first-line-indent: 0pt)
    block(text(size: 16pt, weight: "bold", meta.title))
    if f("course") != "" { block[#f("course")] }
    if names.len() > 0 { names.join("、") }
    if named and f("student_no") != "" { [　学号：#f("student_no")] }
    if f("date") != "" { block[#f("date")] }
  })
  v(8pt)
  slots.body
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) and "bibliography" in slots {
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography, size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt)
  }
  if "appendix" in slots {
    heading(numbering: none)[附录]
    slots.appendix
  }
  if named and "raw-records" in slots {
    pagebreak(weak: true)
    heading(numbering: none)[原始记录]
    slots.at("raw-records")
  }
  if named and f("raw_records_pdf") != "" {
    pagebreak(weak: true)
    oni-embed-pdf-pages(f("raw_records_pdf"), pages: range(1, calc.max(1, int(f("raw_records_pages", d: 1))) + 1))
  }
}
