#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let doc = m("degree") == "doctor"
  let professional = m("degree") == "master-professional"
  let degree = if doc { "博士" } else if professional { "专业硕士" } else { "硕士" }
  let title = m("title")
  let candidate = if meta.is_blind { "" } else { meta.authors.map(a=>a.name).first(default: "") }
  let private(k) = if meta.is_blind { "" } else { m(k) }
  let seq(c) = if c.has("children") { c.children } else { (c,) }
  let body = slots.body
  let parts = seq(body)
  let chaptered = parts.any(x => x.func() == heading)
  let work = body not in (none, [], [ ])
  let sheet = (paper: "a4", margin: (top: 25mm, bottom: 25mm, left: 30mm, right: 20mm))
  let centerline(body, size: 15pt, font: zh-sans, weight: "bold") = block(width: 100%, {
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 0pt, justify: false)
    align(center, text(size: size, font: font, weight: weight, body))
  })
  let head = context block(width: 100%, {
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 0pt)
    let f = query(<nbu-front-start>).first(default: none)
    let b = query(<nbu-body-start>).first(default: none)
    let start = if b != none and here().page() >= b.location().page() { b } else { f }
    let folio = if start != none { here().page() - start.location().page() + 1 } else { 1 }
    centerline(if calc.odd(folio) { "宁波大学" + degree + "学位论文" } else { title }, size: 10.5pt, font: zh-serif, weight: "regular")
    v(1pt)
    line(length: 100%, stroke: .5pt)
  })
  let continuation(page, last) = if page > 0 {
    context {
      let f = query(selector(figure.where(kind: table)).before(here())).last(default: none)
      if f != none {
        let n = numbering(f.numbering, ..f.counter.at(f.location()))
        centerline([续表 #n], size: 10.5pt, font: zh-serif, weight: "regular")
        v(6pt)
      }
    }
  }
  show: oni-academic-defaults.with(continued: continuation)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  set document(title: title, author: if candidate != "" {(candidate,)}else{()})
  set text(font: zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 3.6pt, spacing: 3.6pt)
  if not meta.is_blind {
    page(paper: "a4", margin: (top: 28mm, bottom: 25mm, x: 25mm), numbering: none, header: none, footer: none, {
      set par(first-line-indent: 0pt, leading: 7pt, spacing: 0pt, justify: false)
      align(center, image("assets/emblem.png", width: 32mm, alt: "宁波大学校徽"))
      v(8mm)
      align(center, image("assets/wordmark.png", width: 93mm, alt: "宁波大学校名"))
      v(11mm)
      centerline(degree + "学位论文", size: if professional {29pt} else {40pt})
      v(1fr)
      centerline([论文题目：#title], size: 16pt, font: zh-serif, weight: "regular")
      if m("subtitle") != "" { centerline([——#m("subtitle")], size: 14pt, font: zh-serif, weight: "regular") }
      v(12mm)
      align(center, block(width: 116mm, {
        set text(size: 14pt)
        let field(b) = block(width: 100%, stroke: (bottom: .5pt), inset: (x: 2pt, bottom: 2pt), align(left,b))
        grid(columns: (auto, 1fr), column-gutter: 5pt, row-gutter: 7pt, align: left + top,
          [学　　　号：], field(private("student_id")),
          [姓　　　名：], field(candidate),
          if professional {[专业学位类别：]} else {[专 业 名 称：]}, field(m("major")),
          if professional {[专业学位领域：]} else {[研 究 方 向：]}, field(m("research_direction")),
          [学　　　院：], field(m("department")),
          [指 导 教 师：], field(private("supervisor")),
          [协 作 导 师：], field(private("co_supervisor")),
        )
      }))
      v(6mm)
      centerline([论文提交时间：#m("date")], size: 14pt, font: zh-serif, weight: "regular")
      v(4mm)
      set text(size: 10.5pt)
      grid(columns: (auto,1fr,auto,1fr), column-gutter: 4pt, row-gutter: 4pt, align: left + top,
        [分类号：], m("clc"), [密　级：], m("classification"),
        [UDC：], m("udc"), [单位代码：], [11646],
      )
    })
    if m("title_en") != "" {
      page(..sheet, numbering: none, header: none, footer: none, {
        set text(font: latin-serif)
        set par(first-line-indent: 0pt, leading: 6pt, spacing: 0pt)
        v(32mm)
        centerline("A Thesis Submitted to Ningbo University for the " + if doc {"Doctor’s Degree"} else {"Master’s Degree"}, font: latin-serif, size: 15pt, weight: "regular")
        v(35mm)
        centerline(m("title_en"), font: latin-serif, size: 18pt, weight: "regular")
        v(24mm)
        centerline([Candidate: #if private("author_en") == "" {candidate} else {private("author_en")}], font: latin-serif, size: 14pt, weight: "regular")
        v(7mm)
        centerline([Supervisors: #private("supervisor_en")], font: latin-serif, size: 14pt, weight: "regular")
        v(1fr)
        centerline(m("major_en"), font: latin-serif, size: 14pt, weight: "regular")
        centerline([Ningbo University], font: latin-serif, size: 14pt, weight: "regular")
        centerline([Ningbo 315211, Zhejiang P.R.CHINA], font: latin-serif, size: 14pt, weight: "regular")
        v(8mm)
        centerline(m("date_en"), font: latin-serif, size: 14pt, weight: "regular")
      })
    }
    if candidate != "" or has("declaration") or has("authorization") {
      page(..sheet, numbering: none, header: none, footer: none, {
        set text(size: 14pt)
        set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 10pt, spacing: 10pt)
        centerline([独 创 性 声 明], size: 18pt)
        v(10mm)
        if has("declaration") {s("declaration")}else{
          [本人郑重声明：所呈交的论文是我个人在导师指导下进行的研究工作及取得研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写的研究成果，也不包含为获得宁波大学或其他教育机构的学位或证书所使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中做了明确的说明并表示了谢意。]
          parbreak()
          [若有不实之处，本人愿意承担相关法律责任。]
        }
        v(10mm)
        centerline("签名：___________　日期：____________", size: 14pt, font: zh-serif, weight: "regular")
        v(15mm)
        centerline([关于论文使用授权的声明], size: 18pt)
        v(8mm)
        if has("authorization") {s("authorization")}else{
          [本人完全了解宁波大学有关保留、使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其他复制手段保存论文。]
          parbreak()
          [(保密的论文在解密后应遵循此规定)]
        }
        v(10mm)
        centerline("签名：________　导师签名：________　日期：________", size: 12pt, font: zh-serif, weight: "regular")
      })
    }
  }
  if has("abstract") or has("abstract-en") or has("symbols") or chaptered {
    set page(..sheet, numbering: "I", header: head, header-ascent: 8mm, footer-descent: 8mm, number-align: center + bottom)
    counter(page).update(1)
    [#metadata(none) <nbu-front-start>]
    let front(t, size: 15pt, listed: true) = {
      show heading: it => centerline(it.body, size: size)
      heading(t, numbering: none, outlined: listed)
    }
    if has("abstract") {
      centerline(title, size: 16pt)
      v(15.6pt)
      front([摘　　要], listed: false)
      v(15.6pt)
      s("abstract")
      if meta.keywords_list.len() > 0 {
        v(1fr)
        block(width: 100%, [#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("，")])
      }
      pagebreak(weak:true)
    }
    if has("abstract-en") {
      if m("title_en") != "" {
        centerline(m("title_en"), size: 18pt, font: latin-serif)
        v(15.6pt)
      }
      {
        show heading: it => centerline(it.body, size: 15pt, font: latin-serif)
        heading([Abstract], numbering: none, outlined: false)
      }
      v(15.6pt)
      {
        set text(font: latin-serif)
        s("abstract-en")
        if meta.keywords_en_list.len() > 0 {
          v(1fr)
          block(width: 100%, [Key Words: #meta.keywords_en_list.join(", ")])
        }
      }
      pagebreak(weak:true)
    }
    if has("symbols") {
      front([符号说明])
      s("symbols")
      pagebreak(weak:true)
    }
    if chaptered {
      front([目　　录], size: 16pt, listed: false)
      v(15.6pt)
      show outline.entry: e => {
        set text(size: 12pt, weight: "regular")
        set par(first-line-indent: 0pt, leading: 3.6pt, spacing: 3.6pt)
        block(width: 100%, above: if e.level == 1 { 5pt } else {0pt}, below: 2pt, e)
      }
      outline(title: none, depth: 3, indent: 2em)
      pagebreak(weak:true)
    }
  }
  if work or has("bibliography") or has("appendix") or has("publications") or (not meta.is_blind and has("acknowledgements")) {
    set page(..sheet, numbering: "1", header: head, header-ascent: 8mm, footer-descent: 8mm, number-align: center + bottom)
    counter(page).update(1)
    [#metadata(none) <nbu-body-start>]
    let humanities = m("heading_style") == "humanities"
    let headnum(..ns) = {
      let n = ns.pos()
      if not humanities { numbering("1.1", ..n) }
      else if n.len() == 1 { [第#numbering("一",n.last())章] }
      else if n.len() == 2 { [第#numbering("一",n.last())节] }
      else if n.len() == 3 { numbering("一、",n.last()) }
      else if n.len() == 4 { numbering("（一）",n.last()) }
      else if n.len() == 5 { numbering("1、",n.last()) }
      else { numbering("（1）",n.last()) }
    }
    set heading(numbering: headnum)
    show heading: set text(font: zh-sans, size: 10.5pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, leading: 3.6pt, spacing: 0pt)
    show heading: set block(width: 100%, above: 9pt, below: 5pt, sticky: true)
    show heading.where(level: 1): set text(size: 15pt)
    show heading.where(level: 1): set block(above: 7pt, below: 9pt)
    show heading.where(level: 2): set text(size: 14pt)
    show heading.where(level: 3): set text(size: 12pt)
    let num(n) = numbering("1.1", counter(heading).get().first(),n)
    show figure.where(kind: image): set figure(supplement: [图], numbering: num, gap: 6pt)
    show figure.where(kind: table): set figure(supplement: [表], numbering: num, gap: 6pt)
    show figure: set block(above: 12pt, below: 12pt)
    show figure.caption: set text(font: zh-serif, size: 10.5pt)
    show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 0pt)
    show figure.caption: it => block(width: 100%, sticky: it.kind == table, align(center,it))
    show figure.where(kind: table): set figure.caption(position: top)
    set figure.caption(separator: h(1em))
    set table(inset: 4pt, align: left + top)
    show table.cell: set text(font: zh-serif, size: 10.5pt)
    show table.cell: set par(first-line-indent: 0pt, leading: 3.6pt, spacing: 3.6pt)
    set math.equation(numbering: n => [(#num(n))], number-align: right)
    show footnote.entry: set text(font: zh-serif, size: 10.5pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    let reset() = {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    let head-text(c) = if c.has("text") {c.text} else if c.has("children") {c.children.map(head-text).join()} else if c.has("body") {head-text(c.body)} else {""}
    let first = true
    let in-intro = false
    for x in parts {
      if x.func() == heading and x.at("depth",default:1) == 1 {
        if not first {pagebreak(weak:true)}
        first = false
        reset()
        in-intro = head-text(x.body) in ("引言","引　言","引　　言")
        if in-intro {
          show heading.where(level:1): set align(center)
          show heading.where(level:1): set heading(numbering: none)
          x
        } else {
          x
        }
      } else if in-intro and x.func() == heading {
        show heading: set heading(numbering: none)
        x
      } else {x}
    }
    let endheading(t) = {
      pagebreak(weak:true)
      show heading: it => centerline(it.body, size: 15pt)
      heading(t, numbering:none, outlined:true)
      v(15.6pt)
    }
    if has("bibliography") {
      endheading([参考文献])
      render-bib(slots.bibliography, size: 12pt, leading: 3.6pt, entry-spacing: 3.6pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering: (..ns) => {
        let n = ns.pos()
        if n.len()==1 {[附录 #numbering("A",n.first())]} else {numbering("A.1",..n)}
      })
      show heading.where(level: 1): set align(center)
      let appnum(n)=numbering("A1",calc.max(1,counter(heading).get().first()),n)
      show figure.where(kind: image): set figure(numbering: appnum)
      show figure.where(kind: table): set figure(numbering: appnum)
      set math.equation(numbering: n=>[(#appnum(n))])
      let ap = seq(s("appendix"))
      let ap-first=true
      reset()
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1) {heading([附录],numbering:none,outlined:true)}
      for x in ap {
        if x.func()==heading and x.at("depth",default:1)==1 {
          if not ap-first {pagebreak(weak:true)}
          ap-first=false
          reset()
        }
        x
      }
    }
    if not meta.is_blind and has("publications") {
      endheading([在学研究成果])
      s("publications")
    }
    if meta.is_blind and has("publications-blind") {
      endheading([在学研究成果])
      s("publications-blind")
    }
    if not meta.is_blind and has("acknowledgements") {
      endheading([致　　谢])
      s("acknowledgements")
    }
  }
}
