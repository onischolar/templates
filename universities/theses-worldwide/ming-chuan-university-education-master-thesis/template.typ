#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let en = meta.lang_code == "en"
  let tr(a, b) = if en { b } else { a }
  let zh(t) = oni-passage("zh-TW", t, kind: "emph")
  let e(t) = text(font: latin-serif, lang: "en", t)
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(a => a != "" and a != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let other-author = if named { g("author-translation") } else { "" }
  let zh-author = if en { other-author } else { author }
  let en-author = if en { author } else { other-author }
  let zh-title = if en { g("title-translation") } else { meta.title }
  let en-title = if en { meta.title } else { g("title-translation") }
  let zh-advisor = if named { if en { g("advisor-translation") } else { g("advisor") } } else { "" }
  let en-advisor = if named { if en { g("advisor") } else { g("advisor-translation") } } else { "" }
  let prog = if g("program", default: "regular") == "parttime" { [教育研究所碩士專班] } else { [教育研究所碩士班] }
  let final = g("draft", default: "final") == "final"
  let date = g("publication-date")
  let ds = date.split("-")
  let valid = ds.len() == 2 and ds.first().match(regex("^\\d{4}$")) != none and ds.last().match(regex("^(0?[1-9]|1[0-2])$")) != none
  let roc = if valid { [中華民國 #str(int(ds.first()) - 1911) 年 #str(int(ds.last())) 月] } else { date }
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let phase = state("mcu-edu-phase", 0)
  let mark = metadata("mcu-edu-blank")
  let blank-page() = {
    let p = here().page()
    let mark-on = query(metadata.where(value: "mcu-edu-blank")).any(x => x.location().page() == p)
    let actual = query(heading.where(level: 1)).any(x => x.location().page() == p) or query(metadata.where(value: "mcu-edu-body")).any(x => x.location().page() == p)
    mark-on and not actual
  }
  let odd() = { next(); mark; pagebreak(to: "odd", weak: true) }
  let wm = if has("watermark") {
    show figure: set figure(numbering: none, outlined: false)
    show figure: f => f.body
    align(center + horizon, block(width: 165pt, height: 165pt, align(center + horizon, s("watermark"))))
  } else { none }
  let size = 12pt
  let baseline = 20.7pt
  let lead = baseline - size
  set document(title: meta.title, author: if author == "" { () } else { (author,) })
  set page(paper: "a4", margin: 30mm, numbering: none, background: wm, footer-descent: 7mm, footer: context {
    if not blank-page() {
      if phase.get() == 1 { align(center, counter(page).display("i")) }
      if phase.get() == 2 { align(center, counter(page).display("1")) }
    }
  })
  set text(font: tr(zh-kai, latin-serif), lang: tr("zh", "en"), region: tr("TW", "US"), size: size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead)
  let school() = if has("school-name") {
    show figure: set figure(numbering: none, outlined: false)
    show figure: f => f.body
    c(s("school-name"))
  } else { c(text(size: 34pt, weight: "bold", zh([銘 傳 大 學]))) }
  {
    set par(first-line-indent: 0pt, leading: 13pt, spacing: 0pt)
    school()
    v(35pt)
    c(text(size: 24pt, zh(prog)))
    v(12pt)
    c(text(size: 24pt, zh(if final { [碩士論文] } else { [碩士論文計畫] })))
    v(40pt)
    if named and zh-advisor != "" { c(text(size: 18pt, zh([指導教授：#zh-advisor]))) }
    v(25pt)
    c(text(size: 18pt, weight: "bold", zh(zh-title)))
    if en-title != "" { v(20pt); c(text(size: 18pt, e(en-title))) }
    v(1fr)
    if named and zh-author != "" { c(text(size: 18pt, zh([研究生：#zh-author]))) }
    v(30pt)
    if valid {
      let units = ("中", "華", "民", "國") + str(int(ds.first()) - 1911).clusters() + ("年", str(int(ds.last())), "月")
      grid(columns: (1fr,) * units.len(), align: center, ..units.map(x => text(size: 18pt, zh(x))))
    } else { c(text(size: 18pt, zh(roc))) }
    v(12pt)
  }
  next()
  if final and named {
    if has("approval") { s("approval") } else {
      {
        set par(first-line-indent: 0pt, leading: 12pt, spacing: 10pt)
        school()
        v(18pt)
        c(text(size: 22pt, weight: "bold", zh(prog)))
        c(text(size: 22pt, weight: "bold", zh([論文口試委員會審定書])))
        v(18pt)
        zh([本校教育研究所 #zh-author 君])
        zh([所提論文 #underline(zh-title)])
        zh([合於碩士資格水準，業經本委員會評審認可。])
        v(16pt)
        zh([口試委員：])
        v(8pt)
        grid(columns: (auto, 1fr), column-gutter: 12pt, align: left + top,
          zh([召集人]), if g("chair") != "" { [#zh(g("chair")) #line(length: 75pt, stroke: .5pt)] } else { line(length: 100pt, stroke: .5pt) },
        )
        for name in g("committee").split("\n").filter(x => x != "") {
          v(12pt)
          align(left, [#zh(name) #line(length: 100pt, stroke: .5pt)])
        }
        v(20pt)
        zh([指導教授：#zh-advisor #line(length: 85pt, stroke: .5pt)])
        v(14pt)
        zh([研究所所長：#g("director") #line(length: 85pt, stroke: .5pt)])
        v(1fr)
        c(text(size: 16pt, zh(roc)))
      }
    }
    next()
    if has("acknowledgements") {
      c(text(size: 18pt, weight: "bold", zh([誌謝])))
      v(lead)
      s("acknowledgements")
      next()
    }
  }
  set page(numbering: "i")
  phase.update(1)
  counter(page).update(1)
  set heading(numbering: (..n) => {
    let ns = n.pos()
    let x = ns.last()
    if en { numbering("1.1", ..ns) }
    else if ns.len() == 1 { [第#numbering("一", x)章] }
    else if ns.len() == 2 { [第#numbering("一", x)節] }
    else if ns.len() == 3 { [#numbering("壹", x).replace("贰","貳").replace("叁","參").replace("陆","陸")、] }
    else if ns.len() == 4 { [#numbering("一", x)、] }
    else if ns.len() == 5 { [(#numbering("一", x))] }
    else { numbering("1.", x) }
  }, supplement: tr([節], [Section]))
  show heading: set par(first-line-indent: 0pt)
  show heading: set text(size: size, weight: "regular")
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 18pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: baseline - 18pt, below: lead)
  show heading.where(level: 2): set text(size: 16pt, weight: "bold")
  show heading.where(level: 2): set align(center)
  show heading.where(level: 2): set block(above: baseline - 16pt, below: lead)
  show heading.where(level: 3): set text(size: 14pt, weight: "bold")
  show heading.where(level: 3): set block(above: baseline - 14pt, below: lead)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let zh-abs = if en { s("abstract-zh") } else { merge-primary("abstract-zh") }
  let en-abs = if en { merge-primary("abstract-en") } else { s("abstract-en") }
  if zh-abs not in (none, []) {
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    c(text(size: 16pt, weight: "bold", zh(zh-title)))
    v(lead)
    if named {
      grid(columns: (1fr, 1fr), align: (left + top, right + top), column-gutter: 8pt, text(size: 14pt, zh([研究生：#zh-author])), text(size: 14pt, zh([指導教授：#zh-advisor])))
      v(lead)
    }
    { show heading.where(level: 1): set text(size: 14pt, weight: "regular"); h0(zh([中文摘要])) }
    zh(zh-abs)
    let kw = (if g("keywords_zh") not in (none,""){g("keywords_zh")}else if en{""}else{meta.keywords})
    if kw != "" { parbreak(); zh([#strong([關鍵字：]) #kw]) }
    next()
  }
  if en-abs not in (none, []) {
    {
      set text(font: latin-serif, lang: "en", size: 12pt)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead)
      c(text(size: 16pt, weight: "bold", e(en-title)))
      v(lead)
      if named {
        grid(columns: (1fr, 1fr), align: (left + top, right + top), column-gutter: 8pt, text(size: 14pt, [Student: #en-author]), text(size: 14pt, [Advisor: #en-advisor]))
        v(lead)
      }
      { show heading.where(level: 1): set text(size: 12pt, weight: "bold"); heading(level: 1, numbering: none, outlined: true, [Abstract]) }
      e(en-abs)
      let kw = g("keywords_en", default: if en { meta.keywords } else { "" })
      if kw != "" { parbreak(); { set par(first-line-indent: (amount: 1em, all: true)); [#emph([Keywords:]) #kw] } }
    }
    next()
  }
  let ap = state("mcu-edu-appendix", "")
  let num(n) = {
    let a = ap.get()
    if a == "" { str(n) } else { a + "." + str(n) }
  }
  show figure.where(kind: image): set figure(supplement: tr([圖], [Figure]), numbering: num)
  show figure.where(kind: table): set figure(supplement: tr([表], [Table]), numbering: num)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: cap => block(width: 100%, sticky: true, align(left, {
    set par(first-line-indent: 0pt, spacing: lead)
    context {
      if en { strong([#cap.supplement #cap.counter.display(cap.numbering)]) }
      else { [#cap.supplement#cap.counter.display(cap.numbering)] }
    }
    parbreak()
    if en { emph(cap.body) } else { strong(cap.body) }
  }))
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      h0(tr([目次], [Table of Contents]))
      outline(title: none, depth: 3, indent: 18pt)
      next()
    }
    if query(figure.where(kind: table, outlined: true)).len() > 0 {
      h0(tr([表次], [List of Tables]))
      outline(title: none, target: figure.where(kind: table, outlined: true))
      next()
    }
    if query(figure.where(kind: image, outlined: true)).len() > 0 {
      h0(tr([圖次], [List of Figures]))
      outline(title: none, target: figure.where(kind: image, outlined: true))
      next()
    }
  }
  odd()
  set page(numbering: "1")
  phase.update(2)
  counter(page).update(1)
  metadata("mcu-edu-body")
  counter(heading).update(0)
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)], supplement: tr([式], [Equation]))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt)
  show heading.where(level: 1): hd => {
    if hd.numbering != none {
      odd()
      counter(math.equation).update(0)
    }
    hd
  }
  s("body")
  let entries = slots.at("bib_entries", default: ())
  if entries.len() > 0 or has("bib_manual") {
    odd()
    h0(tr([參考文獻], [References]))
    if has("bib_manual") { s("bib_manual") }
    for (flag, title) in ((true, tr([一、中文部分], [Chinese Sources])), (false, tr([二、英文部分], [English Sources]))) {
      let refs = entries.filter(x => x.lang.starts-with("zh") == flag)
      if refs.len() > 0 {
        block(width: 100%, sticky: true, above: lead, below: lead, text(size: 14pt, weight: "bold", title))
        oni-bib-default(mode: "hanging", entries: refs, leading: lead, entry-spacing: lead, hanging-indent: 2em)
      }
    }
  }
  if has("appendix") {
    next()
    counter(heading).update(0)
    {
      set heading(numbering: (..n) => if n.pos().len() == 1 { tr([附錄 #numbering("A", n.pos().first())], [Appendix #numbering("A", n.pos().first())]) } else { numbering("A.1", ..n.pos()) }, supplement: tr([附錄], [Appendix]))
      show heading.where(level: 1): hd => context {
        ap.update(numbering("A", counter(heading).get().first()))
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        hd
      }
      set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
      s("appendix")
    }
  }
}
