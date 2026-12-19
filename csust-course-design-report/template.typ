#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let new() = pagebreak(weak: true)
  let face = zh-serif + latin-serif
  let center-title(t) = align(center, text(font: face, weight: "bold", size: 16pt, t))
  let field(label, value) = [#label： #value]
  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: (x: 30mm, y: 25mm), numbering: none)
  set text(font: face, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 4pt, spacing: 4pt, first-line-indent: (amount: 2em, all: true))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.caption: set text(size: 10.5pt)
  show heading: set block(above: 10pt, below: 6pt)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 1): set text(size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, weight: "bold")
  {
    set par(first-line-indent: 0pt)
    v(1fr)
    center-title([课程设计说明书])
    v(28pt)
    align(center, block(width: 130mm, text(size: 18pt, weight: "bold", meta.title)))
    v(34pt)
    align(center, block(width: 115mm, {
      if named and g("college") != "" { block(above: 8pt, field("院（系）",g("college"))) }
      if named and g("class_name") != "" { block(above: 8pt, field("班级",g("class_name"))) }
      if authors.len() > 0 { block(above: 8pt, field("学生",authors.join("、"))) }
      if named and g("supervisor") != "" { block(above: 8pt, field("指导教师",g("supervisor"))) }
      if g("report_date") != "" { block(above: 8pt, field("日期",g("report_date"))) }
    }))
    v(1.4fr)
  }
  if "design-assignment" in slots and named {
    new()
    center-title([任务书])
    slots.at("design-assignment")
  }
  if "abstract" in slots {
    new()
    center-title([摘　要])
    slots.abstract
    if meta.keywords_list.len() > 0 {
      block([*关键词：*#meta.keywords_list.join("；")])
    }
  }
  new()
  center-title([目　录])
  {
    set par(first-line-indent: 0pt)
    set text(size: 12pt)
    outline(title: none, depth: 4, indent: 1em)
  }
  new()
  set page(numbering: "1", number-align: center + bottom)
  counter(page).update(1)
  {
    set heading(numbering: "1.1")
    slots.body
  }
  if "appendix" in slots {
    heading(numbering: none)[附录]
    slots.appendix
  }
  if slots.bibliography != none {
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography)
  }
}
