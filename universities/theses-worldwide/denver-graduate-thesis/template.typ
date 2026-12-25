#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show: oni-academic-defaults
  let m(k, d: "") = { let v = meta.at(k, default: d); if v == none { d } else { v } }
  let s(k, d: []) = slots.at(k, default: d)
  let blind = m("is_blind", d: false)
  let names = if blind { () } else { m("authors", d: ()).map(a => a.name) }
  let who = names.join(", ")
  let kind = m("kind", d: "dissertation")
  let form = (thesis: "A Thesis", dissertation: "A Dissertation", "dissertation-in-practice": "A Dissertation in Practice").at(kind, default: "A Dissertation")
  let faculty = (
    arts: "the Faculty of the College of Arts, Humanities and Social Sciences",
    science: "the Faculty of the College of Natural Sciences and Mathematics",
    engineering: "the Faculty of the Daniel Felix Ritchie School of Engineering and Computer Science",
    theology: "the Faculty of the University of Denver and the Iliff School of Theology Joint PhD Program",
    "social-work": "the Faculty of the Graduate School of Social Work",
    education: "the Faculty of the Morgridge College of Education",
    global: "the Faculty of the Josef Korbel School of Global and Public Affairs",
    business: "the Faculty of the Daniels College of Business",
  ).at(m("faculty"), default: "")
  let title = m("title")
  let date = m("graduation")
  let adv = if blind { "" } else { m("advisor") }
  let degree = m("degree")
  let rules = (left: 1.5in, right: 1in, top: 1in, bottom: 100pt)
  let pitch = 15.6pt
  let flat(c) = { set par(first-line-indent: 0pt, justify: false); c }
  let single(c) = { set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt, justify: false); c }
  let cut() = pagebreak(weak: true)
  let ctr(c) = align(center, flat(c))
  let spell(n) = {
    let small = ("Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen")
    let tens = ("", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety")
    if n < 20 { small.at(n) }
    else if n < 100 { tens.at(calc.quo(n, 10)) + if calc.rem(n, 10) > 0 { "-" + spell(calc.rem(n, 10)) } else { "" } }
    else if n < 1000 { small.at(calc.quo(n, 100)) + " Hundred" + if calc.rem(n, 100) > 0 { " " + spell(calc.rem(n, 100)) } else { "" } }
    else { str(n) }
  }
  let chapmark = <denver-chapter>
  let section(c, listed: false) = ctr(heading(level: 1, numbering: none, outlined: listed, c))
  let clean(k) = s(k) not in ([], none)
  set document(title: title, author: names)
  set text(font: latin-serif, size: 12pt, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: pitch, spacing: pitch, first-line-indent: (amount: 0.5in, all: true), justify: false)
  set page(paper: "us-letter", margin: rules, header: none, footer: none)
  show heading: set par(first-line-indent: 0pt)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: pitch, below: pitch, sticky: true)
  show link: set text(fill: black)
  {
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    let row(c) = block(width: 100%, above: 0pt, below: 0pt, ctr(c))
    let sep() = row(pdf.artifact(line(length: 59pt, stroke: .55pt)))
    let seq(..rows) = {
      for (i, x) in rows.pos().enumerate() { if i > 0 { v(pitch) }; row(x) }
    }
    context {
      let over = calc.max(0pt, measure(block(width: 432pt, ctr(title))).height - 12pt) + calc.max(0pt, measure(block(width: 432pt, ctr(faculty))).height - 12pt) + calc.max(0pt, measure(block(width: 432pt, ctr([Advisor: #adv]))).height - 12pt)
      let trim = calc.min(over / 6, 24pt)
      v(49.8pt); row(title); v(41.4pt - trim); sep(); v(43.2pt - trim)
      seq(form, [Presented to], faculty, [University of Denver]); v(55.1pt - trim); sep(); v(43.2pt - trim)
      seq([In Partial Fulfillment], [of the Requirements for the Degree], degree); v(55.2pt - trim); sep(); v(pitch - trim / 2)
      if who not in (none, "") { seq([by], who, date, [Advisor: #adv]) } else { row(date) }
    }
  }
  cut()
  if not blind and m("copyright_year") != "" and who not in (none, "") {
    v(12.6pt); ctr([©Copyright by #who #m("copyright_year")]); ctr([All Rights Reserved]); cut()
  }
  let footer(style) = context {
    let n = box(counter(page).display(style))
    move(dx: 198pt - measure(n).width / 2, dy: 16pt, n)
  }
  set page(numbering: "i", footer: footer("i"), footer-descent: 0pt)
  counter(page).update(2)
  {
    v(13.8pt)
    single({
      if not blind { [Author: #who]; linebreak() }
      [Title: #title]; linebreak()
      if not blind { [Advisor: #adv]; linebreak() }
      [Degree Date: #date]
    })
    section([ABSTRACT])
    s("abstract")
  }
  cut()
  if not blind and clean("acknowledgements") {
    section([ACKNOWLEDGMENTS]); s("acknowledgements"); cut()
  }
  let list-line(t, p, indent: 0pt, extra: 0pt) = block(width: 100%, above: extra, below: 0pt, single(pad(left: indent, [#t #box(width: 1fr, repeat[.]) #p])))
  {
    section([TABLE OF CONTENTS])
    show outline.entry: it => context {
      let row = single(it)
      let here-entry = it.element
      let previous = query(heading.where(outlined: true).before(here-entry.location()))
      if here-entry.level == 1 and previous.len() > 0 { block(above: pitch, below: 0pt, row) }
      else { block(above: 1.8pt, below: 0pt, row) }
    }
    outline(title: none, depth: 4, indent: 36pt)
  }
  let list(k, name) = context {
    let sel = figure.where(kind: k)
    let items = query(sel).filter(e => e.caption != none and e.outlined)
    if items.len() >= 5 {
      cut(); section(if k == table { [LIST OF TABLES] } else { [LIST OF FIGURES] }); v(10.7pt)
      let previous = none
      for e in items {
        let loc = e.location()
        let ch = query(selector(chapmark).before(loc)).last(default: none)
        if ch != none and (previous == none or previous.location() != ch.location()) {
          list-line(link(ch.location(), ch.value), str(counter(page).at(ch.location()).first()), extra: if previous == none { 0pt } else { pitch })
          previous = ch
        }
        let num = numbering(e.numbering, ..counter(sel).at(loc))
        list-line(link(loc, [#name #num]), str(counter(page).at(loc).first()), indent: 36pt, extra: 1.8pt)
      }
    }
  }
  list(table, [Table]); list(image, [Figure]); cut()
  set page(numbering: "1", footer: footer("1"), footer-descent: 0pt)
  counter(page).update(1)
  let split(c) = if c.has("children") { c.children.map(split).flatten() } else { (c,) }
  let top-level(x) = x.func() == heading and (x.fields().at("level", default: auto) == 1 or (x.fields().at("level", default: auto) == auto and x.fields().at("depth", default: 1) == 1))
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 1): it => { cut(); v(1in); ctr(it) }
  set table(align: left + top)
  show table.cell: set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
  show figure.caption: set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: table): it => { show figure.caption: set block(sticky: true); it }
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { block(above: gap, below: gap, it) }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  show footnote.entry: set par(leading: 1.8pt, spacing: pitch, first-line-indent: 0pt)
  let scope(n, fmt, c) = {
    set figure(numbering: j => numbering(fmt, n, j))
    set math.equation(numbering: j => [(#numbering(fmt, n, j))])
    c
  }
  let reset() = {
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
  }
  {
    set heading(numbering: none)
    let n = 0
    for el in split(s("body")) {
      if top-level(el) {
        n += 1
        let lab = [Chapter #spell(n)]
        // Capture outline label and object number in their defining chapter.
        preserve-heading(el,heading(level: 1, numbering: none, [#lab: #el.body]))
        [#metadata(lab)#chapmark]
        reset()
      } else { scope(calc.max(1, n), "1.1", el) }
    }
  }
  if clean("endnotes") { heading(level: 1, numbering: none, [Endnotes]); single(s("endnotes")) }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(level: 1, numbering: none, [References])
    render-bib(s("bibliography"), size: 12pt, leading: pitch, entry-spacing: pitch, hanging-indent: 36pt)
  }
  if clean("appendix") {
    let parts = split(s("appendix"))
    let app = 0
    if not parts.any(top-level) {
      heading(level: 1, numbering: none, [Appendix]); reset()
      scope(1, "A.1", s("appendix"))
    } else {
      let first=parts.position(top-level)
      let intro=parts.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      for el in (parts.at(first),)+intro+parts.slice(first+1) {
        if top-level(el) {
          app += 1
          let lab = [Appendix #numbering("A", app)]
          preserve-heading(el,heading(level: 1, numbering: none, [#lab: #el.body]))
          [#metadata(lab)#chapmark]
          reset()
        } else { scope(calc.max(1, app), "A.1", el) }
      }
    }
  }
}
