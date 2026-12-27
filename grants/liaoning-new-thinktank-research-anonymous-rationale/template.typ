#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (top: 103pt, left: 85.1pt, right: 56.6pt, bottom: 76pt),
    footer-descent: 35%, footer: context {
      let n = counter(page).get().first()
      let odd = not calc.even(n)
      let dash = box(width: 7.7pt, move(dy: -2.8pt, line(length: 7.7pt, stroke: .5pt)))
      move(dx: if odd { 399pt } else { 1.5pt }, dy: 0pt,
        box(dash + h(3pt) + text(font: latin-serif, size: 9pt, str(n)) + h(3pt) + dash))
    })
  set text(font: (latin-serif,zh-serif).flatten(), size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 7.9pt, spacing: 7.9pt, first-line-indent: 0pt, justify: false)
  set heading(numbering:"1.1")
  show std.heading: set text(size:12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption.where(position: top): c => block(sticky: true, c)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let g(k) = slots.at(k, default: [])
  let has(x) = x != [] and x != none and x != [ ]
  place(top + left, dy: 0pt, text(font: zh-sans, size: 16pt, top-edge: 16pt)[附件 2])
  place(top + left, dy: 34.55pt, table(
    columns: (69.8pt, 71.9pt), rows: (26.2pt, 26.3pt), stroke: .5pt, align:center+horizon,
    text(font:zh-sans,size:14pt)[申报年份], text(font:zh-serif,weight:"bold",size:14pt)[2026 年],
    text(font:zh-sans,size:14pt)[课题编号], [],
  ))
  place(top + center, dx: -14.25pt, dy: 104.2pt,
    text(font: zh-serif, size:22pt, top-edge:22pt, weight:"bold")[辽宁省决策咨询和新型智库专项研究课题])
  place(top + center, dx: -14.25pt, dy: 144.6pt,
    text(font: zh-serif, size:22pt, top-edge:22pt, weight:"bold")[活  页])
  v(184.6pt)
  let topic-line = {
    set text(font:zh-sans,size:16pt,top-edge:16pt)
    set par(leading:14pt,spacing:14pt)
    [课题名称：#meta.title]
  }
  block(width:100%,above:0pt,below:0pt,topic-line)
  v(23pt)
  block(width:454pt,above:0pt,below:0pt,sticky:true, {
    set text(size:14pt,top-edge:14pt)
    set par(leading:6pt,spacing:6pt)
    [#h(32pt)说明：本表供专家匿名评审使用。填写时，不得出现课题申报人和#linebreak()
    课题组成员的姓名、单位名称等信息，统一用×××代表。报送宋体、小四、#linebreak()
    A4 纸 *PDF 电子文档*。]
  })
  let title(t) = block(width: 100%, above: 0pt, below: 7.35pt, sticky: true,
    inset:(left:30.1pt,top:0pt), text(font:zh-sans,size:15pt,top-edge:15pt,t))
  let list(xs) = {
    set text(size:14pt, top-edge:14pt)
    set par(leading:15.85pt,spacing:15.85pt)
    for (i,x) in xs.enumerate() { [#(i+1).#x]; if i < xs.len() - 1 {parbreak()} }
  }
  let hint = align(right,pad(right:27.5pt,text(size:12pt,top-edge:12pt)[（纸面不敷，可另加页）]))
  let tshape(h,c) = context {
    let size = measure(c,width:442.6pt).height + 10pt
    let fit = h >= size
    block(width:453.6pt, height:if fit{h}else{auto}, breakable:not fit, stroke:.5pt,
      inset:(x:5.5pt,y:5pt),above:0pt,below:0pt,c)
  }
  v(14.9pt)
  title([一、选题依据])
  let basis = g("topic-basis")
  context {
    let extra = calc.max(0pt, measure(topic-line,width:453.6pt).height - 16pt)
    tshape(324.5pt - extra,{
      list(([本课题选题目的、意义；],[国家与辽宁省相关政策制定概况。]))
      if has(basis) { v(14pt);basis;v(12pt) } else { v(calc.max(0pt,239pt - extra)) }
      hint
    })
  }
  pagebreak(weak:true)
  v(4pt)
  title([二、研究设计])
  let design = g("body")
  let bib = (slots.at("bibliography", default: none) not in (none, [], [ ]))
  tshape(567.3pt,{
    list(([课题研究的基本内容和重点难点；],[课题研究的基本思路与技术路线；],
      [课题研究的主要方法和研究资料来源；],[课题的调研方案设计；],[切实可行的对策建议。]))
    if has(design) { v(14pt);design }
    if bib { block(above:12pt,below:0pt,render-bib(g("bibliography"))) }
  })
  v(7.1pt)
  hint
  v(10pt)
  block(width:100%, breakable:false, above:0pt,below:0pt,
    text(font:zh-sans,size:12pt,top-edge:12pt)[注：请勿在《评审活页》中透露申报人或申报课题组信息。])
}
