#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list).flatten()
  let org-names = units.map(u => u.name).dedup()
  let english-unit(n) = units.find(u => u.name == n and u.at("name_en", default: "") != "")
  let lead = 7pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: lead, spacing: lead)
  set par.line(numbering: n => text(font: latin-serif, size: 7.5pt, str(n)), number-margin: left, number-align: right, number-clearance: 10pt, numbering-scope: "document")
  let front(c, font: zh-serif, size: 9pt, weight: "regular", position: left, gap: 4pt, sticky: false) = block(width: 100%, above: gap, below: gap, sticky: sticky, align(position, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: position == left)
    c
  }))
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if org-names.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(org-names.position(n => n == u.name) + 1)).dedup().join(",")) }
    #if a.at("corresponding", default: false) { super("*") }
  ]).join(if en { [, ] } else { [　] })
  let affiliations-line(en: false) = org-names.enumerate().filter(((i,n)) => not en or english-unit(n) != none).map(((i,n)) => [
    #if org-names.len() > 1 { [#(i+1). ] }
    #if en { english-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let first-email = authors.at(0, default: (:)).at("email", default: "")
  let corresponding-email = authors.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(e => e not in ("", none)).join("; ")
  let private-note = {
    if value("received_date") != "" or value("revised_date") != "" {
      if value("received_date") != "" { [#strong[收稿日期：]#value("received_date")　] }
      if value("revised_date") != "" { [#strong[修订日期：]#value("revised_date")] }
      parbreak()
    }
    if value("funding") != "" { [#strong[基金项目：]#value("funding")]; parbreak() }
    if value("funding_en") != "" { [#strong[Foundation item: ]#value("funding_en")]; parbreak() }
    if value("author_bio") != "" or first-email not in ("", none) {
      [#strong[作者简介：]#value("author_bio")]
      if first-email not in ("", none) { [　E-mail: #first-email] }
      parbreak()
    }
    if value("corresponding_bio") != "" or corresponding-email not in ("", none) {
      [#strong[通信作者：]#value("corresponding_bio")]
      if corresponding-email not in ("", none) { [　E-mail: #corresponding-email] }
    }
  }
  let has-note = not meta.is_blind and (
    ("received_date", "revised_date", "funding", "funding_en", "author_bio", "corresponding_bio").any(k => value(k) != "") or first-email not in ("", none) or corresponding-email not in ("", none)
  )
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(size: 7.5pt)
  show footnote.entry: set par.line(numbering: none)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  front([#meta.title#if has-note { footnote(numbering: _ => "", private-note) }], font: zh-sans, size: 16pt, weight: "bold", position: center, gap: 10pt, sticky: true)
  if has-note { counter(footnote).update(0) }
  if authors.len() > 0 { front(byline(), font: zh-serif, size: 14pt, position: center, sticky: true) }
  if org-names.len() > 0 { front([（#affiliations-line()）], size: 7.5pt, position: center, sticky: true) }
  if has("abstract") { front([#text(font: zh-sans, weight: "bold")[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
  if ("classification", "document_code", "article_number").any(k => value(k) != "") {
    front([
      #if value("classification") != "" { [#text(font: zh-sans, weight: "bold")[中图分类号：]#value("classification")　] }
      #if value("document_code") != "" { [文献标识码：#value("document_code")　] }
      #if value("article_number") != "" { [文章编号：#value("article_number")] }
    ], size: 9pt)
  }
  let body = part("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = heads.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-sans, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(font: zh-sans, size: 12pt, weight: "bold")
  show heading: set block(above: 8pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): it => if intro and it.body in ([引言], [前言]) { [] } else { it }
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.75em))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 7.5pt)
  show table.cell: set par.line(numbering: none)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4.5pt)
  set math.equation(numbering: "(1)", supplement: [式])
  body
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
  if has("appendix") {render-appendix(part("appendix"), bare:{heading(numbering: none)[附录]})}
  if not meta.is_blind and has("acknowledgements") {
    heading(numbering: none)[致谢]
    part("acknowledgements")
  }
  if has("bibliography") or has("bib_manual") {
    heading(numbering: none)[参考文献]
    if has("bibliography") {
      render-bib(part("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    } else {
      render-bib(part("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
    }
  }
  if value("title_en") != "" { front(upper(value("title_en")), font: latin-serif, size: 16pt, weight: "bold", position: center, gap: 8pt, sticky: true) }
  if authors.any(a => a.at("name_en", default: "") != "") { front(byline(en: true), font: latin-serif, size: 14pt, position: center, sticky: true) }
  if org-names.any(n => english-unit(n) != none) { front([(#affiliations-line(en: true))], font: latin-serif, size: 7.5pt, position: center, sticky: true) }
  if has("abstract-en") { front([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
}
