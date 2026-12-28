#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k) = meta.at(k, default: "")
  let authors = if meta.is_blind { () } else { meta.authors }
  let cn = zh-serif + latin-serif
  let kai = zh-kai + latin-serif
  let hei = zh-sans + latin-serif
  let size = 10.5pt
  let pitch = 231mm / 39
  let gap = pitch - size
  let source(field-name, i) = field(field-name).split("\n").at(i - 1, default: "")
  let print-field(label, value) = if value != "" { [#strong(label)#value]; parbreak() }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", binding: left, margin: (inside: 33.5mm, outside: 27.5mm, top: 36mm, bottom: 30mm),
    header: context { counter(footnote).update(0) })
  set text(font: cn, size: size, lang: "zh", top-edge: size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), justify: true, leading: gap, spacing: gap)
  let fixed-line(value, face: cn, fs: size) = block(sticky: true, {
    set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
    text(font: face, size: fs, top-edge: fs, bottom-edge: 0pt, value)
  })
  let title() = align(center, fixed-line(strong(meta.title), face: hei, fs: 18pt))
  if not meta.is_blind and (authors.len() > 0 or ("author_bio", "correspondence", "authors_en", "funding").any(k => field(k) != "") or slots.at("acknowledgements", default: none) not in (none, [], [ ])) {
    title()
    v(pitch)
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    let au(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(v=>v not in ("",none)).dedup()
    let affiliations=authors.map(au).flatten().dedup()
    if affiliations.len() > 1 {
      let names = authors.map(a => {
        let ids=au(a).map(u=>str(affiliations.position(x=>x==u)+1))
        [#a.name#if ids.len()>0{super(ids.join(","))}]
      })
      print-field([作者：], names.join([，]))
    } else if authors.len() > 0 { print-field([作者：], authors.map(a => a.name).join("，")) }
    for (i, a) in affiliations.enumerate() {
      if affiliations.len() > 1 { [#(i+1). #a] } else { a }
      parbreak()
    }
    for a in authors {
      let email = a.at("email", default: "")
      if email != "" { print-field([#a.name：], link("mailto:" + email, email)) }
    }
    if field("author_bio") != "" { fixed-line([#strong[作者简介：]#field("author_bio")], face: kai); parbreak() }
    print-field([通讯方式：], field("correspondence"))
    print-field([英文作者及单位：], field("authors_en"))
    print-field([基金项目：], field("funding"))
    if "acknowledgements" in slots { [#strong[致谢：]#slots.acknowledgements] }
    pagebreak()
  }
  title()
  if "abstract" in slots {
    v(10 * pitch)
    fixed-line([#strong[内容提要：]#slots.abstract], face: kai)
  }
  if meta.keywords_list.len() > 0 {
    fixed-line([#strong[关 键 词：]#meta.keywords_list.join("  ")], face: kai)
  }
  if field("clc") != "" or field("document_code") != "" {
    fixed-line([
      #if field("clc") != "" [#text(font: hei)[中图分类号：]#text(font: kai, size: 9pt, field("clc"))]
      #if field("document_code") != "" [#h(2em)#text(font: hei)[文献标识码：]#text(font: kai, size: 9pt, field("document_code"))]
    ])
    v(2 * pitch)
  }
  set heading(numbering: (..v) => {
    let n = v.pos()
    numbering(("一、", "（一）", "1．", "（1）").at(calc.min(n.len(), 4) - 1), n.last())
  })
  show heading: x => context {
    let number = if x.numbering != none { counter(heading).display(x.numbering) }
    if x.level >= 3 {
      [#text(font: hei, weight: "bold", [#number#x.body])#h(.5em)]
    } else {
      let major = x.level == 1
      let copy = block(above: if major { pitch } else { gap }, below: if major { pitch } else { gap }, sticky: true, {
        set par(first-line-indent: 0pt, justify: false, leading: gap, spacing: gap)
        [#if not major {h(2em)}#text(font: hei, weight: "bold", [#number#x.body])]
      })
      if major { align(center, copy) } else { copy }
    }
  }
  let run(c) = {
    let after = false
    for x in c.at("children", default: (c,)) {
      if x.func() == heading and x.depth >= 3 { parbreak(); x; after = true }
      else if not after or x.func() not in (parbreak, linebreak) { x; after = false }
    }
  }
  set footnote(numbering: "①")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set math.equation(numbering: "（1）", number-align: right)
  set figure.caption(separator: h(.5em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: hei, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set table(stroke: (x: none, y: .45pt), inset: (x: 3pt, y: 2.5pt))
  show table: set text(size: 9pt)
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show figure: item => context {
    if item.kind == image or item.kind == table {
      let n = counter(figure.where(kind: item.kind)).at(item.location()).first()
      if item.kind == table {
        let units = source("table_units", n)
        show figure.caption.where(position: top): cap => if units != "" { [#cap#h(1em)#text(font: cn, size: 7.5pt, [单位：#units])] } else { cap }
        item
      } else { item }
      let label = source(if item.kind == table { "table_sources" } else { "figure_sources" }, n)
      if label != "" { fixed-line([资料来源：#label], fs: 7.5pt) }
    } else { item }
  }
  show figure.where(kind: image): set align(left)
  show figure.where(kind: table): set align(left)
  show figure.where(kind: image): set block(above: pitch, below: pitch)
  show figure.where(kind: table): set block(above: pitch, below: pitch, breakable: true)
  run(slots.body)
  if slots.bibliography not in (none,[]){
    block(above: 2 * pitch, sticky: true, text(font: hei, size: 7.5pt)[参考文献])
    set par(justify: false)
    render-bib(slots.bibliography, size: 7.5pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: 0pt)
  }
  if "abstract-en" in slots {
    block(above: 2 * pitch, {
      set text(font: latin-serif, lang: "en", size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 2pt)
      if field("title_en") != "" { align(center, text(size: 14pt, top-edge: 14pt, weight: "bold", field("title_en"))) }
      [#strong[Abstract:] #slots.at("abstract-en")]
      if meta.keywords_en_list.len() > 0 { parbreak(); [#strong[Keywords:] #meta.keywords_en_list.join(", ")] }
      if field("jel") != "" { parbreak(); [#strong[JEL:] #field("jel")] }
    })
  }
  if "appendix" in slots {
    let app-label = [附录]
    let app = slots.appendix
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(supplement: [附图], numbering: "1")
    show figure.where(kind: table): set figure(supplement: [附表], numbering: "1")
    show math.equation.where(block: true): set math.equation(numbering: n => [（#app-item-number(n)）])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    run(app)
  }
}
