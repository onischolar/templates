#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let field(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let exists(k) = slot(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let names = affiliations.map(u => u.name).dedup()
  let translated(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let gap = 9.95pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm), numbering: "1")
  set text(font: zh-serif, lang: "zh", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, spacing: gap, leading: gap)
  let front(c, size: 10.5pt, family: zh-serif, pos: left, weight: "regular", sticky: false) = block(width: 100%, sticky: sticky, above: gap, below: gap, align(pos, {
    set text(font: family, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 9.95pt, spacing: 9.95pt, justify: pos == left)
    c
  }))
  let author-line(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if names.len() > 1 and a.affiliation_list.len() > 0 {
      super(a.affiliation_list.map(u => str(names.position(n => n == u.name) + 1)).dedup().join(","))
    }
  ]).join(if en { [, ] } else { [，] })
  let unit-line(en: false) = names.enumerate().filter(((i,n)) => not en or translated(n) != none).map(((i,n)) => [
    #if names.len() > 1 { [#(i+1). ] }
    #if en { translated(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let first-email = authors.at(0, default: (:)).at("email", default: "")
  let contact = authors.filter(a => a.at("corresponding", default: false)).map(a => a.name).join("；")
  let notes = {
    if field("received_date") != "" or field("revised_date") != "" {
      if field("received_date") != "" { [收稿日期：#field("received_date")　] }
      if field("revised_date") != "" { [改回日期：#field("revised_date")] }
      parbreak()
    }
    if field("funding") != "" { [基金项目：#field("funding")]; parbreak() }
    if field("author_bio") != "" or first-email not in ("",none) {
      [作者简介：#field("author_bio")]
      if first-email not in ("",none) { [　E-mail: #first-email] }
      parbreak()
    }
    if field("corresponding_bio") != "" or contact not in ("",none) {
      [通讯作者：#if field("corresponding_bio") != "" { field("corresponding_bio") } else { contact }]
    }
  }
  let has-notes = not meta.is_blind and (("received_date","revised_date","funding","author_bio","corresponding_bio").any(k => field(k) != "") or first-email not in ("",none) or contact not in ("",none))
  set footnote.entry(separator: line(length: 18%, stroke: .4pt), indent: 0pt, clearance: 8pt, gap: 3pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, justify: false, leading: 3pt)
  front([#meta.title#if has-notes { footnote(numbering: _ => "", notes) }], size: 22pt, pos: center, sticky: true)
  if has-notes { counter(footnote).update(0) }
  if authors.len() > 0 { front(author-line(), pos: center, sticky: true) }
  if names.len() > 0 { front([（#unit-line()）], pos: center, sticky: true) }
  if exists("abstract") { front([摘要：#slot("abstract")]) }
  if meta.keywords_list.len() > 0 { front([关键词：#meta.keywords_list.join("；")]) }
  if field("classification") != "" or field("document_code") != "" {
    front([
      #if field("classification") != "" { [中图分类号：#field("classification")　] }
      #if field("document_code") != "" { [文献识别码：#field("document_code")] }
    ])
  }
  if field("title_en") != "" { front(field("title_en"), size: 14pt, family: latin-serif, pos: center, weight: "bold", sticky: true) }
  if authors.any(a => a.at("name_en", default: "") != "") { front(author-line(en: true), family: latin-serif, pos: center, sticky: true) }
  if names.any(n => translated(n) != none) { front([(#unit-line(en: true))], family: latin-serif, pos: center, sticky: true) }
  if exists("abstract-en") { front([#strong[Abstract: ]#slot("abstract-en")], family: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], family: latin-serif) }
  let body = slot("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = heads.at(0, default: none)
  let zero = first != none and first.body in ([引言],[前言])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if zero { n.at(0) -= 1 }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set block(above: gap, below: gap, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: h(.75em))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4.5pt)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if exists("appendix") { {
      let ap-content=slot("appendix")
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
  if not meta.is_blind and exists("acknowledgements") { heading(numbering: none)[致谢]; slot("acknowledgements") }
  if exists("bibliography") or exists("bib_manual") {
    heading(numbering: none)[参考文献：]
    if exists("bibliography") { render-bib(slot("bibliography"), size: 10.5pt, leading: gap, entry-spacing: gap) }
    else { render-bib(slot("bib_manual"), size: 10.5pt, leading: gap, entry-spacing: gap) }
  }
  if exists("innovation") {
    heading(numbering: none)[创新性说明]
    slot("innovation")
  }
}
