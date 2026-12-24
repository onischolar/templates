#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let names = meta.authors.map(a => a.name)
  let id = meta.at("student_id", default: "")
  let title-en = meta.at("title_en", default: "")
  let supervisor = meta.at("supervisor", default: "")
  let school = meta.at("school", default: "")
  let major = meta.at("discipline", default: "")
  let grade = meta.at("cohort", default: "")
  let level = meta.at("degree_level", default: "")
  let margins = (top: 2.5cm, left: 2.5cm, bottom: 2cm, right: 2cm)
  let field(label, value, sep: "：") = if value != "" { block(width: 100%)[#label#sep#value] }
  let section(title, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed, title)
    body
  }

  set document(title: meta.title, author: names)
  set text(font: zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, leading: 8.4pt, spacing: 8.4pt, first-line-indent: (amount: 2em, all: true))

  let cover-pdf = meta.at("cover_pdf", default: "")
  if not meta.is_blind and cover-pdf != "" {
    oni-embed-pdf-pages(cover-pdf, pages: meta.at("cover_pages", default: (1,)))
  } else {
    page(paper: "a4", margin: margins, header: none, footer: none)[
      #set par(first-line-indent: 0pt, justify: false, leading: 0.4em, spacing: 10pt)
      #align(center)[
        #image("wordmark.png", width: 3.8cm)
        #v(16pt)
        #text(font: zh-sans, size: 26pt, weight: "bold")[南京大学本科生毕业论文]
        #v(0.7fr)
        #text(font: zh-serif, size: 16pt, weight: "bold", meta.title)
        #if title-en != "" { v(10pt); text(font: latin-serif, size: 14pt, title-en) }
        #v(0.65fr)
        #block(width: 78%, align(left, text(size: 15pt)[
          #if not meta.is_blind { field("作者", names.join("、")); field("学号", id) }
          #field("院系", school)
          #field("专业", major)
          #field("年级", grade)
          #if not meta.is_blind { field("指导教师", supervisor) }
        ]))
        #v(0.7fr)
        #if meta.at("deposit_date", default: "") != "" { text(size: 15pt, meta.deposit_date) }
      ]
    ]
  }

  show heading: set text(font: zh-sans, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 24pt, below: 18pt)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 2): set block(above: 24pt, below: 6pt)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 3): set block(above: 12pt, below: 6pt)
  show heading.where(level: 4): set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 4): set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 0.3em)
  show figure.caption: set figure.caption(separator: h(1em))
  show figure.caption: set block(above: 6pt, below: 6pt)
  show table: set text(size: 10.5pt)
  set footnote(numbering: n => context {
    let notes = query(footnote)
    if n > 0 and n <= notes.len() {
      let sheet = notes.at(n - 1).location().page()
      numbering("1", notes.slice(0, n).filter(f => f.location().page() == sheet).len())
    } else { numbering("1", n) }
  })
  show footnote.entry: set text(size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 0.25em)

  if not meta.is_blind {
    let agreement = meta.at("statement_pdf", default: "")
    if agreement != "" { oni-embed-pdf-pages(agreement, pages: meta.at("statement_pages", default: (1,))) }
    else if "declaration" in slots {
      page(paper: "a4", margin: margins, header: none, footer: none)[
        #heading(numbering: none, outlined: false)[本科毕业论文诚信承诺书]
        #slots.declaration
      ]
    }
  }
  let blank-front(p) = (query(<nju-recto-tail>).any(e=>e.location().page()==p - 1) and
    query(<nju-recto-start>).any(e=>e.location().page()==p + 1))
  let foot(n) = context { if blank-front(here().page()){return}; align(center, text(font: latin-serif, size: 10.5pt, counter(page).display(n))) }
  set page(paper: "a4", margin: margins, header: none, footer: foot("I"))
  counter(page).update(1)
  if "abstract" in slots {
    heading(numbering: none, outlined: false)[摘　要]
    set text(font: zh-kai)
    slots.abstract
    if meta.keywords_list.len() > 0 { parbreak(); [*关键词：*#meta.keywords_list.join("；")] }
    pagebreak(weak: true)
  }
  if "abstract-en" in slots {
    set text(font: latin-serif, lang: "en")
    show heading: set text(font: latin-serif)
    heading(numbering: none, outlined: false)[Abstract]
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { parbreak(); [*Keywords:* #meta.keywords_en_list.join("; ")] }
    pagebreak(weak: true)
  }
  {
    show heading: set text(font: zh-serif, size: 16pt, weight: "bold")
    heading(numbering: none, outlined: false)[目　录]
  }
  show outline.entry: set par(first-line-indent: 0pt)
  show outline.entry: set text(font: zh-serif, size: 12pt)
  show outline.entry.where(level: 1): set text(font: zh-sans, size: 14pt)
  outline(title: none, depth: 3, indent: 1em)
  [#metadata(none)<nju-recto-tail>]
  pagebreak(weak: true, to: "odd")
  [#metadata(none)<nju-recto-start>]
  set page(footer: foot("1"))
  counter(page).update(1)
  counter(heading).update(0)
  let content(doc, appendix: false) = {
    set heading(numbering: (..v) => {
      let ns = v.pos()
      if appendix and ns.len() == 1 { [附录 #numbering("A", ns.first())] }
      
      else { numbering(if appendix { "A.1" } else { "1.1" }, ..ns) }
    })
    let pending = ()
    let ch = 0
    let render(items, idx) = {
      let seq(n) = if idx == 0 { str(n) } else { numbering(if appendix { "A-1" } else { "1-1" }, idx, n) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: seq)
      show figure.where(kind: table): set figure(supplement: [表], numbering: seq)
      set math.equation(numbering: n => [(#seq(n))], supplement: [式])
      items.join()
    }
    let xs=if doc.func()==[].func(){doc.children}else{(doc,)}
    if appendix {
      let k=xs.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true))
      if k==none{xs=(heading([]),)+xs}
      else if k>0{let pre=xs.slice(0,k);let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()};xs=anchor+(xs.at(k),)+pre+xs.slice(k+1)}
    }
    for node in xs {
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
    section([参考文献], render-bib(slots.bibliography, size: 12pt, leading: 8.4pt, entry-spacing: 8.4pt, hanging-indent: 1em))
  }
  if not meta.is_blind {
    if "publications" in slots { section([相关科研成果目录], slots.publications) }
    if "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
  }
  if "appendix" in slots {
    counter(heading).update(0)
    content(slots.appendix, appendix: true)
  }
}
