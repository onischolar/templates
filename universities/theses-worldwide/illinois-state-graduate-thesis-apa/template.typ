#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show raw: set text(font: mono-stack, size: .9em)
  show raw.where(block: true): oni-raw-block
  let m(k, d: "") = { let v = meta.at(k, default: d); if v == none { d } else { v } }
  let s(k, d: []) = { let v = slots.at(k, default: d); if v == none { d } else { v } }
  let blind = m("is_blind", d: false)
  let a = if blind { () } else { m("authors", d: ()).map(x => x.at("name", default: "")).filter(x => x != "") }
  let name = a.join(", ")
  let title = m("title")
  let kind = if m("kind", d: "dissertation") == "thesis" { "Thesis" } else { "Dissertation" }
  let db = 15.6pt
  let sg = 1.8pt
  let flat(c) = { set par(first-line-indent: 0pt, justify: false); c }
  let single(c) = { set par(first-line-indent: 0pt, leading: sg + .8pt, spacing: sg + .8pt, justify: false); c }
  let mid(c) = align(center, flat(c))
  let cut() = pagebreak(weak: true)
  let row(c, a: center) = block(width: 100%, above: 0pt, below: 0pt, align(a, flat(c)))
  let pro(t, listed: false, source:none) = mid(preserve-heading(source,heading(level: 1, numbering: none, outlined: listed, t)))
  let title-lines = context {
    let words = upper(title).split(" ").filter(x => x != "")
    let width(t) = measure(box(t)).width
    let options(done, i, n, limit) = if n == 1 {
      let z = words.slice(i).join(" ")
      if z != "" and width(z) <= limit { (done + (z,),) } else { () }
    } else {
      let pass = ()
      for j in range(i + 1, words.len() - n + 2) {
        let line = words.slice(i, j).join(" ")
        let w = width(line)
        if w <= limit { pass += options(done + (line,), j, n - 1, w) }
      }
      pass
    }
    let chosen = ()
    for count in range(1, calc.min(4, words.len()) + 1) {
      if chosen.len() == 0 {
        let valid = options((), 0, count, 468pt)
        if valid.len() > 0 { chosen = valid.sorted(key: x => -width(x.last())/1pt).first() }
      }
    }
    if chosen.len() > 0 { chosen.join(linebreak()) } else { upper(title) }
  }
  let two() = {
    row(title-lines)
    v(71.6pt)
    row(if name not in (none, "") { upper(name) } else { box(height: 12pt) })
  }
  let last = <isu-last>
  let ack = <isu-ack>
  let tbl = <isu-tables>
  let figs = <isu-figures>
  let start-app = <isu-appendices-start>
  set document(title: title, author: a)
  set text(font: latin-serif, size: 12pt, lang: "en", fill: black, top-edge: 11.2pt, bottom-edge: .8pt)
  set par(leading: db + .8pt, spacing: db + .8pt, first-line-indent: (amount: .5in, all: true), justify: false)
  set page(paper: "us-letter", margin: 1in, header: none, footer: none)
  show heading: set text(size: 12pt, weight: "regular")
  show heading.where(level: 1): set par(first-line-indent: 0pt)
  show heading.where(level: 2): set par(first-line-indent: 0pt)
  show heading.where(level: 3): set par(first-line-indent: 0pt)
  show heading.where(level: 4): set par(first-line-indent: 0pt)
  show heading.where(level: 1): set block(above: db + .8pt, below: db + .8pt, sticky: true)
  show heading.where(level: 2): set block(above: db + .8pt, below: db + .8pt, sticky: true)
  show heading.where(level: 3): set block(above: db + .8pt, below: db + .8pt, sticky: true)
  show heading.where(level: 4): set block(above: db + .8pt, below: db + .8pt, sticky: true)
  show link: set text(fill: black)
  two(); v(db + .8pt)
  row(context {
    let e = query(last).last(default: none)
    if e != none { [#counter(page).at(e.location()).first() Pages] }
  }, a: left)
  v(db + .8pt); s("abstract")
  let keys = m("keywords_list", d: ())
  if keys.len() > 0 { v(27.6pt); flat([KEYWORDS: #keys.sorted(key: lower).join(", ")]) }
  cut()
  two(); v(1fr)
  single({
    mid([A #kind Submitted in Partial\ Fulfillment of the Requirements\ for the Degree of])
    v(db + .8pt); row(upper(m("degree"))); v(db + .8pt); row(m("department")); v(db + .8pt); row([ILLINOIS STATE UNIVERSITY]); v(db + .8pt); row(str(m("year")))
  })
  v(29.6pt); cut()
  if not blind and name not in (none, "") { row([© #m("year") #name]); cut() }
  two(); v(1fr)
  {
    let chair = if blind { "" } else { m("chair") }
    let members = if blind { () } else { m("committee").split("\n").filter(x => x != "") }
    let people = if chair != "" { (chair + ", Chair",) + members } else { members }
    if people.len() > 0 {
      pad(left: 3.5in, block(width: 100%, {
        row([COMMITTEE MEMBERS:], a: left)
        for x in people { v(db + .8pt); row(single(x), a: left) }
      }))
    }
  }
  v(29.6pt); cut()
  let fol(style) = context align(center, counter(page).display(style))
  set page(numbering: "i", footer: fol("i"), footer-descent: 22.2pt)
  counter(page).update(1)
  if not blind and s("acknowledgements") != [] {
    [#metadata(none)#ack]; pro([ACKNOWLEDGMENTS]); s("acknowledgements")
    if m("initials") != "" { row(m("initials"), a: right) }
    cut()
  }
  let tocrow(c, p, leftin: 0pt, space: 0pt) = block(width: 100%, above: space, below: 0pt, single(pad(left: leftin, [#c #box(width: 1fr) #p])))
  pro([CONTENTS]); row([Page], a: right)
  context {
    let first = true
    for (mark, c) in ((ack, [ACKNOWLEDGMENTS]), (tbl, [TABLES]), (figs, [FIGURES])) {
      let x = query(mark).first(default: none)
      if x != none {
        let loc = x.location()
        tocrow(link(loc, c), numbering("i", counter(page).at(loc).first()), space: if first { 16.4pt } else { 26.6pt })
        first = false
      }
    }
    for e in query(heading.where(outlined: true)) {
      let loc = e.location()
      tocrow(link(loc, e.body), str(counter(page).at(loc).first()), leftin: if e.level == 1 { 0pt } else { 36pt * (e.level - 1) }, space: if first { 16.4pt } else if e.level == 1 { 26.6pt } else { 16.4pt })
      first = false
    }
  }
  let list(kind, mark, title, leftlabel) = context {
    let marker = query(start-app).first(default: none)
    let sel = figure.where(kind: kind)
    let items = query(if marker == none { sel } else { sel.before(marker.location()) }).filter(x => x.caption != none and x.outlined)
    if items.len() > 0 {
      cut(); [#metadata(none)#mark]; pro(title)
      tocrow(leftlabel, [Page])
      for x in items {
        let loc = x.location()
        let n = numbering(x.numbering, ..counter(sel).at(loc))
        tocrow(link(loc, [#n #h(1.25em) #x.caption.body]), str(counter(page).at(loc).first()), space: db)
      }
    }
  }
  list(table, tbl, [TABLES], [Table]); list(image, figs, [FIGURES], [Figure]); cut()
  set page(numbering: "1", footer: fol("1"), footer-descent: 22.2pt)
  counter(page).update(1)
  let chapter-title(c,source:none) = { cut(); pro(c, listed: true,source:source) }
  let ishead(x) = x.func() == heading
  let level(x) = if ishead(x) {
    let l = x.fields().at("level", default: auto)
    if l == auto { x.fields().at("depth", default: 1) } else { l }
  } else { 0 }
  let nodes(c) = if c.has("children") { c.children } else { (c,) }
  show heading.where(level: 2): it => align(center, it)
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(weight: "bold")
  show heading.where(level: 4): set text(weight: "bold", style: "italic")
  let ending(c) = if c.fields().at("text", default: "").ends-with(".") {c} else {[#c.]}
  show heading.where(level: 5): h => {strong(ending(h.body)); text(weight: "regular")[ ]}
  show heading.where(level: 6): h => {strong(emph(ending(h.body))); text(weight: "regular")[ ]}
  show ref: r => if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)} else {r}
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption: e => context block(width: 100%, above: 0pt, below: 0pt, sticky: true, align(left, flat({
    strong([#e.supplement #e.counter.display(e.numbering)]); linebreak(); emph(e.body)
  })))
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { set block(above: gap, below: gap);it }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  set table(align: left + top, inset: (x: .7em, y: .35em), stroke: none)
  show table.cell: set par(first-line-indent: 0pt, leading: sg + .8pt, spacing: sg + .8pt)
  let format-blocks(raw, appendix: false) = {
    let original = nodes(oni-run-in-headings(raw, levels: (5,6)))
    let first=if appendix{original.position(x=>level(x)==1)}else{none}
    let xs=if first==none{original}else{
      let prefix=original.slice(0,first);let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      (if anchored{(anchor,)}else{()})+(original.at(first),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(first+1)
    }
    let beginning = 0
    let cursor = 0
    if appendix and not xs.any(x => level(x) == 1) {
      beginning = 1
      chapter-title([APPENDIX A])
      counter(figure.where(kind: image)).update(0); counter(figure.where(kind: table)).update(0); counter(math.equation).update(0)
    }
    while cursor < xs.len() {
      let x = xs.at(cursor)
      cursor += 1
      let l = level(x)
      if l == 1 {
        beginning += 1
        chapter-title(if appendix { [APPENDIX #numbering("A", beginning): #upper(x.body)] } else { [CHAPTER #numbering("I", beginning): #upper(x.body)] },source:x)
        if appendix {
          counter(figure.where(kind: image)).update(0); counter(figure.where(kind: table)).update(0); counter(math.equation).update(0)
        }
      } else {
        let k = calc.max(1, beginning)
        set figure(numbering: if appendix { j => numbering("A-1", k, j) } else { "1" })
        set math.equation(numbering: if appendix { j => [(#numbering("A-1", k, j))] } else { "(1)" })
        x
      }
    }
  }
  show figure.where(kind: table): f => context {
    let parts = f.body.fields().at("children", default: (f.body,))
    let t = parts.first()
    let hd = t.fields().at("children", default: ()).first(default: none)
    if f.caption == none or hd == none or hd.func() != table.header or t.children.any(x => x.func() == table.footer) { f }
    else {
      let args = t.fields()
      let source-rows = args.remove("children")
      let n = t.columns.len()
      let equal = t.columns.all(x => x == auto)
      let available = 468pt
      let w = if equal { available } else { measure(t, width: available).width }
      let width-plan = if equal { range(n).map(_ => 1fr) } else { t.columns }
      let header-cells = hd.children.filter(x => x.func() not in (table.hline, table.vline)).map(x => {
        let a = x.fields()
        let b = if x.func() == table.cell { a.at("body", default: []) } else { x }
        grid.cell(colspan: a.at("colspan", default: 1), single(b))
      })
      let header-height = measure(grid(columns: width-plan, inset: (x: .7em, y: 0pt), ..header-cells), width: w).height
      let tall = measure(t, width: available).height + 58pt > 648pt
      let token = ("isu-table-end", f.location())
      let first-token = ("isu-table-start", f.location())
      show table.cell: cell => context {
        let header = cell.y == 0
        let first = query(metadata).find(x => x.value == first-token)
        let continued = tall and header and first != none and here().page() > first.location().page()
        let repeat-caption = if continued {
          let id = numbering(f.numbering, ..f.caption.counter.at(f.location()))
          block(width: w, above: 0pt, below: 0pt, single([Table #id, Continued]))
        } else { [] }
        let extra = if continued { measure(repeat-caption, width: w).height + 8pt } else { 0pt }
        if header {
          block(width: if equal { w * cell.colspan / n } else { auto }, above: 0pt, below: 0pt, {
            if cell.x == 0 {
              if continued { place(top + left, pdf.artifact(repeat-caption)) }
              place(top + left, dy: extra, line(length: w, stroke: .8pt))
              place(top + left, dy: extra + header-height + 8.4pt, line(length: w, stroke: .5pt))
            }
            if continued { v(extra, weak: false) }
            single(cell)
          })
        } else { cell }
      }
      let close = table.footer(repeat: true, table.cell(colspan: n, inset: 0pt, context {
        let end = query(metadata).find(x => x.value == token)
        block(width: 100%, height: 16pt, above: 0pt, below: 0pt, {
          if tall and (end == none or here().page() < end.location().page()) {
            align(left, pdf.artifact(single([(Table Continues)])))
          } else {
            place(top + left, pdf.artifact(line(length: 100%, stroke: .8pt)))
          }
        })
      }))
      // The original figure retains the target, counter, and caption; emit exactly one native
      // table with a repeating footer here rather than recursively rewriting a table element.
      args.insert("stroke", none)
      let replacement = table(..args, ..source-rows, close)

      block(width: 100%, breakable: tall, {
        block(width: 100%, above: 0pt, below: 0pt, sticky: true, {
          [#metadata(first-token)]
          f.caption
        })
        v(8pt)
        replacement
        [#metadata(token)]
        parts.slice(1).join()
      })
    }
  }
  format-blocks(s("body"))
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    chapter-title([REFERENCES])
    render-bib(s("bibliography"), size: 12pt, leading: db + .8pt, entry-spacing: db + .8pt, hanging-indent: 36pt)
  }
  if s("appendix") != [] {
    cut(); [#metadata(none)#start-app]
    format-blocks(s("appendix"), appendix: true)
  }
  [#metadata(none)#last]
}
