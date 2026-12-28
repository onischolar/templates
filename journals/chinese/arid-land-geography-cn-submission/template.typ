#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(c) = c not in (none, "", [], [ ])
  let field(k) = meta.at(k, default: "")
  let body(k) = slots.at(k, default: none)
  let visible = not meta.is_blind
  let authors = if visible { meta.authors } else { () }
  let records = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = records.map(a => a.name).filter(has).dedup()
  let contact = field("corresponding_author").split(regex("[；;]"))
  let label(a, en: false) = {
    let alias = a.at("name_en", default: "")
    let name = if en and has(alias) { alias } else { a.name }
    let indices = a.at("affiliation_list", default: ()).map(x => x.name).filter(x => x in units).dedup().map(x => str(units.position(y => x == y) + 1))
    let flag = if a.name in contact or a.at("corresponding", default: false) { "*" } else { "" }
    [#name#if indices.len() > 0 or flag != "" { super(indices.join(",") + flag) }]
  }
  let addresses(en: false) = {
    let result = ()
    for (i,u) in units.enumerate() {
      let row = records.find(x => x.name == u and has(x.at("name_en", default: "")))
      let name = if en { if row == none { none } else { row.name_en } } else { u }
      if has(name) { result.push([#(i+1). #name]) }
    }
    result
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  // A4, 90 pt side margins and approximately 15.6 pt text baselines in the accepted manuscript.
  set page(paper: "a4", margin: (x: 90pt, top: 72pt, bottom: 72pt), numbering: "1", number-align: center+bottom)
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.1pt, spacing: 5.1pt, justify: true)
  let row(c, font: zh-serif, size: 10.5pt, weight: "regular", at: left, pitch: 15.6pt, after: 3pt, sticky: false) = {
    block(width: 100%, above: 0pt, below: after, sticky: sticky, {
      set text(font: font, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: at == left)
      align(at, c)
    })
  }
  if has(field("publication_doi")) { row([doi:#field("publication_doi")], font: latin-serif, pitch: 14pt, after: 0pt) }
  if has(field("cstr")) { row([CSTR:#field("cstr")], font: latin-serif, pitch: 14pt, after: 0pt) }
  row(meta.title, size: 22pt, weight: "bold", pitch: 31.2pt, at: center, after: 5pt, sticky: true)
  if authors.len() > 0 { row(authors.map(a => label(a)).join("，"), font: zh-fangsong, size: 12pt, pitch: 17pt, at: center, after: 3pt, sticky: units.len()>0) }
  let cn = addresses()
  if cn.len() > 0 {
    row([（#cn.join("；")）], size: 9pt, at: center, pitch: 15.6pt, after: 3pt)
  }
  if visible {
    let frontnotes = ()
    let dates = ()
    if has(field("received_date")) { dates.push([收稿日期：#field("received_date")]) }
    if has(field("revised_date")) { dates.push([修回日期：#field("revised_date")]) }
    if dates.len() > 0 { frontnotes.push(dates.join("；")) }
    for (k, tag) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_info","通信作者")) {
      if has(field(k)) { frontnotes.push([#strong[#tag：]#field(k)]) }
    }
    if frontnotes.len() > 0 {
      show footnote.entry: set text(font: zh-serif, size: 9pt)
      show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: true)
      footnote(numbering: _ => [], frontnotes.join(linebreak()))
    }
  }
  if has(body("abstract")) { row([#text(font: zh-strong)[摘要：]#body("abstract")], size: 9pt, pitch: 15.6pt, after: 0pt) }
  if meta.keywords_list.len() > 0 { row([#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")], size: 9pt, pitch: 15.6pt, after: 5pt) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 5.1pt, spacing: 5.1pt, justify: false)
  show heading: set block(above: 5.1pt, below: 5.1pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 5pt, below: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(font: zh-strong, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  body("body")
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
  if has(body("appendix")) {render-appendix(body("appendix"), bare:{heading(numbering: none)[附录]})}
  if visible and has(body("acknowledgements")) {
    heading(numbering: none)[致谢]
    body("acknowledgements")
  }
  if visible and has(field("contributions")) {
    heading(numbering: none)[作者贡献]
    row(field("contributions"))
  }
  if visible and has(field("conflicts")) {
    heading(numbering: none)[利益冲突]
    row(field("conflicts"))
  }
  if has(body("bibliography")) {
    heading(numbering: none)[参考文献（References）]
    render-bib(body("bibliography"), size: 9pt, leading: 4pt, entry-spacing: 4pt)
  }
  if has(field("title_en")) {
    v(9pt)
    row(field("title_en"), font: latin-serif, size: 18pt, weight: "bold", at: center, pitch: 24pt, sticky: true, after: 8pt)
  }
  if authors.len() > 0 { row(authors.map(a => label(a, en: true)).join(", "), font: latin-serif, size: 12pt, at: center, pitch: 18pt, after: 3pt) }
  let en = addresses(en: true)
  if en.len() > 0 { row([(#en.join("; "))], font: latin-serif, size: 9pt, at: center, pitch: 14pt) }
  if has(body("abstract-en")) { row([#strong[Abstract:] #body("abstract-en")], font: latin-serif, size: 9pt, pitch: 14pt, after: 4pt) }
  if meta.keywords_en_list.len() > 0 { row([#strong[Keywords:] #meta.keywords_en_list.join("; ")], font: latin-serif, size: 9pt, pitch: 14pt) }
}
