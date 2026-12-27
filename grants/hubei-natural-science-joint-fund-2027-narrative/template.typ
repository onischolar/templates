#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let slot(k) = slots.at(k, default: [])
  let has(k) = slot(k) not in (none, [], [ ])
  let blind = meta.at("is_blind", default: false)
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let name(a) = a.at("name", default: "")
  let black = rgb("#000000")
  set document(title: meta.at("title", default: ""), author: ())
  set page(paper: "a4", margin: (left: 79.4pt, right: 73.7pt, top: 112.9pt, bottom: 99.25pt),
    footer-descent: 0pt,
    footer: context place(top + right, dy: 12.51pt,
      text(font: latin-serif, size: 14pt, top-edge: 1em, bottom-edge: 0pt,
        str(counter(page).get().first()))))
  set text(font: zh-fangsong, lang: "zh", region: "CN", size: 16pt, fill: black, top-edge: 16pt, bottom-edge: 0pt, overhang: false)
  set par(leading: 14pt, spacing: 14pt, first-line-indent: (amount: 32pt, all: true), justify: false)
  set heading(numbering: none)
  show std.heading: set text(size:16pt)
  show heading: h => {
    set par(first-line-indent: 0pt)
    block(width: 100%, sticky: true, above: 14pt, below: 14pt, text(font: zh-sans, h))
  }
  show figure.where(kind: image): set block(above: 30pt, below: 30pt)
  show figure.where(kind: image): it => {
    show grid: g => block(above: 0pt, below: 0pt, breakable: false, sticky: true, g)
    it
  }
  show figure.caption.where(kind: table): set block(sticky: true)
  set table(align: left + top, stroke: .5pt, inset: 4pt)
  show table.cell: set par(justify: false, first-line-indent: 0pt)
  show raw.where(block: true): oni-raw-block
  let prompts = (
    ([1.研究目的及意义。], [重点阐述该项目面向所申报联合基金涉及的地区、行业或企业创新发展需要提出的关键科学问题，分析国内外研究现状及发展动态，阐明该项目研究的创新性和科学价值（1000 字以内）。（可附主要参考文献目录不超过 15 篇，不计入字数统计）]),
    ([2.研究内容及实现方案。], [请写明研究思路和框架，主要研究方法（3000 字以内）。]),
    ([3.年度研究工作计划及预期成果目标（], [1000 字以内）。]),
    ([4.工作基础和条件。], [该项目的前期工作基础及现有的科研环境、仪器设备等（500 字以内），依托单位对该项目前期支持情况（单位内部科研项目、经费及相关政策支持等，500 字以内），依托基础研究类创新平台简介（500 字以内）。]),
    ([5.研究队伍的素质和创新潜力。], [请简要说明研究队伍组成，简介主要骨干的研究方向、在团队中的分工和作用、已取得的代表性研究成果等（2000 字以内）。]),
  )
  let contents = (
    {
      slot("body")
      if has("bibliography") {
        parbreak()
        render-bib(slot("bibliography"), hanging-indent: 16pt)
      }
    },
    slot("research_design"),
    slot("schedule"),
    (slot("foundation"), slot("institution_support"), slot("platform")).filter(v => v not in (none, [], [ ])).join(parbreak()),
    {
      for a in authors {
        let n = name(a)
        let roles = a.at("project_task", default: "")
        let units = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(v => v != "").dedup()
        if n != "" {
          [#n#if units.len() > 0 { [（#units.join("；")）] }#if roles != "" { [：#roles] }]
          parbreak()
        }
      }
      if not blind { slot("team") }
    },
  )
  block(width: 100%, above: 0pt, below: 14pt, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    h(32pt) + text(font: zh-sans)[七、申报书正文编写提纲]
  })
  for (i, pair) in prompts.enumerate() {
    if i > 0 { v(14pt, weak: true) }
    block(width: 100%, sticky: true, above: 0pt, below: 0pt, {
      set par(first-line-indent: 0pt, justify: true)
      h(32pt) + text(font: zh-kai, pair.first()) + pair.last()
    })
    if contents.at(i) not in (none, [], [ ]) {
      block(width: 100%, above: 14pt, below: 0pt, breakable: true, contents.at(i))
    }
  }
}
