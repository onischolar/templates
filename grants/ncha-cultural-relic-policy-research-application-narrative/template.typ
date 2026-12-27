#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(paper: "a4",
    margin: (top: 88.5pt, left: 72.25pt, right: 82.75pt, bottom: 61pt),
    footer-descent: 14%, footer: context {
      let n = counter(page).get().first()
      let even = calc.even(n)
      let dash = box(width: 13pt, move(dy: -4pt, line(length: 13pt, stroke: .55pt)))
      align(if even { left } else { right }, move(dx: 8pt, dy: 1pt,
        box(dash + h(7pt) + text(font: latin-serif, size: 12pt, str(n)) + h(7pt) + dash)))
    },
  )
  counter(page).update(12)
  set text(font: zh-fangsong, size: 14pt, top-edge: 14pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 14pt, spacing: 14pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: "1.1")
  show std.heading: set text(size:14pt)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let g(k) = slots.at(k, default: [])
  let has(x) = x != [] and x != [ ] and x != none
  let hd(t) = block(above: 0pt, below: 20pt, sticky: true,
     text(font: zh-sans, size: 16pt, top-edge: 16pt, t))
  let prompt(t) = block(above: 0pt, below: 14pt, sticky: true, t)
  let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
  let frame(h, inner) = context {
    let used = measure(block(width: 429.3pt, above: 0pt, below: 0pt, inner)).height + 21pt
    let fits = used <= h and not has-note(inner)
    block(width: 100%, height: if fits { h } else { auto },
      breakable: not fits, stroke: .5pt, inset: (x: 5.5pt, top: 12.75pt, bottom: 8.25pt),
      above: 0pt, below: 0pt, inner)
  }
  let b = g("body")
  let has-bib = (slots.at("bibliography", default: none) not in (none, [], [ ]))
  frame(675.5pt, {
    hd([一、研究内容])
    prompt([（课题研究的总体框架、重点难点、创新之处、研究思路、研究方法和主要目标等。可附页。）])
    b
    if has-bib { block(above: 14pt, below: 0pt, render-bib(g("bibliography"))) }
  })
  pagebreak(weak: true)
  let work = g("research-schedule")
  let date = g("completion-date")
  let format = g("deliverable-format")
  let plan-empty = not (has(work) or has(date) or has(format))
  frame(688pt, {
    hd([二、进度计划])
    prompt([（按月划分工作节点，明确关键的、必须实现的节点目标）])
    if plan-empty { v(381pt) } else { work; v(28pt) }
    hd([三、完成日期和预期成果])
    if plan-empty { v(34.25pt) }
    block(sticky: has(date), above: 0pt, below: if has(date) { 14pt } else { 0pt }, [1、完成日期：])
    date
    if plan-empty { v(82.2pt) } else { v(14pt) }
    block(sticky: has(format), above: 0pt, below: if has(format) { 14pt } else { 0pt }, [2、提交成果方式：])
    format
  })
}
