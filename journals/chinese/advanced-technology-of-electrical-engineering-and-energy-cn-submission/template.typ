#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x) = x not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let section(k) = slots.at(k, default: none)
  let contributors = if meta.is_blind { () } else { meta.authors }
  let affiliation-records = contributors.map(a => a.at("affiliation_list", default: ())).flatten()
  let institutions = affiliation-records.map(u => u.name).filter(filled).dedup()
  set document(title: meta.title, author: contributors.map(a => a.name))
  // Single-column author manuscript; publication volume and issue information
  // are added by the editorial office, not invented here.
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 10.5pt, spacing: 10.5pt, justify: true)
  let centered(content, font: zh-serif, size: 10.5pt, weight: "regular", after: 5pt, keep: false) = block(width: 100%, above: 0pt, below: after, sticky: keep, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, justify: false, leading: size * .65, spacing: size * .65)
    align(center, content)
  })
  let person(a, en: false) = {
    let name-en = a.at("name_en", default: "")
    let nm = if en and filled(name-en) { name-en } else { a.name }
    let ids = a.at("affiliation_list", default: ()).map(u => u.name).filter(u => u in institutions).dedup()
    nm
    if institutions.len() > 1 and ids.len() > 0 { super(ids.map(u => str(institutions.position(x => x == u) + 1)).join(",")) }
  }
  let institution-text(en: false) = {
    let all = ()
    for (i, key) in institutions.enumerate() {
      let record = affiliation-records.find(u => u.name == key and filled(u.at("name_en", default: "")))
      let label = if en { if record != none { record.name_en } else { none } } else { key }
      if filled(label) { all.push(if institutions.len() > 1 { [#(i + 1). #label] } else { label }) }
    }
    all.join(if en { "; " } else { "；" })
  }
  let abstract-line(label, body, en: false, gap: 5pt) = block(width: 100%, above: 0pt, below: gap, {
    set text(font: if en { latin-serif } else { zh-serif }, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: true)
    [#text(font: if en { latin-serif } else { zh-strong }, weight: "bold", label)#body]
  })
  let fund-notes = ()
  if not meta.is_blind {
    if filled(value("funding")) { fund-notes.push([基金项目：#value("funding")]) }
    if filled(value("funding_en")) { fund-notes.push([Funding: #value("funding_en")]) }
  }
  let funded = fund-notes.len() > 0
  set footnote(numbering: n => str(calc.max(1, n - if funded { 1 } else { 0 })))
  set footnote.entry(indent: 0pt, gap: 3pt, clearance: 9pt, separator: line(length: 35%, stroke: .5pt))
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5.4pt, spacing: 5.4pt, justify: true)
  centered(meta.title, font: zh-strong, size: 18pt, weight: "bold", after: 11pt, keep: true)
  // No floating parent block: all funding text stays in a genuine page footnote.
  if funded { footnote(numbering: _ => [], fund-notes.join(linebreak())) }
  if contributors.len() > 0 {
    centered(contributors.map(a => person(a)).join("，"), size: 12pt)
    let cn = institution-text()
    if filled(cn) { centered([（#cn）], size: 10.5pt, after: 10pt) }
  }
  if filled(section("abstract")) { abstract-line("摘要：", section("abstract")) }
  if meta.keywords_list.len() > 0 { abstract-line("关键词：", meta.keywords_list.join("；")) }
  if filled(value("clc")) { abstract-line("中图分类号：", value("clc"), gap: 10pt) }
  if filled(value("title_en")) {
    centered(value("title_en"), font: latin-serif, size: 14pt, weight: "bold", after: 8pt, keep: true)
    if contributors.len() > 0 {
      centered(contributors.map(a => person(a, en: true)).join(", "), font: latin-serif, size: 11pt)
      let en = institution-text(en: true)
      if filled(en) { centered([(#en)], font: latin-serif, size: 10pt, after: 8pt) }
    }
  }
  if filled(section("abstract-en")) { abstract-line("Abstract: ", section("abstract-en"), en: true) }
  if meta.keywords_en_list.len() > 0 { abstract-line("Key words: ", meta.keywords_en_list.join("; "), en: true, gap: 10pt) }
  set heading(numbering: "1.1.1")
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 10.5pt, spacing: 10.5pt, justify: false)
  show heading.where(level: 1): set par(leading: 9pt)
  show heading: set block(above: 10.5pt, below: 10.5pt, sticky: true)
  set figure(numbering: "1")
  show figure: set block(above: 10.5pt, below: 10.5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.75em))
  show figure.caption: set text(font: zh-serif, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  set math.equation(numbering: "(1)", number-align: end)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)
  section("body")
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
  if filled(section("appendix")) {render-appendix(section("appendix"), bare:{heading(numbering: none)[附录]})}
  if not meta.is_blind and filled(section("acknowledgements")) {
    heading(numbering: none)[致谢]
    section("acknowledgements")
  }
  if filled(section("bibliography")) {
    heading(numbering: none)[参考文献]
    set par(justify: false)
    render-bib(section("bibliography"), size: 9pt, leading: 5.4pt, entry-spacing: 5.4pt)
  }
  if not meta.is_blind {
    for (key, label) in (("author_bio", "作者简介："), ("corresponding_info", "通信作者："), ("contact_address", "通信地址：")) {
      if filled(value(key)) { abstract-line(label, value(key), gap: 4pt) }
    }
  }
}
