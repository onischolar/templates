#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let sans = latin-serif.slice(0, 2) + zh-sans
  let serif = latin-serif + zh-serif
  let blind = meta.is_blind
  let g(k) = { let v = meta.at(k, default: ""); if v == none { "" } else { v } }
  let p(k) = if blind { "" } else { g(k) }
  let n = if blind { () } else { meta.authors.map(a => a.name) }
  let s(k) = slots.at(k, default: [])
  let kind = (
    "academic-doctor": "学术博士", "professional-doctor": "专业博士",
    "academic-master": "学术硕士", "professional-master": "专业硕士",
    "equivalent-master": "同等学力硕士",
  ).at(g("degree_type"), default: "学术博士/专业博士/学术硕士/专业硕士/同等学力硕士")
  set document(title: meta.title, author: n)
  set text(font: sans, lang: "zh", size: 16pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 5.3pt, spacing: 5.3pt)
  let line(x, size: 16pt, bold: false, font: sans) = text(font: font, size: size, weight: if bold { "bold" } else { "regular" }, top-edge: 1em, bottom-edge: 0pt, x)
  page(paper: "a4", margin: 0pt, header: none, footer: none, {
    place(top + left, dx: 106.8pt, dy: 56.7pt, image("wordmark.png",alt:"浙江师范大学校徽及中英文校名", width: 398.75pt))
    place(top + left, dx: 102.1pt, dy: 218.7pt, line([研究生学位论文开题报告书], size: 26pt, bold: true))
    place(top + left, dx: 101.1pt, dy: 257.3pt, line([（#kind）], bold: true))
    place(top + left, dx: 131.1pt, dy: 325.1pt, grid(
      columns: (103pt, 280pt), align: top + left,
      line([论文题目：]), line(meta.title),
    ))
    let date = if g("proposal_date") == "" { [　　 年　 月　 日] } else { g("proposal_date") }
    place(top + left, dx: 131.1pt, dy: 448.6pt, grid(
      columns: (103pt, 282pt), rows: (46.4pt,) * 7, align: top + left,
      [学　　号：], p("student_id"),
      [姓　　名：], n.join("、"),
      [所在学院：], g("school"),
      [一级学科：], g("discipline"),
      [研究方向：], g("direction"),
      [指导教师：], p("advisor"),
      [开题日期：], underline(date, offset: 2.3pt),
    ))
    place(top + left, dx: 210.2pt, dy: 790pt, line([浙江师范大学研究生院制表]))
  })
  let footer = context {
    align(center, line(counter(page).display(), size: 9pt, font: latin-serif))
  }
  set page(paper:"a4", margin:(left:60.5pt,right:39.8pt,top:57pt,bottom:69.7pt), header:none, footer:footer, footer-descent:1.9pt)
  let title(x) = block(width:100%, above:0pt, below:6pt, sticky:true, line(x,size:14pt,bold:true))
  let prompt(x) = block(width:100%, above:0pt, below:8.8pt, sticky:true, pad(left:10.5pt,line(x,size:10.5pt)))
  let body(x) = {
    set text(font: serif, size: 12pt)
    set par(first-line-indent: (amount: 2em, all: true), leading: 5.3pt, spacing: 5.3pt, justify: true)
    x
  }
  let frame(c) = block(width:100%, stroke:.5pt, breakable:true, inset:(x:5.5pt,y:6.2pt), above:0pt, below:0pt,c)
  let fill(c, height) = if c == [] { v(height) } else {
    context {
      let b = body(c)
      let used = measure(b,width:483pt).height
      b
      if used < height { v(height - used) }
    }
  }
  let next() = pagebreak(weak:true)
  set heading(numbering:"1.1")
  show heading: set text(font:sans,size:12pt,weight:"bold")
  show figure.where(kind:image): set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table): set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  frame({
    title([一、立论依据（与选题有关的国内外研究综述，选题理由及意义）])
    fill(s("body"), 678pt)
  })
  next()
  frame({
    title([二、研究方案（包含以下内容）])
    context {
      let plan = {
    for (k,t) in (
      ("objectives",[1．研究目标、研究内容和拟解决的关键问题]),
      ("methods",[2．拟采取的研究方法（或技术路线、实验方案）及可行性分析]),
      ("innovation",[3．本研究的特色与创新之处]),
      ("schedule",[4．预期的论文进展和成果]),
      ("problems",[5. 可能遇到的困难及相应的解决办法]),
    ) {
      prompt(t)
      if s(k) != [] { body(s(k));v(6pt) }
    }
      }
      let used = measure(plan,width:483pt).height
      plan
      if used < 670pt { v(670pt - used) }
    }
  })
  next()
  frame({ title([三、论文大纲]); fill(s("proposal-outline"),665pt) })
  next()
  frame({
    title([四、主要参考文献])
    if s("bibliography") == [] { v(665pt) } else {
      context {
        let refs = render-bib(s("bibliography"),size:12pt,leading:5.3pt,entry-spacing:5.3pt)
        let used = measure(refs,width:483pt).height
        refs
        if used < 665pt { v(665pt - used) }
      }
    }
  })
}
