#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let names = meta.authors.map(a => a.name)
  let real(k) = if meta.is_blind { "" } else { get(k) }
  let name = if meta.is_blind { "" } else { names.join("、") }
  let degree = if get("degree_level") == "" { "硕士" } else { get("degree_level") }
  let thesis = [中山大学#degree#[]学位论文]
  let margins = (top: 28mm, bottom: 27mm, inside: 32mm, outside: 28mm)
  let sheet(body) = page(paper: "a4", margin: margins, header: none, footer: none, body)
  let title(body, size: 18pt, font: zh-sans) = align(center, text(font: font, weight: "bold", size: size, body))
  let ruled(k, v) = if v != "" { (k, v) } else { () }
  let records(committee: false) = {
    set par(first-line-indent: 0pt, justify: false, leading: 6pt)
    align(center, block(width: 82%, grid(columns: (auto, 1fr), column-gutter: 8pt, row-gutter: 14pt,
      ..ruled([专业名称：], get("discipline")), ..ruled([申请人姓名：], name), ..ruled([导师姓名：], real("supervisor")),
      ..(if committee { ruled([答辩委员会组成：], real("committee")) } else { () }))))
  }
  let heading-number(..n) = {
    let a = n.pos()
    if a.len() == 1 { if get("heading_style") == "chinese" { [第#numbering("一", a.first())章] } else { [第 #a.first() 章] } }
    else if get("heading_style") == "chinese" and a.len() == 2 { [第#numbering("一", a.last())节] }
    else if get("heading_style") == "chinese" and a.len() == 3 { numbering("一、", a.last()) }
    else { numbering("1.1", ..a) }
  }
  set document(title: meta.title, author: names)
  set text(font: zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 0.8em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 8.4pt, spacing: 8.4pt)
  if real("cover_pdf") != "" { oni-embed-pdf-pages(real("cover_pdf")) }
  else {
    sheet({
      v(0.8fr); title(thesis, size: 24pt)
      v(0.9fr); title(meta.title, size: 22pt)
      if get("subtitle") != "" { v(12pt); title(get("subtitle"), size: 16pt) }
      v(1.1fr); records(); v(0.6fr)
      if get("deposit_date") != "" { align(center, get("deposit_date")); v(14pt) }
    })
  }
  if real("title_pdf") != "" { oni-embed-pdf-pages(real("title_pdf")) }
  else {
    sheet({
      v(0.7fr); title(thesis, size: 18pt)
      v(34pt); title(meta.title, size: 22pt)
      if get("subtitle") != "" { v(10pt); title(get("subtitle"), size: 16pt) }
      if get("title_en") != "" {
        v(20pt); title([#get("title_en")#if get("subtitle_en") != "" { [: #get("subtitle_en")] }], font: latin-serif)
      }
      v(1fr); records(committee: true); v(0.5fr)
    })
  }
  if real("statement_pdf") != "" { oni-embed-pdf-pages(real("statement_pdf"), pages: range(1,calc.max(1,calc.floor(meta.at("statement_pages", default: 1)))+1)) }
  else {
    sheet({
      v(16pt); title([论文原创性声明]); v(16pt)
      if not meta.is_blind and "declaration" in slots { slots.declaration }
      else [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本论文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(18pt); [学位论文作者签名：#h(3em)　日期：　年　月　日]
      v(34pt); title([学位论文使用授权声明]); v(16pt)
      [本人完全了解中山大学有关保留、使用学位论文的规定，即：学校有权保留学位论文并向国家主管部门或其指定机构送交论文的电子版和纸质版；有权将学位论文用于非赢利目的的少量复制并允许论文进入学校图书馆、院系资料室被查阅；有权将学位论文的内容编入有关数据库进行检索；可以采用复印、缩印或其他方法保存学位论文；可以为建立了馆际合作关系的兄弟高校用户提供文献传递服务和交换服务。]
      parbreak(); [保密论文保密期满后，适用本声明。]
      v(18pt); [学位论文作者签名：#h(4em)导师签名：]
      parbreak(); [日期：　年　月　日#h(4em)日期：　年　月　日]
    })
  }
  show heading: set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(font: zh-sans, size: 18pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 18pt, below: 36pt, sticky: true)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 2): set block(inset: (left: 24pt), above: 18pt, below: 18pt, sticky: true)
  show heading.where(level: 3): set block(inset: (left: 24pt), above: 18pt, below: 18pt, sticky: true)
  show figure.where(kind: table): set figure.caption(position: top)

  show figure.caption: set align(center)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set par(justify: false, first-line-indent: 0pt, leading: 7.35pt)
  set figure.caption(separator: h(0.5em))

  let folio(n) = context align(center, text(size: 10.5pt, counter(page).display(n)))
  let section(label, body, list: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: list, label)
    body
  }
  let keyword(label, keys, sep) = if keys.len() > 0 {
    block({ set par(first-line-indent: 0pt); [#label#keys.join(sep)] })
  }
  set page(paper: "a4", margin: margins, footer: folio("I"))
  counter(page).update(1)
  if "abstract" in slots { section([摘　要], { slots.abstract; keyword([关键词：], meta.keywords_list, "，") }, list: false) }
  if "abstract-en" in slots {
    section([ABSTRACT], {
      set text(font: latin-serif)
      slots.at("abstract-en")
      keyword([KeyWords：], meta.keywords_en_list, "、")
    }, list: false)
  }
  {
    show outline.entry: it => link(it.element.location(), it.indented(it.prefix(), [#it.body()#h(0.4em)#box(width: 1fr, repeat[·])#h(0.4em)（#it.page()）]))
    show outline.entry: set par(first-line-indent: 0pt)
    section([目　录], outline(title: none, depth: 2, indent: 2em), list: false)
  }
  pagebreak(weak: true)
  set page(footer: folio("1"))
  counter(page).update(1)
  counter(heading).update(0)
  if "preface" in slots { section([前言], slots.preface) }
  if "literature-review" in slots { section([文献综述], slots.at("literature-review")) }
  let pieces(body) = if body.func() == [].func() { body.children } else { (body,) }
  let reset() = { counter(figure.where(kind: image)).update(0); counter(figure.where(kind: table)).update(0); counter(math.equation).update(0) }
  let ref-chapters = meta.at("reference_chapters", default: (:))
  let chapter-refs(n) = slots.bib_entries.filter(e => ref-chapters.at(e.key, default: 0) == n)
  let numbered(body, chapter) = {
    let num(n) = numbering("1-1", calc.max(chapter, 1), n)
    show figure.where(kind: image): set figure(supplement: [图], numbering: num)
    show figure.where(kind: table): set figure(supplement: [表], numbering: num)
    set math.equation(numbering: n => [（#num(n)）], supplement: [式])
    body
    if chapter > 0 and ref-chapters.len() > 0 and chapter-refs(chapter).len() > 0 {
      heading(level: 2, numbering: none, outlined: false)[本章参考文献]
      oni-bib-default(mode: "grid", entries: chapter-refs(chapter))
    }
  }
  {
    set heading(numbering: heading-number)
    let chapter = 0; let run = ()
    for entry in pieces(slots.body) {
      if entry.func() == heading and entry.depth == 1 {
        numbered(run.join(), chapter); run = (); chapter += 1; reset()
        pagebreak(weak: true); entry
      } else { run.push(entry) }
    }
    numbered(run.join(), chapter)
  }
  if "conclusion" in slots { section([结语], slots.conclusion) }
  if ref-chapters.len() > 0 {
    let rest = slots.bib_entries.filter(e => {
      let n = ref-chapters.at(e.key, default: 0)
      n <= 0 or n > pieces(slots.body).filter(x => x.func() == heading and x.depth == 1).len()
    })
    let manual=slots.at("bib_manual", default: none)
    if rest.len() > 0 or manual not in ([],[ ]) {
      section([参考文献], {manual; if rest.len()>0 {oni-bib-default(mode:"grid",entries:rest)}})
    }
  } else if slots.bibliography != none and slots.bibliography != [] { section([参考文献], render-bib(slots.bibliography)) }
  if "appendix" in slots { reset(); section([附录], oni-chapter-numbering(appendix: true, slots.appendix)) }
  if not meta.is_blind and "publications" in slots { section([攻读学位期间与学位论文有关的科研成果], slots.publications) }
  if meta.is_blind and "publications-blind" in slots { section([攻读学位期间与学位论文有关的科研成果], slots.at("publications-blind")) }
  if not meta.is_blind and "acknowledgements" in slots { section([后记], slots.acknowledgements) }
  if real("back_pdf") != "" { oni-embed-pdf-pages(real("back_pdf")) }
}
