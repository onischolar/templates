#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(continued: (none, "续表", "续表"))
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in ("", none, [])
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let units = people.map(a => a.affiliation_list).flatten()
  let orgs = units.map(u => u.name).filter(has).dedup()
  let enunit(n) = units.find(u => u.name == n and has(u.at("name_en", default: "")))
  let byline(en: false) = people.map(a => {
    let n = if en { a.at("name_en", default: "") } else { a.name }
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$")) != none { n = a.name }
    let ns = a.affiliation_list.map(u => orgs.position(x => x == u.name)).filter(x => x != none).map(i => str(i + 1)).dedup()
    if has(n) {
      [#n#if ns.len() > 0 or a.at("corresponding", default: false) { super([#ns.join(",")#if a.at("corresponding", default: false) { text("*") }]) }]
    }
  }).filter(has).join(h(1em))
  let addresses(en: false) = orgs.enumerate().filter(((i,n)) => not en or enunit(n) != none).map(((i,n)) => [
    #(i + 1) #if en { enunit(n).name_en } else { n }
  ]).join([; ])
  let correspondents = people.filter(a => a.at("corresponding", default: false)).map(a => a.at("email", default: "")).filter(has)
  let email = if correspondents.len() > 0 { correspondents.join("; ") } else { m("corresponding_bio") }
  let categories = ("研究论文": "Research Article", "研究报告": "Research Report", "评述与展望": "Review and Progress", "研究资源": "Resource", "数据分析": "Analysis", "技术主题": "Technology Feature")
  let cat = meta.at("article_type", default: "研究论文")
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (left: 90pt, right: 90pt, top: 70pt, bottom: 70pt))
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 16.7pt, spacing: 16.7pt, justify: true)
  set par.line(numbering: n => text(font: latin-serif, size: 10.5pt, str(n)), number-margin: left, number-align: right, number-clearance: 12pt, numbering-scope: "document")
  let front(c, size: 10.5pt, font: zh-serif, weight: "regular", sticky: false) = if has(c) {
    block(width: 100%, above: 8pt, below: 8pt, sticky: sticky, {
      set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 16.7pt, spacing: 16.7pt, justify: false)
      align(left, c)
    })
  }
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 35%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
  show footnote.entry: set par.line(numbering: none)
  if has(cat) {
    front(cat, size: 12pt, sticky: true)
    front(categories.at(cat, default: ""), size: 12pt, font: latin-serif, sticky: true)
  }
  front(meta.title, size: 16pt, weight: "bold", sticky: true)
  if people.len() > 0 {
    front([#byline()#if has(m("funding")) { footnote(numbering: _ => [], [基金项目: #m("funding")]) }], sticky: true)
  } else if named and has(m("funding")) {
    footnote(numbering: _ => [], [基金项目: #m("funding")])
  }
  if named and has(m("funding")) { counter(footnote).update(0) }
  if orgs.len() > 0 { front(addresses(), sticky: true) }
  if named and has(email) { front([#super(text("*"))通信作者, #email]) }
  if has(s("abstract")) { front([#strong[摘　要]　#s("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词]　#meta.keywords_list.join("; ")]) }
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")) { front(m("title_en"), size: 16pt, font: latin-serif, weight: "bold", sticky: true) }
    if has(byline(en: true)) { front(byline(en: true), font: latin-serif, sticky: true) }
    if orgs.any(n => enunit(n) != none) { front(addresses(en: true), font: latin-serif, sticky: true) }
    if named and has(email) { front([#super(text("*")) Corresponding author, #email], font: latin-serif) }
    if has(s("abstract-en")) { front([#strong[Abstract]　#s("abstract-en")], font: latin-serif) }
    if meta.keywords_en_list.len() > 0 { front([#strong[Keywords]　#meta.keywords_en_list.join("; ")], font: latin-serif) }
  }
  let body = s("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = heads.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言], [绪论])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.first() == 1 and n.len() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1.1", ..n)
  })
  show heading.where(level: 1): it => if intro and it.body in ([引言], [前言], [绪论]) { [] } else { it }
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: 16.7pt, justify: false)
  show heading: set block(above: 16.7pt, below: 16.7pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure.caption: set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%, sticky: true)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  show table.cell: set par.line(numbering: none)
  set math.equation(numbering: "(1)", supplement: [式])
  if has(body) { body }
  if has(s("appendix")) { {
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    } }
  if named and has(m("contributions")) {
    heading(numbering: none)[作者贡献]
    m("contributions")
  }
  if named and (has(s("acknowledgements")) or has(m("funding"))) {
    heading(numbering: none)[致谢]
    if has(m("funding")) { [#m("funding")] }
    if has(s("acknowledgements")) { s("acknowledgements") }
  }
  let refs = if has(s("bibliography")) { s("bibliography") } else { s("bib_manual") }
  if has(refs) {
    heading(numbering: none)[参考文献]
    set par(justify: false)
    render-bib(refs, size: 9pt, leading: 13.5pt, entry-spacing: 13.5pt)
  }
}
