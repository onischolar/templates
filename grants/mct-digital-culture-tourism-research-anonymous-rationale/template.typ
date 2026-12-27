#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (top: 72.25pt, left: 81pt, right: 64.3pt, bottom: 74pt),
    header: none, footer: none)
  set text(font: (latin-serif, zh-serif).flatten(), size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 6pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: "1.1")
  show std.heading: set text(size:10.5pt)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let g(k) = slots.at(k, default: [])
  let has(x) = x != [] and x != none and x != [ ]
  let has-bib = (slots.at("bibliography", default: none) not in (none, [], [ ]))
  let rows = (
    ("topic-basis","选题依据",[本课题的研究意义和研究问题（略写）。]),
    ("body","研究内容",[课题研究的主要目标、重点难点、整体框架和核心观点（不少于2000字）。]),
    ("expected-outcomes","预期成果",[成果形式、转化路径及预期效益。（略写）]),
    ("research-plan","研究计划",[课题的研究计划及其可行性（略写）。]),
  )
  let empty = not has-bib and not rows.any(r=>has(g(r.first())))
  place(top + left, dx: 9.1pt, dy: 6pt, text(font: zh-sans, size: 16pt, top-edge: 16pt)[附件 2：])
  place(top + center, dx: -8.35pt, dy: 43.8pt,
    text(font: zh-sans, size: 18pt, top-edge: 18pt)[文化和旅游数智化研究课题活页])
  v(84pt)
  block(width: 100%, inset:(x: 9.1pt), above: 0pt, below: 0pt, sticky: true, {
    set text(font: zh-kai, size: 16pt, top-edge: 16pt)
    [课题名称：#meta.title]
  })
  v(11.7pt)
  let inside = {
    for (i,(k,t,guide)) in rows.enumerate() {
      let b = g(k)
      let label = [#(i+1)．#strong[\[#t\]]]
      block(width: 100%, above: 0pt, below: if has(b) { 6pt } else { 20.7pt },
        sticky: has(b), [#label#h(2.6pt)#if has(b) { if i == 1 { [（不少于2000字）] } } else { guide }])
      b
      if k == "body" and has-bib { block(above: 6pt, below: 6pt, render-bib(g("bibliography"))) }
      if has(b) { v(12pt) }
    }
    block(width: 100%, above: 0pt, below: 0pt, [#h(21pt)以上4项限4000字以内，且不得超过5页A4版面。])
  }
  if empty {
    block(width: 100%, height: 577.7pt, breakable: false, stroke: .5pt,
      inset: (x: 5.5pt, y: 7.5pt), above: 0pt, below: 0pt, inside)
    pagebreak()
    block(width: 100%, height: 62.9pt, stroke: .5pt, above: 0pt, below: 0pt)
  } else {
    block(width: 100%, breakable: true, stroke: .5pt, inset: (x: 5.5pt, y: 7.5pt),
      above: 0pt, below: 0pt, inside)
  }
  v(8pt)
  block(width: 100%, inset: (x: 9.1pt), above: 0pt, below: 0pt,
    text(font: zh-sans)[注：活页中不得直接或间接透露个人相关背景材料，否则取消申报资格。])
}
