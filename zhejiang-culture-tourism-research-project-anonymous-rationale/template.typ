#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let title = meta.at("title", default: "")
  let sl(k) = slots.at(k, default: none)
  let has(k) = sl(k) != none and sl(k) != []
  let fangsong = latin-serif.slice(0, 2) + zh-fangsong
  let song = latin-serif.slice(0, 2) + zh-serif
  let black = zh-sans + latin-sans
  let tx(c, size: 12pt, weight: "regular", font: fangsong) = text(font: font, size: size, top-edge: size, bottom-edge: 0pt, weight: weight, c)
  set document(title: title, author: ())
  set page(paper: "a4", margin: (x: 90.1pt, top: 72pt, bottom: 72pt), header: none, footer: none)
  set text(size: 12pt, font: fangsong, top-edge: 12pt, bottom-edge: 0pt, lang: "zh", region: "CN")
  set par(leading: 8pt, spacing: 8pt, first-line-indent: (amount: 24pt, all: true), justify: false)
  show heading: it => block(width: 100%, sticky: true, above: 8pt, below: 8pt, {
    set par(first-line-indent: 0pt)
    tx(it.body, font: black, weight: "bold")
  })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    if it.placement == none { block(above: 20pt, below: 20pt, it) }
    else { set place(clearance: calc.max(20pt, place.clearance.to-absolute())); it }
  }
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  v(18.2pt)
  block(width: 100%, sticky: true, above: 0pt, below: 22.5pt, align(center, tx([科研项目论证活页], size: 22pt, font: song, weight: "bold")))
  block(width: 100%, sticky: true, above: 0pt, below: 5.8pt, {
    set par(first-line-indent: 0pt)
    tx([课题名称：#title], size: 14pt, font: black)
  })
  let prompt(c) = block(width: 100%, sticky: true, above: 0pt, below: 8pt, {
    set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
    c
  })
  let part(k, index, name, hint) = {
    prompt([#tx([#index.#name], weight: "bold")#hint])
    if has(k) {
      if k == "bibliography" {
        render-bib(sl(k), size: 12pt, leading: 8pt, entry-spacing: 8pt, hanging-indent: 20pt)
      } else { sl(k) }
      v(8pt)
    }
  }
  let narrative = {
      prompt(tx([本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，#linebreak()排版清晰。], weight: "bold"))
      part("topic-basis", 1, [选题：], [本项目国内外研究现状述评；选题的意义。])
      part("body", 2, [内容：], [本项目研究的基本思路和方法，主要观点或基本内容。])
      part("innovation", 3, [创新之处：], [在学术思想、学术观点、研究方法等方面的特色和创新。])
      part("outcomes", 4, [预期成果：], [成果形式、使用去向及预期社会效益等。])
      part("bibliography", 5, [参考文献], [（限填 20 项）。])
  }
  context {
    let short = measure(narrative, width: 404.28pt).height <= 500.7pt
    block(width: 100%, height: if short { 511.3pt } else { auto }, breakable: not short,
      above: 0pt, below: 10.7pt, stroke: .8pt, inset: (x: 5.4pt, top: 5.2pt, bottom: 5.4pt), narrative)
  }
  block(width: 100%, above: 0pt, below: 0pt, {
    set par(first-line-indent: 0pt, leading: 19.2pt)
    [注：本材料不得出现申报人个人及部门信息，否则取消资格。论证不得超过#linebreak()5000 字。]
  })
}
