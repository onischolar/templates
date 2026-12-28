#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let names = meta.authors.map(a => a.name)
  let margins = (x: 3.17cm, y: 2.54cm)
  let field(label, value, separator: "：") = if value != "" {
    block(width: 100%)[#label#separator#value]
  }
  let id = meta.at("student_id", default: "")
  let roman = meta.at("heading_style", default: "chinese")
  let serial = meta.at("serial_numbering", default: false)
  let table-size = if meta.at("small_tables", default: false) { 10.5pt } else { 12pt }
  let titlecase-word(s) = {
    let letters = s.clusters()
    if letters.len() == 0 { s } else { upper(letters.first()) + letters.slice(1).join() }
  }
  let keyword-list(words, en: false) = if words.len() != 0 {
    v(20pt)
    let label = if en { [Key Words:] } else { [关键词：] }
    let body = if en { words.map(titlecase-word).join("; ") } else { words.join("；") }
    block({
      set par(first-line-indent: 0pt, hanging-indent: 0pt, justify: false, leading: 10.4pt)
      grid(columns: (if en { 6.5em } else { 4em }, 1fr), text(weight: "bold", label), body)
    })
  }
  let ughead = align(center, text(font: zh-serif, size: 9pt)[中国科学技术大学本科毕业论文])
  let section(title, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed, title)
    body
  }

  set document(title: meta.title, author: names)
  set text(font: zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, leading: 10.4pt, spacing: 10.4pt, first-line-indent: (amount: 2em, all: true))

  let outer-cover = meta.at("outer_cover_pdf", default: "")
  if not meta.is_blind and outer-cover != "" { oni-embed-pdf-pages(outer-cover) }
  let official-cover = meta.at("cover_pdf", default: "")
  if not meta.is_blind and official-cover != "" {
    oni-embed-pdf-pages(official-cover, pages: range(1,calc.max(1,calc.floor(meta.at("cover_pages", default: 1)))+1))
  } else {
    page(paper: "a4", margin: margins, header: none, footer: none)[
      #set par(first-line-indent: 0pt, justify: false, leading: 0.35em, spacing: 10pt)
      #align(center)[
        #v(30pt)
        #text(font: zh-sans, size: 36pt)[中国科学技术大学]
        #v(22pt)
        #text(font: zh-sans, size: 56pt)[本科毕业论文]
        #v(18pt)
        #image("seal.png", width: 4.6cm, alt: "中国科学技术大学校徽")
        #v(0.7fr)
        #text(font: zh-sans, size: 26pt, weight: "bold", meta.title)
        #v(0.55fr)
        #block(width: 76%, align(left, text(font: zh-sans, size: 16pt)[
          #if not meta.is_blind {
            field("作者姓名", names.join("、"))
            field("学号", id)
          }
          #field("专业", meta.at("discipline", default: ""))
          #if not meta.is_blind { field("导师", meta.at("supervisor", default: "")) }
          #field("完成时间", meta.at("deposit_date", default: ""))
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
  show heading.where(level: 1): set par(leading: 0.2em)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 2): set block(above: 24pt, below: 6pt)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 3): set block(above: 12pt, below: 6pt)
  show heading.where(level: 4): set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 4): set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 12pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 0.3em)
  show figure.caption: set figure.caption(separator: h(1em))
  show figure.caption: set block(above: 6pt, below: 6pt)
  show table: set text(size: table-size)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 0.25em)

  if not meta.is_blind {
    let agreement = meta.at("statement_pdf", default: "")
    if agreement != "" { oni-embed-pdf-pages(agreement, pages: range(1,calc.max(1,calc.floor(meta.at("statement_pages", default: 1)))+1)) }
    else {
      page(paper: "a4", margin: margins, header: ughead, footer: none)[
        #heading(numbering: none, outlined: false)[中国科学技术大学本科毕业论文学术诚信承诺书]
        #if "declaration" in slots { slots.declaration } else {
          [本人郑重承诺：所呈交的本科毕业论文，是本人在导师指导下进行研究工作所取得的成果。除已特别加以标注和致谢的地方外，论文中不包含任何他人已经发表或撰写过的研究成果。与我一同工作的同志对本研究做出的贡献均已在论文中作了明确的说明。如出现侵犯他人知识产权的行为，由本人承担相应法律责任。本人承诺不存在抄袭、伪造、篡改、代写、买卖毕业论文（设计）等违纪行为。]
          v(32pt)
          align(right, [作者签名：#box(line(length: 45mm, stroke: 0.45pt))])
          v(18pt); align(right, [签字日期：#box(line(length: 45mm, stroke: 0.45pt))])
        }
      ]
    }
  }
  let foot() = context { align(center, text(font: zh-serif, size: 9pt, counter(page).display("1"))) }
  set page(paper: "a4", margin: margins, header: ughead, footer: none,
    header-ascent: 0.51cm, footer-descent: 0.79cm)
  if "abstract" in slots {
    heading(numbering: none, outlined: false)[摘　要]
    slots.abstract
    keyword-list(meta.keywords_list)
    pagebreak(weak: true)
  }
  if "abstract-en" in slots {
    set text(font: latin-serif, lang: "en")
    show heading: set text(font: latin-serif)
    heading(numbering: none, outlined: false)[ABSTRACT]
    slots.at("abstract-en")
    keyword-list(meta.keywords_en_list, en: true)
    pagebreak(weak: true)
  }
  set page(footer: foot())
  counter(page).update(1)
  heading(numbering: none, outlined: false)[目　录]
  show outline.entry: set par(first-line-indent: 0pt)
  show outline.entry: set text(font: zh-serif, size: 12pt)
  show outline.entry.where(level: 1): set text(weight: "bold")
  outline(title: none, depth: 3, indent: 2em)
  if "symbols" in slots { section([符号和缩略语说明], slots.symbols, listed: false) }
  pagebreak(weak: true)
  set page(margin: (x: 3.17cm, top: 2.5cm, bottom: 3cm))
  counter(heading).update(0)
  let content(doc, appendix: false) = {
    set heading(numbering: (..v) => {
      let ns = v.pos()
      if appendix and ns.len() == 1 { [附录 #numbering("A", ns.first())] }
      else if appendix { numbering("A.1", ..ns) }
      else if ns.len() == 4 { numbering("1.", ns.last()) }
      else if ns.len() >= 5 { numbering("（1）", ns.last()) }
      else if roman == "chinese" {
        let last = ns.last()
        if ns.len() == 1 { [第#numbering("一", last)章　] }
        else if ns.len() == 2 { [第#numbering("一", last)节　] }
        else { numbering("一、", last) }
      }
      else if ns.len() == 1 and roman != "decimal" { [第 #ns.first() 章　] }
      else { numbering("1.1", ..ns) }
    })
    let pending = ()
    let ch = 0
    let render(items, idx) = {
      let seq(n) = if idx == 0 or (serial and not appendix) { str(n) } else { numbering(if appendix { "A.1" } else { "1.1" }, idx, n) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: seq)
      show figure.where(kind: table): set figure(supplement: [表], numbering: seq)
      set math.equation(numbering: n => [(#seq(n))], supplement: [式])
      items.join()
    }
    let nodes=if doc.func()==[].func(){doc.children}else{(doc,)}
    if appendix{
      let first=nodes.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true))
      if first!=none and first>0{
        let intro=nodes.slice(0,first)
        let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
        nodes=anchor+(nodes.at(first),)+intro+nodes.slice(first+1)
      }
    }
    for node in nodes {
      if node.func() == heading and node.at("depth", default: 1) == 1 and node.at("outlined", default: true) {
        render(pending, ch)
        pending = ()
        ch += 1
        pagebreak(weak: true)
        if appendix or not serial {
          counter(figure.where(kind: image)).update(0)
          counter(figure.where(kind: table)).update(0)
          counter(math.equation).update(0)
        }
        node
      } else { pending.push(node) }
    }
    render(pending, ch)
  }
  content(slots.body)
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 12pt, leading: 10.4pt, entry-spacing: 10.4pt, hanging-indent: 2em))
  }
  if "appendix" in slots {
    counter(heading).update(0)
    let doc = slots.appendix
    let parts = if doc.func() == [].func() { doc.children } else { (doc,) }
    if parts.any(c => c.func() == heading and c.depth == 1) { content(doc, appendix: true) }
    else {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind: image): set figure(supplement: [图], numbering: n => [A.#n])
      show figure.where(kind: table): set figure(supplement: [表], numbering: n => [A.#n])
      set math.equation(numbering: n => [(A.#n)], supplement: [式])
      section([附 录], doc)
    }
  }
  if not meta.is_blind {
    if "acknowledgements" in slots {
      section([致谢], {
        slots.acknowledgements
        let date = meta.at("deposit_date", default: "")
        if date != "" { v(20pt); align(right, date) }
      })
    }
    if "biography" in slots { section([在读期间取得的研究成果及个人简介], slots.biography) }
  }
}
