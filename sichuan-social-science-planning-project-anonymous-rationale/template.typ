#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let annual = meta.at("project_mode", default: "annual") == "annual"
  let title = meta.at("title", default: "")
  let sl(k) = slots.at(k, default: [])
  let roman = latin-serif.slice(0, 2)
  let song = roman + zh-serif
  let fs = roman + zh-fangsong
  let tx(c, s: 12pt, f: fs, wt: "regular") = {
    text(font: f, size: s, top-edge: s, bottom-edge: 0pt, weight: wt, c)
  }
  set document(title: title, author: ())
  set page(paper: "a4", margin: (x: if annual { 71pt } else { 56.7pt }, top: if annual { 67.6pt } else { 72pt }, bottom: if annual { 63pt } else { 72pt }), header: none,
    footer-descent: 0pt, footer: if annual {
      context align(center, move(dy: 23.75pt, tx(str(counter(page).get().first()), s: 9pt, f: song)))
    } else { none })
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
  if annual {
    block(width: 100%, sticky: true, above: 0pt, below: 13.05pt, {
      set par(first-line-indent: 0pt)
      text(font: song, size: 15pt, top-edge: 12.95pt, weight: "bold")[附件 2]
    })
    let code-box(w, lw, label, code) = {
      set text(font: song, size: 10.5pt, top-edge: 10.5pt)
      set par(first-line-indent: 0pt, justify: false, leading: 4pt)
      table(columns: (lw,w - lw), stroke: .8pt, inset: 0pt, align: center + horizon,
        block(width: lw, height: 31.2pt, above: 0pt, below: 0pt, inset: (top: 1.1pt), strong(label)),
        block(width: w - lw, height: 31.2pt, above: 0pt, below: 0pt, inset: 3pt, align(center + horizon, code)),
      )
    }
    block(width: 100%, sticky: true, above: 0pt, below: 13.95pt, {
      grid(columns: (2.9pt, 151.9pt, 144pt, 150.5pt, 1fr), gutter: 0pt, align: left + top,
        [], code-box(151.9pt,70.9pt,[学科分类],meta.at("subject_code", default: "")), [],
        code-box(150.5pt,63pt,[项目编号],[]), [])
    })
    block(width: 100%, sticky: true, above: 0pt, below: 9.4pt, align(center,
      [#tx([2026], s:18pt, f:song, wt:"bold")#h(2pt)#tx([年四川省哲学社会科学基金年度项目课题论证活页], s: 10.5pt, f:song)]))
  } else {
    v(15.35pt)
    block(width: 100%, sticky: true, above: 0pt, below: 13.7pt,
      align(center, tx([四川省哲学社会科学规划项目课题论证活页], s: 18pt, f: song, wt: "bold")))
  }
  let frame-w = if annual { 504pt } else { 487.2pt }
  let text-w = frame-w - 11pt
  let title-row = {
    set par(first-line-indent: 0pt, leading: 8pt)
    tx(if annual { [课题名称：#title] } else { [#strong[课题名称：]#title] }, s: if annual { 15pt } else { 16pt }, f: song)
  }
  let head = context {
    let rh = calc.max(31.7pt, measure(title-row, width: text-w).height + 15.7pt)
    block(width: frame-w, height: rh, above: 0pt, below: 0pt, sticky: true,
      stroke: .5pt, inset: (left: 5.5pt, right: 5.5pt, top: if annual { 9.1pt } else { 8.7pt }), title-row)
  }
  let sec(k, n, label, hint, label-x: 21pt, hint-x: 98pt) = {
    let c = sl(k)
    let lx = if annual { if n == 1 { 21.85pt } else if n == 6 { 16.7pt } else { 19.1pt } } else { label-x }
    let hx = if annual { 98.5pt } else { hint-x }
    block(width: 100%, sticky: c != [], above: 8pt, below: 8pt, {
      set par(first-line-indent: 0pt, justify: false)
      grid(columns: (lx, hx - lx, 1fr), align: left + top, gutter: 0pt,
        [], tx([#n. \[#label\]], wt: "bold"), hint)
    })
    if k == "bibliography" and c != [] {
      render-bib(c, size: 12pt, leading: 8pt, entry-spacing: 8pt, hanging-indent: 19pt)
    } else { c }
  }
  let narrative = {
    if annual {
      block(width: 100%, sticky: true, above: 0pt, below: 14.45pt, {
        set par(first-line-indent: 0pt, leading: 20.7pt)
        let prompt(c) = text(tracking: -.72pt, tx(c, f: song, s: 10.5pt, wt: "bold"))
        [#h(21pt)#prompt([本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排])#linebreak()
        #prompt([版规范。除“研究基础”外，本表与《申请书》表二内容一致，总字数不超过 7000 字。])]
      })
    } else {
      block(width: 100%, sticky: true, above: 0pt, below: 8pt, {
        set par(first-line-indent: 0pt, leading: 8pt)
        let prompt(c) = tx(c, f: song, wt: "bold")
        [#h(21pt)#prompt([本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层])#linebreak()
        #prompt([次分明，内容翔实，排版规范。本表与《申请书》表四内容一致，总字数不超过 7000])#linebreak()
        #prompt([字。])]
      })
    }
    sec("topic-explanation", 1, [选题说明], [选题所研究的具体问题、研究视角和核心概念（300字以内）。], hint-x: 105.1pt)
    sec("topic-basis", 2, [选题依据], if annual { [国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究特别是国家社科基金同类项目的独到学术价值和应用价值。] } else { [国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究同类项目的独到学术价值和应用价值。] }, label-x: 23.9pt, hint-x: 97.25pt)
    sec("body", 3, [研究内容], [课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）], label-x: 23.9pt, hint-x: 99.35pt)
    sec("innovation", 4, [创新之处], [在学术观点、研究方法等方面的特色和创新。])
    sec("outcomes", 5, [预期成果], if annual { [成果形式、宣传转化及预期学术价值和社会效益等。（其中，参照申报公告对基本成果形式的要求，详细列出预期成果形式。其他略写。）] } else { [成果形式、宣传转化及预期学术价值和社会效益等。（略写）] }, hint-x: 99.1pt)
    if annual { sec("research-basis", 6, [研究基础], [申请人前期相关代表性研究成果、核心观点等。（略写）]) }
    sec("bibliography", if annual { 7 } else { 6 }, [参考文献], [开展本课题研究的主要中外参考文献。（略写）], hint-x: 99.1pt)
  }
  pad(left: if annual { -25.3pt } else { -5.4pt }, right: if annual { -25.3pt } else { -.2pt }, {
    head
    context {
      let h = measure(narrative, width: text-w).height
      let nom = calc.max(0pt, (if annual { 573.6pt } else { 619.5pt }) - measure(head, width: frame-w).height)
      let short = h + (if annual { 25.45pt } else { 11.4pt }) <= nom
      block(width: frame-w, height: if short { nom } else { auto }, breakable: not short,
        above: 0pt, below: 0pt, stroke: (x: .5pt, bottom: .5pt),
        inset: (x: 5.5pt, top: if annual { 18.95pt } else { 4.9pt }, bottom: 6.5pt), align(left + top, narrative))
    }
  })
  if annual {
    pad(left: -25.5pt, {
      block(width: 100%, above: 11.15pt, below: 0pt, inset: (top: 3.15pt), {
        set par(first-line-indent: 0pt)
        tx([说明： 1.活页文字表述中不得出现任何可能透露申报人身份的信息。], s: 10.5pt, f: song)
      })
    })
    block(width: 100%, above: 20.7pt, below: 0pt, {
      set par(first-line-indent: 0pt, leading: 20.7pt)
      [#h(10.5pt)#tx([2.课题名称要与《申请书》一致，一般不加副标题。前期相关代表性研究成果限报5项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，#strong[不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期]等。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。], s: 10.5pt, f: song)]
    })
  } else {
    block(width: 100%, above: 4.85pt, below: 0pt, {
      set par(first-line-indent: 0pt)
      tx([说明：1.活页文字表述中不得出现任何可能透露申请人身份的信息。], wt: "bold")
    })
    block(width: 100%, above: 8pt, below: 0pt, inset: (left: 31.6pt, top: 4.65pt), {
      set par(first-line-indent: 0pt)
      tx([2.课题名称要与《申请书》一致，一般不加副标题。], wt: "bold")
    })
  }
}
