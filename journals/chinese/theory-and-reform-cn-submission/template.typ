#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let get(k, d: "") = meta.at(k, default: d)
  let slot(k) = slots.at(k, default: none)
  let ok(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let au = if named { meta.authors } else { () }
  let units = au.map(a => a.at("affiliation_list", default: ())).flatten().map(u => u.name).filter(ok).dedup()
  let notes = ()
  if named {
    if ok(get("funding")) { notes.push([基金项目：#get("funding")]) }
    if ok(get("author_bio")) {
      notes.push([作者简介：#get("author_bio")])
    } else if au.len() > 0 {
      let identities = au.map(a => {
        let aff = a.at("affiliation_list", default: ()).map(u => u.name).filter(ok).dedup()
        [#a.name#if aff.len() > 0 {[，#aff.join("、")]}]
      })
      notes.push([作者简介：#identities.join("；")])
    }
    if ok(get("contact")) { notes.push([联系信息：#get("contact")]) }
  }
  set footnote.entry(separator: line(length: 38%, stroke: 0.45pt), indent: 0pt, clearance: 9pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set document(title: meta.title, author: au.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: center+bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 7pt, spacing: 7pt, justify: true)
  let row(c, size: 12pt, font: zh-serif, weight: "regular", at: left, pitch: 19pt, after: 6pt, sticky: false) = block(width: 100%, above: 0pt, below: after, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: 1em, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: at == left)
    align(at,c)
  })
  let codes = ()
  if ok(get("clc")) { codes.push([【中图分类号】#get("clc")]) }
  if ok(get("document_code")) { codes.push([【文献标识码】#get("document_code")]) }
  if ok(get("article_number")) { codes.push([【文章编号】#get("article_number")]) }
  if ok(get("publication_doi")) { codes.push([DOI：#get("publication_doi")]) }
  if codes.len() > 0 { row(codes.join(h(1em)), size: 9pt, pitch: 14pt) }
  row(meta.title, font: zh-strong, size: 20pt, weight: "bold", at: center, pitch: 28pt, after: 12pt, sticky: true)
  if notes.len() > 0 { footnote(numbering: _ => [], notes.join(linebreak())) }
  if au.len() > 0 { row(au.map(a => a.name).join("　"), at: center, pitch: 19pt, after: 12pt) }
  if ok(slot("abstract")) {
    block(width: 100%, inset: (left: 1em, right: 1em), row([#strong[摘　要：]#slot("abstract")], size: 10.5pt, pitch: 16pt))
  }
  if meta.keywords_list.len() > 0 {
    block(width: 100%, inset: (left: 1em,right:1em), row([#strong[关键词：]#meta.keywords_list.join("；")], size: 10.5pt, pitch:16pt))
  }
  v(10pt)
  set heading(numbering: (..nums) => {
    let a = nums.pos()
    let first = a.first() - if get("intro_heading", d: "normal") == "intro" {1} else {0}
    if a.len() == 1 {
      if first == 0 { [] } else { numbering("一、",first) }
    } else if a.len() == 2 { numbering("（一）",a.last()) }
    else if a.len() == 3 { numbering("1.",a.last()) }
    else { numbering("（1）",a.last()) }
  })
  show heading: set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
  show heading: set block(above: 7pt, below: 7pt, sticky: true)
  show heading.where(level: 1): it => {
    if it.body == [结语] or it.body == [结论] { align(left,it.body) }
    else { align(center,it) }
  }
  show heading.where(level: 2): it => block(inset: (left: 2em), it)
  set figure(numbering: "1")
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(1em))
  show figure.caption: set text(size:10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  show figure.caption: set align(center)
  show table.cell: set text(size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)
  show: oni-caption-en-above
  slot("body")
  if named and ok(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if ok(slot("appendix")) {
    let appendix-content = slot("appendix")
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
  if ok(slot("bib_manual")) {
    heading(numbering:none)[参考文献]
    slot("bib_manual")
  }
  if ok(get("title_en")) {
    v(8pt)
    row(get("title_en"), font: latin-serif, size: 15pt, weight: "bold", at:center, pitch:21pt, after:6pt, sticky:true)
  }
  let en-au = au.filter(a => ok(a.at("name_en", default: "")))
  if en-au.len() > 0 { row(en-au.map(a => a.name_en).join(", "), font: latin-serif, at:center, sticky:true) }
  if ok(slot("abstract-en")) { row([#strong[Abstract: ]#slot("abstract-en")], font: latin-serif, size:10.5pt, pitch:16pt) }
  if meta.keywords_en_list.len() > 0 {
    row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif, size:10.5pt, pitch:16pt)
  }
}
