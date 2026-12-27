#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  set document(title: meta.title, author: ())
  set page(paper: "a4", margin: (top: 56.95pt, left: 45.7pt, right: 45.7pt, bottom: 57pt),
    footer-descent: 20%, footer: align(center, move(dy: 4.7pt,
      text(font: latin-serif, size: 9pt, context counter(page).display("1")))))
  set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 5.5pt, spacing: 5.5pt, first-line-indent: 0pt, justify: false)
  set heading(numbering: "1.1")
  show std.heading: set text(size:10.5pt)
  show figure.where(kind: image): it => context {
    let line = text.size + par.leading
    if it.placement == none { block(above: line, below: line, it) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); it }
  }
  let g(k) = slots.at(k, default: [])
  let has(x) = x != [] and x != [ ] and x != none
  let bs = (slots.at("bibliography", default: none) not in (none, [], [ ]))
  let sections = (
    ("topic-description","选题说明",[选题所研究的具体问题、研究视角和核心概念（300字以内）。]),
    ("research-review","相关研究情况",[国内外有关本课题所涉主题和内容的研究综述；对已有相关代表性成果及观点的分析评价，可进一步探讨、发展或突破的空间。]),
    ("body","研究总体框架和预期目标",[本课题研究拟定的总体思路、总体框架、研究路径以及拟解决的主要问题；本课题研究在解决实践问题、发展学术理论、促进学科建设等方面的预期目标；拟采用的具体研究方法、研究手段。]),
    ("innovation","创新之处",[在学术观点、研究方法等方面的特色和创新。]),
    ("expected-outcomes","预期成果",[成果形式、宣传转化及预期学术价值和社会效益等。（略写）]),
    ("bibliography","参考文献",[开展本课题研究的主要中外参考文献。（略写）]),
  )
  let empty = not bs and not sections.slice(0,5).any(s=>has(g(s.first())))
  place(top + center, dy: 4pt, text(size: 16pt, top-edge: 16pt, font: zh-sans, weight: "bold")[最高人民法院2026年度司法研究重大课题])
  place(top + center, dy: 41.5pt, text(size: 18pt, top-edge: 18pt, font: zh-serif, weight: "bold")[论证活页])
  v(78pt)
  let boxbody = {
    block(width: 100%, sticky: true, inset: (left: 5.5pt, right: 5.5pt, top: 6.8pt, bottom: 9.9pt), above: 0pt, below: 0pt, {
      set text(font: zh-sans, size: 15pt, top-edge: 15pt)
      [课题名称：#meta.title]
    })
    line(length: 100%, stroke: .5pt)
    block(width: 100%, above: 0pt, below: 0pt, inset: (x: 5.5pt, top: 13.5pt, bottom: 6pt), {
      let intro = text(weight: "bold")[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。本表与《申请书》内容一致，总字数不超过5000字。]
      let mark(i,t) = text(size: 12pt, top-edge: 12pt, weight: "bold")[#(i+1). \[#t\]]
      if empty {
        let at(x,y,txt) = place(top + left, dx:x, dy:y, txt)
        at(21pt, 2pt, text(weight:"bold")[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，])
        at(0pt, 33.2pt, text(weight:"bold")[排版规范。本表与《申请书》内容一致，总字数不超过5000字。])
        at(21pt, 57pt, [#mark(0,"选题说明") #h(4pt)选题所研究的具体问题、研究视角和核心概念（300字以内）。])
        at(23.9pt, 82.6pt, [#mark(1,"相关研究情况") #h(4pt)国内外有关本课题所涉主题和内容的研究综述；对已有相关代表性成果及观点的])
        at(118.4pt, 131pt, [分析评价，可进一步探讨、发展或突破的空间。])
        at(23.9pt, 170.2pt, [#mark(2,"研究总体框架和预期目标") #h(4pt)本课题研究拟定的总体思路、总体框架、研究路径以及拟解决的主要])
        at(118.4pt, 218.6pt, [问题；本课题研究在解决实践问题、发展学术理论、促进学科建设等方面的预期目])
        at(118.4pt, 265.4pt, [标；拟采用的具体研究方法、研究手段。])
        for (i,(_,t,guide)) in sections.enumerate().slice(3) {
          at(19pt, 299.1pt + (i - 3) * 20pt, [#mark(i,t) #h(4pt)#guide])
        }
        v(366pt)
      } else {
        block(above: 0pt, below: 11pt, sticky: true, {
          set par(leading: 20.7pt, spacing: 20.7pt, first-line-indent: (amount: 21pt, all: true))
          intro
        })
      for (i,(k,t,guide)) in sections.enumerate() {
        let b = if k=="bibliography" { if bs { render-bib(g(k)) } else { [] } } else { g(k) }
        let label = mark(i,t)
        if has(b) {
          block(width: 100%, above: 3pt, below: 6pt, sticky: true, [#h(20pt)#label#if i == 0 {[（300字以内）]}])
          b
        } else {
          block(width: 100%, above: 0pt, below: 5pt, pad(left: 20pt)[#label#h(5pt)#guide])
        }
      }
      }
    })
  }
  if empty {
    block(width: 100%, height: 644.5pt, breakable: false, stroke: .5pt, above: 0pt, below: 0pt, boxbody)
    pagebreak()
    block(width: 100%, height: 71.7pt, breakable: false, stroke: .5pt, above: 0pt, below: 0pt)
  } else {
    block(width: 100%, breakable: true, stroke: .5pt, above: 0pt, below: 0pt, boxbody)
  }
  v(9.5pt)
  block(width: 100%, breakable: false, above: 0pt, below: 0pt, {
    set text(font: zh-kai, size: 10.5pt, top-edge: 10.5pt)
    set par(leading: 20.7pt, spacing: 20.7pt)
    [说明： 1.活页文字表述中不得出现任何可能透露申请人身份的信息。]
    parbreak()
    [#h(36pt)2.课题名称要与《申请书》一致，一般不加副标题。]
  })
}
