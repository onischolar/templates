#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, fallback: "") = meta.at(k, default: fallback)
  let blind = meta.is_blind
  let name = if blind { () } else { meta.authors.map(x => x.name) }
  let private(k) = if blind { "" } else { g(k) }
  let kind = g("degree", fallback: "academic-master")
  let doctor = kind == "doctor"
  let spec = kind == "professional-master"
  let title = if doctor { "博士学位论文" } else if spec { "专业学位硕士学位论文" } else { "硕士学位论文" }
  let major-label = if spec and g("engineering", fallback: false) { [工 程 领 域] } else { [学 科 专 业] }
  let print = g("print_twoside", fallback: false)
  let cn = zh-serif + latin-serif
  let hei = zh-sans + latin-serif
  let bd = 12pt
  let gap = 7.5pt
  let lab = <dlmu-section>
  let fmt(l) = {
    let n = counter(page).at(l).first()
    if query(<dlmu-main>).any(m => m.location().page() <= l.page()) { str(n) } else { numbering("I", n) }
  }
  let phase(x) = [#metadata(x)#lab]
  let next(right: false) = if right and print { [#metadata(none)<dlmu-tail>#pagebreak(to: "odd", weak: true)] } else { pagebreak(weak: true) }
  let blank(n) = (
    print and query(<dlmu-tail>).any(x => x.location().page() == n - 1) and
    (query(lab).any(x => x.location().page() == n + 1) or query(<dlmu-main>).any(x => x.location().page() == n + 1)) and
    not query(lab).any(x => x.location().page() == n)
  )
  let centered(c, s: 15pt, font: hei, weight: "bold", lead: 6pt) = align(center, block(width: 100%, {
    set text(font: font, size: s, weight: weight, top-edge: s, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, justify: false, leading: lead, spacing: lead)
    c
  }))
  set document(title: meta.title, author: name)
  set text(font: cn, lang: "zh", size: bd, top-edge: bd, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: gap, spacing: gap, justify: true)
  page(paper: "a4", margin: (x: 30mm, top: 23mm, bottom: 24mm), header: none, footer: none, {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt, spacing: 6pt)
    if private("security") != "" { align(right, [密级：#private("security")]) }
    v(22mm)
    centered(title, s: 26pt, font: cn)
    v(16mm)
    centered(meta.title, s: 22pt, lead: 7pt)
    if g("title_en") != "" { v(3mm); centered(g("title_en"), s: 16pt, font: latin-serif) }
    v(17mm)
    let info = (
      ([作 者 姓 名：], name.join("、")),
      ([学　　　号：], private("student_id")),
      ([指 导 教 师：], private("supervisor")),
      ([#major-label：], g("field_name")),
      ([学 位 类 别：], g("degree_name")),
      ([培 养 单 位：], private("school")),
      ([答 辩 时 间：], private("date")),
    )
    let order = if doctor { (0,1,2,3,4,5,6) } else { (0,3,1,2,4,5,6) }
    align(center, grid(columns: (36mm, 79mm), row-gutter: 10pt, align: left + horizon,
      ..order.map(i => {
        let (label, value) = info.at(i)
        (text(label,size:15pt), block(width: 100%, inset: (bottom: 2pt), stroke: (bottom: .4pt), text(value,size: 15pt)))
      }).flatten()))
    v(16mm)
    centered([大连海事大学], s: 18pt, font: cn)
    centered([Dalian Maritime University], s: 13pt, font: latin-serif, weight: "regular")
  })
  if not blind and g("declaration_pdf") != "" {
    oni-embed-pdf-pages(g("declaration_pdf"), pages: range(1, int(g("declaration_pdf_pages", fallback: 1)) + 1))
  }
  if doctor and g("innovation") != "" {
    page(paper: "a4", margin: (x: 32mm, top: 34mm, bottom: 29mm), header: none, footer: none, {
      centered([创新点摘要])
      v(8pt)
      let items = g("innovation").split("\n").filter(x => x != "")
      enum(..items)
    })
  }
  if print and ("abstract" in slots or "abstract-en" in slots) { pagebreak(to: "odd", weak: true) }
  let header = context {
    let l = here()
    let h = query(lab).filter(x => x.location().page() <= l.page()).last(default: none)
    if h != none and not blank(l.page()) {
      let start = query(<dlmu-main>).find(m => m.location().page() <= l.page())
      let start-page = if start == none { query(lab).first().location().page() } else { start.location().page() }
      let parity-page = if print { l.page() } else { l.page() - start-page + 1 }
      let t = if calc.even(parity-page) { meta.title } else if doctor { h.value } else { "大连海事大学" + title }
      centered(t, s: 10.5pt, font: cn, weight: "regular", lead: 3pt)
      line(length: 100%, stroke: .45pt)
    }
  }
  let footer = context if not blank(here().page()) { centered([–#fmt(here())–], s: 10.5pt, font: latin-serif, weight: "regular") }
  set page(paper: "a4", margin: (x: 32mm, top: 34mm, bottom: 29mm), header: header, header-ascent: 4mm, footer: footer, footer-descent: 8mm)
  counter(page).update(1)
  let abstract(k, label, kw, sep, key-label, en: false) = {
    phase(label)
    if en and not doctor and g("title_en") != "" { centered(g("title_en"), font: latin-serif); v(5pt) }
    heading(label, numbering: none)
    {
      if en { set text(font: latin-serif, lang: "en"); slots.at(k) } else { slots.at(k) }
      if kw.len() > 0 { block(above: gap, [#strong(key-label)#kw.join(sep)]) }
    }
    next(right: true)
  }
  let prefix(hd) = if hd.numbering != none {
    [#numbering(hd.numbering, ..counter(heading).at(hd.location()))#h(1em)]
  }
  set heading(numbering: "1.1")
  show heading: hd => context {
    let n = hd.level
    let s = (15pt, 14pt, 12pt, 12pt).at(n - 1, default: 12pt)
    let payload = [#prefix(hd)#hd.body]
    if n == 1 {
      if hd.numbering != none { phase(hd.body) }
      block(sticky: true, above: 5pt, below: 9pt, if hd.numbering == none { centered(payload, s: s) } else { text(font: hei, size: s, payload) })
    } else {
      block(sticky: true, above: 5pt, below: 5pt, {
        set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
        text(font: hei, size: s, payload)
      })
    }
  }
  if "abstract" in slots { abstract("abstract", [摘　要], meta.keywords_list, "；", [关键词：]) }
  if "abstract-en" in slots { abstract("abstract-en", if doctor {[ABSTRACT]}else{[Abstract]}, meta.keywords_en_list, "; ", [Key Words: ], en: true) }
  if "abstract" in slots or "abstract-en" in slots {
    phase([目录]); heading([目　录], numbering: none, outlined: false)
    context for hd in query(heading).filter(x => x.outlined and x.level <= 3) {
      block(link(hd.location(), pad(left: (hd.level - 1) * 1.4em, {
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
        [#prefix(hd)#hd.body#box(width: 1fr, repeat[.])#h(.6em)#fmt(hd.location())]
      })))
    }
    next(right: true)
    context if query(figure.where(kind: image)).len() > 0 or query(figure.where(kind: table)).len() > 0 {
      phase([图表目录]); heading([图表目录], numbering: none, outlined: false)
      for (k,t) in ((image,[图目录]), (table,[表目录])) {
        context if query(figure.where(kind:k)).len() > 0 {
          centered(t, s: 12pt, font: cn)
          for f in query(figure.where(kind: k)).filter(f => f.caption != none) {
            block(link(f.location(), {
              set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
              [#f.supplement #numbering(f.numbering, ..f.caption.counter.at(f.location())) #f.caption.body#box(width: 1fr,repeat[.])#fmt(f.location())]
            }))
          }
        }
      }
      next(right: true)
    }
  }
  if "notation" in slots {
    phase([符号说明]); heading([符号说明], numbering: none)
    slots.notation; next(right: true)
  }
  counter(page).update(1)
  [#metadata(none)<dlmu-main>]
  counter(heading).update(0)
  show figure.where(kind: image): set figure(supplement: [图], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [表], numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set align(center)
  show figure.caption: set text(font: cn, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set table(stroke: (x: none, y: .45pt), inset: (x: 3pt, y: 2pt))
  show table: set text(size: 10.5pt)
  show table: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt)
  set math.equation(numbering: "（1）", number-align: end)
  let part(label, c) = {
    next(right: true); phase(label); heading(label, numbering: none); c
  }
  if "introduction" in slots { phase([引言]); let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled {
      for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }
    }else{heading([引言], numbering: none); intro-content} }
  {
    show heading.where(level: 1): hd => { if hd.numbering != none { next(right: true) }; hd }
    slots.body
  }
  if "conclusion" in slots { let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      next(right:true);phase([结论与展望]);
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    } else { part([结论与展望], slots.conclusion) } }
  if slots.bibliography not in (none,[],[ ]) { part([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 2em)) }
  if "appendix" in slots {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind: image): set figure(numbering: n => "A-" + str(n))
    show figure.where(kind: table): set figure(numbering: n => "A-" + str(n))
    set math.equation(numbering: n => "（A-" + str(n) + "）")
    counter(heading).update(0)
    set heading(numbering: (..n) => "A-" + numbering("1.1", ..n.pos()))
    part([附录 A], slots.appendix)
  }
  if not blind {
    if "acknowledgements" in slots { part([致谢], slots.acknowledgements) }
    if "resume" in slots or "publications" in slots {
      part(if doctor { [作者简历及攻读博士学位期间的科研成果] } else { [作者简历及攻读硕士学位期间的科研成果] },
        [#slots.at("resume",default:[])#parbreak()#slots.at("publications",default:[])])
    }
  }
}
