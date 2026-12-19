#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let address = "天津工业大学"
  let cn = latin-serif.slice(0, 2) + zh-serif + latin-serif
  let hei = zh-sans + latin-sans
  let authors = if blind { () } else { meta.authors.map(a => a.name) }
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let kind = g("degree_kind", d: "academic-master")
  let doctor = kind.ends-with("doctor")
  let degree = if doctor { "博士" } else { "硕士" }
  let school-line = address + degree + "学位论文"
  let binding = g("print_binding", d: false)
  let chapter-id = "1.1"
  let dash = "1.1"
  let lead = 8pt
  let chapter-number(..nn) = {
    let n = nn.pos()
    if n.len() == 1 {
      [第#{ numbering("一", n.first()) }章]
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
  set page(paper: "a4", margin: (x:31.7mm,y:25.4mm), numbering: none)
  set text(font: cn, lang: "zh", region: "CN", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  set heading(numbering: chapter-number)
  show heading: set text(font: hei, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show heading: set block(above: 10pt, below: 8pt)
  show heading.where(level: 2): set text(size: 14pt)

  show heading.where(level: 1): set text(size: 15pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 32pt, below: 32pt)
  show table: set text(size: 10.5pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set text(font: cn, size: 10.5pt)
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
  let professional = kind.starts-with("professional")
  let title-page() = align(center, {
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    grid(columns:(1fr,1fr),align:(left,right),[分类号：#g("classification")],[学校代码：10058])
    v(63pt)
    block(text(font:cn,size:26pt,weight:"bold")[#degree#("学位论文")])
    block(text(size:14pt,weight:"bold",if professional {[（专业型）]}else{[（学术型）]}))
    if professional and not doctor {
      block[#(if g("study_mode")=="full" {[☒]}else{[□]})全日制　#(if g("study_mode")=="part" {[☒]}else{[□]})非全日制]
    }
    v(if professional and not doctor { 18pt } else { 34pt })
    align(left, pad(left: 7pt, image("school-emblem.png", width: 76pt)))
    v(34pt)
    block(text(font:cn,size:22pt,weight:"bold",meta.title))
    if g("title_en")!="" { block(text(font:latin-serif + zh-serif,size:18pt,weight:"bold",g("title_en"))) }
    v(34pt)
    let discipline = if professional {[专业类别]} else {[学科名称]}
    let subject = if professional {[领域（方向）]} else {[研究方向]}
    let vice = if professional {[合作导师]} else {[副指导教师]}
    let private(k)=if blind {""} else {g(k)}
    let entries = (([作者姓名],authors.join("、"),[培养单位],private("school")),
      (discipline,g("major"),subject,g("direction")),
      ([指导教师],private("supervisor"),vice,private("co_supervisor")))
    block(width:100%,grid(columns:(auto,1fr,auto,1fr),column-gutter:6pt,row-gutter:10pt,align:left,
      ..entries.map(r=>([#r.at(0)：],r.at(1),[#r.at(2)：],r.at(3))).flatten()))
    v(26pt)
    if not blind {
      table(columns:(78pt,1fr,1fr,1.5fr), align:center, stroke:.45pt, inset:(x:4pt,y:5pt),
        [答辩日期],table.cell(colspan:3,g("defence_date")),[答辩委员会],[姓名],[职称],[工作单位],
        [主席],g("committee_chair"),g("chair_rank"),g("chair_unit"),
        [委员],table.cell(colspan:3,g("committee_members")))
    }
    v(1fr)
    if g("date")!="" {block[#g("date")]}
  })
  if not blind and g("cover_pdf") != "" { oni-embed-pdf-pages(g("cover_pdf"));pagebreak(weak:true) }
  title-page()
  signed-section()
  pagebreak(weak: true)
  let left-name = if blind { [] } else { school-line }
  let blank(n) = (binding and
    query(<bound-chapter-tail>).any(m => m.location().page() == n - 1) and
    query(<bound-chapter-start>).any(m => m.location().page() == n + 1))
  let footer-num(size: 9pt) = context if not blank(here().page()) {
    align(center, text(font: latin-serif, size: size, counter(page).display()))
  }
  let head(current) = {
    set par(first-line-indent: 0pt)
    set text(size: 10.5pt, font: cn)
    context if calc.odd(here().page()) { align(center, current) } else { align(center, left-name) }
    line(length: 100%, stroke: .75pt)
  }
  set page(numbering: none,
    number-align: center + bottom,
    header: none)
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
  set page(numbering: "I")
  counter(page).update(1)
  align(center, heading(numbering: none, outlined: false)[目　录])
  {
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    outline(title: none, depth: 3, indent: 1em)
  }
  if s("symbols") != none { shorthead([主要符号说明], s("symbols")) }
  if s("abbreviations") != none { shorthead([缩略语表], s("abbreviations")) }
  if binding { pagebreak(weak: true, to: "odd") } else { pagebreak(weak: true) }
  set page(numbering: "1", header-ascent: 10mm,
    footer-descent: 10mm,
    footer: footer-num(size: 7.5pt),
    header: context {
      let hs = query(heading.where(level: 1)).filter(h => h.location().page() <= here().page())
      let h = hs.last(default: none)
      let label = if h == none { [] } else if h.numbering == none { h.body }
        else { [#numbering(h.numbering, ..counter(heading).at(h.location()))　#h.body] }
      if not blank(here().page()) { head(label) }
    })
  counter(page).update(1)
  let fig-number(n) = context numbering(dash, calc.max(1, counter(heading).get().first()), n)
  set figure(numbering: fig-number)
  set figure.caption(separator: [　])
  set math.equation(numbering: n => [(#fig-number(n))], number-align: end)
  {
    show heading.where(level: 1): h => {
      if h.numbering != none {
        if binding {
          [#metadata(none)<bound-chapter-tail>#pagebreak(weak: true, to: "odd")#metadata(none)<bound-chapter-start>]
        } else { pagebreak(weak: true) }
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    slots.body
  }
  section([结　论], s("conclusion"))
  if slots.at("bib_entries", default: ()).len() > 0 and "bibliography" in slots {
    section([参考文献], render-bib(slots.bibliography, size: 12pt, leading: 8pt, entry-spacing: 8pt))
  }
  if not blind { section([发表论文和参加科研情况], s("publications")) }
  if "appendix" in slots {
    pagebreak(weak: true)
    heading(numbering: none)[附　录]
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    {
      set heading(numbering: "A.1")
      let app(k) = context numbering("A.1", calc.max(1, counter(heading).get().first()), k)
      set figure(numbering: app)
      set math.equation(numbering: n => [(#app(n))])
      slots.appendix
    }
  }
  if not blind {
    section([致　谢], if s("acknowledgements") == none { none }
      else { slots.acknowledgements })
  }
}
