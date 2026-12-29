#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let level = meta.at("degree_level", default: "")
  let track = meta.at("degree_track", default: "")
  let english-title = meta.at("title_en", default: "")
  let authors = meta.authors.map(a => a.name)
  let classification = meta.at("classification", default: "")
  let project = meta.at("program_label", default: "")
  let school = meta.at("school", default: "")
  let discipline = meta.at("discipline", default: "")
  let deposit = meta.at("deposit_date", default: "")
  let confidentiality = meta.at("secrecy", default: "")
  let field(label, v) = if v != "" { block(width: 100%)[#label：#v] }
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
    page(paper: "a4", margin: 1in, header: none, footer: none)[
      #set par(first-line-indent: 0pt, justify: false, leading: 0.35em, spacing: 9pt)
      #if confidentiality != "" { align(right, field("密级", confidentiality)) }
      #grid(columns: (1fr, 1fr), column-gutter: 8pt,
        field("中图分类号", classification), align(right, [学校代码：10246]),
        [], align(right, project))
      #v(0.45fr)
      #align(center)[
        #if not meta.is_blind { image("wordmark.png",alt:"复旦大学校名", width: 7.6cm); v(10pt) }
        #text(font: zh-sans, size: 24pt, weight: "bold")[#level#[]学位论文]
        #if track != "" { v(7pt); text(font: zh-serif, size: 18pt)[（#track）] }
        #v(0.8fr)
        #text(font: zh-serif, size: 22pt, weight: "bold", meta.title)
        #if english-title != "" { v(10pt); text(font: latin-serif, size: 16pt, weight: "bold", english-title) }
        #v(0.9fr)
        #block(width: 72%, align(left, text(size: 14pt)[
          #if not meta.is_blind {
            field("学 生 姓 名", authors.join("、"))
            field("学　　号", meta.at("student_id", default: ""))
            field("导师姓名、职称", meta.at("supervisor", default: ""))
          }
          #field("学 科 专 业", discipline)
          #field("培 养 单 位", school)
          #field("论文提交日期", deposit)
        ]))
        #v(0.45fr)
      ]
    ]
  }

  show heading: set text(font: zh-sans, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 24pt, below: 18pt)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 2): set block(above: 24pt, below: 6pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 3): set block(above: 12pt, below: 6pt)
  show heading.where(level: 4): set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 4): set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 11pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 0.3em)
  show figure.caption: set figure.caption(separator: h(1em))
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 0.25em)

  if not meta.is_blind and "advisor-group" in slots {
    page(paper: "a4", margin: 1in, header: none, footer: none)[
      #heading(numbering: none, outlined: false)[指导小组成员名单]
      #slots.at("advisor-group")
    ]
  }

  let front-num=context {
    let p=here().page()
    if not (query(<fudan-front-tail>).last().location().page()==p - 1 and
        query(<fudan-body-start>).any(e=>e.location().page()==p + 1)){align(center,text(font:latin-serif,size:12pt,counter(page).display("I")))}
  }
  set page(paper: "a4", margin: 1in, numbering: "I", number-align: center + bottom, footer: front-num)
  counter(page).update(1)
  heading(numbering: none, outlined: false)[目录]
  show outline.entry: set par(first-line-indent: 0pt)
  show outline.entry.where(level: 1): set text(font: zh-sans, size: 12pt)
  outline(title: none, depth: 3, indent: 1em)
  [#metadata(none)<fudan-front-tail>]
  if "abstract" in slots {
    pagebreak(weak: true)
    align(center, block(above: 18pt, below: 12pt, text(size: 16pt, weight: "bold", meta.title)))
    show heading: set align(left)
    heading(numbering: none)[摘要：]
    slots.abstract
    if meta.keywords_list.len() > 0 { parbreak(); [*关键词：*#meta.keywords_list.join("；")] }
    [#metadata(none)<fudan-front-tail>]
  }
  if "abstract-en" in slots {
    pagebreak(weak: true)
    set text(font: latin-serif, lang: "en")
    show heading: set align(left)
    show heading: set text(font: latin-serif)
    if english-title != "" {
      align(center, block(above: 18pt, below: 12pt, text(size: 16pt, weight: "bold", english-title)))
    }
    heading(numbering: none)[Abstract]
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { parbreak(); [*Keywords:* #meta.keywords_en_list.join("; ")] }
    [#metadata(none)<fudan-front-tail>]
  }
  context {
    for item in ((kind: image, title: [插图清单]), (kind: table, title: [附表清单])) {
      let target = figure.where(kind: item.kind, outlined: true)
      if query(target).len() > 0 {
        section(item.title, outline(title: none, target: target))
        [#metadata(none)<fudan-front-tail>]
      }
    }
  }
  if "symbols" in slots { section([符号与缩略语], slots.symbols); [#metadata(none)<fudan-front-tail>] }

  [#metadata(none)<fudan-front-tail>]
  pagebreak(weak: true, to: "odd")
  [#metadata(none)<fudan-body-start>]
  set page(numbering: "1", footer:auto)
  counter(page).update(1)
  counter(heading).update(0)
  let content(doc, appendix: false) = {
    set heading(numbering: (..v) => {
      let ns = v.pos()
      if ns.len()==0 { [] } else if appendix and ns.len() == 1 { [附录 #numbering("A", ns.first())] }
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
    let nodes = if doc.func() == [].func() { doc.children } else { (doc,) }
    if appendix {
      let first = nodes.position(node => node.func() == heading and node.at("depth",default:1)==1 and node.at("outlined",default:true))
      if first == none { nodes.insert(0,heading([])) }
      else if first > 0 {
        let prefix = nodes.slice(0, first)
        let anchor = if prefix.len()>0 and repr(prefix.last().func())=="context" { (prefix.pop(),) } else { () }
        // Preserve all source content; the chapter heading must precede its introduction.
        nodes = anchor + (nodes.at(first),) + prefix + nodes.slice(first+1)
      }
    }
    for node in nodes {
      if node.func() == heading and node.at("depth", default: 1) == 1 and node.at("outlined", default: true) {
        render(pending, ch)
        pending = ()
        ch += 1
        pagebreak(weak: true)
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        node
      } else { pending.push(node) }
    }
    render(pending, ch)
  }
  content(slots.body)
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 12pt, leading: 8pt, entry-spacing: 8pt, hanging-indent: 1em))
  }
  if "appendix" in slots {
    counter(heading).update(0)
    content(slots.appendix, appendix: true)
  }
  if not meta.is_blind {
    if "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
    if "publications" in slots { section([攻读学位期间的研究成果], slots.publications) }
    let statement = meta.at("statement_pdf", default: "")
    if statement != "" { oni-embed-pdf-pages(statement, pages: range(1,calc.max(1,calc.floor(meta.at("statement_pages", default: 1)))+1)) }
    else if "declaration" in slots {
      page(paper: "a4", margin: 1in, header: none, footer: none, numbering: none)[
        #heading(numbering: none, outlined: false)[学位论文独创性声明与使用授权声明]
        #slots.declaration
      ]
    }
  } else if "publications-blind" in slots {
    section([攻读学位期间的研究成果], slots.at("publications-blind"))
  }
}
