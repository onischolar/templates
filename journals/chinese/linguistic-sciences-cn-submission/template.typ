#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let present(v) = v not in ("", none, [])
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let units = people.map(a => a.affiliation_list).flatten()
  let names = units.map(u => u.name).filter(present).dedup()
  let unit-en(n) = units.find(u => u.name == n and present(u.at("name_en", default: "")))
  let byline(en: false) = people.filter(a => not en or present(a.at("name_en", default: ""))).map(a => {
    let indexes = a.affiliation_list.map(u => names.position(n => n == u.name)).filter(j => j != none).map(j => str(j+1)).dedup()
    [#if en { a.name_en } else { a.name }#if names.len() > 1 and indexes.len() > 0 { super(indexes.join(",")) }]
  }).join(if en { [, ] } else { [　] })
  let affiliations(en: false) = names.enumerate().filter(((j,n)) => not en or unit-en(n) != none).map(((j,n)) => [
    #if names.len() > 1 { [#(j+1). ] }
    #if en { unit-en(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, lang: "zh", size: 11pt, top-edge: 11pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5pt, spacing: 5pt, justify: true)
  let front(content, font: zh-serif, size: 11pt, where: left, weight: "regular", sticky: false) = block(width: 100%, above: 6pt, below: 6pt, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: where == left)
    align(where, content)
  })
  let contact-people = people.filter(a => present(a.at("email", default: "")))
  let contacts = contact-people.map(a => [#a.name：#a.email]).join([；])
  let title-note = named and (present(m("funding")) or present(s("acknowledgements")))
  let private-note = named and (present(m("postal_address")) or present(m("telephone")) or contact-people.len() > 0 or ("received_date","final_date","doi").any(k => present(m(k))))
  let note = {
    if present(m("funding")) { [#m("funding")]; parbreak() }
    if present(s("acknowledgements")) { s("acknowledgements"); parbreak() }
    if present(m("received_date")) { [[收稿日期] #m("received_date")　] }
    if present(m("final_date")) { [[定稿日期] #m("final_date")　] }
    if present(m("doi")) { [doi：#m("doi")] }
    if ("received_date","final_date","doi").any(k => present(m(k))) { parbreak() }
    if present(m("postal_address")) { [通信地址：#m("postal_address")]; parbreak() }
    if present(m("telephone")) { [电话：#m("telephone")]; parbreak() }
    if contact-people.len() > 0 { [E-mail：#contacts] }
  }
  set footnote(numbering: n => [〔#n〕])
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), clearance: 8pt, gap: 3pt, indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  front([#meta.title#if title-note or private-note { footnote(numbering: _ => if title-note { "*" } else { "" },note) }], size: 18pt, font: zh-serif, weight: "bold", where: center, sticky: true)
  if title-note or private-note { counter(footnote).update(0) }
  if people.len() > 0 { front(byline(), size: 12pt, where: center, sticky: true) }
  if names.len() > 0 { front(affiliations(), size: 10.5pt, where: center) }
  if present(s("abstract")) { front([#strong[提要]　#s("abstract")], size: 10.5pt) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词]　#meta.keywords_list.join("　")], size: 10.5pt) }
  if present(m("classification")) or present(m("document_code")) {
    front([
      #if present(m("classification")) {[中图分类号　#m("classification")　]}
      #if present(m("document_code")) {[文献标识码　#m("document_code")]}
    ],size: 9pt)
  }
  set heading(numbering: "1.1")
  show heading: set text(font: zh-serif, weight: "regular")
  show heading.where(level: 1): set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  set math.equation(numbering: "(1)", supplement: [式])
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set align(left)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: c => align(if c.kind == table {left} else {center}, c)
  show figure: set block(above: 5pt, below: 5pt)
  set table(align: left + top)
  show table.cell: set align(left + top)
  show table: set text(size: 10.5pt)
  show table: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  s("body")
  if present(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  let bibliography = if present(s("bibliography")) { s("bibliography") } else { s("bib_manual") }
  if present(bibliography) {
    heading(numbering: none)[参考文献]
    set par(justify: false, first-line-indent: 0pt, hanging-indent: 2em)
    render-bib(bibliography, size: 10.5pt, leading: 4.5pt, entry-spacing: 4.5pt)
  }
  if named and (present(m("author_bio")) or present(s("author-bio"))) {
    front([#strong[作者简介]　#if present(s("author-bio")) { s("author-bio") } else { m("author_bio") }],size: 10pt)
  }
  if present(m("title_en")) { front(m("title_en"), size: 14pt, font: latin-serif, where: center, weight: "bold", sticky: true) }
  if people.any(a => present(a.at("name_en", default: ""))) { front(byline(en: true), font: latin-serif, where: center, sticky: true) }
  if names.any(n => unit-en(n) != none) { front(affiliations(en: true), font: latin-serif, where: center, size: 10pt) }
  if present(s("abstract-en")) { front([#strong[Abstract]　#s("abstract-en")], font: latin-serif, size: 10.5pt) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Key words]　#meta.keywords_en_list.join("; ")], font: latin-serif, size: 10.5pt) }
}
