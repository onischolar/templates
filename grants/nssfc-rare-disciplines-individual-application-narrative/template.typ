#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(
    paper: "a4",
    margin: (top: 85.05pt, right: 56.7pt, bottom: 70.9pt, left: 70.9pt),
    footer-descent: 22.5%,
    footer: align(center, text(font: latin-serif, size: 9pt, top-edge: 9pt,
      context counter(page).display("1"))),
  )
  counter(page).update(3)
  set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 8.8pt, spacing: 8.8pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: "1.1")
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let get(k) = slots.at(k, default: [])
  let has(x) = x != [] and x != [ ] and x != none
  let prose(c)=if has(c) {
    set par(first-line-indent: (amount: 21pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  } else { c }
  let prompt(n, items) = {
    text(size: 12pt, weight: "bold")[填写参考提示（#n 字以内）：]
    parbreak()
    for x in items {
      x
      parbreak()
    }
  }
  let section(t, top, gap, w, h, x, guide) = {
    v(top)
    block(width: 100%, above: 0pt, below: gap, sticky: true,
      align(center, text(font: zh-sans, size: 16pt, top-edge: 16pt, t)))
    let empty = not has(x)
    block(
      width: w, height: if empty { h } else { auto },
      inset: (x: 5.45pt, y: 5.8pt), stroke: .5pt, breakable: not empty,
      above: 0pt, below: 0pt, if empty { guide } else { x },
    )
  }
  section([二、负责人情况], 25.7pt, 20.8pt, 483.1pt, 618.8pt, prose(get("chief-profile")), prompt(1000, (
    [1.本人学术简历，近年所获重要科研奖励或学术荣誉。],
    [2.主要研究领域、与申请课题相关的学术积累、代表性成果及基本观点等。],
  )))
  pagebreak(weak: true)
  let body = get("body")
  let has-bib = (slots.at("bibliography", default: none) not in (none, [], [ ]))
  let design = if has(body) or has-bib {
    prose(body)
    if has-bib { block(above: 8.8pt, below: 0pt, render-bib(get("bibliography"))) }
  } else { [] }
  section([三、课题设计论证], 7.55pt, 18.15pt, 472.65pt, 630.3pt, design, prompt(10000, (
    [1.选题依据，包括研究对象及所要解决的问题。],
    [2.研究的学术和文化价值。],
    [3.研究综述，对已有相关代表性成果及观点作出评价。],
    [4.主要研究内容。],
    [5.研究的整体思路、总体框架、研究方法及可行性。],
    [6.研究的总体进度安排和课题组成员的具体任务分工。],
  )))
}
