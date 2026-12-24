#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let val(k, d: "") = meta.at(k, default: d)
  let sl(k) = slots.at(k, default: [])
  let roman = latin-serif.slice(0, 2)
  let song = roman + zh-serif
  let hei = roman + zh-sans
  let kai = roman + zh-kai
  let tx(c, s: 12pt, f: song, wt: "regular") = {
    text(font: f, size: s, top-edge: s, bottom-edge: 0pt, weight: wt, c)
  }
  set document(title: val("title"), author: ())
  set page(paper: "a4", margin: (top: 53.85pt, bottom: 59.55pt, left: 45.1pt, right: 38.85pt), header: none, footer: none)
  set text(font: song, size: 12pt, lang: "zh", region: "CN", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 8pt, spacing: 8pt, justify: true, first-line-indent: (amount: 19.1pt, all: true))
  show heading: hd => block(width: 100%, sticky: true, above: 8pt, below: 8pt, {
    set par(first-line-indent: 0pt, justify: false)
    tx(hd.body, wt: "bold")
  })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): f => context {
    if f.placement == none { block(above: 20pt, below: 20pt, f) }
    else { set place(clearance: calc.max(20pt, place.clearance.to-absolute())); f }
  }
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  v(2.65pt)
  block(width: 100%, sticky: true, above: 0pt, below: .65pt,
    align(center, tx([湖北省教育科学规划课题论证活页], s: 22pt, f: hei)))
  let dims = (46.5pt, 198.4pt, 69.5pt, 72.3pt, 117.3pt)
  let outcome(i, k) = str(val("result_" + str(i) + "_" + k))
  let rows = range(1, 6).map(i => {
    let fields = ("name", "type", "level", "date").map(k => outcome(i, k))
    (if fields.any(v => v != "") { str(i) } else { "" }, ..fields)
  })
  let name = val("title")
  let top-table = block(width: 504pt, above: 0pt, below: 0pt, sticky: true, breakable: false, {
    let field(c, w, min: 28.85pt, a: center + horizon) = context {
      let height = calc.max(min, measure(c, width: w - 11pt).height + 11pt)
      block(width: w, height: height, above: 0pt, below: 0pt, inset: (x: 5.5pt, y: 5.5pt), align(a, c))
    }
    let title-row = {
      set par(first-line-indent: 0pt, justify: false, leading: 8pt)
      [#tx([课题名称：], s: 15pt, f: hei)#tx(name, s: 15pt)]
    }
    set text(size: 10.5pt, top-edge: 10.5pt)
    let heads = ([序号], [成果名称], [成果形式], [成果等级], [完成时间])
    table(columns: dims, inset: 0pt, stroke: .5pt, align: left + top,
      table.cell(colspan: 5, context {
        let height = calc.max(42.1pt, measure(title-row, width: 493pt).height + 21pt)
        block(width: 504pt, height: height, above: 0pt, below: 0pt,
          inset: (left: 5.45pt, right: 5.5pt, top: 14.25pt), title-row)
      }),
      table.cell(colspan: 5, block(width: 504pt, height: 42.1pt, above: 0pt, below: 0pt,
        inset: (top: 14.25pt), align(center + top, tx([预期研究成果], s: 15pt, f: hei)))),
      ..heads.enumerate().map(((i, c)) => field(c, dims.at(i), min: 28.8pt)),
      ..rows.enumerate().map(((r, values)) => values.enumerate().map(((i, c)) => {
        field(c, dims.at(i), min: if calc.even(r) { 28.9pt } else { 28.8pt },
          a: if i == 1 { left + top } else { center + horizon })
      })).flatten(),
    )
  })
  let prompt(k, label, hint, line2: none) = {
    let c = sl(k)
    block(width: 100%, sticky: c != [], above: 8pt, below: 8pt, {
      set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
      grid(columns: (19.1pt, 79.4pt, 1fr), gutter: 0pt, align: left + top,
        [], tx(label, wt: "bold"), if line2 == none { hint } else { [#hint#linebreak()#line2] })
    })
    if k == "bibliography" and c != [] {
      render-bib(c, size: 12pt, leading: 8pt, entry-spacing: 8pt, hanging-indent: 19pt)
    } else { c }
  }
  let narrative = {
    block(width: 100%, sticky: true, above: 0pt, below: 9.25pt, {
      set par(first-line-indent: 0pt, leading: 10.3pt, justify: true)
      h(21.05pt)
      tx([本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。本表与《申请书》表二和表三内容一致，总字数不超过7500字。], s: 10.5pt, wt: "bold")
    })
    prompt("topic-basis", [1. \[选题依据\]], [国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究的独到学术价值和应用价值。])
    prompt("body", [2. \[研究内容\]], [课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。], line2: [（框架思路要列出提纲或目录）])
    prompt("innovation", [3. \[创新之处\]], [在学术观点、研究方法等方面的特色和创新。])
    prompt("outcomes", [4. \[预期成果\]], [成果形式、宣传转化及预期学术价值和社会效益等。（略写）])
    prompt("research-basis", [5. \[研究基础\]], [综述前期相关研究的核心观点，不得简单罗列研究成果。（500字以内）])
    prompt("bibliography", [6. \[参考文献\]], [开展本课题研究的主要中外参考文献。（略写）])
  }
  pad(left: 3.7pt, right: 3.7pt, {
    top-table
    context {
      let h = measure(narrative, width: 493.1pt).height
      let nominal = calc.max(0pt, 608pt - measure(top-table, width: 504pt).height)
      let short = h + 19.2pt <= nominal
      block(width: 504pt, height: if short { nominal } else { auto }, breakable: not short,
        above: 0pt, below: 0pt, stroke: (x: .5pt, bottom: .5pt),
        inset: (x: 5.45pt, top: 13.7pt, bottom: 6.5pt), align(left + top, narrative))
    }
  })
  block(width: 100%, above: 4.85pt, below: 0pt, inset: (left: 37.25pt), {
    set text(overhang: false)
    set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
    [#h(.01pt)（#tx([填表说明：], f: kai, wt: "bold")本表供匿名评审使用。填写时，不得出现课题申请人和课题组成员的姓名、]
    parbreak()
    [单位名称等信息，统一用×××、××××××代替。否则，一律不得进入评审程序。）]
  })
}
