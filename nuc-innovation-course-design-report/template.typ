#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let field(k) = meta.at(k, default: "")
  let cn = zh-serif + latin-serif
  let label(k, v) = block[#k：#v]
  let num(n) = context numbering("1.1", calc.max(1, counter(heading).get().first()), n)
  let reset(h) = {
    if h.numbering != none {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      counter(footnote).update(0)
    }
    h
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (top: 30mm, bottom: 25mm, left: 30mm, right: 20mm))
  set text(font: cn, size: 12pt, lang: "zh", region: "CN", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 6pt, first-line-indent: (amount: 2em, all: true))
  set heading(numbering: "1.1")
  show heading: set text(font: zh-sans + latin-sans, size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 1): set text(size: 15pt, weight: "bold")
  show heading.where(level: 1): set block(above: 15pt, below: 15pt)
  show heading.where(level: 2): set text(weight: "bold")
  show table: set text(size: 10.5pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt)
  set figure(numbering: num)
  set math.equation(numbering: n => [(#num(n))])
  set footnote(numbering: num)
  show footnote.entry: set text(size: 9pt)
  {
    set par(first-line-indent: 0pt)
    align(center, {
      [附件3]
      v(1fr)
      block(text(size: 26pt, weight: "bold", [中北大学]))
      v(8mm)
      block(text(size: 24pt, weight: "bold", [#field("course")课程设计说明书]))
      v(1fr)
    })
    align(center, block(width: 130mm, align(left, {
      label([学　　　院], field("college"))
      label([专　　　业], field("major"))
      if named { label([学生姓名], [#names.join("、")　　学号：#field("student_no")]) }
      label([课程设计题目], meta.title)
      label([起 迄 日 期], field("period"))
      if named {
        label([指 导 教 师], field("teacher"))
        label([教学部负责人], field("lead"))
      }
    })))
    v(.75fr)
    align(center)[#if field("date") != "" { field("date") } else [年　　月　　日]]
  }
  if named and field("task_pdf") != "" {
    pagebreak(weak: true)
    oni-embed-pdf-pages(field("task_pdf"))
  } else if "task-sheet" in slots and named {
    pagebreak(weak: true)
    align(center, heading(numbering: none, outlined: false)[课程设计任务书])
    slots.at("task-sheet")
  }
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom, footer-descent: 7mm)
  counter(page).update(1)
  align(center, heading(numbering: none, outlined: false)[目　录])
  outline(title: none, depth: 3)
  pagebreak(weak: true)
  set page(numbering: "1", header-ascent: 5mm, header: {
    align(center, text(font: zh-sans + latin-sans, size: 12pt, [中北大学 #field("course")课程设计说明书]))
    line(length: 100%, stroke: .5pt)
  })
  counter(page).update(1)
  { show heading.where(level: 1): reset; slots.body }
  if slots.at("bib_entries", default: ()).len() > 0 and "bibliography" in slots {
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography)
  }
  if "appendix" in slots { heading(numbering: none)[附录]; slots.appendix }
}
