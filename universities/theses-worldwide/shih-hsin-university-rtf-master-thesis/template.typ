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
  let cover-zh(t) = text(font: zh-sans, lang: "zh", region: "TW", t)
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(a => a != "" and a != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let zh-title = if en { g("title-translation") } else { meta.title }
  let en-title = if en { meta.title } else { g("title-translation") }
  let parttime = g("program", default: "regular") == "parttime"
  let prog = if parttime { [廣播電視電影學系碩士在職專班] } else { [廣播電視電影學系碩士班] }
  let date = g("publication-date")
  let ds = date.split("-")
  let valid = ds.len() == 2 and ds.first().match(regex("^\\d{4}$")) != none and ds.last().match(regex("^(0?[1-9]|1[0-2])$")) != none
  let roc = if valid { [中華民國#str(int(ds.first()) - 1911)年#str(int(ds.last()))月] } else { date }
  let d = g("defense-date")
  let dd = d.split("-")
  let valid-d = dd.len() == 3 and dd.first().match(regex("^\\d{4}$")) != none and dd.at(1).match(regex("^(0?[1-9]|1[0-2])$")) != none and dd.last().match(regex("^\\d{1,2}$")) != none
  let defense = if valid-d { [中華民國 #str(int(dd.first()) - 1911) 年 #str(int(dd.at(1))) 月 #str(int(dd.last())) 日] } else { d }
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let size = 12pt
  let lead = 15.6pt
  set document(title: meta.title, author: if author == "" { () } else { (author,) })
  set page(paper: "a4", margin: (x: 90pt, y: 72pt), numbering: none)
  set text(font: tr(zh-serif, latin-serif), lang: tr("zh", "en"), region: tr("TW", "US"), size: size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: (amount: 12.7mm, all: true), leading: lead, spacing: lead)
  {
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 0pt)
    c(text(size: 20pt, font: zh-sans, cover-zh([世新大學])))
    v(6pt)
    c(text(size: 20pt, font: zh-sans, cover-zh(prog)))
    v(6pt)
    c(text(size: 20pt, font: zh-sans, cover-zh([碩士學位論文])))
    v(110pt)
    c(text(size: 16pt, cover-zh(if parttime { [「#zh-title」] } else { zh-title })))
    v(42pt)
    if en-title != "" { c(text(size: 16pt, e(if parttime { [「#en-title」] } else { en-title }))) }
    v(108pt)
    if named and author != "" { c(text(size: 16pt, cover-zh([研究生：#author]))) }
    v(5pt)
    if named and g("advisor") != "" { c(text(size: 16pt, cover-zh([指導教授：#g("advisor")]))) }
    v(if parttime { 100pt } else { 42pt })
    if date != "" {
      if parttime { c(text(size: 16pt, cover-zh(roc))) } else { align(left, text(size: 16pt, cover-zh(roc))) }
    }
  }
  next()
  if named {
    if has("approval") { s("approval") } else {
      set page(margin: (x: 63pt, top: 70pt, bottom: 55pt))
      set text(font: zh-sans, size: 18pt)
      set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
      c(text(size: 22pt, cover-zh([世新大學#prog])))
      v(32pt)
      cover-zh([論文題目：#zh-title])
      v(24pt)
      cover-zh([研究生：#author])
      v(35pt)
      let embargo = g("embargo-years")
      block(width: 100%, text(size: 16pt, cover-zh([#if embargo == "" { [☑] } else { [□] }本文承蒙下列口試委員審議通過，電子全文於上傳後公開。])))
      block(width: 100%, text(size: 16pt, cover-zh([#if embargo != "" { [☑] } else { [□] }本文承蒙下列口試委員審議通過，電子全文延後#if embargo != "" { embargo } else { [＿＿] }年公開。])))
      v(10pt)
      cover-zh([口試委員])
      let names = g("committee").split("\n").filter(x => x != "")
      for i in range(calc.max(3, names.len())) {
        v(17pt)
        block(width: 100%, { cover-zh(names.at(i, default: "")); line(length: 100%, stroke: .5pt) })
      }
      v(24pt)
      cover-zh([指導教授])
      v(18pt)
      block(width: 100%, { cover-zh(g("advisor")); line(length: 100%, stroke: .5pt) })
      v(1fr)
      if defense != "" { c(cover-zh(defense)) }
    }
    next()
    if has("acknowledgements") {
      set page(margin: 25.4mm)
      c(text(size: 12pt, weight: "bold", zh([謝誌])))
      s("acknowledgements")
      next()
    }
  }
  set page(margin: 25.4mm, numbering: "i", footer: context align(center, counter(page).display("i")))
  counter(page).update(1)
  set heading(numbering: none, supplement: tr([節], [Section]))
  show ref: r => if r.element != none and r.element.func() == heading and r.element.numbering == none { link(r.target, r.element.body) } else { r }
  show heading.where(level: 1): set par(first-line-indent: 0pt)
  show heading.where(level: 2): set par(first-line-indent: 0pt)
  show heading.where(level: 3): set par(first-line-indent: 0pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(size: size, weight: "bold")
  show heading.where(level: 2): set text(size: size, weight: "bold")
  show heading.where(level: 3): set text(size: size, weight: "bold", style: "italic")
  show heading.where(level: 1): set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 2): set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 3): set block(sticky: true, above: lead, below: lead)
  let h0(t) = heading(level: 1, numbering: none, t)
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
    h0(zh([中文摘要]))
    { set par(first-line-indent: 0pt); zh(zh-abs) }
    let kw = (if g("keywords_zh") not in (none,""){g("keywords_zh")}else if en{""}else{meta.keywords})
    if kw != "" { parbreak(); zh([#emph([關鍵詞：]) #kw]) }
    next()
  }
  if en-abs not in (none, []) {
    h0(e([Abstract]))
    { set par(first-line-indent: 0pt); e(en-abs) }
    let kw = g("keywords_en", default: if en { meta.keywords } else { "" })
    if kw != "" { parbreak(); e([#emph([Keywords:]) #kw]) }
    next()
  }
  let ap = state("shu-rtf-appendix", "")
  let num(n) = {
    let a = ap.get()
    if a == "" { str(n) } else { a + "." + str(n) }
  }
  show figure.where(kind: image): set figure(supplement: tr([圖], [Figure]), numbering: num)
  show figure.where(kind: table): set figure(supplement: tr([表], [Table]), numbering: num)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: cap => context block(width: 100%, sticky: true, align(left, {
    set par(first-line-indent: 0pt, spacing: lead)
    strong([#cap.supplement #cap.counter.display(cap.numbering)])
    linebreak()
    emph(cap.body)
  }))
  context {
    if query(heading.where(outlined: true)).len() > 0 { h0(tr([目錄], [Contents])); outline(title: none, depth: 3, indent: 18pt); next() }
    if query(figure.where(kind: image, outlined: true)).len() > 0 { h0(tr([圖目次], [List of Figures])); outline(title: none, target: figure.where(kind: image, outlined: true)); next() }
    if query(figure.where(kind: table, outlined: true)).len() > 0 { h0(tr([表目次], [List of Tables])); outline(title: none, target: figure.where(kind: table, outlined: true)); next() }
  }
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(page).update(1)
  counter(heading).update(0)
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  set math.equation(numbering: n => [(#num(n))], supplement: tr([式], [Equation]))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt)
  let term(t) = {
    let content = t.fields().at("text", default: "")
    if content.ends-with(".") or content.ends-with("。") { t } else { [#t#if en { [.] } else { [。] }] }
  }
  show heading.where(level: 4): h => { strong(term(h.body)); text(weight: "regular")[ ] }
  show heading.where(level: 5): h => { strong(emph(term(h.body))); text(weight: "regular")[ ] }
  oni-run-in-headings(s("body"), levels: (4, 5))
  let entries = slots.at("bib_entries", default: ())
  if entries.len() > 0 or has("bib_manual") {
    next()
    h0(tr([參考資料], [References]))
    if has("bib_manual") { s("bib_manual") }
    oni-bib-default(mode: "hanging", entries: entries, hanging-indent: 12.7mm, leading: lead, entry-spacing: lead)
  }
  if has("appendix") {
    next()
    counter(heading).update(0)
    {
      set heading(numbering: (..n) => if n.pos().len() == 1 { tr([附錄 #numbering("A", n.pos().first())], [Appendix #numbering("A", n.pos().first())]) } else { numbering("A.1", ..n.pos()) })
      show heading.where(level: 1): hd => context {
        next()
        ap.update(numbering("A", counter(heading).get().first()))
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        hd
      }
      oni-run-in-headings(s("appendix"), levels: (4, 5))
    }
  }
}
