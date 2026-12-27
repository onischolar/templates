#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (top: 77pt, left: 65.5pt, right: 65.5pt, bottom: 83pt),
    footer-descent: 12%, footer: align(center, text(font: zh-fangsong, size: 14pt,
      context [—#counter(page).display("1")—])))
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
  let body = g("body")
  let research = g("research-basis")
  let has-bib = (slots.at("bibliography", default: none) not in (none, [], [ ]))
  let blank = not (has(body) or has(research) or has-bib)
  place(top + left, dx: -16.5pt, text(font: zh-sans, size: 16pt, top-edge: 16pt)[附件 3])
  for (i, line) in ([国家知识产权局软科学研究项目], [论证表]).enumerate() {
    place(top + center, dx: -28.2pt, dy: 22pt + i * 28pt,
      text(font: zh-serif, weight: "bold", size: 22pt, top-edge: 22pt, line))
  }
  v(107.25pt)
  block(width: 100%, stroke: .5pt, above: 0pt, below: 0pt, breakable: not blank, {
    block(above: 0pt, below: 0pt, sticky: true, inset: (left: 5.5pt, right: 5.5pt, top: 6pt, bottom: 6pt), {
      set text(font: zh-sans, size: 15pt, top-edge: 15pt)
      set par(leading: 13pt, spacing: 13pt)
      [课题名称：]
      if has(meta.title) { meta.title }
    })
    line(length: 100%, stroke: .5pt)
    block(width: 100%, inset: (left: 5.5pt, right: 5.5pt, top: 6pt, bottom: 5pt), above: 0pt, below: 0pt, {
      {
        set par(first-line-indent: (amount: 28pt, all: true))
        [本表参照以下提纲撰写，除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过5000字。]
      }
      v(14pt)
      block(sticky: has(body), above: 0pt, below: 14pt, [#h(28pt)一、研究方案])
      body
      block(sticky: has(research), above: 0pt, below: 0pt, [#h(28pt)二、研究基础])
      research
      if has-bib { block(above: 14pt, below: 0pt, render-bib(g("bibliography"))) }
      if blank { v(271pt) } else { v(14pt) }
      align(right)[（可加页）]
    })
  })
  v(10pt)
  block(width: 100%, inset: (x: 24.5pt), breakable: false, above: 0pt, below: 0pt, {
    set text(font: zh-kai, size: 10.5pt, top-edge: 10.5pt)
    set par(leading: 8.5pt, spacing: 8.5pt, first-line-indent: (amount: 42pt, all: true))
    { set par(first-line-indent: (amount: 21pt, all: true))
      [注：1.论证表中*不得直接或间接透露个人信息或相关背景资料*，否则取消参评资格。] }
    parbreak()
    [2.课题名称要与《申请书》一致。相关研究成果只填名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，*不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等*。申请人承担的在研项目、与本课题无关的成果等不能作为研究基础填写。申请人的前期成果不列入参考文献。]
    parbreak()
    [3.请以 word 格式提交本表。]
  })
}
