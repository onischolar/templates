#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (top: 105.15pt, left: 71.2pt, right: 72.2pt, bottom: 82pt),
    footer-descent: 15%, footer: context {
      let n = counter(page).get().first()
      let dash = box(width: 14pt, move(dy: -4pt, line(length: 14pt, stroke: .55pt)))
      move(dx: if calc.even(n) {5.5pt} else {303.6pt}, dy: -4pt,
        box(dash + h(6pt) + text(font: latin-serif, size: 14pt, str(n)) + h(6pt) + dash))
    })
  counter(page).update(5)
  set text(font: (latin-serif,zh-fangsong).flatten(), size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 18.5pt, spacing: 18.5pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: "1.1")
  show std.heading: set text(size:10.5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption.where(position: top): c => block(sticky: true, c)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let g(k) = slots.at(k, default: [])
  let has(x) = x != [] and x != none and x != [ ]
  let title(t) = block(sticky: true, width: 100%, inset:(left: 5.5pt, top: 3.5pt), above:0pt, below:11.5pt,
    text(font: zh-sans, size: 14pt, top-edge: 14pt, t))
  let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
  let form(w,h,c,notes:false) = context {
    let used = measure(c,width:w - 11pt).height + 16pt
    let short = used <= h and not notes
    block(width:w, height:if short{h}else{auto}, breakable:not short, stroke:.5pt,
      inset:(x:5.5pt,y:8pt), above:0pt,below:0pt,c)
  }
  let tip(t) = block(sticky: true, above:0pt,below:0pt,{
    set par(first-line-indent:0pt)
    [#h(32pt)#t]
  })
  title([四、团队优势])
  let team = g("team-strengths")
  form(451.9pt,435.5pt,{
    let add = text(size:12pt,top-edge:12pt)[（纸面不敷，可另加页）]
    if has(team) {
      team
      v(6pt)
      align(right, add)
    } else {
      v(26pt)
      tip([课题负责人及其团队在该领域的优势。])
      v(347pt)
      align(right, add)
    }
  })
  pagebreak(weak: true)
  title([五、研究设计])
  let body = g("body")
  let bib = (slots.at("bibliography", default: none) not in (none, [], [ ]))
  form(444.8pt,576.5pt,{
    tip([1、课题研究背景；2、课题研究的基本内容和重点难点；3、课题研究的基本思路和方法；4、课题研究的前期基础和资料准备；5、课题研究报价及主要费用组成。])
    if has(body) { v(14pt); body; }
    if bib { block(above: 14pt, below: 0pt, render-bib(g("bibliography"))) }
  },notes:has-note(body))
  pagebreak(weak: true)
  title([六、研究进度与成果形式])
  set table(stroke:.5pt, inset:(x: 5.5pt, y: 4.5pt))
  block(width:451.9pt, above:0pt,below:0pt, {
    table(
      columns:(213pt,238.9pt),
      rows:(31.3pt,auto),
      align:(left+top, left+top),
      table.header(
        align(center+horizon,text(font:zh-fangsong,size:14pt,top-edge:14pt)[完成时间]),
        align(center+horizon,text(font:zh-fangsong,size:14pt,top-edge:14pt)[最终成果形式]),
      ),
      block(width:100%, above:0pt, below:0pt, {
        if has(g("completion-time")){g("completion-time")}else{v(91.6pt)}
      }),
      block(width:100%, above:0pt, below:0pt, {
        if has(g("deliverable-format")){g("deliverable-format")}else{v(91.6pt)}
      }),
    )
  })
}
