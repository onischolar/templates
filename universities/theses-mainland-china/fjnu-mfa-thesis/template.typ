#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let blind = meta.is_blind
  let private(k) = if blind { "" } else { g(k) }
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let cover-title = "艺术硕士专业学位硕士学位论文"
  let img-width = (left: 29mm, right: 28mm, top: 30mm, bottom: 30mm)
  let layout = (paper: "a4", margin: img-width, numbering: none)
  let main(l) = query(<fjnu-mfa-main>).any(x => x.location().page() <= l.page())
  let folio(l) = {
    let n = counter(page).at(l).first()
    if main(l) { str(n) } else { numbering("I", n) }
  }
  let centred(x, size: 18pt, family: zh-serif, weight: "bold") = align(center, block(width: 100%, {
    set text(font: family, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    x
  }))
  let nums(..args) = {
    let d = args.pos()
    let i = d.last()
    if d.len() == 1 { numbering("一、", i) }
    else if d.len() == 2 { numbering("（一）", i) }
    else if d.len() == 3 { numbering("1.", i) }
    else { numbering("（1）", i) }
  }
  let hprefix(hd) = if hd.numbering == none { [] } else {
    [#numbering(hd.numbering, ..counter(heading).at(hd.location()))#h(1em)]
  }
  let band() = context {
    if main(here()) {
      centred([福建师范大学#if names.len() > 0 { [ #names.first() ] }硕士学位论文],
        size: 10.5pt, weight: "regular")
    }
  }
  set document(title: meta.title, author: names)
  set text(font: zh-serif, lang: "zh", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 10pt, spacing: 10pt, justify: true)
  page(..layout, header: none, footer: none, {
    set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 5pt)
    grid(columns: (1fr, 1fr), row-gutter: 9pt, [学校代码：10394], [图书分类号：#g("classification")],
      [学　　号：#private("student_id")], [密　　级：#private("security")])
    v(31mm); centred(cover-title, size: 26pt, family: zh-sans)
    v(13mm); centred(meta.title, size: 22pt, family: zh-sans)
    if g("title_en") != "" { v(5pt); centred(g("title_en"), size: 22pt, family: latin-serif) }
    v(20mm)
    let fields = (
      ([论 文 作 者：], names.join("、")), ([指 导 教 师：], private("supervisor")),
      ([学 科 专 业：], g("major")), ([研 究 方 向：], g("research")),
      ([学 习 形 式：], g("study_mode")), ([培 养 单 位：], private("school")),
      ([提 交 时 间：], private("date")),
    )
    align(center, grid(columns: (30mm, 78mm), row-gutter: 9pt, align: left + horizon,
      ..fields.map(((k, value)) => (k, block(width: 100%, inset: (bottom: 3pt), stroke: (bottom: .45pt), value))).flatten()))
  })
  let artifact = if blind { slots.at("artwork-blind", default: []) } else { slots.at("artwork", default: []) }
  if artifact != [] or private("artwork_title") != "" or private("artwork_link") != "" {
    page(..layout, header: none, footer: none, {
      centred([福建师范大学艺术硕士])
      v(6pt)
      centred([艺术创作作品简介])
      v(11pt)
      let rows = (([作品名称：], private("artwork_title")), ([专业领域：], g("artwork_field")),
        ([作品链接：], private("artwork_link")), ([提取码：], private("artwork_key")))
      for (tag, value) in rows {
        if value != "" {
          block(above: 6pt, { set par(first-line-indent: 0pt); [#tag#value] })
        }
      }
      if artifact != [] {
        block(above: 8pt, { set par(first-line-indent: 0pt); [作品简介：]; artifact })
      }
    })
  }
  if not blind {
    for key in ("declaration_pdf", "defense_pdf") {
      if g(key) != "" { oni-embed-pdf-pages(g(key), pages: range(1, int(g(key + "_pages", d: 1)) + 1)) }
    }
  }
  let footer() = context centred(folio(here()), size: 12pt, family: latin-serif, weight: "regular")
  set page(..layout, header: band(), header-ascent: 15mm, footer: footer(), footer-descent: 2mm)
  counter(page).update(1)
  set heading(numbering: nums)
  show heading: hd => context {
    let lv = hd.level
    let sz = (18pt, 15pt, 14pt, 12pt).at(lv - 1, default: 12pt)
    block(width: 100%, above: 12pt, below: 8pt, sticky: true,
      if hd.numbering == none { centred(hd.body, size: sz) } else {
        set par(first-line-indent: 0pt, justify: false)
        text(size: sz, weight: "bold")[#hprefix(hd)#hd.body]
      })
  }
  let title(x, entry: true) = heading(x, numbering: none, outlined: entry)
  if "abstract" in slots {
    title([中文摘要]); slots.abstract
    if meta.keywords_list.len() > 0 { block({ set par(first-line-indent: 0pt); [关键词：#meta.keywords_list.join("；")] }) }
    pagebreak(weak: true)
  }
  if "abstract-en" in slots {
    set text(font: latin-serif, lang: "en")
    show heading: hd => centred(hd.body, family: latin-serif)
    title([Abstract])
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { block({ set par(first-line-indent: 0pt); [Keywords: #meta.keywords_en_list.join("; ")] }) }
    pagebreak(weak: true)
  }
  if "abstract" in slots or "abstract-en" in slots {
    title([目录], entry: false)
    context for hd in query(heading).filter(x => x.outlined and x.level <= 3) {
      block(link(hd.location(), pad(left: (hd.level - 1) * 2em, {
        set par(first-line-indent: 0pt, leading: 10pt, spacing: 10pt)
        text(weight: "bold")[#hprefix(hd)#hd.body#box(width: 1fr, repeat[.])#text(font: latin-serif, folio(hd.location()))]
      })))
    }
    pagebreak(weak: true)
  }
  counter(page).update(1)
  [#metadata(none)<fjnu-mfa-main>]
  counter(heading).update(0)
  show figure.where(kind: image): set figure(supplement: [图], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [表], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set figure.caption(separator: [　])
  set math.equation(numbering: "(1)", number-align: end)
  if "introduction" in slots { let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled {
      for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }
    }else{title([引言]); intro-content} }
  slots.body
  if "conclusion" in slots { let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      pagebreak(weak:true);
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}
      }
    } else { pagebreak(weak: true); title([结论]); slots.conclusion } }
  if "appendix" in slots { pagebreak(weak: true); title([附录 1]); { set heading(numbering: none); slots.appendix } }
  if slots.bib_entries.len() > 0 {
    pagebreak(weak: true); title([参考文献])
    let ordered = slots.bib_entries.sorted(key: e => e.at("order", default: e.index))
    block({
      set text(size: 12pt)
      set par(first-line-indent: 0pt, leading: 10pt, spacing: 10pt)
      slots.at("bib_manual", default: none)
      oni-bib-default(mode: "grid", entries: if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{ordered.map(e => e + (label: [],))}, leading: 10pt, entry-spacing: 10pt)
    })
  } else if slots.bibliography not in (none, []) {
    pagebreak(weak: true); title([参考文献])
    render-bib(slots.bibliography, size: 12pt, leading: 10pt, entry-spacing: 10pt, hanging-indent: 2em)
  }
  if not blind {
    for (key, head) in (("acknowledgements", [致谢]), ("resume", [个人简历])) {
      if key in slots { pagebreak(weak: true); title(head); slots.at(key) }
    }
  }
}
