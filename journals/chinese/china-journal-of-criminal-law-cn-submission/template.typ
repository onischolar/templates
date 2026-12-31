#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_declaration: meta.at("ai_declaration_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let available(x) = x not in (none, "", [], [ ])
  let data(k) = meta.at(k, default: "")
  let content(k) = slots.at(k, default: none)
  let visible = not meta.is_blind
  let people = if visible { meta.authors } else { () }
  set document(title: meta.title, author: people.map(a => a.name))
  // The official guide specifies manuscript information and annotation rules,
  // without a downloadable page geometry specimen. For these unspecified
  // settings, use the sponsor’s 2026 academic submission call: 14pt Song
  // single-spaced text, 10.5pt Song notes, 22pt centered black title.
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 14pt, top-edge: 1em, bottom-edge: 0pt, lang: "zh")
  set par(first-line-indent: (amount: 2em, all: true), leading: 3.5pt, spacing: 3.5pt, justify: true)
  let strip(c, face: zh-serif, size: 14pt, at: left, pitch: 17.5pt, after: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: after, sticky: sticky, {
    set text(font: face, size: size)
    set par(first-line-indent: 0pt, leading: calc.max(0pt,pitch - size), spacing: calc.max(0pt,pitch - size), justify: at == left)
    align(at, c)
  })
  let affiliations = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let locations = affiliations.map(x => x.name).filter(available).dedup()
  let authors = people.map(a => a.name).join("　")
  let notes = ()
  if visible {
    if available(authors) { notes.push([作者信息：#authors]) }
    if locations.len() > 0 { notes.push([工作单位：#locations.join("；")]) }
    for (k, label) in (("author_bio", "作者简介"), ("author_contact", "联系方式"), ("funding", "课题信息")) {
      if available(data(k)) { notes.push([#label：#data(k)]) }
    }
  }
  let identity-note = notes.len() > 0
  // The journal expressly uses circled footnote numbers restarting on
  // the physical page and an asterisk for author or project information.
  set footnote.entry(separator: line(length: 40%, stroke: .45pt), gap: 3pt, clearance: 10pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: true)
  strip(meta.title, face: zh-strong, size: 22pt, at: center, pitch: 27pt, after: 6pt, sticky: true)
  if available(data("subtitle")) {
    strip([——#data("subtitle")], face: zh-kai, size: 16pt, at: center, pitch: 21pt, sticky: true)
  }
  if people.len() > 0 {
    strip([#authors#if identity-note { footnote(numbering: _ => "*", notes.join(linebreak())) }], face: zh-kai, size: 14pt, at: center, after: 8pt)
  } else if identity-note {
    footnote(numbering: _ => "*", notes.join(linebreak()))
  }
  if locations.len() > 0 { strip(locations.join("；"), face: zh-kai, size: 14pt, at: center, after: 8pt) }
  if available(data("title_en")) {
    strip(data("title_en"), face: latin-serif, size: 16pt, at: center, pitch: 21pt, after: 6pt, sticky: true)
    let english-names = people.map(a => a.at("name_en", default: "")).filter(available)
    if english-names.len() > 0 { strip(english-names.join(", "), face: latin-serif, size: 12pt, at: center, pitch: 16pt) }
  }
  if available(content("abstract")) { strip([#strong[摘　要：]#content("abstract")], size: 14pt, pitch: 17.5pt) }
  if meta.keywords_list.len() > 0 { strip([#strong[关键词：]#meta.keywords_list.join("　")], size: 14pt, pitch: 17.5pt, after: 10pt) }
  if available(content("abstract-en")) { strip([#strong[Abstract: ]#content("abstract-en")], face: latin-serif, size: 11pt, pitch: 16.5pt) }
  if meta.keywords_en_list.len() > 0 { strip([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], face: latin-serif, size: 11pt, pitch: 16.5pt, after: 10pt) }
  set heading(numbering: (..numbers) => {
    let ns = numbers.pos()
    if ns.len() == 1 { numbering("一、",ns.first()) }
    else if ns.len() == 2 { numbering("（一）",ns.last()) }
    else if ns.len() == 3 { numbering("1.",ns.last()) }
    else { numbering("（1）",ns.last()) }
  })
  show heading: set text(font: zh-strong, size: 14pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading:set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  show heading:set block(above:3.5pt,below:3.5pt,sticky:true)
  set figure(numbering: "1")
  show figure:set block(above: 8pt, below: 8pt)
  show figure.where(kind:image):set figure(supplement: [图])
  show figure.where(kind:table):set figure(supplement: [表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(center)
  set figure.caption(separator:h(1em))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)", number-align:end)
  content("body")
  if available(content("appendix")) {
    {
      let ap-content=content("appendix")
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
  if available(data("ai_declaration")) {
    heading(numbering:none)[AI使用声明]
    data("ai_declaration")
  }
  if visible and available(content("acknowledgements")) {
    heading(numbering:none)[致谢]
    content("acknowledgements")
  }
  // Automatic source information is printed in the native in-page notes.
  // Preserve a separately supplied manual list without reprinting automatic entries.
  if available(content("bib_manual")) {
    heading(numbering:none)[参考文献]
    content("bib_manual")
  }
}
