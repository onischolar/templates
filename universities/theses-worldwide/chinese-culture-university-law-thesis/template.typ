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
  let doctor = g("degree-type", default: "master") == "doctor"
  let degree-z = if doctor { [博士] } else { [碩士] }
  let degree-e = if doctor { [Doctor’s Dissertation] } else { [Master’s Thesis] }
  let date = g("publication-date")
  let ds = date.split("-")
  let valid = ds.len() == 2 and ds.first().match(regex("^\\d{4}$")) != none and ds.last().match(regex("^(0?[1-9]|1[0-2])$")) != none
  let months = ("January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December")
  let roc = if valid { [中華民國 #str(int(ds.first()) - 1911) 年 #str(int(ds.last())) 月] } else { date }
  let edate = if valid { months.at(int(ds.last()) - 1) + " " + ds.first() } else { date }
  let def = g("defense-date")
  let dd = def.split("-")
  let def-valid = dd.len() == 3 and dd.first().match(regex("^\\d{4}$")) != none and dd.at(1).match(regex("^(0?[1-9]|1[0-2])$")) != none and dd.last().match(regex("^\\d{1,2}$")) != none
  let def-roc = if def-valid { [中華民國 #str(int(dd.first()) - 1911) 年 #str(int(dd.at(1))) 月 #str(int(dd.last())) 日] } else { def }
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let size = 12pt
  let lead = 8.7pt
  set document(title: meta.title, author: if author == "" { () } else { (author,) })
  set page(paper: "a4", margin: (x: 31.7mm, y: 30mm), numbering: none)
  set text(font: tr(zh-kai, latin-serif), lang: tr("zh", "en"), region: tr("TW", "GB"), size: size, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead)
  {
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 0pt)
    c(text(size: 18pt, zh([中國文化大學法學院法律學系])))
    c(text(size: 18pt, zh([#degree-z 論文])))
    v(12pt)
    c(text(size: 14pt, e(degree-e)))
    c(text(size: 14pt, e([Department of Law])))
    c(text(size: 14pt, e([College of Law])))
    c(text(size: 14pt, e([Chinese Culture University])))
    v(1fr)
    if zh-title != "" { c(text(size: 18pt, zh(zh-title))) }
    if en-title != "" { v(12pt); c(text(size: 14pt, e(en-title))) }
    v(1fr)
    if named and zh-advisor != "" { c(text(size: 18pt, zh([指導教授：#zh-advisor]))) }
    if named and en-advisor != "" { c(text(size: 14pt, e([Advisor: #en-advisor]))) }
    v(12pt)
    if named and zh-author != "" { c(text(size: 18pt, zh([研 究 生：#zh-author]))) }
    if named and en-author != "" { c(text(size: 14pt, e([Graduate Student: #en-author]))) }
    v(12pt)
    if date != "" {
      c(text(size: 18pt, zh(roc)))
      c(text(size: 14pt, e(edate)))
    }
  }
  next()
  if named {
    if has("approval") { s("approval") } else {
      set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
      c(text(size: 24pt, zh([中國文化大學])))
      c(text(size: 20pt, zh([#degree-z 學位論文])))
      v(35pt)
      c(text(size: 18pt, zh(zh-title)))
      if en-title != "" { c(text(size: 14pt, e(en-title))) }
      v(28pt)
      c(text(size: 16pt, zh([研究生：#zh-author])))
      c(text(size: 16pt, zh([經考試合格特此證明])))
      v(25pt)
      let committee = g("committee").split("\n").filter(x => x != "")
      let number = calc.max(if doctor { 5 } else { 3 }, committee.len())
      grid(columns: (auto, 1fr), column-gutter: 10pt, row-gutter: 17pt, align: left + top,
        zh([口試委員：]), [#zh(committee.at(0, default: "")) #line(length: 140pt, stroke: .5pt)],
        ..range(1, number).map(i => ([], [#zh(committee.at(i, default: "")) #line(length: 140pt, stroke: .5pt)])).flatten(),
        zh([指導教授：]), [#zh(zh-advisor) #line(length: 140pt, stroke: .5pt)],
        zh([所　　長：]), [#zh(g("director")) #line(length: 140pt, stroke: .5pt)],
      )
      v(1fr)
      c(text(size: 16pt, zh([口試日期：#def-roc])))
    }
    next()
  }
  set page(numbering: "i", footer: context align(center, counter(page).display("i")))
  counter(page).update(1)
  set heading(numbering: (..n) => {
    let ns = n.pos()
    let i = ns.last()
    if en { numbering("1.1", ..ns) }
    else if ns.len() == 1 { [#numbering("壹", i).replace("贰", "貳").replace("叁", "參").replace("陆", "陸")、] }
    else if ns.len() == 2 { [#numbering("一", i)、] }
    else if ns.len() == 3 { [(#numbering("一", i))] }
    else if ns.len() == 4 { numbering("1.", i) }
    else { numbering("(1)", i) }
  }, supplement: tr([節], [Section]))
  show heading: set par(first-line-indent: 0pt)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 18pt)
  show heading.where(level: 1): set block(above: 2.7pt)
  show heading.where(level: 2): set text(size: 16pt)
  show heading.where(level: 2): set block(above: 4.7pt)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 3): set block(above: 6.7pt)
  let h0(t) = heading(level: 1, numbering: none, t)
  if named and has("acknowledgements") { h0(zh([誌謝])); s("acknowledgements"); next() }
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
    zh(zh-abs)
    let kw = (if g("keywords_zh") not in (none,""){g("keywords_zh")}else if en{""}else{meta.keywords})
    if kw != "" { parbreak(); zh([#strong([關鍵詞：]) #kw]) }
    next()
  }
  if en-abs not in (none, []) {
    h0(e([Abstract]))
    e(en-abs)
    let kw = g("keywords_en", default: if en { meta.keywords } else { "" })
    if kw != "" { parbreak(); e([#strong([Keywords:]) #kw]) }
    next()
  }
  let ch-num(n) = [#counter(heading).get().first().#n]
  let ap = state("pccu-law-appendix", "")
  let num(n) = {
    let a = ap.get()
    if a == "" { ch-num(n) } else { a + "." + str(n) }
  }
  show figure.where(kind: image): set figure(supplement: tr([圖], [Figure]), numbering: num)
  show figure.where(kind: table): set figure(supplement: tr([表], [Table]), numbering: num)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set block(width: 100%, sticky: true)
  context {
    if query(heading.where(outlined: true)).len() > 0 { h0(tr([目次], [Contents])); outline(title: none, depth: 3, indent: 18pt); next() }
    if query(figure.where(kind: table, outlined: true)).len() > 0 { h0(tr([表次], [List of Tables])); outline(title: none, target: figure.where(kind: table, outlined: true)); next() }
    if query(figure.where(kind: image, outlined: true)).len() > 0 { h0(tr([圖次], [List of Figures])); outline(title: none, target: figure.where(kind: image, outlined: true)); next() }
  }
  set page(numbering: "1", footer: context align(center, counter(page).display("1")))
  counter(page).update(1)
  counter(heading).update(0)
  show figure: set block(above: lead, below: lead)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  set math.equation(numbering: n => [(#num(n))], supplement: tr([式], [Equation]))
  set footnote(numbering: "1")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt)
  show heading.where(level: 1): hd => {
    if hd.numbering != none {
      next()
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    hd
  }
  s("body")
  let entries = slots.at("bib_entries", default: ())
  if entries.len() > 0 or has("bib_manual") {
    next()
    h0(tr([參考文獻], [References]))
    if has("bib_manual") { s("bib_manual") }
    let groups = (
      ("zh", tr([中文資料], [Chinese Sources])),
      ("ja", tr([日文資料], [Japanese Sources])),
      ("ko", tr([韓文資料], [Korean Sources])),
      ("western", tr([西文資料], [Western Sources])),
    )
    let types = (
      (("book",), tr([書籍], [Books])),
      (("chapter", "entry", "entry-encyclopedia", "entry-dictionary"), tr([專書論文], [Book Chapters])),
      (("article-journal", "article-magazine", "article-newspaper"), tr([期刊論文], [Articles])),
      (("thesis",), tr([學位論文], [Theses])),
    )
    let known = types.map(x => x.first()).flatten()
    for (lang, title) in groups {
      let refs = entries.filter(x => if lang == "western" { not ("zh", "ja", "ko").any(y => x.lang.starts-with(y)) } else { x.lang.starts-with(lang) })
      if refs.len() > 0 {
        block(width: 100%, sticky: true, above: lead, below: lead, strong(title))
        for (kinds, title) in types + (((), tr([其他資料], [Other Sources])),) {
          let subset = refs.filter(x => if kinds.len() == 0 { x.type not in known } else { x.type in kinds })
          if subset.len() > 0 {
            block(width: 100%, sticky: true, above: lead, below: lead, strong(title))
            oni-bib-default(mode: "hanging", entries: subset.map(x => x + (label: none)), leading: lead, entry-spacing: lead)
          }
        }
      }
    }
  }
  if has("appendix") {
    next()
    counter(heading).update(0)
    {
      set heading(numbering: (..n) => if n.pos().len() == 1 { tr([附錄 #numbering("A", n.pos().first())], [Appendix #numbering("A", n.pos().first())]) } else { numbering("A.1", ..n.pos()) })
      show heading.where(level: 1): hd => context {
        ap.update(numbering("A", counter(heading).get().first()))
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        hd
      }
      s("appendix")
    }
  }
}
