#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let sans = latin-serif.slice(0, 2) + zh-sans
  let serif = latin-serif + zh-serif
  let blind = meta.is_blind
  let g(k) = { let v = meta.at(k, default: ""); if v == none { "" } else { v } }
  let p(k) = if blind { "" } else { g(k) }
  let n = if blind { () } else { meta.authors.map(a => a.name) }
  let s(k) = slots.at(k, default: [])
  set document(title: meta.title, author: n)
  set text(font: sans, lang: "zh", size: 14pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 5.2pt, spacing: 5.2pt)
  let line(x, size: 14pt, bold: false) = text(font: sans, size: size, weight: if bold { "bold" } else { "regular" }, top-edge: 1em, bottom-edge: 0pt, x)
  page(paper: "a4", margin: (x: 89.85pt, y: 0pt), header: none, footer: none, {
    place(top + center, dy: 127pt, line([北#h(17.96pt)京#h(17.96pt)师#h(17.96pt)范#h(17.96pt)大#h(17.96pt)学], size: 36pt, bold: true))
    place(top + center, dy: 194.7pt, line([硕士研究生学位论文开题报告], size: 24pt, bold: true))
    let role(title, v) = (align(right,line(title)), pad(left: 5pt,line(v)))
    let sup = if p("advisor_title") == "" { p("advisor") } else if p("advisor") == "" { p("advisor_title") } else { [#p("advisor")、#p("advisor_title")] }
    let joined = n.join("、")
    let date = if g("enrolled") == "" { [20　　 年　　 月] } else { g("enrolled") }
    place(top + left, dx: 78.7pt, dy: 301.7pt, grid(
      columns: (100.5pt, 1fr), column-gutter: 0pt, rows: (31.2pt,) * 7, align: top + left,
      ..role([研 究 生 姓 名], joined), ..role([学　　　　号], p("student_id")),
      ..role([导师姓名、职称], sup), ..role([培　养　单　位], g("school")),
      ..role([专　　　　业], g("major")), ..role([研　究　方　向], g("direction")),
      align(right,line([入　学　时　间])), pad(left: 5pt,underline(date, offset: 2.5pt)),
    ))
    place(top + left, dx: 78.7pt, dy: 582.5pt,
      grid(columns: (100.5pt, 1fr), align: top + left, align(right,line([论　文　题　目])), pad(left: 5pt,line(meta.title))))
  })
  let footer = context {
    let numbers = counter(page).display((p,t) => [第 #p 页 共 #t 页], both: true)
    pad(left: 210pt, align(left, line([#numbers　　　　　教务部培养办公室#line([制表], size: 12pt)], size: 10.5pt)))
  }
  let page-spec = (paper: "a4", margin: (left: 30.1pt, right: 43.2pt, top: 72pt, bottom: 73.9pt), header: none, footer: footer, footer-descent: 4.8pt)
  set page(..page-spec)
  let title(x) = block(width: 100%, above: 0pt, below: 5.7pt, sticky: true, pad(left: 59.8pt, line(x)))
  let prompt(x) = block(width: 100%, above: 0pt, below: 6.8pt, sticky: true, line(x, size: 10.5pt))
  let body(x) = {
    set text(font: serif, size: 12pt)
    set par(first-line-indent: (amount: 2em, all: true), leading: 3.6pt, spacing: 3.6pt, justify: true)
    x
  }
  let frame(c, left: 0pt) = pad(left: left, block(width: 100%, stroke: .5pt, breakable: true, inset: (x: 5.4pt, y: 4.2pt), above: 0pt, below: 0pt, c))
  let space-for(c, height) = block(width: 100%, above: 0pt, below: 0pt, {
    if c == [] { v(height) } else {
      context {
        let content = body(c)
        let used = measure(content, width: 500pt).height
        content
        if used < height { v(height - used) }
      }
    }
  })
  let next() = pagebreak(weak: true)
  set heading(numbering: "1.1")
  show heading: set text(font: sans, size: 12pt, weight: "bold")
  show figure.where(kind: image): set figure(supplement: [图], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [表], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt)
  v(65pt)
  title([一、立论依据])
  frame({
    prompt([写作说明：选题的研究背景（该部分最后一段中应*明确提出研究问题*）、研究意义、研究现状述评（包括对现有研究成果的总结和评价）。])
    space-for(s("body"), 510pt)
  }, left: 6.6pt)
  next()
  v(11pt)
  title([二、研究方案])
  frame({
    prompt([1．研究目标、研究内容（需至少包括核心概念、理论基础、分析框架）])
    space-for(s("objectives"), 310pt)
    v(8pt)
    prompt([2．研究思路和方法、可行性分析])
    space-for(s("methods"), 278pt)
  })
  next()
  v(16pt)
  frame({
    prompt([3．本研究的特色与创新之处])
    space-for(s("innovation"), 272pt)
    v(8pt)
    prompt([4．预期的论文进展和成果])
    space-for(s("schedule"), 328pt)
  })
  next()
  v(42pt)
  title([三、论文大纲#line([（可加页）], size: 10.5pt)])
  frame(space-for(s("proposal-outline"), 604pt))
  next()
  v(54pt)
  title([四、主要参考文献])
  frame({
    if s("bibliography") != [] {
      context {
        let refs = render-bib(s("bibliography"), size: 10.5pt, leading: 4.5pt, entry-spacing: 4.5pt)
        let used = measure(refs, width: 511pt).height
        refs
        if used < 363pt { v(363pt - used) }
      }
    } else { v(365pt) }
  })
  if not blind {
    v(9pt)
    title([五、导师意见])
    frame(block(width: 100%, breakable: false, {
      v(158pt)
      pad(left: 303pt,line([导师签名：], size: 10.5pt))
      v(8pt)
      align(right, line([20　　年　月　日], size: 10.5pt))
    }))
  }
}
