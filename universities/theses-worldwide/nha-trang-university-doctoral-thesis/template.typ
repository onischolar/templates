#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let slot(key) = slots.at(key, default: none)
  let has(key) = slot(key) not in (none, [])
  let get(key) = if meta.at(key, default: none) == none { "" } else { str(meta.at(key)) }
  let named = not meta.is_blind
  let people = if named { meta.authors.map(a => a.name).filter(n => n != "") } else { () }
  let person = if people.len() > 0 { people.join(", ") } else { "" }
  let priv(key) = if named { get(key) } else { "" }
  let advisors = (priv("supervisor"), priv("supervisor2")).filter(a => a != "")
  let line-gap = 9pt
  let single = 2pt
  let fresh() = pagebreak(weak: true)
  let plain(c) = if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join() } else if c.has("body") { plain(c.body) } else { "" }
  let is-untitled(c) = upper(plain(c)) in ("MỞ ĐẦU", "KẾT LUẬN", "KẾT LUẬN VÀ KIẾN NGHỊ", "KẾT LUẬN VÀ KHUYẾN NGHỊ")
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (left: 3cm, right: 2cm, top: 2cm, bottom: 2cm), numbering: none)
  set text(font: latin-serif, lang: "vi", region: "VN", size: 13pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: line-gap, spacing: line-gap + 6pt, justify: true, first-line-indent: (amount: 1.25cm, all: true))
  show link: set text(fill: black)
  let center-line(c, size: 14pt, bold: false) = block(width: 100%, above: 0pt, below: 0pt, {
    set par(justify: false, leading: single, spacing: single, first-line-indent: 0pt)
    align(center, text(size: size, weight: if bold { "bold" } else { "regular" }, c))
  })
  let cover(inner: false) = {
    set page(background: place(top + left, dx: 23mm, dy: 15mm, rect(width: 173mm, height: 263mm, stroke: 1pt)))

    set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
    center-line([BỘ GIÁO DỤC VÀ ĐÀO TẠO])
    center-line([TRƯỜNG ĐẠI HỌC NHA TRANG], bold: true)
    if inner and named and get("school_logo") != "" {
      v(5mm)
      align(center, image("/" + get("school_logo"), width: 3.5cm, alt: "Trường Đại học Nha Trang"))
    }
    v(if inner { 1fr } else { 2fr })
    if person != "" { center-line(upper(person), bold: true) }
    v(1.5fr)
    center-line(upper(meta.title), size: 16pt, bold: true)
    if inner {
      v(10mm)
      let fields = (("Ngành đào tạo:", get("major")), ("Mã số:", get("major_code"))).filter(f => f.at(1) != "")
      if fields.len() > 0 {
        block(width: 100%, inset: (left: 18mm, right: 8mm), {
          set text(size: 14pt, weight: "bold")
          grid(columns: (auto, 1fr), align: left + top, column-gutter: 6pt, row-gutter: 3pt, ..fields.flatten())
        })
      }
    }
    v(1.5fr)
    center-line([LUẬN ÁN TIẾN SĨ], bold: true)
    if inner and named {
      v(1fr)
      if advisors.len() > 0 {
        block(width: 100%, inset: (left: 55mm), {
          set text(size: 14pt)
          [NGƯỜI HƯỚNG DẪN KHOA HỌC:]
          parbreak()
          for (i, a) in advisors.enumerate() {
            if advisors.len() > 1 { [#(i + 1). ] }
            upper(a)
            parbreak()
          }
        })
      }
      for (i, r) in (priv("reviewer1"), priv("reviewer2"), priv("reviewer3")).enumerate() {
        if r != "" { block(width: 100%, [Phản biện #(i + 1): #r]) }
      }
    }
    v(2fr)
    center-line(if get("year") != "" { [KHÁNH HÒA – #get("year")] } else { [KHÁNH HÒA] }, bold: inner)
    v(5mm)
  }
  cover()
  fresh()
  cover(inner: true)
  if has("body") or has("declaration") or has("acknowledgements") or has("abstract") or has("abstract-en") or has("bibliography") or has("bib_manual") or has("appendix") or has("publications") or has("procedural-documents") {
  fresh()
  counter(page).update(3)
  set page(numbering: "i", number-align: center + bottom, footer-descent: 50%)
  let section(title, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: set block(above: 0pt, below: line-gap, sticky: true)
    show heading: set text(size: 14pt, weight: "bold")
    show heading: set par(first-line-indent: 0pt, justify: false)
    align(center, heading(level: 1, title))
  }
  let signed() = if named and person != "" {
    v(10pt)
    align(right, block(width: 70mm, {
      set par(first-line-indent: 0pt, justify: false, leading: single)
      align(center, {
        if get("signature_date") != "" { emph(get("signature_date")); parbreak() }
        [Tác giả luận án]
        v(15mm)
        strong(person)
      })
    }))
  }
  if has("declaration") and named {
    section([LỜI CAM ĐOAN])
    slot("declaration")
    signed()
    fresh()
  }
  if has("acknowledgements") and named {
    section([LỜI CẢM ƠN])
    slot("acknowledgements")
    signed()
    fresh()
  }
  if has("body") and plain(slot("body")) != "" {
    section([MỤC LỤC])
    {
      set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
      show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 5mm), {
        if e.element.numbering != none and not is-untitled(e.element.body) {
          if e.level == 1 { [Chương #counter(heading).at(e.element.location()).first().] } else { e.prefix(); [.] }
          h(4pt)
        }
        if e.level == 1 { upper(plain(e.element.body)) } else { e.element.body }
        box(width: 1fr, repeat[.])
        if upper(plain(e.element.body)) != "PHẦN THỦ TỤC" { e.page() }
      }))
      outline(title: none, depth: 4)
    }
    fresh()
  }
  for (key, title) in (("symbols", [DANH MỤC KÝ HIỆU]), ("abbreviations", [DANH MỤC CHỮ VIẾT TẮT])) {
    if has(key) {
      section(title)
      slot(key)
      fresh()
    }
  }
  context {
    for (k, title) in ((table, [DANH MỤC BẢNG]), (image, [DANH MỤC HÌNH])) {
      if query(figure.where(kind: k, outlined: true)).len() > 0 {
        section(title)
        set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
        outline(title: none, target: figure.where(kind: k))
        fresh()
      }
    }
  }
  if has("graphs") {
    section([DANH MỤC ĐỒ THỊ])
    slot("graphs")
    fresh()
  }
  let findings(key, english: false) = {
    section(if english { [KEY FINDINGS] } else { [TÓM TẮT NHỮNG ĐÓNG GÓP MỚI CỦA LUẬN ÁN] })
    set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
    if english { set text(lang: "en", region: "US") }
    let rows = (
      (if english { "Thesis title:" } else { "Đề tài luận án:" }, if english and get("title_en") != "" { get("title_en") } else { meta.title }),
      (if english { "Major:" } else { "Ngành:" }, get("major")),
      (if english { "Major code:" } else { "Mã số:" }, get("major_code")),
      (if english { "PhD Student:" } else { "Nghiên cứu sinh:" }, person),
      (if english { "Cohort:" } else { "Khóa:" }, get("cohort")),
      (if english { "Supervisor:" } else { "Người hướng dẫn:" }, advisors.join("; ")),
      (if english { "Institution:" } else { "Cơ sở đào tạo:" }, if english { "Nha Trang University" } else { "Trường Đại học Nha Trang" }),
    ).filter(f => f.at(1) != "")
    grid(columns: (auto, 1fr), align: left + top, column-gutter: 6pt, row-gutter: 3pt, ..rows.flatten())
    v(6pt)
    strong(if english { [Key Findings:] } else { [Nội dung:] })
    parbreak()
    slot(key)
    if named and person != "" {
      v(12pt)
      grid(columns: (1fr, 1fr), align: center + top, column-gutter: 8pt,
        strong(if english { [Supervisor] } else { [Người hướng dẫn] }),
        strong(if english { [PhD Student] } else { [Nghiên cứu sinh] }),
        block(width: 100%, { v(15mm); advisors.join("; ") }),
        block(width: 100%, { v(15mm); person }))
    }
  }
  if has("abstract") { findings("abstract"); fresh() }
  if has("abstract-en") { findings("abstract-en", english: true); fresh() }
  counter(page).update(1)
  set page(numbering: "1")
  counter(heading).update(0)
  let chapter-number(n) = [#counter(heading).get().first().#n]
  set heading(numbering: (..ns) => {
    let a = ns.pos()
    numbering("1.1", ..a)
  })
  set figure(numbering: chapter-number, gap: 6pt)
  show figure.where(kind: table): set figure(supplement: [Bảng])
  show figure.where(kind: image): set figure(supplement: [Hình])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 13pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  set table(align: left + top, inset: 4pt)
  show table.cell: set text(size: 12pt)
  show table.cell: set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)], supplement: [Phương trình])
  show math.equation.where(block: true): set math.equation(number-align: right)
  show footnote.entry: set text(size: 11pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: single, spacing: single)
  let reset-objects() = {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
  }
  {
    show heading.where(level: 1): set heading(supplement: [Chương])
    show heading.where(level: 1): h => {
      fresh()
      if upper(plain(h.body)) == "MỞ ĐẦU" { counter(heading).update(0) }
      reset-objects()
      block(width: 100%, above: 0pt, below: line-gap + 6pt, sticky: true, {
        set par(first-line-indent: 0pt, justify: false)
        let caption = if is-untitled(h.body) { upper(plain(h.body)) } else { [Chương #counter(heading).at(h.location()).first(). #upper(plain(h.body))] }
        align(center, text(size: 14pt, weight: "bold", caption))
      })
    }
    let subheading(h) = block(width: 100%, above: line-gap + 6pt, below: line-gap + 6pt, sticky: true, {
      set par(first-line-indent: 0pt, justify: true)
      text(size: 13pt, weight: "bold", [#numbering(h.numbering, ..counter(heading).at(h.location())). #h.body])
    })
    show heading.where(level: 2): subheading
    show heading.where(level: 3): subheading
    show heading.where(level: 4): subheading
    slot("body")
  }
  if has("publications") and named {
    fresh()
    section([DANH MỤC CÔNG TRÌNH ĐÃ CÔNG BỐ])
    set par(first-line-indent: 0pt, leading: single, spacing: single + 6pt)
    slot("publications")
  }
  if has("bibliography") or has("bib_manual") {
    fresh()
    section([DANH MỤC TÀI LIỆU THAM KHẢO])
    set par(first-line-indent: 0pt, leading: single, spacing: single + 6pt)
    if has("bibliography") {
      render-bib(slot("bibliography"), size: 13pt, leading: single, entry-spacing: single + 6pt)
    } else {
      slot("bib_manual")
    }
  }
  if has("appendix") {
    fresh()
    counter(page).update(1)
    set page(numbering: (..ns) => [-#(ns.pos().first())-])
    section([PHỤ LỤC])
    context {
      for a in query(heading.where(level: 1, outlined: false)) {
        if a.location().page() > here().page() and a.numbering != none {
          link(a.location(), block(width: 100%, {
            [Phụ lục #numbering("A", counter(heading).at(a.location()).first()). #a.body]
            box(width: 1fr, repeat[.])
            [-#(counter(page).at(a.location()).first())-]
          }))
        }
      }
    }
    set par(leading: single, spacing: single + 6pt)
    counter(heading).update(0)
    set heading(numbering: "A.1", outlined: false)
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    show heading.where(level: 1): set heading(supplement: [Phụ lục])
    show heading.where(level: 1): h => {
      fresh()
      reset-objects()
      block(width: 100%, below: single + 6pt, sticky: true, center-line([Phụ lục #numbering("A", counter(heading).at(h.location()).first()). #h.body], bold: true))
    }
    slot("appendix")
  }
  if has("procedural-documents") and named {
    fresh()
    set page(numbering: none)
    section([PHẦN THỦ TỤC])
    slot("procedural-documents")
  }
  }
}
