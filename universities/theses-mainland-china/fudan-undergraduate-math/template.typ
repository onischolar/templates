#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let duplex = meta.at("duplex_print", default: false)
  let new-leaf() = if duplex { [#metadata(none)<fudan-math-before-recto>];pagebreak(weak: true, to: "odd") } else { pagebreak(weak: true) }
  let names = meta.authors.map(a => a.name)
  let title-en = meta.at("title_en", default: "")
  let classification = meta.at("classification", default: "")
  let margins = (x: 1in, y: 1.25in)
  let field(label, value) = if value != "" { block(width: 100%)[#label：#value] }
  let section(title, body, listed: true) = {
    new-leaf()
    heading(numbering: none, outlined: listed, title)
    body
  }

  set document(title: meta.title, author: names)
  set text(font: zh-serif, size: 10.5pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, leading: 8pt, spacing: 8pt, first-line-indent: (amount: 2em, all: true))

  let cover = meta.at("cover_pdf", default: "")
  if not meta.is_blind and cover != "" {
    oni-embed-pdf-pages(cover, pages: range(1,calc.max(1,calc.floor(meta.at("cover_pages", default: 1)))+1))
  } else {
    page(paper: "a4", margin: margins, header: none, footer: none)[
      #set par(first-line-indent: 0pt, justify: false, leading: 0.4em, spacing: 10pt)
      #align(right)[学校代码：10246]
      #v(0.5fr)
      #align(center)[
        #image("wordmark.svg",alt:"复旦大学校名", width: 46%)
        #v(10pt)
        #text(font: zh-sans, size: 22pt, weight: "bold")[本科毕业论文]
        #v(0.8fr)
        #text(font: zh-sans, size: 18pt, weight: "bold", meta.title)
        #if title-en != "" { v(10pt); text(font: latin-serif, size: 16pt, title-en) }
        #v(0.9fr)
        #block(width: 75%, align(left, text(size: 14pt)[
          #field("院系", meta.at("school", default: "数学科学学院"))
          #field("专业", meta.at("discipline", default: ""))
          #if not meta.is_blind {
            field("姓名", names.join("、"))
            field("学号", meta.at("student_id", default: ""))
            field("指导老师", meta.at("supervisor", default: ""))
          }
          #field("完成日期", meta.at("deposit_date", default: ""))
        ]))
        #v(0.55fr)
      ]
    ]
  }

  show heading: set text(font: zh-sans, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 22pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 24pt, below: 32pt)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 2): set align(center)
  show heading.where(level: 2): set block(above: 24pt, below: 6pt)
  show heading.where(level: 3): set text(size: 12pt)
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

  let main-start(p)={let a=query(<fudan-math-main>).first(default:none);if a==none{p}else{a.location().page()}}
  let chapters(p) = query(heading.where(level: 1)).filter(h => main-start(p) <= h.location().page() and h.location().page() <= p)
  let first-in-chapter(p) = p==main-start(p) or chapters(p).any(h => h.location().page() == p)
  let is-verso(p)=duplex and calc.even(p) and query(<fudan-math-before-recto>).any(m=>m.location().page()+1==p)
  let running() = context {
    let p = here().page()
    if not is-verso(p) and not first-in-chapter(p) {
      let odd = calc.odd(p - main-start(p) + 1)
      let current = chapters(p).at(-1, default: none)
      let start = if current == none { 0 } else { current.location().page() }
      let headings = if odd { query(heading.where(level: 2)).filter(h => start <= h.location().page() and h.location().page() <= p) } else { chapters(p) }
      let value = if headings.len() > 0 {
        let h = headings.last()
        if h.numbering == none { h.body }
        else { [#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body] }
      } else { [] }
      let n = str(p - main-start(p) + 1)
      set text(font: zh-serif, size: 10.5pt)
      grid(columns: (1fr, 1fr), if odd { value } else { n }, align(right, if odd { n } else { value }))
      v(1pt)
      line(length: 100%, stroke: 0.5pt)
    }
  }
  let footer(num) = context {
    if not is-verso(here().page()) and (num == "i" or first-in-chapter(here().page())) {
      align(center, text(font: latin-serif, size: 10.5pt, if num=="i"{counter(page).display(num)}else{str(here().page() - main-start(here().page()) + 1)}))
    }
  }
  set page(paper: "a4", margin: margins, numbering:"i",header: none, footer: footer("i"),
    header-ascent: 0.42cm, footer-descent: 1.1cm)
  counter(page).update(1)
  heading(numbering: none, outlined: false)[目　录]
  show outline.entry: set par(first-line-indent: 0pt)
  show outline.entry: set text(font: zh-serif, size: 10.5pt)
  outline(title: none, depth: 3, indent: 1em)
  if "abstract" in slots {
    pagebreak(weak: true)
    heading(numbering: none)[摘　要]
    slots.abstract
    if meta.keywords_list.len() > 0 { v(12pt); [*关键词：*#meta.keywords_list.join("，")] }
    pagebreak(weak: true)
  }
  if "abstract-en" in slots {
    pagebreak(weak: true)
    set text(font: latin-serif, lang: "en")
    show heading: set text(font: latin-sans)
    heading(numbering: none)[Abstract]
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { parbreak(); [*Keywords:* #meta.keywords_en_list.join("; ")] }
    if classification != "" { parbreak(); [*CLC code:* #classification] }
    pagebreak(weak: true)
  }
  if "symbols" in slots { section([符号与缩略语], slots.symbols) }

  new-leaf()
  set page(numbering:"1",header: running(), footer: footer("1"))
  counter(page).update(1)
  counter(heading).update(0)
  [#metadata(none)<fudan-math-main>]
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
    let nodes=if doc.func()==[].func(){doc.children}else{(doc,)}
    let root(x)=x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true)
    if appendix{let k=nodes.position(root);if k==none{new-leaf();ch=1;heading(numbering:none,[附录 A])}else{let p=nodes.slice(0,k);let j=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);let a=if j==none{()}else{(p.at(j),)};let intro=if j==none{p}else{p.slice(0,j)+p.slice(j+1)};nodes=a+(nodes.at(k),)+intro+nodes.slice(k+1)}}
    for node in nodes {
      if root(node) {
        render(pending, ch)
        pending = ()
        ch += 1
        new-leaf()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        node
      } else { pending.push(node) }
    }
    render(pending, ch)
  }
  content(slots.body)
  if "appendix" in slots {
    counter(heading).update(0)
    content(slots.appendix, appendix: true)
  }
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 6pt, entry-spacing: 6pt, hanging-indent: 1em))
  }
  if not meta.is_blind {
    if "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
  }
  if not meta.is_blind and meta.at("statement_pdf", default: "") != "" {
    oni-embed-pdf-pages(meta.statement_pdf)
  }
}
