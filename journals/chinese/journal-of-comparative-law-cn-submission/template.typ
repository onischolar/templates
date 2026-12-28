#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%8C%E6%A0%87%E6%B3%A8%E9%A1%B5%E7%A0%81%EF%BC%89/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%8C%E6%A0%87%E6%B3%A8%E9%A1%B5%E7%A0%81%EF%BC%89.csl")
  let emit-auto = other-style and (slots.bib_entries.len() > 0 or slots.at("bib_manual", default: none) not in (none, [], [ ]))
  show: oni-academic-defaults
  let named = not meta.is_blind
  let aa = if named { meta.authors } else { () }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(c) = c not in (none, "", [], [ ])
  let short = if has(g("running_title")) { g("running_title") } else { meta.title }
  set document(title: meta.title, author: aa.map(a => a.name))
  set page(width: 595.3pt, height: 808pt, margin: (x: 70.9pt, top: 100pt, bottom: 82pt),
    header-ascent: 45%, footer-descent: 10%, header: context {
      let n = counter(page).get().first()
      if n > 1 {
        set text(font: zh-kai, size: 9pt)
        set par(first-line-indent: 0pt)
        let t = if short.clusters().len() > 34 { short.clusters().slice(0, 33).join() + "…" } else { short }
        align(center, if calc.even(n) { [#t#if named and aa.len()>0 { [　#aa.map(a=>a.name).join("　")] }] } else { [《比较法研究》] })
        line(length: 100%, stroke: .35pt)
      }
    }, footer: context {
      set text(font: zh-serif, size: 10pt)
      set par(first-line-indent: 0pt)
      align(if calc.odd(counter(page).get().first()) { right } else { left },
        [·#counter(page).display("1")·])
    })
  set text(font: zh-serif, size: 10.2pt, lang: "zh", top-edge: 10.2pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5pt, spacing: 5pt, justify: true)
  set heading(numbering: (..ns) => {
    let a = ns.pos()
    if a.len()==1 { numbering("一、", a.last()) }
    else if a.len()==2 { numbering("（一）", a.last()) }
    else if a.len()==3 { numbering("1.", a.last()) }
    else { numbering("（1）", a.last()) }
  })
  show heading: set par(first-line-indent: 0pt)
  show heading: set text(font: zh-strong, size: 10.2pt, weight: "regular")
  show heading: set block(sticky: true, above: 5pt, below: 5pt)
  show heading.where(level: 1): set text(font: zh-serif, size: 13.5pt, weight: "regular")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 16pt, below: 16pt)
  set footnote(numbering: n => [〔#n〕])
  set footnote.entry(separator: line(length: 100%, stroke: .45pt), gap: 2pt, clearance: 9pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: it => { show super: k => k.body; it }
  // Note-style citation destinations are represented by the actual footnotes rather than a separate bibliography.
  let targets = slots.bib_entries.filter(e => e.target != none).map(e => label(e.target))
  show link: it => if not other-style and it.dest in targets { it.body } else { it }
  show figure.where(kind: image): set figure(supplement: [图], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [表], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set table(align: left+top)
  show table: set text(size: 9pt)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set math.equation(numbering: "(1)", number-align: end)
  let centered(body, size, font: zh-serif, weight: "regular", above: 0pt, below: 0pt) = {
    block(width: 100%, sticky: true, above: above, below: below, {
      set par(first-line-indent: 0pt, leading: 5pt)
      align(center, text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt, body))
    })
  }
  if meta.at("output_part", default: "manuscript") == "reference-list" {
    set par(first-line-indent: 0pt)
    align(center, strong[参考文献核对稿])
    [本稿用于参考文献核对，不属于该刊脚注式投稿正文。自动引注仍按所选样式在正文中排印；如样式提供文末书目，此处一并列出。]
    parbreak()
    if slots.at("bibliography", default: none) not in (none, [], [ ]) { slots.at("bibliography", default: none) }
    else { [本稿未录入独立书目；请在正文查看自动引注。] }
    return
  }
  if has(g("column_name")) {
    block(width: 100%, below: 13pt, sticky: true, {
      set par(first-line-indent: 0pt)
      text(font: zh-strong, size: 12pt, [【#g("column_name")】])
    })
  }
  centered(meta.title, 20pt, above: 15pt, below: 20pt)
  if aa.len() > 0 { centered(aa.map(a => a.name).join("　"), 13.5pt, font: zh-kai, below: 24pt) }
  if has(s("abstract")) or meta.keywords_list.len() > 0 {
    block(width: 100%, above: 9pt, below: 20pt, {
      set text(font: zh-kai, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
      set par(first-line-indent: (amount: 2em, all: true), leading: 6.5pt, spacing: 6.5pt)
      if has(s("abstract")) { [#text(font: zh-strong)[摘　要：]#s("abstract")]; parbreak() }
      if meta.keywords_list.len()>0 { [#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")] }
    })
  }
  s("body")
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if emit-auto { parbreak(); slots.at("bibliography", default: none) }
  else if slots.at("bib_manual", default: none) not in (none, [], [ ]) {
    parbreak()
    if meta.at("output_part", default: "complete") == "complete" {
      [手录文献核对（不属于投稿正文；请选「投稿正文」导出正式稿）：]
      parbreak()
      slots.at("bib_manual", default: none)
    } else {
      [本刊采用脚注引文。手录文献未列入投稿正文，请选「完整核对稿」或「参考文献核对稿」查看全文。]
    }
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    block(width: 100%, above: 14pt, {
      set text(font: latin-serif, lang: "en", size: 11pt, top-edge: 11pt, bottom-edge: 0pt)
      set par(first-line-indent: (amount: 2em, all: true), leading: 5.5pt, spacing: 5.5pt)
      if has(g("title_en")) { centered(g("title_en"), 12pt, font: latin-serif, weight: "bold", below: 4pt) }
      let en = aa.map(a => a.at("name_en", default: "")).filter(has)
      if en.len()>0 { centered(en.join(", "), 11pt, font: latin-serif, below: 5pt) }
      if has(s("abstract-en")) { [#strong[Abstract:] #s("abstract-en")]; parbreak() }
      if meta.keywords_en_list.len()>0 { [#strong[Keywords:] #meta.keywords_en_list.join("; ")] }
    })
  }
  if named and has(g("author_notes")) {
    block(width:100%, above:12pt, {
      set text(size: 9pt)
      [作者信息：#g("author_notes")]
    })
  }
}
