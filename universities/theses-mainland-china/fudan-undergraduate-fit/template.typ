#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let cover-kind = meta.at("project_type", default: "毕业论文")
  let authors = meta.authors.map(a => a.name)
  let cover-title = [本科#cover-kind]
  let margins = (x: 1.25in, y: 1in)
  let field(label, value) = if value != "" {
    block(width: 100%)[#label：#value]
    v(6pt)
  }
  let section(title, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed, title)
    body
  }

  set document(title: meta.title, author: authors)
  set text(font: zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, leading: 10.4pt, spacing: 10.4pt, first-line-indent: (amount: 2em, all: true))

  let cover = meta.at("cover_pdf", default: "")
  if not meta.is_blind and cover != "" {
    oni-embed-pdf-pages(cover, pages: range(1,calc.max(1,calc.floor(meta.at("cover_pages", default: 1)))+1))
  } else {
    page(paper: "a4", margin: margins, header: none, footer: none)[
      #set par(first-line-indent: 0pt, justify: false, leading: 0.4em, spacing: 8pt)
      #align(center)[
        #image("wordmark.png",alt:"复旦大学校名", width: 7cm)
        #v(0.4fr)
        #text(font: zh-sans, size: 35pt, weight: "bold", cover-title)
        #v(12pt)
        #image("seal.png",alt:"复旦大学校徽", width: 3.7cm)
        #v(1fr)
        #text(font: zh-sans, size: 18pt, weight: "bold", meta.title)
        #v(0.9fr)
        #block(width: 79%, align(left, text(font: zh-sans, size: 15pt)[
          #if not meta.is_blind {
            grid(columns: (1fr, 1fr), gutter: 0.75em,
              field("姓　名", authors.join("、")), field("学　号", meta.at("student_id", default: "")))
          }
          #field("院　系", meta.at("school", default: ""))
          #field("专　业", meta.at("discipline", default: ""))
          #if not meta.is_blind {
            grid(columns: (1fr, 1fr), gutter: 0.75em,
              field("指导教师", meta.at("supervisor", default: "")),
              field("职　称", meta.at("supervisor_title", default: "")))
            field("单　位", meta.at("organization", default: ""))
          }
          #field("完成日期", meta.at("deposit_date", default: ""))
        ]))
        #v(0.55fr)
      ]
    ]
  }

  show heading: set text(font: zh-sans, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 24pt, below: 18pt)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 2): set block(above: 24pt, below: 6pt)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 3): set block(above: 12pt, below: 6pt)
  show heading.where(level: 4): set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 4): set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 0.3em)
  show figure.caption: set figure.caption(separator: h(1em))
  show figure.caption: set block(above: 6pt, below: 6pt)
  show table: set text(size: 10pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 0.25em)

  if not meta.is_blind {
    let agreement = meta.at("statement_pdf", default: "")
    if agreement != "" { oni-embed-pdf-pages(agreement, pages: range(1,calc.max(1,calc.floor(meta.at("statement_pages", default: 1)))+1)) }
    else if "declaration" in slots {
      page(paper: "a4", margin: margins, header: none, footer: none)[
        #heading(numbering: none, outlined: false)[论文撰写人承诺书]
        #slots.declaration
      ]
    }
  }
  let running(fixed: none) = context {
    let p = here().page()
    let start=query(<fudan-fit-body-start>).first(default:none)
    let roots = query(heading.where(level: 1, outlined: true)).filter(h => h.location().page() <= p and (start==none or h.location().page()>=start.location().page()))
    let txt = if fixed != none { fixed } else if roots.len() > 0 {
      let h = roots.last()
      if h.numbering == none { h.body }
      else { [#numbering(h.numbering, ..counter(heading).at(h.location()))#h.body] }
    }
    align(center, text(font: zh-serif, size: 10.5pt, txt))
  }
  let footer(num) = context { align(center, text(font: latin-serif, size: 9pt, counter(page).display(num))) }
  set page(paper: "a4", margin: margins, header: running(fixed: [目录]), footer: footer("I"),
    header-ascent: 0.05cm, footer-descent: 0.8cm)
  counter(page).update(1)
  context if query(heading.where(outlined:true)).len()>0 {
    heading(numbering:none,outlined:false)[目　录]
    show outline.entry: set par(first-line-indent:0pt)
    show outline.entry: set text(font:zh-serif,size:12pt)
    outline(title:none,depth:3,indent:1em)
  }
  if "abstract" in slots {
    pagebreak(weak: true)
    set page(header: running(fixed: [摘要]))
    heading(numbering: none)[摘　要]
    slots.abstract
    if meta.keywords_list.len() > 0 { v(12pt); [*关键词：*#meta.keywords_list.join("，")] }
    pagebreak(weak: true)
  }
  if "abstract-en" in slots {
    pagebreak(weak: true)
    set page(header: running(fixed: [ABSTRACT]))
    set text(font: latin-serif, lang: "en")
    show heading: set text(font: latin-sans)
    heading(numbering: none)[ABSTRACT]
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { v(12pt); [*Key Words:* #meta.keywords_en_list.join(", ")] }
    pagebreak(weak: true)
  }
  if "symbols" in slots { section([符号与缩略语], slots.symbols) }

  pagebreak(weak: true)
  set page(header: running(), footer: footer("1"))
  counter(page).update(1)
  counter(heading).update(0)
  [#metadata(none)<fudan-fit-body-start>]
  let content(doc, appendix: false) = {
    set heading(numbering: (..v) => {
      let ns = v.pos()
      if appendix and ns.len() == 1 { [附录 #numbering("A", ns.first())] }
      else if not appendix and ns.len() == 1 { [第#numbering("一", ns.first())章　] }
      else { numbering(if appendix { "A.1" } else { "1.1" }, ..ns) }
    })
    let pending = ()
    let ch = 0
    let render(items, idx) = {
      let seq(n) = if idx == 0 { str(n) } else { numbering(if appendix { "A.1" } else { "1.1" }, idx, n) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: seq)
      show figure.where(kind: table): set figure(supplement: [表], numbering: seq)
      set math.equation(numbering: n => [(#seq(n))], supplement: [式])
      items.join()
    }
    for node in (if doc.func() == [].func() { doc.children } else { (doc,) }) {
      if node.func() == heading and node.at("depth", default: 1) == 1 and node.at("outlined", default: true) {
        let first-appendix = appendix and ch == 0
        let prefix = if first-appendix {pending} else {()}
        if not first-appendix{render(pending,ch)}
        pending = ()
        ch += 1
        pagebreak(weak: true)
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
        node
        if prefix.len()>0{render(prefix,ch)}
      } else { pending.push(node) }
    }
    if appendix and ch==0{pagebreak(weak:true);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);heading(level:1)[];ch=1}
    render(pending, ch)
  }
  content(slots.body)
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 12pt, leading: 8pt, entry-spacing: 8pt, hanging-indent: 2em))
  }
  if "appendix" in slots {
    counter(heading).update(0)
    content(slots.appendix, appendix: true)
  }
  if not meta.is_blind {
    if "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
    if "evaluation" in slots {
      page(paper: "a4", margin: margins, header: none, footer: none)[
        #heading(numbering: none, outlined: false)[综合评价]
        #slots.evaluation
      ]
    }
  }
}
