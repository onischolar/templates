#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let cn = zh-serif + latin-serif
  let sans = zh-sans + latin-sans
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let get(k) = meta.at(k, default: "")
  let aff(a) = a.affiliation_list.map(u=>u.name).filter(x=>x!="")
  let units = authors.map(aff).flatten().dedup()
  let registry = authors.map(a=>a.affiliation_list).flatten()
  let shown-en(u)=registry.find(x=>x.name==u and x.at("name_en",default:"")!="")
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
        let marks = aff(a).filter(u=>not en or shown-en(u)!=none).dedup().map(u=>str(units.position(x=>x==u)+1))
        [#name#if marks.len()>0 { super(marks.join(",")) }#if a.at("corresponding",default:false) { super("*") }]
      }).join(if en { ", " } else { "，" }), en: en)
      let lines = ()
      for (i, u) in units.enumerate() {
        let translated=shown-en(u)
        let shown = if en { if translated==none { "" } else { translated.name_en } } else { u }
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
    set text(font: if en { latin-sans } else { cn }, size: 8pt)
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
  let journal-panels(media) = if media.func() == grid {
      let g = media
      let cells = g.children.enumerate().map(((i, cell)) => {
        block(width: 100%, {
          show block.where(above: .35em): b => {
            let items = b.body.at("children", default: (b.body,))
            let first = items.first().at("text", default: "")
            if regex("^\\([a-z]\\)$") in first { block(above: .35em, items.slice(1).join()) } else { b }
          }
          cell
          place(top + left, dx: 2pt, dy: 2pt, box(fill: white, inset: 1pt, text(font: latin-sans, size: 10pt, weight: "bold", numbering("A", i + 1))))
        })
      })
      grid(columns: g.columns, column-gutter: g.at("column-gutter", default: 1em), row-gutter: g.at("row-gutter", default: 1em), ..cells)
  } else { media }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 3cm, header: none,
    footer: context align(center, text(font: latin-serif, size: 9pt, str(here().page()))))
  set text(font: cn, size: 11pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 22pt, all: true), leading: 5.5pt, spacing: 5.5pt, justify: true)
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
  show figure.caption: set text(font: sans, size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2.5pt, spacing: 2.5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): f => context {
    let parts = f.body.at("children", default: ())
    block(breakable: true, above: 9pt, below: 9pt, if f.caption != none and parts.len() == 2 {
      let n = f.caption.counter.display(f.numbering)
      let media = parts.first()
      if media.func() == grid { journal-panels(media) } else { block(sticky: true, media) }
      block(breakable:block.breakable, {
        cap([图 #n #f.caption.body])
        extra(parts.last(), false, n)
        extra(parts.last(), true, n)
      })
    } else { f })
  }
  set table(stroke: none, inset: (x: 4pt, y: 3pt), align: center)
  show table: set text(font: latin-sans, size: 8pt)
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
      parts.first()
      extra(parts.last(), true, n, table-mode: true)
    } else { f })
  }
  show footnote.entry: set text(font: cn, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  let first-notes = ()
  if named {
    if "funding" in slots { first-notes.push([基金项目：] + slots.funding) }
    else if get("funding") != "" { first-notes.push([基金项目：] + get("funding")) }
    for a in authors {
      let address = a.at("email", default: "")
      if a.at("corresponding", default: false) and address != "" {
        first-notes.push([#text("*") 通讯作者：#link("mailto:" + address, address)])
      }
    }
  }
  header-line(meta.title, size: 17pt, bold: true)
  authors-line()
  if "abstract" in slots { field([摘要：], slots.abstract) }
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  if first-notes.len() > 0 {
    align(left, footnote(first-notes.join(linebreak()), numbering: _ => []))
    counter(footnote).update(0)
  }
  v(7pt)
  slots.body
  if "conclusion" in slots {
    heading(level: 1)[讨论]
    slots.conclusion
  }
  if named and "acknowledgements" in slots {
    heading(numbering: none)[致谢]
    slots.acknowledgements
  }
  if named and ("author-contributions" in slots or get("contributions") != "") {
    heading(numbering: none)[作者贡献声明]
    if "author-contributions" in slots { slots.at("author-contributions") } else { get("contributions") }
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography, size: 10.5pt, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 1em)
  }
  if get("title_en") != "" { header-line(get("title_en"), en: true, size: 15pt, bold: true) }
  authors-line(en: true)
  let structured = (("INTRODUCTION", "en_intro"), ("RATIONALE", "en_rationale"), ("RESULTS", "en_results"), ("CONCLUSION", "en_conclusion"))
  if structured.any(pair => get(pair.last()) != "") {
    for (section, key) in structured { if get(key) != "" { field([#section: ], get(key), en: true) } }
  } else if "abstract-en" in slots { field([Abstract: ], slots.at("abstract-en"), en: true) }
  let keys = meta.at("keywords_en_list", default: ())
  if keys.len() > 0 { field([Keywords: ], keys.join("; "), en: true) }
  if named and ("author-notes" in slots or get("team_profile") != "") {
    heading(numbering: none)[通讯作者／团队简介]
    if "author-notes" in slots { slots.at("author-notes") } else { get("team_profile") }
  }
  if "appendix" in slots {
    render-appendix(slots.appendix)
  }
}
