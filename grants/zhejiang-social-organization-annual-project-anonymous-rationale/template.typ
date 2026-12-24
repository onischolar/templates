#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: none) = meta.at(k, default: d)
  let sl(k) = slots.at(k, default: [])
  let title = get("title", d: "")
  let roman = latin-serif.slice(0, 2)
  let song = roman + zh-serif
  let hei = roman + zh-sans
  let kai = roman + zh-kai
  let leading = 13.35pt
  let pitch = 25.35pt
  let tx(c, s: 12pt, f: song, wt: "regular") = {
    text(font: f, size: s, top-edge: s, bottom-edge: 0pt, weight: wt, c)
  }
  set document(title: title, author: ())
  set page(paper: "a4", margin: (x: 89.85pt, y: 72pt), header: none,
    footer-descent: 32pt,
    footer: context {
      let n = counter(page).get().first()
      align(if calc.odd(n) { right } else { left },
        move(dy: -6.7pt, pad(left: 18pt, right: 10pt, tx([—#n—], s: 14pt))))
    })
  set text(font: song, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "zh", region: "CN")
  set par(leading: leading, spacing: leading, justify: true, first-line-indent: (amount: 32pt, all: true))
  show heading: hd => block(sticky: true, width: 100%, above: leading, below: leading, {
    set par(first-line-indent: 0pt, justify: false)
    tx(hd.body, wt: "bold")
  })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    if it.placement == none { block(above: pitch, below: pitch, it) }
    else { set place(clearance: calc.max(pitch.to-absolute(), place.clearance.to-absolute())); it }
  }
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  v(7.85pt)
  block(width: 100%, sticky: true, above: 0pt, below: 16.5pt, {
    set par(first-line-indent: 0pt, justify: false)
    tx([附件2], s: 16pt, f: hei)
  })
  block(width: 100%, sticky: true, above: 0pt, below: 8.3pt,
    align(center, tx([浙江省社科社会组织课题论证（活页）], s: 22pt, wt: "bold")))
  let mark(on, label) = [#box(width: 9pt, height: 9pt, stroke: .5pt, align(center + horizon, if on { text(size: 7pt)[✓] } else { [] }))#h(1.5pt)#label]
  let choice = get("research_type", d: "")
  let head = block(width: 425pt, above: 0pt, below: 0pt, sticky: true, breakable: false, {
    let row-value(c, left-inset: 5.5pt) = context {
      let rh = calc.max(26pt, measure(c, width: 351pt - left-inset).height + 6pt)
      block(width: 358.55pt, height: rh, above: 0pt, below: 0pt, inset: (left: left-inset, right: 5.5pt),
        align(left + horizon, c))
    }
    table(columns: (66.45pt, 358.55pt), stroke: .5pt, inset: 0pt,
      align: (x, _) => if x == 0 { center + horizon } else { left + horizon },
      [课题名称], row-value(title),
      [研究类型], row-value([#mark(choice == "basic", [基础研究类])#h(33pt)#mark(choice == "applied", [应用对策类])#h(29pt)#mark(choice == "combined", [综合研究])], left-inset: 17.5pt),
      [预期成果], row-value([#mark(get("result_paper", d: false), [论文])#h(13pt)#mark(get("result_report", d: false), [研究报告])#h(13pt)#mark(get("result_book", d: false), [专著])#h(13pt)#mark(get("result_other", d: false), [其他])], left-inset: 16.05pt),
    )
  })
  let sec(label, prompt, c) = {
    block(width: 100%, sticky: c != [], above: leading, below: leading,
      {
        set par(first-line-indent: 0pt, justify: true)
        [#h(32pt)#strong(label)#prompt]
      })
    c
  }
  let writing = {
    strong[本表参照以下提纲撰写，要求内容完整，逻辑清晰，重点突出，层次分明，排版清楚。本表栏总字数不超过6000字。]
    parbreak()
    sec([1.选题依据], [：国内外相关研究现状述评，选题的意义；], sl("topic-basis"))
    sec([2.研究内容：], [本课题研究的基本思路、主要内容和基本步骤；], sl("body"))
    sec([3.学术价值：], [本课题研究学术观点、学术思想的特色和创新；], sl("academic-value"))
    sec([4.预期成果：], [预期成果形式、实际应用价值、成果去向；], sl("outcomes"))
    sec([5.研究基础：], [课题负责人前期相关研究成果；], sl("research-basis"))
    sec([6.参考文献：], [开展本课题研究的主要中外参考文献（课题负责人的成果除外）（限填10项）。], if sl("bibliography") != [] {
      render-bib(sl("bibliography"), size: 12pt, leading: leading, entry-spacing: leading, hanging-indent: 18pt)
    } else { [] })
  }
  pad(left: -4.65pt, right: -4.65pt, {
    head
    context {
      let h = measure(writing, width: 414.1pt).height
      let short = h + 27.4pt <= 481.9pt and measure(head, width: 425pt).height <= 79pt
      block(width: 425pt, height: if short { 481.9pt } else { auto }, breakable: not short,
        above: 0pt, below: 0pt, stroke: (x: .5pt, bottom: .5pt), inset: (x: 5.45pt, top: 20.9pt, bottom: 6.5pt),
        align(left + top, writing))
    }
  })
  block(width: 100%, above: 5.35pt, below: 0pt, breakable: true, {
    set par(first-line-indent: (amount: 2.1pt, all: true), leading: 9.25pt, spacing: 9.25pt, justify: true)
    tx([提示：1.“活页”不得透露个人信息，否则取消参评资格。2.“活页”首行中课题名称必须与系统中填写的一致。3.“课题负责人前期相关研究成果”只填与本课题研究相关的成果名称、成果形式、作者排序、刊物级别等，不得填写作者姓名、单位、刊名或出版社名称。4.本表转为PDF文件并#strong[以课题名称命名]，在附件区上传。], s: 11pt, f: kai)
  })
}
