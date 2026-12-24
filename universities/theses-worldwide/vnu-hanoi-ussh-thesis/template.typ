#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let info(k) = if meta.at(k, default: none) == none { "" } else { str(meta.at(k)) }
  let named = not meta.is_blind
  let private(k) = if named { info(k) } else { "" }
  let doctor = info("degree_type") == "doctor"
  let degree = if doctor { "LUẬN ÁN TIẾN SĨ" } else { "LUẬN VĂN THẠC SĨ" }
  let student = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let fresh() = pagebreak(weak: true)
  let lead = 9.4pt
  let single = 1.95pt
  let as-text(t) = if t.has("text") { t.text } else if t.has("children") { t.children.map(as-text).join() } else { "" }
  let special(h) = upper(as-text(h)) in ("MỞ ĐẦU", "INTRODUCTION", "KẾT LUẬN", "KẾT LUẬN VÀ KIẾN NGHỊ", "CONCLUSION", "CONCLUSIONS")
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set text(font: latin-serif, lang: "vi", region: "VN", size: 13pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: 1cm, all: true))
  set page(paper: "a4", margin: (left: 3.5cm, right: 2cm, top: if doctor { 3.5cm } else { 3cm }, bottom: if doctor { 3cm } else { 3.5cm }), numbering: none)
  show link: set text(fill: black)
  let centered(c, size: 13pt, bold: false, lines: single) = block(width: 100%, above: 0pt, below: 0pt, {
    set par(first-line-indent: 0pt, justify: false, leading: lines, spacing: lines)
    align(center, text(size: size, weight: if bold { "bold" } else { "regular" }, c))
  })
  let cover(inner: false) = {
    set page(
      margin: (top: if doctor { 3.2cm } else { 3.9cm }, bottom: if doctor { 3.1cm } else { 4.4cm }, left: 3.7cm, right: 2.2cm),
      background: if doctor { none } else {
        place(top + left, dx: 3.5cm, dy: 3.65cm, rect(width: 15.45cm, height: 21.95cm, stroke: 1pt))
      },
    )
    centered([ĐẠI HỌC QUỐC GIA HÀ NỘI], size: 14pt)
    centered([TRƯỜNG ĐẠI HỌC KHOA HỌC XÃ HỘI VÀ NHÂN VĂN], size: 14pt, bold: true)
    v(4pt)
    align(center, line(length: 6cm, stroke: .5pt))
    v(if inner { 3cm } else { 4cm })
    centered(upper(student), size: if doctor { 13pt } else { 12pt }, bold: true)
    v(if inner { 2.4cm } else { 3cm })
    centered(upper(meta.title), size: if doctor { 18pt } else { 20pt }, bold: true, lines: 4pt)
    v(1fr)
    if inner {
      block(width: 100%, {
        set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
        align(center, grid(columns: (auto, 1fr), align: (left+top, left+top), column-gutter: 5pt,
          [Chuyên ngành:], info("specialty"), [Mã số:], info("specialty_code")))
      })
      v(1.5cm)
    }
    centered([#degree #upper(info("major"))], size: 14pt)
    if inner {
      v(1fr)
      if named and (private("supervisor") != "" or private("supervisor2") != "") {
        align(right, block(width: 65%, {
          set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
          if doctor {
            [NGƯỜI HƯỚNG DẪN KHOA HỌC:]
            parbreak()
            if private("supervisor") != "" { [1. #private("supervisor")] }
            if private("supervisor2") != "" { parbreak(); [2. #private("supervisor2")] }
          } else {
            [Người hướng dẫn khoa học: #private("supervisor")]
            if private("supervisor2") != "" { parbreak(); private("supervisor2") }
          }
        }))
      }
    }
    v(1fr)
    centered([Hà Nội - #info("year")], size: if doctor { 13pt } else { 15pt }, bold: true)
  }
  cover()
  fresh()
  cover(inner: true)
  fresh()
  let title(t, outlined: true) = {
    set heading(numbering: none)
    show heading: set block(above: 0pt, below: lead, sticky: true)
    show heading: set text(size: 14pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false)
    align(center, heading(level: 1, outlined: outlined, t))
  }
  if named and has("declaration") {
    title([LỜI CAM ĐOAN])
    s("declaration")
    v(15pt)
    align(right, block(width: 55%, {
      centered(info("declaration_date"))
      centered(if doctor { [Tác giả] } else { [Học viên] }, bold: true)
      v(1.5cm)
      centered(student, bold: true)
    }))
    fresh()
  }
  if named and has("acknowledgements") {
    title([LỜI CẢM ƠN])
    s("acknowledgements")
    fresh()
  }
  // The PhD summary is formally a separate booklet; include only when expressly provided as a custom manuscript section.
  counter(page).update(1)
  set page(numbering: "1", number-align: center + bottom)
  title([MỤC LỤC])
  {
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    align(right, [Trang])
    show outline.entry: e => link(e.element.location(), block(width: 100%, above: 0pt, below: single, inset: (left: if e.level == 1 { 0pt } else { (e.level - 1) * 5mm }), {
      let h = e.element
      if upper(as-text(h.body)) in ("LỜI CAM ĐOAN", "LỜI CẢM ƠN") {
        h.body
      } else if h.numbering != none and not special(h.body) {
        [#e.prefix() #h.body #box(width: 1fr, repeat[.]) #e.page()]
      } else {
        [#h.body #box(width: 1fr, repeat[.]) #e.page()]
      }
    }))
    outline(title: none, depth: 4)
  }
  if has("abbreviations") or has("symbols") {
    fresh()
    title(if doctor { [DANH MỤC CÁC KÝ HIỆU VÀ CHỮ VIẾT TẮT] } else { [DANH MỤC CÁC CHỮ VIẾT TẮT] })
    set par(first-line-indent: 0pt)
    s("abbreviations")
    s("symbols")
  }
  context {
    for (t, k) in ((if doctor { [DANH MỤC CÁC BẢNG] } else { [DANH MỤC CÁC BẢNG BIỂU] }, table), ([DANH MỤC CÁC HÌNH VẼ, ĐỒ THỊ], image)) {
      if query(figure.where(kind: k, outlined: true)).len() > 0 {
        fresh()
        title(t)
        set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
        outline(title: none, target: figure.where(kind: k))
      }
    }
  }
  fresh()
  counter(heading).update(0)
  let sep = if doctor { "." } else { ":" }
  set heading(numbering: (..ns) => {
    let a = ns.pos()
    if a.len() == 1 { [Chương #a.first()#sep] } else if a.first() == 0 { numbering("1.1.", ..a.slice(1)) } else { numbering("1.1.", ..a) }
  })
  let chap-num(n) = [#counter(heading).get().first().#n]
  set figure(numbering: chap-num, gap: lead)
  show figure.where(kind: table): set figure(supplement: [Bảng])
  show figure.where(kind: image): set figure(supplement: [Hình])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: c => block(width: 100%, above: lead, below: lead, sticky: c.kind == table, {
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
    align(center, [#strong[#c.supplement #c.counter.display(c.numbering):] #c.body])
  })
  set table(align: left + top, inset: 4pt, stroke: .5pt)
  show table.cell: set text(size: 13pt)
  show table.cell: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)], supplement: [Phương trình])
  show footnote.entry: set text(size: 11pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: single, spacing: single)
  show quote.where(block: true): q => block(inset: (left: 2cm), above: lead, below: lead, {
    set par(first-line-indent: 0pt)
    q.body
  })
  {
    show heading.where(level: 1): h => {
      fresh()
      block(width: 100%, above: 0pt, below: lead, sticky: true, {
        if upper(as-text(h.body)) in ("MỞ ĐẦU", "INTRODUCTION") {
          counter(heading).update(0)
        }
        counter(figure.where(kind: table)).update(0)
        counter(figure.where(kind: image)).update(0)
        counter(math.equation).update(0)
        if special(h.body) { centered(upper(as-text(h.body)), size: 14pt, bold: true, lines: lead) } else {
          centered([#numbering(h.numbering, ..counter(heading).at(h.location())) #upper(as-text(h.body))], size: 14pt, bold: true, lines: lead)
        }
      })
    }
    show heading.where(level: 2): h => block(width: 100%, above: lead, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      strong([#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body])
    })
    show heading.where(level: 3): h => block(width: 100%, above: lead, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      strong(emph([#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body]))
    })
    show heading.where(level: 4): h => block(width: 100%, above: lead, below: lead, sticky: true, {
      set par(first-line-indent: 0pt, justify: false)
      emph([#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body])
    })
    s("body")
  }
  if doctor and named and has("publications") {
    fresh()
    title([DANH MỤC CÔNG TRÌNH KHOA HỌC CỦA TÁC GIẢ LIÊN QUAN ĐẾN LUẬN ÁN])
    set par(first-line-indent: 0pt, hanging-indent: 1cm)
    s("publications")
  }
  if has("bibliography") or has("bib_manual") {
    fresh()
    title([TÀI LIỆU THAM KHẢO])
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    if has("bibliography") { render-bib(s("bibliography"), size: 13pt, leading: lead, entry-spacing: lead, hanging-indent: 1cm) } else { s("bib_manual") }
  }
  if has("appendix") {
    fresh()
    title([PHỤ LỤC])
    counter(heading).update(0)
    set heading(numbering: "A.1", outlined: false)
    let app-num(n) = [#numbering("A", counter(heading).get().first()).#n]
    set figure(numbering: app-num)
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    show heading.where(level: 1): h => {
      let n = counter(heading).at(h.location()).first()
      if n > 1 { fresh() }
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      block(width: 100%, above: 0pt, below: lead, sticky: true, centered([Phụ lục #numbering("A", n). #h.body], bold: true))
    }
    s("appendix")
  }
}
