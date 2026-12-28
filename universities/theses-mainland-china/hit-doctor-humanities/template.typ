#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
} else { it }
#let oni-app-label(it, gap: 0pt) = { context numbering(it.numbering, ..counter(heading).at(it.location())); if gap > 0pt { v(gap) } }
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let name = meta.authors.map(a => a.name).join("、")
  let title-en = get("title_en")
  let strings(item) = {
    if item.func() == text { item.text }
    else if item.func() == [].func() { item.children.map(strings).join() }
    else { "" }
  }
  let captions-en = meta.at("captions_en", default: (:));   let headings-en = (
    "摘　要": "Abstract in Chinese", "Abstract": "Abstract", "物理量名称及符号表": "Symbols and Notation",
    "结　论": "Conclusions", "结论": "Conclusions", "结论与讨论": "Conclusions and Discussion", "参考文献": "References", "攻读博士学位期间发表的成果": "Publications During Doctoral Study",
    "原创性声明": "Declaration of Originality", "使用授权说明": "Authorization",
    "致　谢": "Acknowledgements", "个人简历": "Curriculum Vitae", "索引": "Index",
  ) + meta.at("headings_en", default: (:))
  let degree = "博士"
  let phd = true
  let margins = (x: 30mm, top: 39mm, bottom: 31mm)
  let center-title(body, size: 18pt, font: zh-strong) = align(center, text(font: font, size: size, weight: "bold", body))
  let new-cover(body) = page(paper: "a4", margin: margins, header: none, footer: none, body)
  let mark(title, listed: false) = place(top + left, { show heading: hide; heading(numbering: none, outlined: listed, bookmarked: true, title) })
  let school = [哈尔滨工业大学]; let unit = [Harbin Institute of Technology]
  let thesis = [#degree#[]学位论文]
  let title(sub, primary, en: false, caps: false) = context {
    let font = if en { latin-serif } else { zh-strong }
    let main = if caps { upper(primary) } else { primary }
    let full = if en and sub != "" { [#main: #if caps { upper(sub) } else { sub }] } else { main }
    let size = if caps and measure(text(font: font, size: 22pt, weight: "bold", full), width: 150mm).height > 50pt { 18pt } else { 22pt }
    center-title(full, size: size, font: font)
    if sub != "" and not en { align(center, pad(left: 2em, text(font: zh-strong, size: 18pt)[——#sub])) }
  }
  let row(label, val, en: false) = if val != "" { (text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label), val) } else { () }
  let private(k) = if meta.is_blind { "" } else { get(k) }; set document(title: meta.title, author: meta.authors.map(a => a.name))
  set text(font: zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, leading: 5.4pt, spacing: 5.4pt, first-line-indent: (amount: 2em, all: true))
  if get("spine_only") == true and not meta.is_blind {
    let upright(value) = stack(dir: ttb, ..value.clusters().map(c => box(height: 12pt, text(font: zh-strong, size: 12pt, c))))
    return new-cover(align(center + horizon, stack(dir: ttb, spacing: 16mm, upright(meta.title), upright("哈尔滨工业大学"+degree+"学位论文"))))
  }
  if get("cover_pdf") != "" and not meta.is_blind {
    oni-embed-pdf-pages(get("cover_pdf"), pages: range(1,calc.max(1,calc.floor(meta.at("cover_pages", default: 1)))+1))
  } else {
    new-cover({
      set par(justify: false, first-line-indent: 0pt)
      v(0.8fr); center-title(thesis, size: 24pt, font: zh-serif)
      if get("track") != "" { v(14pt); center-title([（#get("track")）], font: zh-serif) }
      v(0.9fr); title(get("subtitle"), meta.title)
      if title-en != "" { v(14pt); title(get("subtitle_en"), title-en, en: true, caps: true) }
      v(0.9fr); if not meta.is_blind { center-title(name, font: zh-serif) }
      v(0.8fr)
      center-title(school, font: zh-kai)
      if get("submission_date") != "" { v(12pt); center-title(get("submission_date"), font: zh-serif) }
      v(0.4fr)
    })
  }
  let title-sheet(en: false) = new-cover({
    mark(if en { [English Title Page] } else { [中文内封] })
    set text(font: if en { latin-serif } else { zh-serif })
    set par(justify: false, first-line-indent: 0pt)
    grid(columns: (1fr, 1fr), row-gutter: 8pt,
      if en { [CLC: #get("clc")] } else { [国内图书分类号：#get("clc")] },
      align(right, if en { [University Code: 10213] } else { [学校代码：10213] }),
      if en { [UDC: #get("udc")] } else { [国际图书分类号：#get("udc")] },
      align(right, if en { [Security: #get("security_en")] } else { [密级：#get("security")] }))
    v(0.75fr); center-title(if en { if phd { [Doctoral Dissertation] } else { [Master’s Thesis] } } else { thesis },
      font: if en { latin-serif } else { zh-serif })
    v(29pt); title(if en { get("subtitle_en") } else { get("subtitle") }, if en { title-en } else { meta.title }, en: en)
    v(1fr); set par(leading: 9.8pt); let fields = if en { let row = row.with(en: true); (
      row([Candidate:], if meta.is_blind { "" } else if get("author_en") != "" { get("author_en") } else { name }) +
      row([Supervisor:], private("supervisor_en")) + row([Co-supervisor:], private("co_supervisor_en")) +
      row([Industry Supervisor:], private("industry_supervisor_en")) +
      row([Academic Degree Applied For:], get("degree_en")) + row([Discipline:], get("discipline_en")) +
      row([Affiliation:], private("school_en")) + row([Date of Defence:], get("defence_date_en")) +
      row([Degree-Conferring Institution:], unit))
    } else { (
      row([#degree#[]研究生：], if meta.is_blind { "" } else { name }) + row([导　师：], private("supervisor")) +
      row([副导师：], private("co_supervisor")) + row([行业导师：], private("industry_supervisor")) +
      row([申请学位：], get("degree_name")) + row([学科或类别：], get("discipline")) +
      row([所在单位：], private("school")) + row([答辩日期：], get("defence_date")) + row([授予学位单位：], school))
    }
    align(center, block(width: 94%, inset: (left: if en { 0pt } else { 79.8pt }), text(size: 14pt,
      grid(columns: (auto, 1fr), row-gutter: 9.8pt, column-gutter: 8pt, align: if en { auto } else { (right + top, left + top) }, ..fields))))
    v(0.65fr)
  })
  title-sheet(); if title-en != "" { title-sheet(en: true) }
  show heading: set text(font: zh-strong, weight: "bold"); show super: it => { let m = it.body.at("children", default: (it.body,)).map(x => x.at("text", default: "")).join().match(regex("^\\[([0-9]+):([0-9]+(?:[-–][0-9]+)?)\\]$")); if m == none { it } else { super("[" + m.captures.first() + "]" + m.captures.last()) } }
  show heading: set par(justify: false, first-line-indent: 0pt, leading: 0.25em)
  show heading.where(level: 1): set text(size: 18pt); show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 1em, below: 0.8em, sticky: true)
  show heading.where(level: 2): set text(size: 15pt); show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 4): set text(size: 12pt); show heading.where(level: 4): set block(above: 5.4pt, below: 5.4pt, sticky: true)
  show heading.where(level: 2): set block(above: 0.5em, below: 0.5em, sticky: true)
  show heading.where(level: 3): set block(above: 0.5em, below: 0.5em, sticky: true)
  let circles = "①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  set footnote(numbering: n => circles.at(n - 1, default: [(#n)]))
  show footnote.entry: set text(size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  show table: set text(font: zh-serif, size: 10.5pt)
  set table(stroke: none); show table.cell: cell => {
    if cell.y == 0 { set table.cell(stroke: (top: 0.8pt, bottom: 0.5pt)); cell }
    else { cell }
  }
  let details(body) = meta.at("caption_details", default: (:)).at(strings(body), default: (:))
  let fig-note(body) = { let n = details(body).at("note", default: ""); if n != "" { block(text(size: 10.5pt, n)) } }
  let fig-source(body) = { let r = details(body).at("source", default: ""); if r != "" { super(text(size: 12pt, r)) } }
  show figure.caption: it => if details(it.body).len() == 0 { it } else { if it.kind == image { fig-note(it.body) }; [#if it.numbering != none { [#it.supplement #context it.counter.display(it.numbering)#h(0.5em)] }#it.body#fig-source(it.body)] }
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: image): it => context {
    let grids = it.body.at("children", default: ()).filter(n => n.func() == grid)
    let split = it.caption != none and it.numbering != none and grids.any(g => {
      measure(g, width: 150mm).height > 187mm
    })
    show figure.caption: x => if not split { x }
    show grid: g => {
      if split and not g.children.any(x => x.func() == grid.footer) {
        let foot = context {
          let first = here().page() == it.location().page()
          let n = numbering(it.numbering, counter(figure.where(kind: image)).at(it.location()).first())
          set text(font: zh-serif, size: 10.5pt)
          if first { fig-note(it.caption.body) }; [图 #n #if first { it.caption.body + fig-source(it.caption.body) } else { [（续图）] }]
          if first { let en = captions-en.at(strings(it.caption.body), default: ""); if en != "" { linebreak(); text(font: latin-serif)[Fig. #n #en] } }
        }
        grid(columns: g.columns, gutter: 1em, ..g.children,
          grid.footer(repeat: true, grid.cell(colspan: g.columns.len(), align(center, foot))))
      } else { g }
    }; show figure.where(kind: image): set block(breakable: true) if split; it
  }
  show figure.where(kind: table): set figure.caption(position: top); show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(justify: false, first-line-indent: 0pt, leading: 2.5pt)
  show figure.caption: set align(center); set figure.caption(separator: h(0.5em))
  show figure.caption: it => {
    let en = captions-en.at(strings(it.body), default: "")
    if en == "" { it }
    else {
      it
      linebreak()
      text(font: latin-serif, lang: "en")[
        #if it.kind == table [Table] else [Fig.]
        #if it.numbering != none { context it.counter.display(it.numbering) }
        #h(0.5em)#en
      ]
    }
  }
  show figure.where(kind: table): item => context {
    show table: t => { let h = t.children.first()
      if h.func() == table.header and h.children.len() == t.columns.len() and item.numbering != none {
        let continued = context { let start = item.location()
          if here().page() > start.page() {
            let n = counter(figure.where(kind: table)).at(start).first()
            align(right, text(size: 10.5pt)[#item.supplement #numbering(item.numbering, n)（续表）]); v(3pt)
          }
        }
        let header = table.header(table.cell(colspan: t.columns.len(), inset: 0pt, stroke: none, continued), table.hline(stroke: 0.8pt), ..h.children, table.hline(stroke: 0.5pt))
        set table(stroke: none); show table.cell.where(y: 1): set table.cell(stroke: (top: 0.8pt, bottom: 0.5pt))
        table(columns: t.columns, align: t.align, header, ..t.children.slice(1))
      } else { t }
    }; set block(breakable: measure(item.body,width:150mm).height + 26pt > 227mm); item
  }
  let running = context {
    let physical = here().page(); let roots = query(heading.where(level: 1)).filter(h => h.location().page() <= physical and (h.outlined or h.numbering != none))
    let fixed = [#school#thesis]; let label = if phd and calc.odd(physical) and roots.len() > 0 {
      let h = roots.last()
      if h.numbering == none { h.body }
      else { [#numbering(h.numbering, ..counter(heading).at(h.location()))#h.body] }
    } else { fixed }
    align(center, text(font: zh-serif, size: 9pt, label)); v(2pt)
    box(width: 100%, height: 4pt, {
      place(top + left, line(length: 100%, stroke: 0.8mm))
      place(top + left, dy: 2.3pt, line(length: 100%, stroke: 0.25mm))
    })
  }
  let folio(n) = context { align(center, text(font: latin-serif, size: 9pt, counter(page).display(n))) }
  set page(paper: "a4", margin: margins, header: running, numbering: "I", footer: folio("I"), header-ascent: 0mm, footer-descent: 4.8mm)
  counter(page).update(1); let section(title, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed, bookmarked: true, title); body
  }
  let keywords(label, words, sep) = if words.len() > 0 { context {
    v(12pt)
    let term = strong(label); set par(first-line-indent: 0pt, hanging-indent: measure(term).width)
    [#term#words.join(sep)]
  }}
  if "abstract" in slots {
    section([摘　要], { slots.abstract; keywords([关键词：], meta.keywords_list, "；") })
  }
  if "abstract-en" in slots {
    set text(font: latin-serif, lang: "en"); show heading: set text(font: latin-serif, weight: "bold")
    section([Abstract], { slots.at("abstract-en"); keywords([Keywords: ], meta.keywords_en_list.map(lower), ", ") })
  }
  show outline.entry: set par(first-line-indent: 0pt); show outline.entry: set text(font: zh-serif, size: 12pt)
  show outline.entry.where(level: 1): set text(font: zh-strong)
  show outline.entry: oni-app-outline
  let body-headings = if slots.body.func() == [].func() { slots.body.children } else { (slots.body,) }
  if body-headings.any(h => h.func() == heading) {
    section([目　录], outline(title: none, depth: 3, indent: auto), listed: false)
    set text(font: latin-serif, lang: "en")
    show heading: set text(font: latin-serif)
    show outline.entry: it => {
      let body = if oni-is-bare-app(it.element.body) { [] } else { headings-en.at(strings(it.body()), default: it.body()) }
      let at-app = query(<oni-hit-humanities-app-start>).first(default:none)
      let in-app = at-app != none and it.element.location().page() >= at-app.location().page()
      let pfx = if it.element.numbering == none { none }
        else if it.level == 1 { if in-app {[Appendix #numbering("A",counter(heading).at(it.element.location()).first())]} else {[Chapter #counter(heading).at(it.element.location()).first()]} }
        else { it.prefix() }
      link(it.element.location(), it.indented(pfx, [
        #text(font: latin-serif, weight: if it.level == 1 { "bold" } else { "regular" }, body)
        #h(0.4em)#box(width: 1fr, it.fill)#h(0.4em)#it.page()
      ]))
    }
    section([Contents], outline(title: none, depth: 3, indent: auto), listed: false)
  }
  if "symbols" in slots { section([物理量名称及符号表], slots.symbols) }
  pagebreak(weak: true)
  set page(numbering: "1", footer: folio("1"))
  counter(page).update(1); counter(heading).update(0)
  let content(doc, appendix: false) = {
    show heading.where(level:1): it=>if appendix and oni-is-bare-app(it.body){oni-app-label(it)}else{it}
    set heading(numbering: (..tokens) => {
      let ns = tokens.pos()
      if appendix and ns.len() == 1 { [附录 #numbering("A", ns.first())　] }
      else if appendix { numbering("A.1", ..ns) }
      else if ns.len() == 1 { [第#numbering("一", ns.first())#[]章　] }
      else if ns.len() == 2 { [#numbering("一", ns.last())#[]、] }
      else if ns.len() == 3 { [（#numbering("一", ns.last())）] }
      else if ns.len() == 4 { [#ns.last()#[].] }
      else { [(#ns.last())] }
    })
    let is-chapter(x) = x.func() == heading and x.at("depth", default: 1) == 1 and x.at("outlined", default: true)
    let reset() = {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    let pending = (); let i = 0
    let render(items, idx) = {
      let num(n) = if idx == 0 { str(n) } else { numbering(if appendix { "A-1" } else { "1-1" }, idx, n) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: num)
      show figure.where(kind: table): set figure(supplement: [表], numbering: num)
      set math.equation(numbering: n => [(#num(n))], supplement: [式])
      items.join()
    }
    let original = if doc.func() == [].func() { doc.children } else { (doc,) }
    let first = original.position(is-chapter); let nodes = if not appendix {original} else if first==none {(heading(depth:1,oni-bare-app-cn),)+original} else {
      let prefix=original.slice(0,first); let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      (if anchored{(anchor,)}else{()})+(original.at(first),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(first+1)
    }
    for node in nodes {
      if is-chapter(node) {
        render(pending, i); pending = ()
        i += 1
        pagebreak(weak: true); reset()
        let unnumbered = ("结论", "结论与讨论", "Conclusions", "索引", "Index").contains(strings(node.body))
        if unnumbered { heading(numbering: none, node.body) } else { node }
      } else { pending.push(node) }
    }
    render(pending, i)
  }
  content(slots.body)
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 12pt, leading: 5.4pt, entry-spacing: 5.4pt, hanging-indent: 2em))
  }
  if "appendix" in slots {
    pagebreak(weak: true); counter(heading).update(0)
    [#metadata(none)<oni-hit-humanities-app-start>]
    content(slots.appendix, appendix: true)
  }
  if not meta.is_blind {
    if "publications" in slots { section([攻读#degree#[]学位期间发表的成果], slots.publications) }
    let committee = get("defence_committee"); if committee != "" {
      section([学位论文评阅人、答辩委员会名单及答辩决议], {
        let cols = (1fr, 1fr, 1.8fr)
        for key in ("reviewers", "members") {
          if key in committee {
            block(sticky: true, strong(if key == "reviewers" { [公开评阅人] } else { [答辩委员会] }))
            table(columns: cols, table.header([姓名], [职称], [单位]), ..committee.at(key).flatten())
          }
        }
        if "decision" in committee { strong[答辩决议]; parbreak(); committee.decision }
      }, listed: false)
    }
    if get("statement_pdf") != "" {
      let pages = meta.at("statement_pages", default: (1,)); for (i, n) in pages.enumerate() {
        page(margin: 0pt, header: none, footer: none, {
          if i == 0 { mark([原创性声明], listed: true) }
          if i == calc.min(1, pages.len() - 1) { mark([使用授权说明], listed: true) }
          image("/" + get("statement_pdf"), page: n, width: 100%, height: 100%)
        })
      }
    } else if "declaration" in slots {
      section([哈尔滨工业大学学位论文原创性声明和使用权限], {
        mark([原创性声明], listed: true); mark([使用授权说明], listed: true); slots.declaration
      }, listed: false)
    }
    if "acknowledgements" in slots { section([致　谢], slots.acknowledgements) }
    if "biography" in slots { section([个人简历], slots.biography) }
  }
  if meta.is_blind and "blind_publications" in meta { section([攻读博士学位期间发表的成果], { for e in meta.blind_publications { par([#e.title　作者排序：#e.rank]) } }) }
  if "index" in slots { section([索引], slots.index) }
}
