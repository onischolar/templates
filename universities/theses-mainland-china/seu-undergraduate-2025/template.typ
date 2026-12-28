#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  set footnote(numbering: page-footnotes("①"))
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  let get(k, default: "") = meta.at(k, default: default)
  let protected(k) = if meta.is_blind { "" } else { get(k) }
  let author = if meta.is_blind { "" } else { meta.authors.map(a => a.name).join("、") }
  let margins = if get("duplex_edition") == true { (inside: 25mm, outside: 20mm, y: 20mm) } else { (left: 25mm, right: 20mm, y: 20mm) }
  let hei = latin-serif.slice(0, 5) + zh-sans.slice(3)
  let mark(title) = place(top + left, { show heading: hide; heading(numbering: none, outlined: false, bookmarked: true, title) })
  let centered(s, size, font: hei, weight: "bold") = align(center, text(font: font, weight: weight, size: size, s))
  let folio(n) = context align(center, text(font: zh-serif, size: 9pt, counter(page).display(n)))
  set document(title: meta.title, author: if meta.is_blind { () } else { meta.authors.map(a => a.name) })
  set text(font: zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 0.8em, bottom-edge: 0pt)
  set par(leading: 8.4pt, spacing: 8.4pt, justify: true, first-line-indent: (amount: 2em, all: true))
  page(paper: "a4", margin: (x: 0pt, y: 20mm), header: none, footer: none,
    background: if get("paper_cover") != true { image("assets/campus.jpg", width: 100%, height: 100%) },
    {
      mark([封面])
      set block(spacing: 0pt); set par(first-line-indent: 0pt, justify: false, leading: 0.3em)
      v(19mm)
      if get("paper_cover") != true {
        align(center, image("assets/emblem.png", width: 85.66mm, height: 24.42mm))
        v(3.32mm); pad(left: 15.2pt, align(center, image("assets/heading.png", width: 164.79mm, height: 27.54mm)))
      } else { v(55.28mm) }
      v(14.17mm)
      align(center, block(width: 152mm, {
        centered(meta.title, 22pt)
        if get("subtitle") != "" { v(8pt); centered([——#get("subtitle")], 22pt) }
      }))
      v(if get("subtitle") == "" { 105pt } else { 71pt })
      pad(left: 52mm, right: 32mm, grid(columns: (41mm, 1fr), row-gutter: 19.6pt, align: horizon,
        ..(("学　　号", protected("student_id")), ("姓　　名", author), ("学　　院", protected("school")),
          ("专　　业", get("discipline")), ("指导教师", protected("supervisor")), ("起止日期", protected("study_period")))
          .map(((k,v)) => (text(font: hei, size: 14pt, weight: "medium")[#k：], block(below: 2pt, width: 100%, stroke: (bottom: 0.45pt), align(center, text(font: zh-serif, size: 18pt, v))))).flatten()
      ))
      v(43pt); if protected("submission_date") != "" { centered(protected("submission_date"), 14pt, font: zh-serif, weight: "regular") }
      v(8mm)
    })
  // Keep all three unsigned structures in blind mode. Signed pages always come from the author.
  let forms = protected("signed_forms_pdf")
  let form-count = calc.max(1, calc.floor(get("signed_forms_pages", default: 2)))
  if forms != "" { oni-embed-pdf-pages(forms, pages: range(1, form-count + 1)) }
  else {
    let declaration(title, slot, left, right, top: 20mm) = page(paper: "a4", margin: (left: 25mm, right: 20mm, bottom: 20mm, top: top), header: none, footer: none, {
      v(25pt); centered(title, 18pt)
      v(42pt); set par(leading: 29.4pt, spacing: 29.4pt)
      slot
      v(if top == 47mm { 33pt } else { 34pt }); pad(left: if top == 47mm { 48pt } else { 24pt }, grid(columns: (1fr, 1fr), left, right))
    })
    declaration([东南大学毕业（设计）论文独创性声明], "本人声明所呈交的毕业（设计）论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得东南大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。", [论文作者签名：], [日期：　　　年　　月　　日], top: 47mm)
    declaration([东南大学毕业（设计）论文使用授权声明], "东南大学有权保留本人所送交毕业（设计）论文的复印件和电子文档，可以采用影印、缩印或其他复制手段保存论文。本人电子文档的内容和纸质论文的内容相一致。除在保密期内的保密论文外，允许论文被查阅和借阅，可以公布（包括刊登）论文的全部或部分内容。论文的公布（包括刊登）授权东南大学教务处办理。", [论文作者签名：\ 日期：　　年　　月　　日], [导师签名：\ 日期：　　年　　月　　日])
  }
  set page(paper: "a4", margin: margins, header: none, footer: folio("I"), numbering: "I", footer-descent: 12pt)
  counter(page).update(1)
  let signed-ai = protected("signed_ai_pdf")
  let ai-count = calc.max(1, calc.floor(get("signed_ai_pages", default: 1)))
  if signed-ai != "" { oni-embed-pdf-pages(signed-ai, pages: range(1, ai-count + 1)) }
  else if forms != "" and get("forms_has_ai", default: false) {
    oni-embed-pdf-pages(forms, pages: range(form-count + 1, form-count + ai-count + 1))
  } else {
    centered([东南大学本科毕业论文（设计）AI 工具使用情况说明表], 16pt); v(13pt)
    set text(size: 12pt); set par(first-line-indent: 0pt, justify: false, leading: 8.4pt)
    let c(s, span: 1) = table.cell(text(font: hei, weight: "bold", s), colspan: span)
    let status = get("ai_status")
    let mark(selected)=box(rect(width:9pt,height:9pt,stroke:.6pt,inset:0pt,align(center+horizon,if selected{text(font:latin-serif,size:8pt,fill:black,"✓")}else{[]})))
    let tool-name(value)={
      show regex("\\S{12,}"): token=>context if measure(token).width>80pt{token.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)}else{token}
      value
    }
    table(columns: (0.9fr, 1.05fr, 1.25fr, 1.1fr), inset: 6pt, stroke: 0.6pt,
      c([课题名称]), table.cell(meta.title, colspan: 3),
      c([学　　号]), protected("student_id"), c([姓　　名]), author,
      c([是否使用生成式人工智能]), table.cell([#mark(status=="used")是　　#mark(status=="not-used")否], colspan: 3),
      c([工具、版本号]), c([使用范围]), c([使用过程]), c([章节（页码）]),
      ..get("ai_rows").split("\n").map(x=>x.split("|")).map(x=>(tool-name(x.at(0,default:"")),x.at(1,default:""),x.at(2,default:""),if x.len()>3{x.slice(3).join("|")}else{""})).flatten(),
      table.cell(colspan: 4, [选择否：#slots.at("ai-no-use", default: [])]),
      c([学生诚信申明]), table.cell(colspan: 3, [本人郑重声明，上述关于生成式人工智能使用情况的陈述真实无误，已对使用此类技术的所有细节进行了全面且诚实的报告。本人深知学术诚信的重要性，如有任何隐瞒或虚假之处，愿承担学术不端行为带来的相关惩处。\ 学生签名：\ 　　　　年　　月　　日]),
      c([指导教师意见]), table.cell(colspan: 3, [意见：#if not meta.is_blind { slots.at("ai-adviser", default: []) }\ 指导教师签名：\ 　　　　年　　月　　日]))
  }
  let section(title, body, listed: true) = {
    pagebreak(weak: true); heading(numbering: none, outlined: listed, title); body
  }
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(font: hei, weight: "bold", size: 16pt)
  show heading.where(level: 2): set text(font: hei, size: 14pt)
  show heading.where(level: 3): set text(font: zh-serif, size: 12pt, weight: "bold")
  let keyword(s, keys, sep) = if keys.len() > 0 { v(12pt); block({ set par(first-line-indent: 0pt); [#s#keys.join(sep)] }) }
  if "abstract" in slots { section([摘　　要], { slots.abstract; keyword([关键词：], meta.keywords_list, "，") }) }
  if "abstract-en" in slots {
    set text(font: latin-serif, lang: "en"); show heading: set text(font: latin-serif)
    section([ABSTRACT], { slots.at("abstract-en"); keyword([KEY WORDS: ], meta.keywords_en_list.map(w => upper(w.first()) + w.slice(1)), ", ") })
  }
  show outline.entry: set par(first-line-indent: 0pt)
  section([目　　录], outline(title: none, depth: 3, indent: n => 2em * (n - 1)))
  pagebreak(weak: true)
  let running = align(center, {
    text(font: zh-serif, size: 9pt)[东南大学本科毕业设计（论文）]
    v(3.5pt); line(length: 100%, stroke: 0.75pt)
  })
  set page(header: running, header-ascent: 0pt, footer: folio("1"), numbering: "1")
  counter(page).update(1); counter(heading).update(0)
  show raw: set text(font: mono-stack)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 0.25em)
  set figure.caption(separator: h(0.5em))
  show table: set text(size: 10.5pt)
  set table(stroke: none, align: center + horizon, inset: 4pt)
  show figure.where(kind: table): t => {
    show table: tbl => {
      let header = tbl.children.first()
      if tbl.children.any(x => x.func() == table.hline) { tbl }
      else if header.func() == table.header and t.numbering != none {
        let cont = context if here().page() > t.location().page() {
          let n = counter(figure.where(kind: table)).at(t.location()).first()
          {align(right, [续表 #numbering(t.numbering, n)]);v(5pt)}
        }
        table(columns: tbl.columns, align: tbl.align, table.header(
          table.cell(colspan: tbl.columns.len(), inset: 0pt, cont), table.hline(stroke: 1pt), ..header.children, table.hline(stroke: 0.6pt)
        ), ..tbl.children.slice(1), table.hline(stroke: 1pt))
      } else { table(columns: tbl.columns, align: tbl.align, table.hline(stroke: 1pt), ..tbl.children, table.hline(stroke: 1pt)) }
    }; t
  }
  let display(doc, app: false) = {
    let serial = get("continuous_numbering") == true
    let roots(x) = x.func() == heading and x.at("depth", default: 1) == 1 and x.at("outlined", default: true)
    let nodes = if doc.func() == [].func() { doc.children } else { (doc,) }
    let reset() = {
      counter(figure.where(kind: image)).update(0); counter(figure.where(kind: table)).update(0); counter(math.equation).update(0)
    }
    let piece(items, i) = {
      let f(n) = if serial { str(n) } else { numbering(if app { "A-1" } else { "1-1" }, i, n) }
      let t(n) = if serial { str(n) } else { numbering(if app { "A.1" } else { "1.1" }, i, n) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: f)
      show figure.where(kind: table): set figure(supplement: [表], numbering: t)
      set math.equation(numbering: n => [(#t(n))], supplement: [式])
      set heading(numbering: (..a) => numbering(if app { "A.1" } else { "1.1" }, i, ..a.pos().slice(1)))
      items.join()
    }
    let idx = 0; let part = ()
    if app and not nodes.any(roots) { heading(numbering: none, [附录 A]); idx = 1; if not serial { reset() } }
    for n in nodes {
      if roots(n) {
        let prefix = if app and idx == 0 { part } else { () }
        if not app or idx > 0 { piece(part, calc.max(1, idx)) }
        part = (); idx += 1
        pagebreak(weak: true); v(21pt)
        if prefix.len() > 0 and repr(prefix.last().func()) == "context" { prefix.pop() }
        if not serial { reset() }
        labelled-heading(n,heading(numbering: none, if app { [附录 #numbering("A", idx) #n.body] } else { [第#numbering("一", idx)章 #n.body] }))
        counter(heading).update((idx,0))
        part = prefix
      } else { part.push(n) }
    }
    piece(part, calc.max(1, idx))
  }
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, justify: true)
  display(slots.body)
  if slots.bibliography != none and slots.bibliography != [] { section([参考文献], render-bib(slots.bibliography, size: 10.5pt)) }
  if "appendix" in slots { pagebreak(weak: true); counter(heading).update(0); display(slots.appendix, app: true) }
  if "publications" in slots and not meta.is_blind { section([学术成果], slots.publications) }
  if "acknowledgements" in slots and not meta.is_blind { section([致　　谢], slots.acknowledgements) }
}
