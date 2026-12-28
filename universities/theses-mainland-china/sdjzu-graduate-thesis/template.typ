#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let address = "山东建筑大学"
  let cn = latin-serif.slice(0, 2) + zh-serif + latin-serif
  let hei = zh-sans + latin-sans
  let authors = if blind { () } else { meta.authors.map(a => a.name) }
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let kind = g("degree_kind", d: "academic-master")
  let doctor = kind.ends-with("doctor")
  let degree = if doctor { "博士" } else { "硕士" }
  let school-line = address + degree + "学位论文"
  let human = g("humanities", d: false)
  let binding = g("print_binding", d: false)
  let chapter-id = "1.1"
  let dash = "1.1"
  let lead = 6pt
  let chapter-number(..nn) = {
    let n = nn.pos()
    if n.len() == 1 {
      [第#if human { numbering("一", n.first()) } else { str(n.first()) }章]
    } else if human {
      if n.len() == 2 {[第#numbering("一", n.last())节]}
      else if n.len() == 3 {[#numbering("一", n.last())、]}
      else {[（#numbering("一", n.last())）]}
    } else { numbering(chapter-id, ..n) }
  }
  let named-label(l, v) = if not blind and v != "" { block[#l：#v] }
  let section(l, body, listed: true) = {
    if body != none {
      pagebreak(weak: true)
      heading(numbering: none, outlined: listed)[#l]
      body
    }
  }
  let shorthead(l, body) = section(l, body, listed: false)
  let words(key, label, sep) = {
    let v = meta.at(key, default: ())
    if v.len() > 0 { parbreak(); strong(label); v.join(sep) }
  }
  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: (left:27mm,right:22mm,y:25mm), numbering: none)
  set text(font: cn, lang: "zh", region: "CN", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  set heading(numbering: chapter-number)
  show heading: set text(font: hei, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show heading: set block(above: 9pt, below: 0pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 2): set align(center) if human
  show heading.where(level: 1): set text(size: 15pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 12pt, below: 12pt)
  show table: set text(size: 10.5pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt)
  show figure.caption: set text(font: zh-kai + latin-serif, size: 10.5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 2pt, spacing: 2pt, first-line-indent: 0pt)
  let sign = if blind { "" } else { g("declaration_pdf") }
  let signed-section() = {
    if not blind and sign != "" {
      pagebreak(weak: true)
      oni-embed-pdf-pages(sign, pages: range(1, calc.max(1, int(g("declaration_pages", d: 1))) + 1))
    } else if not blind and s("declaration") != none {
      section([独创性声明及学位论文使用授权书], s("declaration"), listed: false)
    }
  }
  let title-page() = align(center, {
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    align(left, {
      if g("classification") != "" { [分类号：#g("classification")] }
      if g("secrecy") != "" { [　密级：#g("secrecy")] }
    })
    v(1fr)
    block(text(size: 26pt, weight: "bold", address))
    v(8mm)
    block(text(size: 25pt, weight: "bold", [#(degree + "学位论文")]))
    v(6mm)
    block[#if kind.starts-with("professional") [（专业学位）] else [（学术学位）]]
    v(9mm)
    block(text(size: 18pt, weight: "bold", meta.title))
    if g("title_en") != "" { block(text(font: latin-serif + zh-serif, size: 16pt, weight: "bold", g("title_en"))) }
    v(.9fr)
    if authors.len() > 0 { block[作者：#authors.join("、")] }
    if g("major") != "" { block[学科专业：#g("major")] }
    named-label([学号], g("student_no"))
    named-label([指导教师], g("supervisor"))
    named-label([培养单位], g("school"))
    {
      named-label([受资助项目及编号], g("fund"))
      named-label([评阅人], g("reviewers"))
      named-label([院长], g("dean"))
      context {
        let figures = query(figure.where(kind: image)).len()
        let tables = query(figure.where(kind: table)).len()
        let pages = counter(page).final().first()
        block[论文页数：#pages　　表格：#tables　　插图：#figures]
      }
    }
    v(15pt)
    if g("date") != "" { block[#g("date")] }
    v(.45fr)
  })
  if not blind and g("cover_pdf") != "" { oni-embed-pdf-pages(g("cover_pdf")) }
  title-page()
  signed-section()
  pagebreak(weak: true)
  let left-name = if blind { [] } else { school-line }
  let blank(n) = false
  let footer-num(size: 9pt) = context if not blank(here().page()) {
    align(center, text(font: latin-serif, size: size, counter(page).display()))
  }
  let head(current) = {
    set par(first-line-indent: 0pt)
    set text(size: 10.5pt, font: hei)
    align(center, left-name)
  }
  set page(numbering: "I",
    number-align: center + bottom,
    header: { context {
      let mark = query(heading.where(level: 1)).filter(x => x.location().page() <= here().page()).last(default: none)
      head(if mark == none { [] } else { mark.body })
    } })
  counter(page).update(1)
  if s("abstract") != none {
    shorthead([摘　要], {
      slots.abstract
      words("keywords_list", [关键词：], "；")
    })
  }
  if s("abstract-en") != none {
    shorthead([ABSTRACT], {
      set text(font: latin-serif + zh-serif)
      slots.at("abstract-en")
      words("keywords_en_list", [Key Words: ], ", ")
    })
  }
  pagebreak(weak: true)

  align(center, heading(numbering: none, outlined: false)[目　录])
  {
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    outline(title: none, depth: 3, indent: 1em)
  }
  if s("symbols") != none { shorthead([主要符号说明], s("symbols")) }
  if s("abbreviations") != none { shorthead([缩略语表], s("abbreviations")) }
  pagebreak(weak: true)
  set page(numbering: "1", header-ascent: 10mm,
    footer-descent: 10mm,
    footer: footer-num(size: 9pt),
    header: context {
      let hs = query(heading.where(level: 1)).filter(h => h.location().page() <= here().page())
      let h = hs.last(default: none)
      let label = if h == none { [] } else if h.numbering == none { h.body }
        else { [#numbering(h.numbering, ..counter(heading).at(h.location()))　#h.body] }
      if not blank(here().page()) { head(label) }
    })
  counter(page).update(1)
  let fig-number(n) = numbering(dash, calc.max(1, counter(heading).get().first()), n)
  set figure(numbering: fig-number)
  set figure.caption(separator: [　])
  set math.equation(numbering: n => [(#fig-number(n))], number-align: end)
  {
    show heading.where(level: 1): h => {
      if h.numbering != none {
        pagebreak(weak: true)
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    section([前　言], s("preface"))
    slots.body
  }
  section([结　论], s("conclusion"))
  if slots.bibliography not in (none,[]) {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt))
  }
  if "appendix" in slots {
    pagebreak(weak: true)
    heading(numbering: none)[附　录]
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    {
      set heading(numbering: "A.1")
      let app(k) = numbering("A.1", calc.max(1, counter(heading).get().first()), k)
      set figure(numbering: app)
      set math.equation(numbering: n => [(#app(n))])
      slots.appendix
    }
  }
  if not blind {
    section([后　记], if s("acknowledgements") == none { none }
      else { slots.acknowledgements })
    section([攻读学位期间取得的研究成果], s("publications"))
    section([个人简历], s("biography"))
    section([外文论文], s("foreign-article"))
  }
}
