#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let names = meta.authors.map(a => a.name)
  let margins = (x: 3.17cm, y: 2.54cm)
  let val(key) = meta.at(key, default: "")
  let title-en = val("title_en")
  let author-en = val("author_en")
  let degree = val("degree_level")
  let doctoral = degree == "博士"
  let cover(contents) = page(paper: "a4", margin: margins, header: none, footer: none, contents)
  let cover-line(body, size: 14pt, bold: false, font: zh-serif) = align(center, text(font: font, size: size, weight: if bold { "bold" } else { "regular" }, body))
  set document(title: meta.title, author: names)
  set text(font: zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, leading: 5.4pt, spacing: 5.4pt, first-line-indent: (amount: 2em, all: true))
  if val("cover_pdf") != "" and not meta.is_blind {
    oni-embed-pdf-pages(val("cover_pdf"), pages: meta.at("cover_pages", default: (1,)))
  } else {
    cover({
      set par(first-line-indent: 0pt, justify: false, leading: 0.28em)
      v(74pt)
      align(center, image("wordmark.png", width: 10.55cm))
      v(32pt)
      cover-line([#degree#[]学位论文], size: 26pt, bold: true, font: zh-sans)
      v(54pt)
      cover-line(underline(meta.title), size: 15pt, bold: true, font: zh-sans)
      v(60pt)
      let cell(value) = align(center, block(width: 100%, stroke: (bottom: 0.55pt), inset: (bottom: 4pt), value))
      let rows = (
        [作者姓名：], cell(if not meta.is_blind { names.join("、") }),
        [指导教师：], cell(if not meta.is_blind {
          val("supervisor")
          if val("supervisor_unit") != "" { linebreak(); val("supervisor_unit") }
        }),
        [学位类别：], cell(val("degree_field")),
        [学科专业：], cell(val("discipline")),
        [培养单位：], cell(if not meta.is_blind { val("school") }),
      )
      align(center, grid(columns: (5.5em, 1fr), rows: (35pt, 70pt, 35pt, 35pt, 35pt), inset: (y: 2pt),
        ..rows.map(c => text(size: 14pt, weight: "bold", c))))
      v(36pt)
      cover-line(val("deposit_date"), bold: true)
    })
  }
  if title-en != "" {
    pagebreak(weak: true, to: "odd")
    cover({
      set text(font: latin-serif, lang: "en", size: 14pt)
      set par(first-line-indent: 0pt, justify: false, leading: 0.68em)
      set align(center)
      v(75pt)
      text(size: 15pt, weight: "bold", title-en)
      v(91pt)
      let en-name = if meta.is_blind { [] } else if author-en != "" { author-en } else { names.join(", ") }
      let en-supervisor = if meta.is_blind { [] } else { val("supervisor_en") }
      stack(dir: ttb, spacing: 12pt, ..(
        if doctoral { [A dissertation submitted to] } else { [A thesis submitted to] },
        [University of Chinese Academy of Sciences],
        [in partial fulfillment of the requirement],
        [for the degree of],
        text(weight: "bold", val("degree_en")),
        if val("discipline_en") != "" { [in #val("discipline_en")] } else { box(height: 14pt) },
        [By], block(width: 100%, if en-name == [] { v(14pt) } else { text(weight: "bold", en-name) }), [Supervisor: #en-supervisor],
      ).map(c => align(center, c)))
      v(96pt)
      if not meta.is_blind { val("school_en") }
      v(41pt)
      val("deposit_date_en")
    })
  }

  show heading: set text(font: zh-sans, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 24pt, below: 18pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 2): set block(above: 24pt, below: 6pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 3): set block(above: 12pt, below: 6pt)
  show heading.where(level: 4): set text(size: 12pt)
  show heading.where(level: 4): set block(above: 12pt, below: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 2.5pt)
  show figure.caption: set figure.caption(separator: h(1em))
  show figure.caption: set block(above: 6pt, below: 6pt)
  show table: set text(size: 10.5pt)
  show figure.where(kind: table): item => {
    show table.cell.where(y: 0, x: 0): cell => [
      #context {
        let start = item.location()
        if here().page() > start.page() and item.numbering != none and item.caption != none {
          let n = counter(figure.where(kind: table)).at(start).first()
          let extra = text(size: 10.5pt, weight: "bold")[#item.supplement #numbering(item.numbering, n)　#item.caption.body#[]（续表）]
          let span = page.width - 2 * margins.x
          let label = box(width: span, align(center, extra))
          place(top + left, dx: margins.x - here().position().x, dy: -15pt, label)
        }
      }
      #cell
    ]
    item
  }
  let circles = "①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  set footnote(numbering: n => context {
    let notes = query(footnote)
    let local = if n > 0 and n <= notes.len() {
      let sheet = notes.at(n - 1).location().page()
      notes.slice(0, n).filter(f => f.location().page() == sheet).len()
    } else { n }
    circles.at(local - 1, default: [（#local）])
  })
  show footnote.entry: set text(size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 0.25em)
  show outline.entry: set par(first-line-indent: 0pt)
  show outline.entry: set text(font: zh-sans, size: 12pt)
  show outline.entry.where(level: 1): set text(size: 14pt)

  if not meta.is_blind {
    if val("statement_pdf") != "" {
      pagebreak(weak: true, to: "odd")
      oni-embed-pdf-pages(val("statement_pdf"), pages: meta.at("statement_pages", default: (1,)))
    } else if "declaration" in slots {
      pagebreak(weak: true, to: "odd")
      cover([
        #heading(numbering: none, outlined: false)[学位论文原创性声明与使用授权声明]
        #slots.declaration
      ])
    }
  }
  let blank(p)=query(<ucas-odd-before>).enumerate().any(((i,b))=>{let a=query(<ucas-odd-after>).at(i,default:none);a!=none and b.location().page() < p and p < a.location().page()})
  let odd()={ [#metadata(none)<ucas-odd-before>];pagebreak(weak:true,to:"odd");[#metadata(none)<ucas-odd-after>] }
  let header = context {
    let p = here().page()
    let roots = query(heading.where(level: 1)).filter(h => h.location().page() <= p)
    if roots.len() > 0 and not blank(p) {
      let h = roots.last()
      let english = title-en != "" and h.body == [ABSTRACT]
      let heading-text = if h.numbering == none { h.body }
        else { [#numbering(h.numbering, ..counter(heading).at(h.location()))#h.body] }
      let label = if calc.odd(p) { heading-text } else if english { title-en } else { meta.title }
      align(center, text(font: if english { latin-serif } else { zh-serif }, size: 9pt, label))
      line(length: 100%, stroke: 0.4pt)
    }
  }
  let foot(style, outside: false) = context {
    let pos = if outside { if calc.odd(here().page()) { right } else { left } } else { center }
    if not blank(here().page()){align(pos, text(font: latin-serif, size: 9pt, counter(page).display(style)))}
  }
  let section(title, body, listed: true) = {
    odd()
    v(24pt)
    heading(numbering: none, outlined: listed, title)
    body
  }
  odd()
  set page(paper: "a4", margin: margins, header: header, footer: foot("I"), header-ascent: 0.54cm, footer-descent: 0.78cm)
  counter(page).update(1)
  if "abstract" in slots {
    v(24pt)
    heading(numbering: none, outlined: false)[摘　要]
    slots.abstract
    if meta.keywords_list.len() > 0 {
      v(12pt)
      set par(first-line-indent: 0pt)
      [*关键词：*#meta.keywords_list.join("，")]
    }
  }
  if "abstract-en" in slots {
    odd()
    set text(font: latin-serif, lang: "en")
    show heading: set text(font: latin-serif)
    v(24pt)
    heading(numbering: none, outlined: false)[ABSTRACT]
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 {
      v(12pt)
      set par(first-line-indent: 0pt)
      [*Key Words:* #meta.keywords_en_list.join(", ")]
    }
  }
  section([目　录], outline(title: none, depth: 3, indent: 1em), listed: false)
  context {
    let images = figure.where(kind: image, outlined: true)
    let tables = figure.where(kind: table, outlined: true)
    let has-images = query(images).len() > 0
    let has-tables = query(tables).len() > 0
    if has-images or has-tables {
      section([图表目录], {
        if has-images { outline(title: none, target: images) }
        if has-tables { outline(title: none, target: tables) }
      }, listed: false)
    }
  }
  if "symbols" in slots { section([符号说明], slots.symbols, listed: false) }
  odd()
  set page(footer: foot("1", outside: true))
  counter(page).update(1)
  counter(heading).update(0)
  let content(doc, appendix: false) = {
    let nodes = if doc.func() == [].func() { doc.children } else { (doc,) }
    let is-chapter(node) = node.func() == heading and node.at("depth", default: 1) == 1 and node.at("outlined", default: true)
    let appendix-count = if appendix { nodes.filter(is-chapter).len() } else { 0 }
    let first=nodes.position(is-chapter)
    if appendix and first!=none and first>0{
      let intro=nodes.slice(0,first)
      let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
      nodes=anchor+(nodes.at(first),)+intro+nodes.slice(first+1)
    }
    set heading(numbering: (..v) => {
      let ns = v.pos()
      if ns.len() == 1 {
        if appendix {
          let names = "一二三四五六七八九十".clusters()
          let suffix = if appendix-count > 1 { names.at(ns.first() - 1, default: str(ns.first())) } else { "" }
          [附录#suffix#[]　]
        } else { [第 #ns.first() 章　] }
      } else { numbering("1.1", ..ns) }
    })
    let pending = ()
    let ch = 0
    if appendix and first==none{heading([附录],numbering:none);ch=1}
    let render(items, idx) = {
      let seq(n) = if idx == 0 { str(n) } else { numbering("1-1", idx, n) }
      show figure.where(kind: image): set figure(supplement: if appendix { [附图] } else { [图] }, numbering: seq)
      show figure.where(kind: table): set figure(supplement: if appendix { [附表] } else { [表] }, numbering: seq)
      set math.equation(numbering: n => [(#seq(n))], supplement: [式])
      items.join()
    }
    for node in nodes {
      if is-chapter(node) {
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
    section([参考文献], render-bib(slots.bibliography, size: 12pt, leading: 5.4pt, entry-spacing: 5.4pt, hanging-indent: 2em))
  }
  if "appendix" in slots {
    odd()
    counter(heading).update(0)
    content(slots.appendix, appendix: true)
  }
  if not meta.is_blind {
    if "acknowledgements" in slots {
      section([致　谢], {
        slots.acknowledgements
        if val("deposit_date") != "" { align(right, val("deposit_date")) }
      })
    }
    if "biography" in slots or "publications" in slots {
      section([作者简历及攻读学位期间发表的学术论文与其他相关学术成果], {
        if "biography" in slots { slots.biography }
        if "publications" in slots { slots.publications }
      })
    }
  }
}
