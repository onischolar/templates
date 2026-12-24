#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let title = meta.at("title", default: "")
  let sl(k) = slots.at(k, default: [])
  let roman = latin-serif.slice(0, 2)
  let song = roman + zh-serif
  let fs = roman + zh-fangsong
  let tx(c, s: 12pt, f: fs, wt: "regular") = text(font: f, size: s, top-edge: s, bottom-edge: 0pt, weight: wt, c)
  set document(title: title, author: ())
  set page(paper: "a4", margin: (x: 46pt, top: 57pt, bottom: 58pt), header: none,
    footer-descent: 0pt, footer: context align(center, move(dy: 19pt, tx(str(counter(page).get().first()), s: 9pt, f: song))))
  set text(font: fs, size: 12pt, lang: "zh", region: "CN", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 8pt, spacing: 8pt, justify: false, first-line-indent: (amount: 21pt, all: true))
  show heading: hd => block(width: 100%, sticky: true, above: 8pt, below: 8pt, {
    set par(first-line-indent: 0pt)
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
  v(29pt)
  block(width: 100%, sticky: true, above: 0pt, below: 11pt, align(center, tx([内蒙古自治区社科规划项目课题论证活页], s: 22pt, f: song, wt: "bold")))
  block(width: 100%, above: 0pt, below: 0pt, sticky: true, stroke: .5pt, inset: (x: 6pt, y: 8pt), {
    set par(first-line-indent: 0pt)
    tx([课题名称：#title], s: 15pt, f: song)
  })
  let prompt(c, s: 12pt, wt: "regular", after: 19pt, keep: false) = {
    block(width: 100%, above: 0pt, below: after, sticky: keep, {
      set par(first-line-indent: 0pt, leading: 19pt, spacing: 19pt, justify: false)
      [#h(19pt)#tx(c, f: song, s: s, wt: wt)]
    })
  }
  let sec(k, n, name, note) = {
    prompt([#n. \[#strong(name)\] #note], after: if sl(k) != [] {8pt} else {19pt}, keep: sl(k) != [])
    if k == "bibliography" and sl(k) != [] {
      render-bib(sl(k), size: 12pt, leading: 8pt, entry-spacing: 8pt, hanging-indent: 19pt)
    } else { sl(k) }
    if sl(k) != [] { v(8pt) }
  }
  block(width: 100%, breakable: true, above: 0pt, below: 8pt,
    stroke: (x: .5pt, bottom: .5pt),
    inset: (x: 6pt, top: 19pt, bottom: 7pt), {
      prompt([本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。本表与《申请书》表二内容一致，字数控制在 4000–7000 字。], wt: "bold", after: 0pt, keep: true)
      v(55pt)
      sec("topic-explanation", 1, [选题说明], [选题所研究的具体问题、研究视角和核心概念（300字以内）。])
      sec("topic-basis", 2, [选题依据], [国内外相关研究的学术史梳理及研究动态（略写）；本课题相对于已有研究的独到学术价值和应用价值等。])
      sec("body", 3, [研究内容], [本课题的研究对象、框架、思路、重点难点、主要目标、研究计划及其可行性等。（框架思路要列出研究提纲或目录）])
      sec("innovation", 4, [创新之处], [在学术思想、学术观点、研究方法等方面的特色和创新。])
      sec("outcomes", 5, [预期成果], [成果形式、使用去向及预期社会效益等。（略写）])
      sec("research-basis", 6, [研究基础], [课题负责人前期相关代表性研究成果、核心观点及社会评价等。])
      prompt([请注意：由于本表将作为匿名评审的主要材料，因而与《申请书》表三“研究基础和条件保障”部分填写要求不同，《申请书》表三中可填写完整信息，包括个人信息；但此表格对信息填写有如下要求：前期相关代表性研究成果，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。表述中不得出现任何可能透露申请人身份的信息。], wt: "bold")
      sec("bibliography", 7, [参考文献], [开展本课题研究的主要中外参考文献。（略写）])
      prompt([请注意：申请人的前期成果不列入参考文献。], wt: "bold")
    })
  {
    set par(first-line-indent: 0pt, leading: 13pt, spacing: 7pt)
    tx([说明：1. 活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。], f: song, s: 10.5pt)
    parbreak()
    tx([2. 课题名称要与《申请书》一致，一般不加副标题。前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。], f: song, s: 10.5pt)
    parbreak()
    tx([3. 本表须用 A3 纸双面印制中缝装订。正文请用合适字号行距排版，各级标题可用黑体字。], f: song, s: 10.5pt)
  }
}
