#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let valid(x) = x not in (none, "", [], [ ])
  let m(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let institutions = people.map(a => a.at("affiliation_list", default: ())).flatten()
  let labels = institutions.map(i => i.name).filter(valid).dedup()
  let name-with-number(a, english: false) = {
    let en = a.at("name_en", default: "")
    let indices = a.at("affiliation_list", default: ()).map(x => x.name).filter(x => x in labels).dedup()
    let numbers = indices.map(x => str(labels.position(y => y == x) + 1))
    let name = if english and valid(en) { en } else { a.name }
    [#name#if numbers.len()>0 { super(numbers.join(",")) }]
  }
  let units(english: false) = {
    let output = ()
    for (i,name) in labels.enumerate() {
      let item = institutions.find(x => x.name == name and valid(x.at("name_en", default: "")))
      let label = if english { if item != none { item.name_en } else { none } } else { name }
      if valid(label) { output.push([#(i+1). #label]) }
    }
    output
  }
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 62pt, top: 75pt, bottom: 65pt), numbering: "1", number-align: center+bottom)
  // The printed body in the 2026 issue uses a FangSong face.
  set text(font: zh-fangsong, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 4.2pt, spacing: 4.2pt, justify: true)
  let row(x, face: zh-serif, size: 10.5pt, weight: "regular", at: left, pitch: 14.7pt, gap: 5pt, sticky: false) = {
    block(width: 100%, above: 0pt, below: gap, sticky: sticky, {
      set text(font: face, weight: weight, size: size)
      set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: at == left)
      align(at,x)
    })
  }
  let frontcodes = ()
  if valid(m("article_number")) { frontcodes.push([文章编号：#m("article_number")]) }
  if valid(m("publication_doi")) { frontcodes.push([doi：#m("publication_doi")]) }
  if frontcodes.len()>0 { row(frontcodes.join(h(1em)), face: zh-strong, size: 8pt, pitch: 12pt, gap: 9pt) }
  let info = ()
  if named {
    let dates = ()
    if valid(m("received_date")) { dates.push([收稿日期：#m("received_date")]) }
    if valid(m("revised_date")) { dates.push([修回日期：#m("revised_date")]) }
    if dates.len()>0 { info.push(dates.join("；")) }
    for (k, label) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_info","通讯作者")) {
      if valid(m(k)) { info.push([#text(font: zh-strong)[#label：]#m(k)]) }
    }
  }
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  row([#meta.title#if info.len()>0 { footnote(numbering: _ => [\*], info.join(linebreak())) }], face: zh-strong, size: 20pt, pitch: 27pt, at: center, gap: 15pt, sticky: true)
  if people.len()>0 { row(people.map(a => name-with-number(a)).join("，"), size: 14pt, at: center, pitch: 19pt, gap: 2pt, sticky: labels.len()>0) }
  let cn = units()
  if cn.len()>0 { row([（#cn.join("；")）], size: 8pt, at: center, pitch: 12pt, gap: 8pt) }
  block(width: 100%, inset: (left: 24pt, right: 24pt), {
    if valid(slot("abstract")) {
      row([#text(font: zh-strong)[摘　要：]#slot("abstract")], size: 9pt, pitch: 13.2pt, gap: 2pt)
    }
    if meta.keywords_list.len()>0 { row([#text(font: zh-strong)[关键词：]#meta.keywords_list.join("；")], size: 9pt, pitch: 13.2pt, gap: 2pt) }
    let code = ()
    if valid(m("clc")) { code.push([#text(font:zh-strong)[中图分类号：]#m("clc")]) }
    if valid(m("document_code")) { code.push([#text(font:zh-strong)[文献标识码：]#m("document_code")]) }
    if code.len()>0 { row(code.join(h(1em)), size:9pt, pitch:13.2pt, gap:5pt) }
  })
  set heading(numbering: (..n) => {
    let a = n.pos()
    if a.len()<=3 { numbering("1.1.1", ..a) }
    else { numbering("(1)",a.last()) }
  })
  show heading: set text(font: zh-strong, size: 10.5pt)
  show heading.where(level: 1): set text(size: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 4.2pt, spacing: 4.2pt, justify: false)
  show heading: set block(above: 5pt, below: 5pt, sticky: true)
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
  show table.cell: set text(font: zh-serif, size: 8pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))

  slot("body")
  if valid(slot("appendix")) {
    {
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
    }
  }
  if named and valid(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if valid(slot("bibliography")) {
    v(7pt)
    row([参考文献], face: zh-strong, size: 10.5pt, at: center, pitch: 15pt, sticky: true)
    render-bib(slot("bibliography"), size: 8pt, leading: 4.2pt, entry-spacing: 4.2pt)
  }
  if valid(m("title_en")) {
    v(10pt)
    row(m("title_en"), face: latin-serif, size: 14pt, weight: "bold", pitch: 20pt, gap: 14pt, sticky: true)
  }
  if people.len()>0 { row(people.map(a => name-with-number(a, english: true)).join(", "), face: latin-serif, size: 12pt, pitch: 17pt, gap: 4pt) }
  let en = units(english: true)
  if en.len()>0 { row([(#en.join("; "))], face: latin-serif, size: 8pt, pitch: 12pt, gap: 10pt) }
  if valid(slot("abstract-en")) { row([#strong[Abstract:] #slot("abstract-en")], face: latin-serif, size: 10.5pt, pitch: 14.7pt) }
  if meta.keywords_en_list.len()>0 { row([#strong[Key words:] #meta.keywords_en_list.join("; ")], face: latin-serif, size: 10.5pt, pitch: 14.7pt) }
}
