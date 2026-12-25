#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let author = meta.authors.map(a => a.name).join("、")
  let margins = (top: 25mm, bottom: 20mm, x: 30mm)
  let green = rgb("#005232")
  let main-title = (size: 22pt, font: zh-sans, fill: black, it) => align(center, text(size: size, font: font, weight: "bold", fill: fill, it))
  let sheet(it) = page(paper: "a4", margin: margins, header: none, footer: none, it)
  let folio(n) = context align(center, text(font: zh-serif, size: 10.5pt, counter(page).display(n)))
  set document(title: meta.title, author: meta.authors.map(a => a.name))
  set text(font: zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 8.4pt, spacing: 8.4pt)
  if not meta.is_blind {
    let cover(inner: false) = sheet({
      set par(first-line-indent: 0pt, justify: false, leading: 0.42em)
      if not inner {
        image("emblem.png", width: 31mm)
        v(12pt)
        main-title(size: 24pt, fill: green, [本科生毕业论文（设计）])
        v(8pt)
        place(left, dx: -30mm, line(length: 210mm, stroke: 2.3pt + green)); v(12pt)
        place(left, dx: -30mm, line(length: 210mm, stroke: 0.8pt + green)); v(12pt)
      }
      v(0.65fr)
      main-title(if inner { meta.title } else { [题目：#meta.title] })
      if get("subtitle") != "" { v(6pt); main-title(size: 16pt, get("subtitle")) }
      if inner and get("title_en") != "" { v(21pt); main-title(size: 20pt, font: latin-serif, get("title_en")) }
      v(0.8fr)
      let entry(k, v) = if v != "" { ([#k], block(width: 100%, breakable: false, stroke: (bottom: 0.35pt), inset: (bottom: 3pt), v)) } else { () }
      align(center, block(width: 80%, text(size: 15pt, grid(columns: (auto, 1fr), row-gutter: 11pt, column-gutter: 8pt,
        ..entry("姓　名", author), ..entry("学　号", get("student_id")), ..entry("院　系", get("school")),
        ..entry("专　业", get("discipline")), ..entry("指导教师", get("supervisor"))))))
      if get("deposit_date") != "" { v(25pt); align(center, text(size: 14pt, get("deposit_date"))) }
      v(0.28fr)
    })
    if get("cover_pdf") != "" { oni-embed-pdf-pages(get("cover_pdf")) } else { cover() }
    cover(inner: true)
    if get("statement_pdf") != "" { oni-embed-pdf-pages(get("statement_pdf")) }
    else if "declaration" in slots { sheet({ v(32pt); main-title(size: 16pt, [学术诚信声明]); v(12pt); slots.declaration }) }
  }

  let decimal = get("heading_style") != "chinese"
  let chapterwise = get("chapter_numbers") == true
  let body-number(..ns) = {
    let a = ns.pos()
    if decimal { numbering("1.1", ..a) }
    else { let n = a.last(); if a.len() == 1 { numbering("一、", n) } else if a.len() == 2 { numbering("（一）", n) } else if a.len() == 3 { numbering("1、", n) } else { numbering("（1）", n) } }
  }
  show heading: set text(font: zh-sans, weight: "bold", size: 12pt)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 9pt, below: 9pt, sticky: true)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 3): set text(font: zh-serif)
  show heading.where(level: 4): set text(font: zh-serif)
  show heading.where(level: 3): set block(inset: (left: 24pt))
  show heading.where(level: 4): set block(inset: (left: 24pt))
  let strings(value) = {
    if value.func() == text { value.text }
    else if value.func() == [].func() { value.children.map(strings).join() }
    else { "" }
  }
  show figure.caption.where(kind: image): it => context {
    align(center)[#it.supplement #it.counter.display(it.numbering)#h(0.5em)#it.body]
    let entry = meta.at("subfigure_notes", default: (:)).at(strings(it.body), default: (:))
    let panels = entry.at("panels", default: ())
    let legend = entry.at("legend", default: "")
    if panels.len() != 0 or legend != "" {
      block(width: 100%, sticky: false, {
        set text(font: zh-serif, size: 10.5pt)
        set par(first-line-indent: 0pt, justify: false, leading: 7.35pt)
        if panels.len() != 0 {
          panels.enumerate().map(((i, title)) => [#numbering("(a)", i + 1) #title]).join([；])
        }
        if legend != "" { parbreak(); legend }
      })
    }
  }
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 7.35pt)
  show figure.caption: set align(center)
  set figure.caption(separator: h(0.5em))
  show figure.where(kind: table): item => {
    let parts = if item.caption != none { meta.at("table_parts", default: (:)).at(strings(item.caption.body), default: (:)) } else { (:) }
    show table: t => { let h = t.children.first()
      let first = if h.func() == table.header { h.children.first().at("body", default: []) } else { [] }
      let mark = if first.func() == [].func() and first.children.len() > 0 { first.children.first() } else { first }
      let ready = mark.func() == metadata and mark.value == "sysu-continuation"
      if h.func() == table.header and not ready and item.numbering != none {
        let continued = context {
          let start = item.location()
          if here().page() > start.page() {
            let n = counter(figure.where(kind: table)).at(start).first()
            align(right, text(size: 10.5pt)[续表#numbering(item.numbering, n)]); v(3pt)
          } else if parts.at("incoming", default: "") != "" {
            align(right, text(size: 10.5pt, parts.incoming)); v(3pt)
          }
        }
        let header = table.header(table.cell(colspan: t.columns.len(), inset: 0pt, stroke: none, [#metadata("sysu-continuation")#continued]), table.hline(stroke: 0.8pt), ..h.children, table.hline(stroke: 0.5pt))
        set table(stroke: none)
        show table.cell.where(y: 1): set table.cell(stroke: (top: 0.8pt, bottom: 0.5pt))
        let foot = if parts.at("outgoing", default: "") != "" {
          (table.footer(repeat: false, table.cell(colspan: t.columns.len(), stroke: none, align(right, text(size: 10.5pt, parts.outgoing)))),)
        } else { () }
        table(columns: t.columns, align: t.align, header, ..t.children.slice(1), ..foot)
      } else { t }
    }; item
  }
  set footnote(numbering: "①")
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 6.3pt)
  let running = align(center, text(font: zh-serif, size: 10.5pt)[中山大学本科毕业论文（设计）])
  set page(paper: "a4", margin: margins, header: running, footer: folio("I"))
  counter(page).update(1)
  let abstract(en: false, value, keys) = {
    if en { set text(font: latin-serif); main-title(size: 16pt, font: latin-serif, [ABSTRACT]); value }
    else { main-title(size: 16pt, [摘　要]); value }
    if keys.len() > 0 {
      block(sticky: false, {
        set par(first-line-indent: 0pt)
        [*#(if en { [Keywords: ] } else { [关键词：] })*#keys.join(if en { ", " } else { "，" })]
      })
    }
  }
  if "abstract" in slots { abstract(slots.abstract, meta.keywords_list); pagebreak(weak: true) }
  if "abstract-en" in slots { abstract(en: true, slots.at("abstract-en"), meta.keywords_en_list); pagebreak(weak: true) }
  let pieces(doc) = if doc.func() == [].func() { doc.children } else { (doc,) }
  let has-headings = pieces(slots.body).any(it => it.func() == heading)
  if "abstract" in slots or "abstract-en" in slots or has-headings {
    main-title(size: 16pt, [目　录])
    show outline.entry: set text(font: zh-serif, size: 12pt)
    show outline.entry: set par(first-line-indent: 0pt)
    outline(title: none, depth: 4, indent: 2em)
    pagebreak(weak: true)
  }
  set page(footer: folio("1"))
  counter(page).update(1)
  let reset() = { counter(figure.where(kind: image)).update(0); counter(figure.where(kind: table)).update(0); counter(math.equation).update(0) }
  let numbered(content, prefix: "") = {
    let num(n) = prefix + str(n)
    show figure.where(kind: image): set figure(numbering: num)
    show figure.where(kind: table): set figure(numbering: num)
    set math.equation(numbering: n => [（#num(n)）], supplement: [式])
    content
  }
  if meta.is_blind and not ("abstract" in slots or "abstract-en" in slots or has-headings) { main-title(meta.title) }
  {
    set heading(numbering: body-number)
    if chapterwise {
      let run = (); let chapter = 0
      for item in pieces(slots.body) {
        if item.func() == heading and item.depth == 1 {
          numbered(run.join(), prefix: if chapter == 0 { "" } else { str(chapter) + "-" })
          run = (); reset(); chapter += 1; item
        } else { run.push(item) }
      }
      numbered(run.join(), prefix: if chapter == 0 { "" } else { str(chapter) + "-" })
    } else { numbered(slots.body) }
  }
  let section(label, body, size: 12pt) = {
    pagebreak(weak: true)
    heading(numbering: none, label)
    set text(size: size)
    body
  }
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 7.35pt, entry-spacing: 7.35pt))
  }
  if "publications" in slots and not meta.is_blind { section([相关科研成果目录], slots.publications) }
  if "appendix" in slots {
    let doc = pieces(slots.appendix)
    let root(it)=it.func()==heading and it.depth==1
    let heads=doc.filter(root).len()
    let first=doc.position(root)
    if first!=none and first>0{
      let intro=doc.slice(0,first)
      let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
      doc=anchor+(doc.at(first),)+intro+doc.slice(first + 1)
    }
    let app(content, letter) = {
      set heading(numbering: (..ns) => {
        let a = ns.pos().slice(1)
        if a.len() > 0 { [附 #letter#numbering("1.1", ..a)] } else { none }
      })
      numbered(content, prefix: letter)
    }
    if heads == 0 { counter(heading).update((1,)); reset(); section([附录 A], app(slots.appendix, "A")) }
    else {
      let n = 0; let run = ()
      for item in doc {
        if item.func() == heading and item.depth == 1 {
          app(run.join(), numbering("A", calc.max(1, n)))
          run = (); reset(); n += 1
          pagebreak(weak: true)
          labelled-heading(item,heading(numbering: none)[附录 #numbering("A", n)　#item.body])
          counter(heading).update((1,))
        } else { run.push(item) }
      }
      app(run.join(), numbering("A", calc.max(1, n)))
    }
  }
  if not meta.is_blind and "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
}
