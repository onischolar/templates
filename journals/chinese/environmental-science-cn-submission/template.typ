#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let cn = zh-serif + latin-serif
  let sans = zh-sans + latin-sans
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let get(k) = meta.at(k, default: "")
  let aff(a) = a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let units = authors.map(aff).flatten().dedup()
  let translated(u) = authors.map(a=>a.at("affiliation_list",default:()).filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).find(x=>x!="")).find(x=>x not in (none,""))
  let header-line(x, en: false, size: 12pt, bold: false) = block(width: 100%, sticky: true, above: 4pt, below: 4pt, align(center, {
    set text(font: if en { latin-serif } else { cn }, size: size, weight: if bold { "bold" } else { "regular" })
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    x
  }))
  let authors-line(en: false) = {
    let people = if en { authors.filter(a => a.at("name_en", default: "") != "") } else { authors }
    if people.len() > 0 {
      header-line(people.map(a => {
        let name = if en { a.name_en } else { a.name }
        let marks=aff(a).filter(u=>not en or translated(u)!=none).map(u=>str(units.position(x=>x==u)+1))
        [#name#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false) and a != authors.first() { super("*") }]
      }).join(if en { ", " } else { "，" }), en: en)
      let lines = ()
      for (i, u) in units.enumerate() {
        let shown = if en { translated(u) } else { u }
        if shown != none and shown != "" { lines.push([#str(i+1). #shown]) }
      }
      if lines.len() > 0 { header-line(if en { [(#lines.join("; "))] } else { [（#lines.join("；")）] }, en: en, size: 10.5pt) }
    }
  }
  let field(label, value, en: false) = block(width: 100%, above: 4pt, below: 4pt, {
    set text(font: if en { latin-serif } else { cn }, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt)
    strong(label) + value
  })
  let cap(x, en: false, note: false) = block(width: 100%, above: if note { 2pt } else { 3pt }, below: 2pt, align(center, {
    set text(font: if en { latin-serif } else if note { cn } else { sans }, size: 7.5pt)
    set par(first-line-indent: 0pt, leading: 2.5pt, spacing: 2.5pt, justify: false)
    x
  }))
  let extra(c, is-note, num, table-mode: false) = {
    set figure.caption(position: top)
    show block.where(above: .35em): b => if (b.body.func() == align) == is-note {
      if is-note { cap(b.body, note: true) }
      else { cap([#if table-mode [Table] else [Fig.] #num #b.body], en: true) }
    }
    c
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (x: 2.5cm, y: 2.5cm), header: none,
    footer: context align(center, text(font: latin-serif, size: 9pt, str(here().page()))))
  set text(font: cn, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: 6pt, spacing: 6pt, justify: true)
  set heading(numbering: (..args) => {
    let p = args.pos()
    if p.len() < 4 { p.map(str).join(".") }
    else if p.len() == 4 { numbering("（1）", p.last()) } else { numbering("①", p.last()) }
  })
  show heading: set text(font: sans, size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 10pt, below: 5pt)
  show heading.where(level: 4): set block(inset: (left: 24pt))
  show heading.where(level: 5): set block(inset: (left: 24pt))
  set math.equation(numbering: "(1)", number-align: right, supplement: [式])
  show regex("[!-~]{58,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  set figure.caption(separator: h(.45em))
  show figure.caption: set text(font: sans, size: 7.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2.5pt, spacing: 2.5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): f => context {
    let parts = f.body.at("children", default: ())
    block(breakable: true, above: 9pt, below: 9pt, if f.caption != none and parts.len() == 2 {
      let n = f.caption.counter.display(f.numbering)
      parts.first()
      block(breakable:block.breakable, {
        extra(parts.last(), true, n)
        cap([图 #n #f.caption.body])
        extra(parts.last(), false, n)
      })
    } else { f })
  }
  set table(stroke: none, inset: (x: 4pt, y: 3pt), align: center)
  show table: set text(font: cn, size: 7.5pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show table: t => {
    let h = t.children.at(0, default: none)
    if h != none and h.func() == table.header and not t.children.any(e => e.func() == table.hline) {
      block(breakable: true, table(columns: t.columns, align: t.align,
        table.header(table.hline(stroke: .8pt), ..h.children, table.hline(stroke: .4pt)),
        ..t.children.slice(1), table.hline(stroke: .8pt)))
    } else { t }
  }
  show figure.where(kind: table): f => context {
    let parts = f.body.at("children", default: ())
    block(breakable: true, above: 9pt, below: 9pt, if f.caption != none and parts.len() == 2 and parts.first().func() == table {
      let n = f.caption.counter.display(f.numbering)
      block(sticky: true, { cap([表 #n #f.caption.body]); extra(parts.last(), false, n, table-mode: true) })
      if parts.first().children.len()>1+parts.first().columns.len()*3{show block:set block(breakable:true);parts.first()}else{parts.first()}
      extra(parts.last(), true, n, table-mode: true)
    } else {
      let t=if f.body.func()==table{f.body}else{parts.find(x=>x.func()==table)}
      if t!=none and t.children.len()>1+t.columns.len()*3{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        show block:set block(breakable:true)
        f.body
      }else{f}
    })
  }
  show footnote.entry: set text(font: cn, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  let first-notes = ()
  for (label, key) in (([收稿日期：], "received"), ([修订日期：], "revised")) {
    if get(key) != "" { first-notes.push(label + get(key)) }
  }
  if named {
    if "funding" in slots { first-notes.push([基金项目：] + slots.funding) }
    else if get("funding") != "" { first-notes.push([基金项目：] + get("funding")) }
    if get("author_bio") != "" { first-notes.push([作者简介：] + get("author_bio")) }
    for a in authors {
      let address = a.at("email", default: "")
      if a.at("corresponding", default: false) and a != authors.first() and address != "" {
        first-notes.push([#text("*") 通讯联系人，E-mail：#link("mailto:" + address, address)])
      }
    }
  }
  header-line({
    meta.title
    if first-notes.len() > 0 { footnote(first-notes.join(linebreak()), numbering: _ => []) }
  }, size: 17pt, bold: true)
  counter(footnote).update(0)
  authors-line()
  if named and "author-notes" in slots { slots.at("author-notes") }
  if "abstract" in slots { field([摘要：], slots.abstract) }
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  if get("classification") != "" { field([中图分类号：], get("classification")) }
  field([文献标识码：], [A])
  if get("article_identifier") != "" { field([文章编号：], get("article_identifier")) }
  if get("title_en") != "" { header-line(get("title_en"), en: true, size: 15pt, bold: true) }
  authors-line(en: true)
  if "abstract-en" in slots { field([Abstract: ], slots.at("abstract-en"), en: true) }
  let keys = meta.at("keywords_en_list", default: ())
  if keys.len() > 0 { field([Keywords: ], keys.join("; "), en: true) }
  v(7pt)
  slots.body
  if "conclusion" in slots {
    {
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level: 1)[结论] }; section-content
  }
  }
  if named and "acknowledgements" in slots {
    heading(numbering: none)[致谢]
    slots.acknowledgements
  }
  if slots.bibliography not in (none,[],[ ]) {
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography, size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt)
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if "appendix" in slots { render-appendix(slots.appendix) }
}
