#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let address = "北京印刷学院"
  let cn = latin-serif.slice(0, 2) + zh-serif + latin-serif
  let hei = zh-sans + latin-sans
  let authors = if blind { () } else { meta.authors.map(a => a.name) }
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let kind = g("degree_kind", d: "academic-master")
  let school-line = address + "硕士学位论文"
  let binding = g("print_binding", d: false)
  let chapter-id = "1.1"
  let dash = "1-1"
  let lead = 8pt
  let chapter-number(..nn) = {
    let n = nn.pos()
    if n.len() == 1 {
      [第#{ str(n.first()) }章]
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
  set page(paper: "a4", margin: (left:35mm,right:25mm,top:30mm,bottom:25mm), numbering: none)
  set text(font: cn, lang: "zh", region: "CN", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  set heading(numbering: chapter-number)
  show heading: set text(font: hei, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show heading: set block(above: 24pt, below: 18pt)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 3): set text(size: 14pt)

  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 24pt, below: 18pt)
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
  let title-page(outer: false) = align(center, {
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    set text(size: if outer { 14pt } else { 10.5pt })
    grid(columns: (1fr, 1fr), align: (left, right), [学校代码：10015], [密级：#g("secrecy", d: "公开")])
    v(if outer { 14pt } else { 40pt })
    image("school-name.png", width: if outer { 133pt } else { 132pt })
    v(if outer { 5pt } else { 18pt })
    block(text(font: cn, size: if outer { 18pt } else { 22pt }, weight: if outer { "regular" } else { "bold" })[硕士学位论文])
    v(if outer { 110pt } else { 46pt })
    block(text(font: if outer { hei } else { cn }, size: if outer { 26pt } else { 15pt }, meta.title))
    if g("title_en") != "" {
      v(if outer { 0pt } else { 18pt })
      block(text(font: latin-serif + zh-serif, size: if outer { 18pt } else { 15pt }, g("title_en")))
    }
    v(if outer { 180pt } else { 50pt })
    set text(size: if outer { 16pt } else { 14pt })
    let field(k,l) = [#l：#g(k)]
    let subject = if kind.starts-with("professional") { [专业学位] } else if outer { [学　　科] } else { [学科名称] }
    if outer {
      block[#subject：#g("major")]
      if not blind { block[作　　者：#authors.join("、")] }
      named-label([指导教师], g("supervisor") + " " + g("supervisor_rank"))
      named-label([　　　　　], g("second_supervisor"))
    } else {
      align(left,{
        grid(columns: (1fr,1fr), column-gutter: 5pt, row-gutter: 17pt,
          if blind { [] } else { [作者姓名：#authors.join("、")] },
          if blind { [] } else { field("student_no", [学　　号]) },
          if blind { [] } else { field("supervisor", [导师姓名]) },
          if blind { [] } else { field("supervisor_rank", [导师职称]) },
          if blind { [] } else { g("second_supervisor") },[],
          [#subject：#g("major")],[学位级别：硕士])
      })
    }
    v(1fr)
    if g("date") != "" { block[#g("date")] }
    v(if outer { 39pt } else { 26pt })
  })
  if not blind {
    if g("cover_pdf") != "" { oni-embed-pdf-pages(g("cover_pdf")) }
    else {
      { set page(margin: (left: 25mm,right: 25mm,top: 23mm,bottom: 30mm))
        title-page(outer: true) }
    }
  }
  pagebreak(weak: true)
  title-page()
  pagebreak(weak: true)
  let left-name = if blind { [] } else { school-line }
  let blank(n) = (binding and query(<bigc-bound-tail>).any(x => x.location().page() == n - 1)
    and query(<bigc-bound-next>).any(x => x.location().page() == n + 1))
  let footer-num(size: 9pt) = context if not blank(here().page()) {
    align(center, text(font: latin-serif, size: size, counter(page).display()))
  }
  let head(current) = {
    set par(first-line-indent: 0pt)
    set text(size: 10.5pt, font: cn)
    [#left-name #h(1fr) #current]
    line(length: 100%, stroke: .75pt)
  }
  set page(numbering: "I", header-ascent: 14mm, footer-descent: 10mm,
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
      words("keywords_en_list", [KEYWORDS: ], "; ")
    })
  }
  pagebreak(weak: true)

  align(center, heading(numbering: none, outlined: false)[目　录])
  {
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    outline(title: none, depth: 3, indent: 1em)
  }
  if s("symbols") != none { shorthead([主要符号说明], s("symbols")) }
  if s("illustrations") != none { shorthead([图表清单], s("illustrations")) }
  if binding { pagebreak(weak: true, to: "odd") } else { pagebreak(weak: true) }
  set page(numbering: "1", header-ascent: 14mm,
    footer-descent: 10mm,
    footer: footer-num(size: 9pt),
    header: context {
      let hs = query(heading.where(level: 1)).filter(h => h.location().page() <= here().page())
      let h = hs.last(default: none)
      let label = if h == none { [] } else if h.numbering == none { h.body }
        else { h.body }
      if not blank(here().page()) { head(label) }
    })
  counter(page).update(1)
  let fig-number(n) = numbering(dash, calc.max(1, counter(heading).get().first()), n)
  set figure(numbering: fig-number)
  show figure.where(kind:image): f=>if f.placement==none{block(above:20pt,below:20pt,f)}else{f}
  show figure.where(kind:table): f=>{
    show table:t=>{
      let header=t.children.first(default:none)
      if header==none or header.func()!=table.header or t.children.any(x=>x.func()==table.hline){t}
      else{
        let token=("bigc-table",f.location())
        let title=table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,context{
          metadata(token)
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and f.caption!=none{
            block(inset:(bottom:5pt),align(center,text(font:cn,size:10.5pt,[表#numbering(f.numbering,..f.caption.counter.at(f.location()))（续表） #f.caption.body])))
          }
        })
        table(columns:t.columns,rows:t.rows,align:t.align,inset:t.inset,stroke:none,
          table.header(title,table.hline(stroke:.9pt),..header.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.9pt))
      }
    }
    block(above:20pt,below:20pt,breakable:true,f)
  }
  set figure.caption(separator: [　])
  set math.equation(numbering: n => [(#fig-number(n))], number-align: end)
  {
    show heading.where(level: 1): h => {
      if h.numbering != none {
        if binding {
          [#metadata(none)<bigc-bound-tail>#pagebreak(weak: true, to: "odd")#metadata(none)<bigc-bound-next>]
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
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) and "bibliography" in slots {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 5.5pt, entry-spacing: 5.5pt))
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
  if not blind { section([致　谢], s("acknowledgements")) }
  signed-section()
}
