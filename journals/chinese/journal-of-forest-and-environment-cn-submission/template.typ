#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let forest-figure(it) = context {
    let p = oni-parts(it)
    if p == none { return it }
    let titles = {
      p.words
      p.caption
      if p.translated != none {
        block(width: 100%, above: 3pt, sticky: p.above, align(center, {
          set text(font: latin-serif, size: 7.5pt, weight: "regular")
          set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
          if it.numbering != none {
            let n = numbering(it.numbering, ..it.counter.at(it.location()))
            [#if it.kind == image { [Figure] } else { [Table] } #n #h(.8em)]
          }
          p.translated
        }))
      }
    }
    let note() = if p.note != none { block(above: 3pt, align(left, text(size: 7.5pt, p.note))) }
    let whole = block({
      set par(first-line-indent: 0pt, hanging-indent: 0pt)
      if p.above { titles; p.body; note() }
      else { p.body; note(); titles }
      p.footnotes
    })
    if it.placement == none { whole }
    else { place(it.placement, scope: it.scope, float: true, whole) }
  }
  show figure.where(kind: image): forest-figure
  show figure.where(kind: table): forest-figure
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: [])
  let has(k) = part(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).dedup()
  let en-unit(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let lead = 5.5pt
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 24mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let full(c, font: zh-serif, size: 9pt, weight: "regular", where: left, gap: 3pt) = block(width: 100%, above: gap, below: gap, align(where, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: where == left)
    c
  }))
  let byline(en: false) = people.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if units.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(units.position(n => n == u.name) + 1)).dedup().join(",")) }
  ]).join([, ])
  let orgs(en: false) = units.enumerate().filter(((i,n)) => not en or en-unit(n) != none).map(((i,n)) => [
    #if units.len() > 1 { [#(i+1). ] }
    #if en { en-unit(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let has-note = not meta.is_blind and ("received_date", "revised_date", "funding", "author_bio", "corresponding_bio").any(k => val(k) != "")
  let info = {
    if val("received_date") != "" or val("revised_date") != "" {
      if val("received_date") != "" { [#text(font: zh-sans, weight: "bold")[收稿日期：]#val("received_date")　] }
      if val("revised_date") != "" { [#text(font: zh-sans, weight: "bold")[修回日期：]#val("revised_date")] }
      parbreak()
    }
    for (k,l) in (("funding", "基金项目："), ("author_bio", "第一作者："), ("corresponding_bio", "通信作者：")) {
      if val(k) != "" { [#text(font: zh-sans, weight: "bold")[#l]#val(k)]; parbreak() }
    }
  }
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(size: 7.5pt, top-edge: 7.5pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  full([#meta.title#if has-note { footnote(numbering: _ => "", info) }], font: zh-serif, size: 22pt, weight: "bold", where: center, gap: 8pt)
  if people.len() > 0 { full(byline(), font: zh-serif, size: 10.5pt, where: center, gap: 5pt) }
  if units.len() > 0 { full([(#orgs())], font: zh-kai, size: 10.5pt, where: center) }
  if has("abstract") { full([#text(font: zh-sans, weight: "bold")[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { full([#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
  if ("classification", "document_code", "article_number").any(k => val(k) != "") {
    full([
      #if val("classification") != "" { [#text(font: zh-sans, weight: "bold")[中图分类号：]#val("classification")　] }
      #if val("document_code") != "" { [文献标志码：#val("document_code")　] }
      #if val("article_number") != "" { [文章编号：#val("article_number")] }
    ])
  }
  if val("title_en") != "" { full(val("title_en"), font: latin-serif, size: 12pt, weight: "bold", where: center, gap: 8pt) }
  if people.any(a => a.at("name_en", default: "") != "") { full(byline(en: true), font: latin-serif, size: 10.5pt, where: center) }
  if units.any(n => en-unit(n) != none) { full([(#orgs(en: true))], font: latin-serif, where: center) }
  if has("abstract-en") { full([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { full([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  let body = part("body")
  let headings = body.fields().at("children", default: (body,)).filter(c => c.func() == heading)
  let first = headings.at(0, default: none)
  let next = headings.at(1, default: none)
  let intro = first != none and first.body in ([引言], [前言]) and (next == none or next.at("depth", default: 1) == 1)
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.len() == 1 and n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-fangsong, size: 10.5pt, weight: "regular")
  show heading.where(level: 1): set text(font: zh-sans, size: 12pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-sans, size: 10.5pt, weight: "bold")
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: lead, justify: false)
  show heading.where(level: 1): it => if intro and it.body in ([引言], [前言]) { [] } else { it }
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.8em))
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  show table: set text(size: 7.5pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if has("appendix") { {
      let ap-content=part("appendix")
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
  if not meta.is_blind and has("acknowledgements") { heading(numbering: none)[致谢]; part("acknowledgements") }
  if has("bibliography") or has("bib_manual") {
    align(center, block(sticky: true, text(font: zh-sans, size: 10.5pt, weight: "bold")[参考文献]))
    if has("bibliography") { render-bib(part("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
    else { render-bib(part("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
  }
}
