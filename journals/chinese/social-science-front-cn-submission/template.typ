#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let has(k) = part(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: 31.75mm, y: 25.4mm), numbering: "1")
  set text(font: zh-serif, size: 12pt, lang: "zh")
  set par(first-line-indent: (amount: 2em, all: true), leading: 6pt, spacing: 6pt, justify: true)
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and (l.dest in targets) { l.body } else { l }
  let centered(c, size: 12pt, font: zh-serif, weight: "regular") = block(width: 100%, above: 6pt, below: 6pt, sticky: true, align(center, {
    set text(font: font, size: size, weight: weight)
    set par(first-line-indent: 0pt, leading: 6pt, justify: false)
    c
  }))
  let front(c) = block(width: 100%, above: 6pt, below: 6pt, {
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: true)
    c
  })
  centered(meta.title, size: 18pt, weight: "bold")
  if val("title_en") != "" { centered(val("title_en"), font: latin-serif) }
  if people.len() > 0 {
    centered(people.map(a => a.name).join("　"))
    let all-units = people.map(a => a.affiliation_list.map(u => u.name)).flatten().filter(u => u != "").dedup()
    if all-units.len() > 0 { centered([( #all-units.join("；") )]) }
  }
  if has("abstract") { front([#strong[摘要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if has("abstract-en") { front([#strong[Abstract: ]#part("abstract-en")]) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")]) }
  if val("clc") != "" { front([#strong[中图分类号：]#val("clc")]) }
  let body = part("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = heads.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言])
  set heading(numbering: (..args) => {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 {
      if intro and n == 1 { [] }
      else { [#numbering("一", if intro { n - 1 } else { n })、] }
    }
    else if ns.len() == 2 { numbering("1.", n) }
    else if ns.len() == 3 { [(#n)] }
    else { numbering("a.", n) }
  })
  show heading.where(body: [结语]): set heading(numbering: none)
  show heading.where(body: [结论]): set heading(numbering: none)
  show heading: set text(font: zh-serif, size: 12pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(weight: "regular")
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, leading: 6pt, justify: false)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set text(font: zh-serif, size: 10pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  body
  if has("appendix") {
    let appendix-content = part("appendix")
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
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();bibliography}
  if not meta.is_blind {
    if val("author_bio") != "" { front([#strong[作者简介：]#val("author_bio")]) }
    if val("funding") != "" { front([#strong[基金项目：]#val("funding")]) }
    if has("acknowledgements") { front([#strong[致谢：]#part("acknowledgements")]) }
    let emails = people.map(a => a.at("email", default: "")).filter(e => e != "").dedup()
    if val("contact") != "" or emails.len() > 0 {
      pagebreak()
      centered([联系方式], size: 14pt, weight: "bold")
      if val("contact") != "" { front(val("contact")) }
      if emails.len() > 0 { front([电子邮箱：#emails.join("；")]) }
    }
  }
}
