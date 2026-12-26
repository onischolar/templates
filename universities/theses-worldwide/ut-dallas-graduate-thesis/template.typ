#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show: oni-academic-defaults
  let m(k, d: "") = { let x = meta.at(k, default: d); if x == none { d } else { x } }
  let s(k) = slots.at(k, default: [])
  let blind = m("is_blind", d: false)
  let names = if blind { () } else { m("authors", d: ()).map(a => a.name) }
  let who = names.join(", ")
  let degree = m("degree")
  let form = if m("kind", d: "dissertation") == "thesis" { "THESIS" } else { "DISSERTATION" }
  let title = m("title")
  let conferred = m("conferred")
  let year = conferred.split(" ").last(default: "")
  let advisor = if blind { "" } else { m("advisor") }
  let cm = if blind { () } else { m("committee").split(";").map(str.trim).filter(x => x != "") }
  let suffix = if m("previous_degrees") == "" { "" } else { ", " + m("previous_degrees") }
  let sm = 13.8pt
  let db = 27.6pt
  let pitch = if m("line_spacing") == "one-half" { 20.7pt } else { db }
  let rules = (top: 90pt, bottom: 90pt, left: 90pt, right: 54pt)
  let flip() = pagebreak(weak: true)
  let plain(c) = { set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: 0pt); c }
  let single(c) = { set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt); c }
  let row(c) = block(width: 100%, above: 0pt, below: 0pt, align(center, single(c)))
  let seq(gap, ..rows) = { for (i, a) in rows.pos().enumerate() { if i > 0 { v(gap - 12pt) }; row(a) } }
  let footer(fmt) = context align(center, move(dy: 21pt, box(counter(page).display(fmt))))
  let pyramid(t) = context {
    let w = upper(t).split(" ").filter(x => x != "")
    let all = w.join(" ")
    let width(z) = measure(box(z)).width
    let maxw = 449pt
    let marker = w.position(x => x.ends-with(":"))
    let lo = if marker != none and marker + 1 < w.len() and width(w.slice(0, marker + 1).join(" ")) <= maxw { marker + 1 } else { none }
    if lo == none and width(all) <= maxw { row(all) }
    else {
      let opts = range(1, w.len()).filter(i => (lo == none or i == lo) and width(w.slice(0, i).join(" ")) <= maxw and width(w.slice(i).join(" ")) <= maxw)
      let best = opts.sorted(key: i => {
        let a = width(w.slice(0, i).join(" ")); let b = width(w.slice(i).join(" "))
        calc.abs((a - b) / 1pt) + if a < b { 1000 } else { 0 }
      }).first(default: none)
      if best != none { seq(db, w.slice(0, best).join(" "), w.slice(best).join(" ")) }
      else { align(center, block(width: maxw, above: 0pt, below: 0pt, plain(all))) }
    }
  }
  set document(title: title, author: names)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: (amount: 36pt, all: true), justify: false)
  set page(paper: "us-letter", margin: rules, header: none, footer: none)
  show link: set text(fill: black)
  show heading: set text(size: 12pt)
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 15.6pt, below: 15.6pt, sticky: true)
  let section(c, listed: true, bold: false, source:none) = align(center, preserve-heading(source, heading(level: 1, numbering: none, outlined: listed, text(weight: if bold { "bold" } else { "regular" }, c))))
  pyramid(title)
  if who not in (none, "") { v(29.4pt); row([by]); v(29.4pt); row(who) }
  if cm.len() > 0 {
    context {
      let band = 258pt
      let committee-row(n) = block(width: 100%, above: 0pt, below: 0pt, single(n))
      let roster = cm.enumerate().map(((i, a)) => if i == 0 and not lower(a).contains("chair") { a + ", Chair" } else { a })
      let heights = roster.map(x => measure(block(width: band, above: 0pt, below: 0pt, committee-row(x))).height)
      let title-extra = calc.max(0pt, measure(block(width: 468pt, pyramid(title))).height - 39.6pt)
      let cover-extra = if who in (none, "") { 0pt } else { calc.max(0pt, measure(block(width: 468pt, row(who))).height - 12pt) }
      let gap = calc.max(22pt, 69pt - calc.max(0, roster.len() - 4) * 12pt)
      v(calc.max(15pt, 152.4pt - calc.max(0pt, gap * (roster.len() - 1) - 207pt) - title-extra - cover-extra - calc.max(0pt, heights.sum() - 12pt * roster.len())))
      pad(left: 211.6pt, {
        set align(left)
        committee-row([APPROVED BY SUPERVISORY COMMITTEE:])
        v(gap - 17.8pt)
        for (i, a) in roster.enumerate() {
          if i > 0 { v(calc.max(12pt, gap - heights.at(i - 1) - 5.8pt)) }
          block(height: 0pt, above: 0pt, below: 0pt, pdf.artifact(line(length: 100%, stroke: .5pt)))
          v(5.8pt)
          committee-row(a)
        }
      })
    }
  }
  flip()
  if not blind and m("copyright_year") != "" and who not in (none, "") { v(219.6pt); seq(db, [Copyright #m("copyright_year")], who, [All Rights Reserved]); flip() }
  if not blind and m("dedication") != "" { v(164.4pt); row(m("dedication")); flip() }
  {
    pyramid(title)
    if who not in (none, "") { v(57pt); row([by]); v(57pt); row(upper(who + if blind { "" } else { suffix })) }
    context { v(calc.max(25pt, 70.8pt - calc.max(0pt, measure(block(width: 468pt, pyramid(title))).height - 39.6pt))) }
    seq(db, form, [Presented to the Faculty of], [The University of Texas at Dallas], [in Partial Fulfillment], [of the Requirements], [for the Degree of])
    if degree != "" or m("field") != "" {
      v(43.2pt)
      if degree != "" { row(upper(degree + if m("field") == "" { "" } else { " in" })) }
      if m("field") != "" { if degree != "" { v(15.6pt) }; row(upper(m("field"))) }
    }
    v(57pt); row([THE UNIVERSITY OF TEXAS AT DALLAS]); if conferred != "" { v(15.6pt); row(conferred) }
  }
  flip()
  set page(numbering: "i", footer: footer("i"), footer-descent: 0pt)
  if not blind and s("acknowledgements") != [] {
    section([ACKNOWLEDGMENTS]); plain(s("acknowledgements"))
    if m("defended") != "" { v(13.8pt); plain(m("defended")) }; flip()
  }
  pyramid(title); v(29.4pt)
  if who not in (none, "") { row(who + if m("degree_short") == "" { "" } else { ", " + m("degree_short") }); v(1.8pt) }
  row([The University of Texas at Dallas#if year != "" [,#h(3pt)#year]]); 
  section([ABSTRACT]); v(13.8pt)
  if advisor != "" { pad(left: 36pt, single([Supervising Professor: #advisor])); v(41.4pt) } else { v(14pt) }
  plain(s("abstract")); flip()
  let linked(sel) = {
    show outline.entry: it => context {
      let loc = it.element.location()
      let body = it.body()
      show linebreak: [ #h(2pt) ]
      let terminal = it.element.func() == heading and it.element.body == [CURRICULUM VITAE]
      let prefix = if it.element.func() == figure { [#numbering(it.element.numbering, ..counter(figure.where(kind: it.element.kind)).at(loc))#h(8pt)] } else { it.prefix() }
      let line = if terminal { body } else { [#body #box(width: 1fr, repeat[.]) #it.page()] }
      block(width: 100%, above: 0pt, below: 0pt, breakable: false, single(link(loc, it.indented(prefix, line))))
      v(15.6pt, weak: true)
    }
    outline(title: none, target: sel, depth: 3, indent: 18pt)
  }
  section([TABLE OF CONTENTS], listed: false); linked(heading)
  let listing(k, t) = context {
    let sel = figure.where(kind: k)
    if query(sel).any(x => x.caption != none and x.outlined) {
      flip(); section(t); linked(sel)
    }
  }
  listing(image, [LIST OF FIGURES]); listing(table, [LIST OF TABLES])
  if s("symbols") != [] { flip(); section([LIST OF ABBREVIATIONS]); single(s("symbols")) }
  flip()
  set page(numbering: "1", footer: footer("1"), footer-descent: 0pt)
  counter(page).update(1)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic")
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  show figure.caption: c => block(width: 100%, above: 0pt, below: 0pt, sticky: c.kind == table, align(left, c))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set figure(gap: 8pt)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  let depth(c) = c.fields().at("level", default: auto)
  let top(c) = c.func() == heading and (depth(c) == 1 or (depth(c) == auto and c.fields().at("depth", default: 1) == 1))
  let split(c) = if c.has("children") { c.children.map(split).flatten() } else { (c,) }
  let two(t, sub, source:none) = {
    flip()
    {
      show heading: set block(above: 0pt, below: 0pt, sticky: true)
      set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
      section([#t#linebreak()#sub], bold: true,source:source)
    }
    v(29.4pt)
  }
  {
    set heading(numbering: none)
    let chapter = 0
    set par(leading: pitch - 12pt, spacing: pitch - 12pt, first-line-indent: (amount:36pt,all:false))
    show heading: set block(above: pitch - 12pt + pitch / 2, below: pitch - 12pt, sticky: true)
    for el in split(s("body")) {
      if top(el) { chapter += 1; two([CHAPTER #chapter], upper(el.body),source:el) }
      else { el }
    }
  }
  if s("appendix") != [] {
    let a = split(s("appendix"))
    let k=a.position(top)
    if k!=none and k>0{let pre=a.slice(0,k);let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()};a=anchor+(a.at(k),)+pre+a.slice(k+1)}
    let count = a.filter(top).len()
    set heading(numbering: none)
    set par(leading: pitch - 12pt, spacing: pitch - 12pt, first-line-indent: (amount:36pt,all:false))
    show heading: set block(above: pitch - 12pt + pitch / 2, below: pitch - 12pt, sticky: true)
    if count == 0 { flip(); section([APPENDIX], bold: true); a.join() }
    else {
      let at = 0
      for q in a {
        if top(q) { at += 1; let name = if count == 1 { [APPENDIX] } else { [APPENDIX #numbering("A", at)] }; two(name, upper(q.body),source:q) }
        else { q }
      }
    }
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    flip(); section([REFERENCES], bold: true); render-bib(s("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 15.6pt, hanging-indent: 36pt)
  }
  if not blind and s("biography") != [] { flip(); section([BIOGRAPHICAL SKETCH], bold: true); plain(s("biography")) }
  if not blind and s("curriculum-vitae") != [] {
    flip(); set page(numbering: none, footer: none)
    section([CURRICULUM VITAE], bold: true); single(s("curriculum-vitae"))
  }
}
