#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let at(k) = meta.at(k, default: "")
  let hd(item) = block(above: 8pt, below: 5pt, {
    let num = context {
      let parts = counter(heading).get()
      let n = parts.last()
      if item.numbering != none {
        if item.level == 1 { [#numbering("一", n)、] }
        else if item.level == 2 { [#n、] }
        else if item.level == 3 { [（#numbering("一", n)）] }
        else { [(#n)] }
      }
    }
    h(if item.level == 1 { 24pt } else { 21pt })
    text(size: if item.level == 1 { 12pt } else { 10.5pt }, weight: "bold", [#num#item.body])
  })
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 25mm, y: 15mm))
  set text(font: latin-serif.slice(0, 2) + zh-serif + latin-serif, size: 10.5pt, lang: "zh", region: "CN", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 5.25pt, spacing: 5.25pt, first-line-indent: (amount: 2em, all: true))
  set heading(numbering: "1.1")
  show heading: hd
  show table: set text(size: 9.5pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set par(first-line-indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  align(center, {
    set par(first-line-indent: 0pt)
    block(text(size: 16pt, weight: "bold", meta.title))
    if at("course") != "" { [#at("course")]; linebreak() }
    if named and names.len() > 0 { names.join("、") }
    if named and at("student_id") != "" { [　学号：#at("student_id")] }
    if named and at("class_name") != "" { [　班级：#at("class_name")] }
    if at("experiment_date") != "" { block[#at("experiment_date")] }
  })
  v(8pt)
  slots.body
  if slots.at("bib_entries", default: ()).len() > 0 and "bibliography" in slots {
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography, leading: 5.25pt, entry-spacing: 5.25pt)
  }
  if "appendix" in slots {
    heading(numbering: none)[附录]
    slots.appendix
  }
}
