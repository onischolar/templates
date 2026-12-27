#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let keys = ("topic-statement","rationale","body","innovation","outcomes","bibliography")
  let labels = ("1. [选题说明]","2. [选题依据]","3. [研究内容]","4．[创新之处]","5．[预期成果]","6．[参考文献]")
  let prompts = (
    [选题所研究的具体问题、研究视角和核心概念（300字以内）。],
    [国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究特别是省社科规划同类项目的独到学术价值和应用价值。],
    [课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）],
    [在学术观点、研究方法等方面的特色和创新。],
    [成果形式、宣传转化及预期学术价值和社会效益等。（略写）],
    [开展本课题研究的主要中外参考文献。（略写）],
  )
  let slot(k) = slots.at(k, default: [])
  let filled(v) = v != none and v != [] and v != [ ] and v != ""
  let blank = not keys.any(k => filled(slot(k)))
  let category = (major: "重点项目", general: "一般项目").at(meta.at("project_category", default: ""), default: "")
  set document(title: meta.title, author: ())
  // Electronic panels are A4, as in the attachment; A3 saddle printing is imposition.
  set page(paper: "a4", margin: (left: 64pt, right: 58pt, top: 112pt, bottom: 96pt),
    footer-descent: 8.3%, footer: context {
      let n = counter(page).get().first()
      pad(left: if calc.odd(n) {314pt} else {16pt}, text(font: zh-serif, size: 12pt)[—#(n)—])
    })
  set text(font: zh-serif, lang: "zh", size: 12pt, top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 10pt, spacing: 10pt, justify: true)
  set heading(numbering: "1.1")
  show heading: set text(size:12pt,font: zh-sans)
  show heading: set block(above: 10pt, below: 10pt, sticky: true)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  block(above: 0pt, below: 0pt, height: 24.6pt, pad(left: 22pt, text(font: zh-sans, size: 16pt, top-edge: 16pt)[附件 #("2")]))
  let entry(w1, w2, label, value) = table(
    columns: (w1, w2), rows: (28.8pt,), inset: 0pt, align: center + horizon, stroke: .9pt,
    label, value,
  )
  layout(size => {
    grid(columns: (179.6pt, 109.8pt, 183pt), align: top,
      entry(83.7pt, 95.9pt, [项目登记号], []), [], entry(81.3pt, 101.7pt, [项目类别], category))
  })
  v(30.6pt)
  block(above: 0pt, below: 0pt, height: 32.6pt, width: 100%,
    pad(right: 17.3pt, align(center + top, text(font: zh-serif, weight: "bold", size: 18pt, top-edge: 18pt)[云南省哲学社会科学规划社会智库项目论证活页])))
  block(above: 0pt, below: 0pt, width: 100%, stroke: .5pt, sticky: true,
    inset: (x: 5.4pt, y: 8.35pt), text(font: zh-sans, size: 15pt, top-edge: 15pt)[项目名称：#meta.title])
  let body = {
    if blank {
      block(above: 0pt, below: 15pt)[
        #set text(size: 10.5pt, top-edge: 10.5pt, weight: "bold")
        #par(leading: 20.7pt, spacing: 20.7pt, justify: true)[#h(31.6pt, weak:false)本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。本表与《申请书》表二内容一致，总字数不超过7000字。]
      ]
    }
    for (i,k) in keys.enumerate() {
      let title = text(weight: "bold", labels.at(i))
      let data = slot(k)
      if blank {
        par(first-line-indent: (amount: 25.4pt, all: true), justify: true)[#title #h(8pt) #prompts.at(i)]
      } else {
        block(above: 0pt, below: 10pt, sticky: filled(data), pad(left: 25.4pt,title))
        if filled(data) {
          if k == "bibliography" {render-bib(data)} else {data}
        }
      }
    }
  }
  block(width: 100%, above: 0pt, below: 0pt, breakable: not blank,
    height: if blank {480.1pt} else {auto},
    inset: (x: 5.4pt, top: 17.8pt, bottom: 12pt),
    stroke: (left: .5pt, right: .5pt, bottom: .5pt), body)
  if blank { pagebreak(weak: true) } else { v(12pt) }
  pad(left: 31.6pt, [
    #set text(font: zh-kai, size: 10.5pt, top-edge: 10.5pt)
    #set par(leading: 20.7pt, spacing: 20.7pt)
    说明：1.活页文字表述中不得出现任何可能透露申请人身份的信息。

    #text("2. “项目登记号”不需要填写，“项目类别”中填写“重点项目”或“一般项目”。")

    3.项目名称要与《申请书》一致，一般不加副标题。

    4.本表须用A3纸双面印制中缝装订，排版一般不超过8个A4版面，各级标题可用黑体字。
  ])
}
