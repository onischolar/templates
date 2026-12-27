#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (top: 107.7pt, right: 73.7pt, bottom: 73.7pt, left: 79.35pt),
    header: none, footer: none)
  set text(font: (latin-serif, zh-fangsong).flatten(), size: 15pt, top-edge: 15pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 16.2pt, spacing: 16.2pt, first-line-indent: (amount: 30pt, all: true), justify: false)
  set heading(numbering: "1.1")
  show std.heading: set text(size:15pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption.where(position: top): c => block(sticky: true, c)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let g(k) = slots.at(k, default: [])
  let has(x) = x != [] and x != none and x != [ ]
  let title = if has(meta.title) { [#meta.title 课题论证报告] } else { [课题论证报告] }
  block(width: 100%, above: 0pt, below: 46.2pt, sticky: true, {
    set par(first-line-indent: 0pt, leading: 14pt, spacing: 14pt)
    align(center, text(font: zh-serif, size: 16pt, top-edge: 16pt, weight: "bold", title))
  })
  for (i,(k,guide)) in (
    ("context-value",[本课题研究现状述评及研究意义；]),
    ("body",[研究的主要内容、基本思路和方法、重点难点、主要观点及创新之处；]),
    ("expected-outcomes",[预期成果（拟提出的建议和创新的理论）；]),
    ("research-foundation",[前期研究基础、研究条件和保证。]),
  ).enumerate() {
    let x = g(k)
    block(width: 100%, above: 0pt, below: 16.2pt, sticky: has(x), par([#(i+1).#guide]))
    if has(x) { x; v(16.2pt) }
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    block(above: 0pt, below: 0pt, {
      set par(first-line-indent: 0pt)
      render-bib(g("bibliography"))
    })
  }
}
