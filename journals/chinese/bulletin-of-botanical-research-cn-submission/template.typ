#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let corrs = if has(get("corresponding_name")) { get("corresponding_name").split(regex("[；;、,，]\\s*")).filter(has) } else { () }
  let affiliations(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all = authors.map(affiliations).flatten()
  let units = all.map(u => u.name).dedup()
  let people(en: false) = {
    let k = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(k, default: ""))).map(a => {
      let ids = affiliations(a).map(u => str(units.position(n => n == u.name) + 1)).dedup()
      let marks = if ids.len() > 0 { ids.join(",") } else { "" }
      if a.name in corrs { marks += "*" }
      let item = [#a.at(k)#if has(marks) { super(marks) }]
      if a.at(k).len() <= 35 { box(item) } else { item }
    }).join([　])
  }
  let addresses(en: false) = units.enumerate().map(((i,n)) => {
    let u = all.find(a => a.name == n and has(a.at("name_en", default: "")))
    let value = if en { if u != none { u.name_en } } else { n }
    if has(value) { [#(i+1).#value] }
  }).filter(has).join(if en { [; ] } else { [；] })
  let lead = 8.8pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 53.85pt, right: 73.7pt, top: 90.7pt, bottom: 65.2pt))
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 35%, stroke: 0.5pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
  let centered(x, size: 10.5pt, font: zh-serif, en: false, bold: false, before: 0pt, after: 6pt, inset: 0pt) = if has(x) {
    block(width: 100%, above: before, below: after, sticky: true, {
      set text(font: font, lang: if en { "en" } else { "zh" }, size: size, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      pad(x: inset, align(center, x))
    })
  }
  let field(label, x, en: false, inset: 0pt, size: 10.5pt) = if has(x) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: size)
      set par(first-line-indent: 0pt, leading: 19.3pt - size, spacing: 7.5pt, justify: true)
      pad(x: inset, [#strong(label)#x])
    })
  }
  let mails = authors.filter(a => a.name in corrs and has(a.at("email", default: ""))).map(a => [#a.name（#a.email）]).join([；])
  let mail = if has(get("correspondence_en")) { get("correspondence_en") } else { mails }
  let notes = (
    if named and has(get("funding")) { [基金项目：#get("funding")] },
    if named and has(get("funding_en")) { [#text(font: latin-serif, lang: "en")[Funding: #get("funding_en")]] },
    if named and has(get("first_author_bio")) { [第一作者简介：#get("first_author_bio")] },
    if named and has(get("corresponding_bio")) { [通信作者简介：#get("corresponding_bio")] },
    if named and has(mail) { [#text("*") 通信作者：E-mail: #mail] },
    if named and has(get("received_date")) { [收稿日期：#get("received_date")] },
  ).filter(has)
  let article-types = (research: [研究论文 Original Paper], review: [综述文章 Review Article], viewpoint: [前瞻观点 Viewpoint])
  let article-type = article-types.at(get("article_type"), default: article-types.research)
  block(width: 100%, below: 18pt, sticky: true, {
    set par(first-line-indent: 0pt, justify: false)
    box(fill: luma(216), inset: (x: 2pt, y: 1pt), text(size: 9pt, font: zh-serif, article-type))
  })
  centered([#meta.title#if notes.len() > 0 {
    footnote(numbering: n => [], notes.join(linebreak()))
    counter(footnote).update(0)
  }], size: 16pt, font: zh-strong, bold: true, after: 9pt, inset: 73.5pt)
  centered(people(), size: 14pt, font: zh-fangsong, before: 6.3pt, after: 8.95pt, inset: 21pt)
  let cn = addresses()
  if has(cn) { centered([（#cn）], size: 8pt, after: 8.95pt) }
  field([摘　要　], slot("abstract"), inset: 21pt, size: 9pt)
  if meta.keywords_list.len() > 0 { field([关键词　], meta.keywords_list.join("；"), inset: 21pt, size: 9pt) }
  let codes = (
    if has(get("classification")) { [中图分类号：#get("classification")] },
    if has(get("document_code")) { [文献标志码：#get("document_code")] },
  ).filter(has)
  if codes.len() > 0 { field([], codes.join([　]), inset: 21pt, size: 9pt) }
  if has(get("title_en")) or has(slot("abstract-en")) {
    centered(get("title_en"), size: 14pt, font: latin-serif, en: true, bold: true, before: 13.1pt, after: 5.25pt)
    centered(people(en: true), font: latin-serif, en: true, before: 5.25pt, after: 5.25pt)
    let en = addresses(en: true)
    if has(en) { centered([(#en)], font: latin-serif, en: true, size: 8pt, after: 12.1pt) }
    field([Abstract　], slot("abstract-en"), en: true)
    if meta.keywords_en_list.len() > 0 { field([Key words　], meta.keywords_en_list.join("; "), en: true) }
  }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set text(font: zh-kai, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: 6.3pt, below: 6.3pt, sticky: true)
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  show: oni-caption-en-above
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 8pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(slot("body")) {
    show heading.where(level: 1, numbering: "1.1.1"): h => context {
      let earlier = query(selector(heading).before(h.location(), inclusive: false))
      let following = query(selector(heading).after(h.location(), inclusive: false))
      if h.body in ([引言], [前言]) and earlier.len() == 0 and (following.len() == 0 or following.first().level == 1) {
        counter(heading).update(0)
      } else { h }
    }
    slot("body")
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(slot("appendix")) {render-appendix(slot("appendix"), bare:{heading(numbering: none)[附录]})}
  if named { field([致谢　], slot("acknowledgements")) }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 7.9pt, below: 2.65pt, sticky: true, align(center, text(font: zh-strong, size: 12pt)[参考文献]))
    render-bib(slot("bibliography"), size: 8pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 16pt)
  }
  field([图版说明　], get("plate_notes"))
}
