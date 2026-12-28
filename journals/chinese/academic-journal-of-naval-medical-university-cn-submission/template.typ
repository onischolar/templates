#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
      ("conflict","anonymous_conflict"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let value(k) = meta.at(k, default: "")
  let content(k) = slots.at(k, default: none)
  let exists(k) = content(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliation-items = people.map(a => a.affiliation_list).flatten()
  let affiliations = affiliation-items.map(u => u.name).filter(n => n != "").dedup()
  let en-unit(n) = affiliation-items.find(u => u.name == n and u.at("name_en", default: "") not in ("", none))
  let author-list(en: false) = people.filter(a => not en or a.at("name_en", default: "") not in ("", none)).map(a => [
    #if en { a.name_en } else { a.name }
    #let ns = a.affiliation_list.map(u => affiliations.position(n => n == u.name)).filter(i => i != none).map(i => str(i+1)).dedup()
    #if affiliations.len() > 1 and ns.len() > 0 { super(ns.join(",")) }
    #if a.at("corresponding", default: false) { super("*") }
  ]).join(if en { [, ] } else { [，] })
  let organization-lines(en: false) = affiliations.enumerate().filter(((i,n)) => not en or en-unit(n) != none).map(((i,n)) => [
    #if affiliations.len() > 1 { [#(i+1). ] }
    #if en { en-unit(n).name_en } else { n }
  ]).join(linebreak())
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, lang: "zh", size: 10.5pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: 6pt, spacing: 6pt)
  let front(c, family: zh-serif, size: 10.5pt, weight: "regular", gap: 5pt, sticky: false) = block(width: 100%, above: gap, below: gap, sticky: sticky, {
    set text(font: family, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    c
  })
  let first-email = people.at(0, default: (:)).at("email", default: "")
  let contacts = people.filter(a => a.at("corresponding", default: false))
  let contact-line = contacts.map(a => [
    #a.name#if a.at("email", default: "") not in ("",none) { [，E-mail：#a.email] }
  ]).join([；])
  let note-needed = not meta.is_blind and (("funding","funding_en","author_bio","corresponding_bio","received_date").any(k => value(k) != "") or first-email not in ("",none) or contacts.len() > 0)
  let note = {
    if value("received_date") != "" { [#strong[收稿日期：]#value("received_date")]; parbreak() }
    if value("funding") != "" { [#strong[基金项目：]#value("funding")]; parbreak() }
    if value("funding_en") != "" { [#strong[Supported by: ]#value("funding_en")]; parbreak() }
    if value("author_bio") != "" or first-email not in ("",none) {
      [#strong[作者简介：]#value("author_bio")]
      if first-email not in ("",none) { [　E-mail：#first-email] }
      parbreak()
    }
    if contacts.len() > 0 or value("corresponding_bio") != "" {
      [#strong[通信作者：]#contact-line]
      if value("corresponding_bio") != "" { [；#value("corresponding_bio")] }
    }
  }
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  front([#meta.title#if note-needed { footnote(numbering: _ => "", note) }], family: zh-sans, size: 18pt, weight: "bold", gap: 10pt, sticky: true)
  if note-needed { counter(footnote).update(0) }
  if people.len() > 0 { front(author-list(), family: zh-serif, size: 11pt, sticky: true) }
  if affiliations.len() > 0 { front(organization-lines(), size: 9pt) }
  if exists("abstract") { front([#text(font: zh-sans, weight: "bold")[【摘要】]#content("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#text(font: zh-sans, weight: "bold")[【关键词】]#meta.keywords_list.join("；")]) }
  if not meta.is_blind and value("citation_cn") != "" { front([#strong[【引用本文】]#value("citation_cn")], size: 9pt) }
  if value("classification") != "" { front([#strong[【中图分类号】]#value("classification")], size: 9pt) }
  if value("title_en") != "" { front(value("title_en"), family: latin-serif, size: 15pt, weight: "bold", gap: 8pt, sticky: true) }
  if people.any(a => a.at("name_en", default: "") not in ("",none)) { front(author-list(en: true), family: latin-serif, size: 11pt) }
  if affiliations.any(n => en-unit(n) != none) { front(organization-lines(en: true), family: latin-serif, size: 9pt) }
  if exists("abstract-en") { front([#strong[【Abstract】 ]#content("abstract-en")], family: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[【Key words】 ]#meta.keywords_en_list.join("; ")], family: latin-serif) }
  if not meta.is_blind and value("citation_en") != "" { front([#strong[【Citation】 ]#value("citation_en")], family: latin-serif, size: 9pt) }
  let b = content("body")
  let hs = if b == none { () } else { b.fields().at("children", default: (b,)).filter(c => c.func() == heading) }
  let first = hs.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.len() == 1 and n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1", ..n)
  })
  show heading.where(level: 1): it => if intro and it.body in ([引言],[前言]) { [] } else { it }
  show heading: set text(font: zh-sans, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 3): set text(font: zh-kai, weight: "regular")
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  set table(align: left + top)
  show table: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  set math.equation(numbering: "(1)", supplement: [式])
  b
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
  if exists("appendix") {render-appendix(content("appendix"), bare:{heading(numbering: none)[附录]})}
  if value("ethics") != "" { front([#strong[伦理声明：]#value("ethics")]) }
  if value("conflict") != "" { front([#strong[利益冲突：]#value("conflict")]) }
  if not meta.is_blind and value("contributions") != "" { front([#strong[作者贡献：]#value("contributions")]) }
  if not meta.is_blind and exists("acknowledgements") { front([#strong[致谢：]#content("acknowledgements")]) }
  if exists("bibliography") or exists("bib_manual") {
    heading(numbering: none)[参考文献]
    let refs = if exists("bibliography") { content("bibliography") } else { content("bib_manual") }
    render-bib(refs, size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt)
  }
}
