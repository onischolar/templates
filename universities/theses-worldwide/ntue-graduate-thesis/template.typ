#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], [ ])
  let english = m("language") == "english"
  let printed = m("edition") == "print"
  let duplex = m("duplex") == "duplex"
  let phd = m("degree") == "doctor"
  let degree = if phd { "博士論文" } else { "碩士論文" }
  let degree-en = if phd { "Doctoral Dissertation" } else { "Master’s Thesis" }
  let name = if meta.is_blind { "" } else { meta.authors.map(a => a.name).first(default: "") }
  let private(k) = if meta.is_blind { "" } else { m(k) }
  let title-zh = if english { m("title_zh") } else { m("title") }
  let title-en = if english { m("title") } else { m("title_en") }
  let name-zh = if english { private("author_translation") } else { name }
  let name-en = if english { name } else { private("author_translation") }
  let paper = (paper: "a4", margin: (top: 30mm, bottom: 20mm, x: 30mm))
  let font = if english { ("Times New Roman",) + latin-serif } else if m("zh_font") == "serif" { zh-serif } else { zh-kai }
  let leading = if english { 12pt } else { 6pt }
  set document(title: m("title"), author: if name == "" { () } else { (name,) })
  set text(font: font, size: 12pt, lang: if english { "en" } else { "zh" }, region: if english { "US" } else { "TW" }, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: leading, spacing: leading)
  let mark = if has(s("watermark")) {
    show figure: set figure(numbering: none, outlined: false)
    show figure: f => f.body
    align(center + horizon, pdf.artifact(s("watermark")))
  }
  let centered(x, size: 18pt, en: false) = if has(x) and x != "" {
    block(width: 100%, {
      set par(justify: false, first-line-indent: 0pt, spacing: 0pt, leading: size / 2)
      align(center, text(font: if en { latin-serif } else { zh-kai }, size: size, lang: if en { "en" } else { "zh" }, x))
    })
  }
  let cover(watermark: none) = page(paper: "a4", margin: (top: 40mm, bottom: 30mm, x: 25mm), numbering: none, header: none, footer: none, background: watermark, {
    centered([國立臺北教育大學#m("college")#m("department")])
    centered(degree)
    v(6pt)
    centered(m("department_en"), en: true, size: 14pt)
    centered(m("college_en"), en: true, size: 14pt)
    centered("National Taipei University of Education", en: true, size: 14pt)
    centered(degree-en, en: true, size: 14pt)
    v(1fr)
    centered(title-zh)
    centered(title-en, en: true, size: 16pt)
    v(1fr)
    centered(name-zh)
    centered(name-en, en: true, size: 16pt)
    v(1fr)
    if private("supervisor") != "" { centered([指導教授：#private("supervisor")]) }
    if private("supervisor_en") != "" { centered([Advisor: #private("supervisor_en")], en: true, size: 16pt) }
    v(1fr)
    if m("roc_date") != "" { centered([中華民國 #m("roc_date")]) }
    centered(m("date_en"), en: true)
  })
  if printed { cover() }
  cover(watermark: mark)
  if printed and not meta.is_blind {
    for k in ("authorization", "approval", "declaration") {
      if has(s(k)) { page(..paper, numbering: none, header: none, footer: none, s(k)) }
    }
  }
  let words = if english {
    (ack: [Acknowledgements], zh: [中文摘要], en: [Abstract], toc: [Contents], tab: [List of Tables], fig: [List of Figures], bib: [References], app: [Appendix])
  } else {
    (ack: [謝誌], zh: [中文摘要], en: [英文摘要], toc: [目錄], tab: [表目錄], fig: [圖目錄], bib: [參考文獻], app: [附錄])
  }
  let front(title, cnt, listed: false) = {
    show heading: it => block(width: 100%, above: 0pt, below: leading + 12pt, sticky: true, align(center, text(size: 18pt, weight: "bold", it.body)))
    heading(title, numbering: none, outlined: listed)
    cnt
    pagebreak(weak: true)
  }
  if not meta.is_blind and has(s("acknowledgements")) {
    page(..paper, numbering: none, header: none, footer: none, background: mark, {
      show heading: it => block(width: 100%, below: 18pt, sticky: true, align(center, text(size: 18pt, weight: "bold", it.body)))
      heading(words.ack, numbering: none, outlined: false)
      s("acknowledgements")
    })
  }
  let combine(a, b) = if has(a) { if has(b) and a != b { a + parbreak() + b } else { a } } else { b }
  let zhabs = if english { s("abstract-zh") } else { combine(s("abstract"), s("abstract-zh")) }
  let enabs = if english { combine(s("abstract"), s("abstract-en")) } else { s("abstract-en") }
  let nodes(x) = if x.has("children") { x.children } else { (x,) }
  let chapters = nodes(slots.body).any(x => x.func() == heading)
  if has(zhabs) or has(enabs) or chapters {
    set page(..paper, numbering: "i", number-align: center + bottom, background: mark, header: none)
    counter(page).update(1)
    let num(loc) = {
      let start = query(<ntue-body>).first(default: none)
      if start != none and loc.page() >= start.location().page() { "1" } else { "i" }
    }
    show outline.entry: it => link(it.element.location(), it.indented(it.prefix(), [
      #it.body() #h(.25em)#box(width: 1fr, it.fill)#h(.25em)#context numbering(num(it.element.location()), ..counter(page).at(it.element.location()))
    ]))
    if has(zhabs) {
      front(words.zh, {
        set text(font: zh-kai, lang: "zh", region: "TW")
        zhabs
        let extra = if m("keywords_zh") == "" { () } else { m("keywords_zh").split(regex("[、,，;；]+")) }
        let kw = if english { extra } else { (meta.keywords_list + extra).dedup() }
        if kw.len() > 0 { parbreak(); [關鍵詞：#kw.join("、")] }
      })
    }
    if has(enabs) {
      front(words.en, {
        set text(font: latin-serif, lang: "en", region: "US")
        enabs
        let kw = if english { (meta.keywords_list + meta.keywords_en_list).dedup() } else { meta.keywords_en_list }
        if kw.len() > 0 { parbreak(); [Keywords: #kw.join(", ")] }
      })
    }
    if chapters {
      front(words.toc, outline(title: none, depth: 4, indent: 1em), listed: false)
      context if query(figure.where(kind: table)).any(f => f.outlined) {
        front(words.tab, outline(title: none, target: figure.where(kind: table)), listed: false)
      }
      context if query(figure.where(kind: image)).any(f => f.outlined) {
        front(words.fig, outline(title: none, target: figure.where(kind: image)), listed: false)
      }
    }
  }
  let blank-leaf() = {
    let p = here().page()
    let mark-on = query(metadata.where(value: "ntue-blank")).any(x => x.location().page() == p)
    let used = query(heading.where(level: 1)).any(x => x.location().page() == p) or query(<ntue-body>).any(x => x.location().page() == p)
    mark-on and not used
  }
  let odd-leaf() = {
    pagebreak(weak: true)
    metadata("ntue-blank")
    pagebreak(to: "odd", weak: true)
  }
  set page(..paper, numbering: "1", number-align: center + bottom, background: context if not blank-leaf() { mark }, header: none, footer: context if not blank-leaf() { align(center, counter(page).display("1")) })
  counter(page).update(1)
  [#metadata(none)<ntue-body>]
  let chapter-n(..nums) = {
    let n = nums.pos()
    if english { numbering("1.1", ..n) }
    else if n.len() == 1 { [第#numbering("一", n.first())章] }
    else { numbering("1.1", ..n) }
  }
  set heading(numbering: chapter-n)
  show heading: it => {
    let sz = (18pt, 16pt, 14pt, 12pt).at(it.level - 1, default: 12pt)
    set text(size: sz, weight: "bold")
    set par(first-line-indent: 0pt, justify: false, leading: leading, spacing: 0pt)
    if it.level == 1 {
      if duplex { odd-leaf() } else { pagebreak(weak: true) }
    }
    block(width: 100%, above: leading + 9pt, below: leading + 4pt, sticky: true, if it.level == 1 { align(center, it) } else { it })
  }
  set figure(gap: 6pt, numbering: n => numbering("1-1", counter(heading).get().first(), n))
  show heading.where(level: 1): it => {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
    it
  }
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 5pt)
  show table: set par(first-line-indent: 0pt, leading: 5pt)
  set table(inset: 4pt)
  set math.equation(numbering: n => numbering("(1-1)", counter(heading).get().first(), n))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt)
  slots.body
  if has(s("bibliography")) {
    heading(words.bib, numbering: none)
    render-bib(s("bibliography"), size: 12pt, leading: leading)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..nums) => {
      let n = nums.pos()
      if n.len() == 1 { [#words.app #numbering("A", n.first())] } else { numbering("A.1", ..n) }
    })
    set figure(numbering: n => numbering("A-1", counter(heading).get().first(), n))
    set math.equation(numbering: n => numbering("(A-1)", counter(heading).get().first(), n))
    if not nodes(s("appendix")).any(x => x.func() == heading and x.depth == 1) { heading(words.app, numbering: none) }
    s("appendix")
  }

  if (not printed) and not meta.is_blind and ("declaration",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "zh" { "已填簽名之原創性暨生成式 AI 聲明不列於電子版。請切換「紙本版」查看，依規定裝訂於審定書之後。" } else { "The signed originality and AI declaration is included in the printed thesis only. Choose Print edition to review it." }))
  }
}
