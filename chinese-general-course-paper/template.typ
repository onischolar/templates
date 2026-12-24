#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let source-name = [课程论文]
  let value(key) = meta.at(key, default: "")
  let academic-field(key) = if meta.is_blind { "" } else { value(key) }
  let lab = false
  let year = false
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let size-list = (16pt, 15pt, 14pt, 12pt)
  let gap = 15pt
  let screen = lab and meta.at("display_mode", default: "print") == "screen"
  let m = if screen { (x: 50pt, top: 45pt, bottom: 60pt) } else { (left: 25mm, right: 20mm, top: 25mm, bottom: 35mm) }
  let title = if lab and value("experiment") != "" { value("experiment") } else { meta.title }
  let field(name, v) = if v != "" { block(width: 100%)[#name：#v] }
  set document(title: title, author: names)
  set text(lang: meta.lang_code, font: zh-serif, size: 12pt, top-edge: 0.7em, bottom-edge: 0pt)
  set par(leading: gap, spacing: gap, justify: true, first-line-indent: (amount: if lab { 0em } else { 2em }, all: true))
  page(paper: "a4", margin: m, header: none, footer: none)[
    #set par(first-line-indent: 0pt, justify: false, leading: 9pt, spacing: 9pt)
    #align(center)[
      #v(0.8fr)
      #if academic-field("institution") != "" { text(font: zh-sans, size: 18pt, academic-field("institution")); v(18pt) }
      #if lab { line(length: 6em, stroke: 2pt); v(15pt) }
      #text(font: zh-sans, size: 22pt, weight: "bold", source-name)
      #v(20pt)
      #text(font: zh-sans, size: 22pt, weight: "bold", title)
      #if lab { v(15pt); line(length: 6em, stroke: 2pt) }
      #v(1fr)
      #block(width: 74%, align(left, text(size: 14pt)[
        #field("课程名称", value("course"))
        #field("学院", academic-field("department"))
        #if not lab { field("专业", value("discipline")) }
        #if not meta.is_blind {
          field("学生姓名", names.join("、"))
          field("学号", value("student_id"))
          field("指导教师", value("instructor"))
          if lab { field("实验组别", value("group")) }
        }
      ]))
      #v(0.55fr)
      #value("date")
      #v(0.55fr)
    ]
  ]
  let sheet(n) = context {
    let m = text(size: 10.5pt, counter(page).display(n))
    if screen { grid(columns: (1fr, auto), text(size: 10.5pt, title), m) }
    else { align(center, m) }
  }
  let report-head = if lab and not screen {
    [
      #set par(first-line-indent: 0pt)
      #grid(columns: (1fr, auto), text(size: 10.5pt, title), text(size: 10.5pt, value("course")))
      #v(2pt)
      #line(length: 100%, stroke: 1pt)
    ]
  } else { none }
  set page(paper: "a4", margin: m, header: none, footer: none)
  show heading: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  show heading: set text(font: zh-sans, weight: "bold")
  show heading.where(level: 1): set text(size: size-list.at(0))
  show heading.where(level: 2): set text(size: size-list.at(1))
  show heading.where(level: 3): set text(size: size-list.at(2))
  show heading.where(level: 4): set text(size: size-list.at(3))
  show heading.where(level: 1): set block(above: 16pt, below: 9pt)
  show heading.where(level: 2): set block(above: 12pt, below: 6pt)
  show heading: set block(sticky: true)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set align(center)
  show table: set text(size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  show footnote.entry: set text(size: 10.5pt)
  let section(label, doc) = {
    heading(numbering: none, label)
    doc
  }
  if "abstract" in slots {
    if year { align(center, heading(numbering: none, outlined: false)[摘　要]) }
    else { heading(numbering: none, outlined: false)[摘　要] }
    slots.abstract
    if meta.keywords_list.len() > 0 {
      parbreak()
      set par(first-line-indent: 0pt)
      [*关键词：*#meta.keywords_list.join("；")]
    }
  }
  if "abstract-en" in slots {
    set text(font: latin-serif, lang: "en")
    if year { align(center, heading(numbering: none, outlined: false)[Abstract]) }
    else { heading(numbering: none, outlined: false)[Abstract] }
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 {
      parbreak()
      set par(first-line-indent: 0pt)
      [*Keywords:* #meta.keywords_en_list.join("; ")]
    }
  }
  if meta.at("show_contents", default: false) {
    heading(numbering: none, outlined: false)[目　录]
    show outline.entry: set par(first-line-indent: 0pt)
    outline(title: none, depth: 3, indent: 2em)
  }
  pagebreak(weak: true)
  set page(header: report-head, footer: sheet("1"))
  counter(page).update(1)
  set heading(numbering: if lab { (..ns) => {
    let n = ns.pos().last()
    let d = ns.pos().len()
    if d == 1 { [#numbering("一", n)、] }
    else if d == 2 { [（#numbering("一", n)）] }
    else if d == 3 { [#n、] }
    else { [（#n）] }
  } } else { "1.1" })
  slots.body
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 1em))
  }
  if "appendix" in slots {
    heading(numbering: none)[附录]
    counter(heading).update(0)
    set heading(numbering: "A.1")
    slots.appendix
  }
  if not meta.is_blind and "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
}
