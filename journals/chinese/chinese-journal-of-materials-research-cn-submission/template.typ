#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let v(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [])
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations = authors.map(a => a.affiliation_list).flatten()
  let orgs = affiliations.map(a => a.name).dedup()
  let org-en(n) = affiliations.find(a => a.name == n and a.at("name_en", default: "") != "")
  let correspondents = authors.filter(a => a.at("corresponding", default: false))
  let emails = correspondents.map(a => a.at("email", default: "")).filter(m => m not in (none, "")).join("; ")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1")
  set text(font: zh-serif, size: 11pt, lang: "zh", top-edge: 11pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.5pt, spacing: 5.5pt, justify: true)
  let full(body, size: 10.5pt, font: zh-serif, weight: "regular", pos: center, above: 5pt, below: 5pt) = block(width: 100%, above: above, below: below, align(pos, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: .5em, spacing: .5em, justify: pos == left)
    body
  }))
  let byline(en: false) = authors.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if orgs.len() > 1 and a.affiliation_list.len() > 0 {
      super(a.affiliation_list.map(u => str(orgs.position(n => n == u.name) + 1)).dedup().join(","))
    }
    #if a.at("corresponding", default: false) { super(text("*")) }
  ]).join(if en { [, ] } else { [，] })
  let units(en: false) = orgs.enumerate().filter(((i,n)) => not en or org-en(n) != none).map(((i,n)) => [
    #if orgs.len() > 1 { [#(i+1). ] }
    #if en { org-en(n).name_en } else { n }
  ]).join(linebreak())
  let note = not meta.is_blind and (
    v("funding") != "" or v("author_bio") != "" or v("corresponding_bio") != "" or v("received_date") != "" or emails not in (none, "")
  )
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), clearance: 10pt, indent: 0pt, gap: 3pt)
  show footnote.entry: set text(size: 8pt, top-edge: 8pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  let note-content = {
    for (key, caption) in (("received_date", "收稿日期："), ("funding", "基金资助："), ("author_bio", "作者简介："), ("corresponding_bio", "通讯作者：")) {
      if v(key) != "" {
        [#caption#v(key)]
        parbreak()
      }
    }
    if emails not in (none, "") { [Corresponding author E-mail: #emails] }
  }
  full([
    #meta.title
    #if note { footnote(numbering: _ => "", note-content) }
  ], font: zh-sans, size: 18pt, weight: "bold", above: 7pt, below: 10pt)
  if note { counter(footnote).update(0) }
  if authors.len() > 0 { full(byline(), font: zh-kai, size: 12pt) }
  if orgs.len() > 0 { full(units(), size: 9pt) }
  if v("title_en") != "" { full(v("title_en"), font: latin-serif, size: 14pt, weight: "bold", above: 9pt, below: 6pt) }
  if authors.any(a => a.at("name_en", default: "") != "") { full(byline(en: true), font: latin-serif, size: 11pt) }
  if orgs.any(n => org-en(n) != none) { full(units(en: true), font: latin-serif, size: 9pt) }
  if has("abstract") {
    full([#strong[摘　要]　#s("abstract")], size: 10pt, pos: left, above: 7pt, below: 3pt)
  }
  if meta.keywords_list.len() > 0 {
    full([#strong[关键词]　#meta.keywords_list.join("；")], size: 10pt, pos: left)
  }
  if v("classification") != "" { full([#strong[中图分类号]　#v("classification")], size: 9pt, pos: left) }
  if v("document_code") != "" { full([#strong[文献标志码]　#v("document_code")], size: 9pt, pos: left) }
  if has("abstract-en") {
    full([#strong[Abstract ]#s("abstract-en")], font: latin-serif, size: 10pt, pos: left, above: 8pt)
  }
  if meta.keywords_en_list.len() > 0 {
    full([#strong[Key words ]#meta.keywords_en_list.join("; ")], font: latin-serif, size: 10pt, pos: left, below: 9pt)
  }
  let body = s("body")
  let headings = body.fields().at("children", default: (body,)).filter(c => c.func() == heading)
  let first = headings.at(0, default: none)
  let second = headings.at(1, default: none)
  let intro = first != none and first.body == [引言] and (second == none or second.at("depth", default: 1) == 1)
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.len() == 1 and n.first() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1", ..n)
  })
  show heading: set text(font: zh-sans, size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading: set block(above: 8pt, below: 5.5pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt, font: zh-serif)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if has("appendix") {
    {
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
    }
  }
  if not meta.is_blind and has("acknowledgements") {
    heading(numbering: none)[致谢]
    s("acknowledgements")
  }
  if has("bibliography") or has("bib_manual") {
    heading(numbering: none)[参考文献]
    if has("bibliography") { render-bib(s("bibliography"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
    else { render-bib(s("bib_manual"), size: 9pt, leading: 4.5pt, entry-spacing: 4.5pt) }
  }
}
