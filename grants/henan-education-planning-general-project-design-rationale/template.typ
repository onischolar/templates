#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let title = meta.at("title", default: "")
  let hei = latin-serif.slice(0, 2) + zh-sans
  set document(title: title, author: ())
  set page(paper: "a4", margin: (left: 70pt, right: 65pt, top: 95pt, bottom: 102pt), numbering: none)
  set text(font: zh-fangsong, size: 14.06pt, lang: "zh", fill: black, top-edge: 14.06pt, bottom-edge: 0pt, overhang: false)
  set par(leading: 5.38pt, spacing: 0pt, justify: false)
  set heading(numbering: none)
  show std.heading: set text(size:14.06pt)
  set table(align: left + top,stroke:(_,y)=>(top:if y==0{.9pt}else{none},bottom:if y==0{.5pt}else{none}))
  show heading: set block(sticky: true)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { set block(above: gap, below: gap);it }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  let ink(t, font: zh-fangsong, size: 14.06pt, weight: "regular") = text(t, font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
  let source-line(t, w) = context {
    let b = box(t)
    let a = measure(b).width
    if a > w { scale(x: w / a * 100%, y: 100%, reflow: true, origin: top + left, b) }
    else { b }
  }
  let at(x, y, b) = place(top + left, dx: x, dy: y, b)
  let heading-band(w, label) = block(width: w, height: 15pt, above: 0pt, below: 0pt, align(center + top, ink(label, font: hei, size: 15pt)))
  let note1 = (
    "文本提示：1.活页文字表述中不得直接或间接透露个人信息或相",
    "关背景资料，否则取消参评资格。2.课题名称须与《申请书》一致，",
    "一般不加副标题。已取得的相关研究成果只填成果名称、成果形式（如",
    "论文、著作、研究报告等）和作者排序，不得填写作者姓名、单位、",
    "刊物或出版社名称、发表时间或刊期等。3.左上角登记号由省教科规",
    "划办编写，申请人不填写。",
  )
  block(width: 100%, height: 289.3pt, above: 0pt, below: 0pt, breakable: false, {
    at(6.56pt, 5.87pt, ink("附件 2", font: hei, size: 15.96pt))
    at(1.11pt, 34.4pt, table(columns: (65.39pt, 92.16pt), rows: (30.9pt,), stroke: 0.71pt, inset: (left: 10.3pt, top: 5.9pt, bottom: 0pt, right: 0pt), align: left + top, ink("登记号", size: 15pt), []))
    for (i, t) in ("河南省教育科学“十五五”规划2026 年度一般课题", "设计论证活页").enumerate() {
      at(6.8pt, (81.72pt, 115.2pt).at(i), box(width: 451pt, align(center, source-line(ink(t, font: zh-serif, size: 21.94pt, weight: "bold"), 451pt))))
    }
    for (i, t) in note1.enumerate() {
      let x = if i == 0 { 36.7pt } else { 6.56pt }
      at(x, 157.88pt + i * 19.44pt, source-line(ink(t, size: 15pt), 459pt - x))
    }
  })
  pad(left: 6.56pt, block(width: 441.64pt, above: 0pt, below: 0pt, breakable: false,
    grid(columns: (119.14pt, 322.5pt), align: left + top,
      source-line(ink("课题名称（必填）：", font: hei), 119.14pt),
      block(width: 100%, above: 0pt, below: 0pt, inset: (bottom: 1.44pt), stroke: (bottom: 0.6pt), align(left + top, if title == "" { box(height: 14.06pt) } else { ink(title) })),
    )
  ))
  v(15.56pt)
  pad(left: 7.9pt, heading-band(447.9pt, "课题设计论证"))
  v(22.14pt)
  let guide1 = (
    (33.5pt, 20.24pt, "本表与《申请书》表五“课题设计论证”内容一致，不超过5000 字。"),
    (33.5pt, 42pt, "（一）选题依据：本课题的概念界定、国内外相关研究状况、选题意"),
    (5.4pt, 57pt, "义和研究价值等。"),
    (33.5pt, 72pt, "（二）目标内容：本课题的研究对象、研究目标、研究内容、重点"),
    (5.4pt, 87pt, "难点等。"),
    (33.5pt, 102pt, "（三）方法过程：本课题研究的基本思路、具体研究方法和研究计划等。"),
    (33.5pt, 117pt, "（四）拟创新点：本课题在学术观点、研究方法、实践对策等方面"),
    (5.4pt, 132pt, "的特色和创新。"),
    (33.5pt, 147pt, "（五）预期成果：本课题最终成果形式及预期社会效益等。"),
    (33.5pt, 162pt, "（六）参考文献：本课题研究的主要参考文献（限填10 项）。"),
  )
  let guide2 = (
    (33.1pt, 14.75pt, "本表与《申请书》表六“课题研究的基础和条件”主要内容一致，"),
    (5.1pt, 33.8pt, [填写时请注意#ink("有关匿名", size: 15pt)的文本提示，不超过2000 字。]),
    (33.1pt, 52.3pt, "（一）研究基础：1.课题主持人的主要学术简历及在相关研究领域"),
    (5.1pt, 70.4pt, "的学术积累和贡献等；2.主要参与者的学术背景和研究经验、组成结构"),
    (5.1pt, 88.7pt, "（如职务、专业、年龄）等。"),
    (33.1pt, 106.8pt, "（二）保障条件：完成本课题研究的时间保证、资料设备、经费支"),
    (5.1pt, 124.9pt, "持及所在单位的科研氛围。"),
  )
  let part(rows, w) = context {
    align(left + top, {
      set text(bottom-edge:-5.6pt)
      set par(leading:0pt,spacing:5.38pt)
      for (k, label) in rows {
        let raw = s(k)
        if (if k == "bibliography" { (slots.at("bibliography", default: none) not in (none, [], [ ])) } else { measure(block(width: w, raw)).height > 0.1pt }) {
          block(sticky: true, above: 0pt, below: 5.38pt, ink(label, font: hei))
          if k == "bibliography" { render-bib(raw) } else { raw }
        }
      }
    })
  }
  let frame(w, guide, divider, minimum, rows) = context {
    let content-width = w - 10.2pt
    let data = part(rows, content-width)
    let data-height = measure(block(width: content-width, data)).height
    block(width: w, above: 0pt, below: 0pt, breakable: true, stroke: 0.96pt, {
      block(width: w, height: divider, above: 0pt, below: 0pt, breakable: false, stroke: (bottom: 0.48pt), {
        for (x, y, t) in guide { at(x, y - 14.06pt, source-line(ink(if repr(t).starts-with("\"（") { [#h(0.01pt)#t] } else { t }), w - x - 4pt)) }
      })
      if data-height > 0.1pt {
        v(5.1pt)
        pad(x: 5.1pt, data)
        v(calc.max(7pt, minimum - divider - 5.1pt - data-height))
      } else { v(minimum - divider) }
    })
  }
  pad(left: 7.9pt, frame(447.9pt, guide1, 171.5pt, 263.5pt, (
    ("rationale", "（一）选题依据"), ("body", "（二）目标内容"), ("methods", "（三）方法过程"),
    ("innovation", "（四）拟创新点"), ("outcomes", "（五）预期成果"), ("bibliography", "（六）参考文献"),
  )))
  block(width: 100%, height: 0pt, above: 0pt, below: 0pt, at(6.56pt, 0.68pt, ink("注：本栏可加页。", font: zh-kai, size: 11.99pt)))
  pagebreak(weak: true)
  v(6.46pt)
  pad(left: 4.5pt, heading-band(454.7pt, "完成课题的可行性分析"))
  v(9.74pt)
  pad(left: 4.5pt, frame(454.7pt, guide2, 133.7pt, 565pt, (("research-foundation", "（一）研究基础"), ("support-conditions", "（二）保障条件"))))
  block(width: 100%, height: 0pt, above: 0pt, below: 0pt, at(30.7pt, 3.18pt, ink("注：本栏可加页。", font: zh-kai, size: 11.99pt)))
}
