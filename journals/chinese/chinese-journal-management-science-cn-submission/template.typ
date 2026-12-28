#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k) = meta.at(k, default: "")
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let cn = zh-serif + latin-serif
  let black = zh-sans + latin-sans
  let registry = meta.at("affiliations", default: ()).filter(a => not repr(a).starts-with("\"")).map(a => a.name)
  let split-units(value) = {
    if value == "" { () }
    else if value in registry { (value,) }
    else {
      let first = registry.sorted(key: u => 0 - u.len()).find(u => value.starts-with(u + ", "))
      if first != none { (first,) + split-units(value.slice(first.len() + 2)) }
      else { value.split(regex("\s*[;；]\s*")).filter(u => u != "") }
    }
  }
  let units-of(a) = a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let units = authors.map(units-of).flatten().dedup()
  let mark(a) = {
    let nums = units-of(a).map(u => str(units.position(x => x == u) + 1))
    if nums.len() > 0 and units.len() > 1 { super(nums.join(",")) }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", columns: 2, margin: (x: 21mm, top: 24mm, bottom: 25mm))
  set text(font: cn, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 5pt, spacing: 5pt, first-line-indent: (amount: 2em, all: true))
  let centered(value, face: cn, size: 10.5pt, weight: "regular") = align(center, {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    text(font: face, size: size, weight: weight, value)
  })
  let pair(label, value) = if value != "" { [#strong(label)#value] }
  let front = {
  centered(meta.title, size: 22pt)
  if authors.len() > 0 {
    v(8pt)
    centered(authors.map(a => [#a.name#mark(a)]).join([，]), size: 14pt, face: zh-kai + latin-serif)
  }
  if units.len() > 0 {
    let numbered = units.enumerate().map(((i, u)) => [#if units.len() > 1 { str(i + 1) + ". " }#u])
    centered([（#numbered.join([；])）], face: zh-fangsong + latin-serif)
  }
  if "abstract" in slots {
    block(above: 8pt, {
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
      [#strong[摘　要：]#slots.abstract]
    })
  }
  if meta.keywords_list.len() > 0 or field("clc") != "" or field("doc_code") != "" {
    block({
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
      if meta.keywords_list.len() > 0 { pair([关键词：], meta.keywords_list.join("；")); parbreak() }
      pair([中图分类号：], field("clc"))
      if field("clc") != "" and field("doc_code") != "" { h(2em) }
      pair([文献标识码：], field("doc_code"))
    })
  }
  }
  place(top, scope: "parent", float: true, clearance: 4pt, block(width: 100%, front))
  set heading(numbering: (..v) => {
    let n = v.pos()
    if n.len() <= 3 { numbering("1.1", ..n) } else { numbering("（1）", n.last()) }
  })
  show heading: set text(font: black, size: 14pt)
  show heading: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 3.5pt, justify: false)
  show heading: set block(above: 8pt, below: 5pt, sticky: true)
  show heading.where(level: 3): set text(size: 10.5pt, weight: "bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 10.5pt, weight: "regular")
  set math.equation(numbering: "（1）", number-align: right)
  set figure.caption(separator: h(.6em))
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set text(size: 9pt)
  show table: set text(size: 9pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show footnote.entry: set text(size: 9pt, font: cn)
  let foot-info = (
    pair([基金项目：], field("funding")),
    pair([通讯作者简介：], field("correspondence_bio")),
    pair([通讯地址与电话：], field("correspondence_postal")),
    pair([E-mail：], field("author_email")),
  ).filter(v => v != none)
  if not blind and foot-info.len() > 0 {
    place(bottom + left, float: true, clearance: 5pt, block(width: 100%, {
      set text(font: cn, size: 9pt)
      set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      line(length: 35mm, stroke: .4pt)
      foot-info.join(linebreak())
    }))
  }
    slots.body
    if not blind and "acknowledgements" in slots {
      heading(numbering: none)[致谢]
      slots.acknowledgements
    }
    if slots.bibliography not in (none,[],[ ]) {
      heading(numbering: none)[参考文献]
      set par(justify: false)
      render-bib(slots.bibliography, size: 9pt, leading: 3.5pt, entry-spacing: 3.5pt, hanging-indent: 10pt)
    }
  if "abstract-en" in slots {
    place(bottom, scope: "parent", float: true, clearance: 8pt, block(width: 100%, {
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
      if field("title_en") != "" { centered(field("title_en"), face: black, weight: "bold") }
      if not blind {
        if field("authors_en") != "" {
          let roman = field("authors_en").split(regex("\s*[;；]\s*")).filter(x => x != "")
          let roman-text = roman.enumerate().map(((i, name)) => {
            let a = authors.at(i, default: none)
            [#name#if a != none and roman.len() == authors.len() { mark(a) }]
          }).join(", ")
          centered(roman-text, face: latin-serif, size: 9pt)
        }
        let structured=units.map(u=>authors.map(a=>a.at("affiliation_list",default:()).filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).find(x=>x!="")).find(x=>x not in (none,"")))
        if structured.any(x=>x!=none) or field("affiliations_en")!="" {
          let aff=if structured.any(x=>x!=none){structured.enumerate().map(((i,x))=>if x==none{field("affiliations_en").split("\n").at(i,default:"")}else{x})}else{field("affiliations_en").split("\n").filter(x=>x!="").dedup()}
          let text-aff = aff.enumerate().map(((i,u)) => if aff.len() > 1 { str(i + 1) + ". " + u } else { u })
          centered(text-aff.join("; "), face: latin-serif, size: 9pt)
        }
      }
      text(font: latin-serif, lang: "en", [#strong[Abstract:] #slots.at("abstract-en")])
      if meta.keywords_en_list.len() > 0 {
        parbreak()
        text(font: latin-serif, lang: "en", [#strong[Key words:] #meta.keywords_en_list.join("; ")])
      }
    }))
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
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [（#app-item-number(n)）])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
}
