#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let m(k, d: "") = { let v = meta.at(k, default: d); if v == none { d } else { v } }
  let s(k) = slots.at(k, default: none)
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let names = authors.join(", ")
  let committee = if named { m("committee").split("\n").filter(has).map(t => t.split("|").map(str.trim)) } else { () }
  let code = m("degree", d: "PhD")
  let doctorate = code == "PhD"
  let degree = if has(m("degree_name")) { m("degree_name") } else if doctorate { "Doctor of Philosophy" } else if code == "MFA" { "Master of Fine Arts" } else { "Master of Arts" }
  let doc-kind = if doctorate { "Dissertation" } else { "Thesis" }
  let form = m("format", d: "traditional")
  let unchaptered = form == "creative-no-chapters"
  let journals = m("article_journals").split("\n").filter(has)
  let font-name = m("font_style", d: "serif")
  let fnt = if font-name == "helv" { ("Helvetica",) + latin-sans } else if font-name == "geneva" { ("Geneva",) + latin-sans } else if font-name == "cgtimes" { ("CG Times",) + latin-serif } else { ("Times New Roman",) + latin-serif }
  let next() = pagebreak(weak: true)
  let folio(roman) = context {
    if roman { align(center, counter(page).display("i")) }
    else {
      let first = query(<shsu-main-start>).first(default: none)
      align(right, if first == none { counter(page).display("1") } else { str(here().page() - first.location().page() + 1) })
    }
  }
  let flat(c) = { set par(first-line-indent: 0pt); c }
  let front-title(t, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: 15.6pt, align(center, strong(h.body)))
    heading(t)
  }
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: (top: 1in, bottom: 1in, left: 1.5in, right: 1in), numbering: none, header: none, footer: none)
  set text(font: fnt, size: 12pt, lang: "en", region: "US", top-edge: 12pt, bottom-edge: 0pt, fill: black)
  set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: (amount: .5in, all: true), justify: false)
  let rule() = line(length: 1in, stroke: .6pt)
  page(numbering: none, footer: none, {
    counter(page).update(1)
    align(center, flat({
      if has(m("title")) { upper(m("title")); parbreak() }
      v(27.6pt)
      rule()
      v(39.6pt)
      [A #doc-kind]
      parbreak()
      [Presented to]
      parbreak()
      [The Faculty of the Department#if has(m("department")) { [ of #m("department")] }]
      parbreak()
      [Sam Houston State University]
      parbreak()
      v(15.6pt)
      rule()
      v(39.6pt)
      [In Partial Fulfillment]
      parbreak()
      [of the Requirements for the Degree of]
      parbreak()
      degree
      parbreak()
      v(15.6pt)
      rule()
      v(39.6pt)
      if authors.len() > 0 { [by]; parbreak(); names; parbreak() }
      if has(m("date")) { str(m("date")) }
    }))
  })
  if named and committee.len() > 0 {
    next()
    align(center, flat({
      if has(m("title")) { upper(m("title")); parbreak() }
      v(15.6pt)
      if authors.len() > 0 { [by]; parbreak(); names; parbreak() }
      v(15.6pt)
      rule()
    }))
    v(39.6pt)
    pad(left: 50%, flat({
      [APPROVED:]
      for (i, row) in committee.enumerate() {
        v(15.6pt)
        block(width: 100%, breakable: false, {
          set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
          row.first()
          linebreak()
          if row.len() > 1 { row.at(1) } else if i == 0 { [Committee Director] } else { [Committee Member] }
        })
      }
    }))
    if form.starts-with("creative") and has(m("style_statement")) {
      v(1fr)
      align(center, flat({ set par(leading: 1.8pt, spacing: 1.8pt); m("style_statement") }))
    }
  }
  if not form.starts-with("creative") and has(m("style_statement")) { next(); align(center, flat({ set par(leading: 1.8pt, spacing: 1.8pt); m("style_statement") })) }
  next()
  set page(numbering: "i", footer: folio(true), footer-descent: 0pt)
  if named and has(s("dedication")) { front-title([DEDICATION]); s("dedication"); next() }
  if has(s("abstract")) {
    front-title([ABSTRACT])
    flat({
      set par(leading: 1.8pt, spacing: 1.8pt)
      let a = if named { m("abstract_author", d: names) } else { "" }
      let a = if has(a) { a } else { names }
      let ttl = if has(m("abstract_title")) { m("abstract_title") } else { m("title") }
      if has(a) { [#a, ] }
      if has(ttl) { [#ttl. ] }
      [#degree#if has(m("major")) { [ (#m("major"))] }#if has(m("date")) { [, #m("date")] }, Sam Houston State University, Huntsville, Texas.]
    })
    s("abstract")
    let words = m("keywords")
    if words.len() > 0 {
      parbreak()
      flat({ set par(leading: 1.8pt, spacing: 1.8pt); [KEY WORDS: #words.replace(", ", "; ")] })
    }
    next()
  }
  if named and has(s("acknowledgements")) { front-title([ACKNOWLEDGMENTS]); s("acknowledgements"); next() }
  if has(s("preface")) { front-title([PREFACE]); s("preface"); next() }
  let body-heads = if has(s("body")) { s("body").at("children", default: (s("body"),)).filter(x => x.func() == heading) } else { () }
  if body-heads.len() > 0 or has(s("bibliography")) or has(s("appendix")) or has(s("abstract")) or (named and has(s("dedication"))) or has(s("preface")) { 
    front-title([TABLE OF CONTENTS])
    flat(align(right, [Page]))
    set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: 0pt)
    show outline.entry: it => context {
      let el = it.element
      let prefix = if el.numbering != none and it.level == 1 { [CHAPTER #numbering("I", counter(heading).at(el.location()).first()):] } else { it.prefix() }
      link(el.location(), it.indented(prefix, it.inner()))
    }
    outline(title: none, indent: 36pt, target: heading.where(outlined: true), depth: 2)
    next()
  }
  for (kind, title) in ((table, [LIST OF TABLES]), (image, [LIST OF FIGURES])) {
    context {
      let starts = query(<shsu-main-start>)
      let ends = query(<shsu-main-end>)
      if starts.len() > 0 and ends.len() > 0 {
        let target = figure.where(kind: kind).after(starts.first().location()).before(ends.first().location())
        let count = query(target).len()
        if count >= 5 or (m("lists", d: "auto") == "all" and count > 0) {
          front-title(title)
          flat(grid(columns: (1fr, auto), align: (left, right), if kind == table { [Table] } else { [Figure] }, [Page]))
          set par(leading: 15.6pt, spacing: 15.6pt, first-line-indent: 0pt)
          show outline.entry: it => context {
            let n = counter(figure.where(kind: kind)).at(it.element.location()).first()
            link(it.element.location(), it.indented(str(n), it.inner()))
          }
          outline(title: none, target: target)
          next()
        }
      }
    }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) or has(s("vita")) {
    next()
    set page(numbering: "1", header: folio(false), footer: none, header-ascent: 0pt)
    counter(page).update(1)
    counter(heading).update(0)
    [#metadata(none)<shsu-main-start>]
    set par(first-line-indent: (amount: .5in, all: true), leading: 15.6pt, spacing: 15.6pt)
    show: oni-academic-defaults.with(continued: (none, [(continued)#v(4pt)], [(continued)#v(4pt)]))
    set heading(numbering: "I")
    show heading.where(level: 1): h => context {
      let n = counter(heading).get().first()
      block(width: 100%, sticky: true, below: 15.6pt, align(center, flat({
        if h.numbering != none { strong([CHAPTER #numbering("I", n)]); parbreak() }
        strong(h.body)
      })))
    }
    show heading.where(level: 2): h => block(width: 100%, sticky: true, above: 15.6pt, below: 15.6pt, flat(strong(h.body)))
    show heading.where(level: 3): h => block(width: 100%, sticky: true, above: 15.6pt, below: 15.6pt, flat(strong(emph(h.body))))
    show heading.where(level: 4): h => strong[#h.body. ]
    show heading.where(level: 5): h => strong(emph[#h.body. ])
    set figure(gap: 8pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: it => context block(width: 100%, sticky: true, align(left, flat({
      set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
      strong([#it.supplement #it.counter.display(it.numbering)])
      linebreak()
      emph(it.body)
    })))
    show table.cell: set text(size: 10pt, top-edge: 10pt)
    show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    show footnote.entry: set text(size: 10pt, top-edge: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    let raw = s("body")
    let nodes = if has(raw) { raw.at("children", default: (raw,)) } else { () }
    let chap-total = nodes.filter(x => x.func() == heading and x.at("depth", default: 1) == 1).len()
    let chapters(c, appendix: false) = {
      let chapter = 0
      for x in c.at("children", default: (c,)) {
        if x.func() == heading {
          let lv = x.at("depth", default: 1)
          let tag = x.at("label", default: none)
          let precreative = form == "creative-chapters" and chapter < 2 and lv == 1 and not appendix
          let is-chap = lv == 1 and not appendix and not unchaptered and not precreative
          if lv == 1 and not appendix { chapter += 1; next() }
          if form == "creative-chapters" and chapter == 3 and lv == 1 and not appendix { counter(heading).update(0) }
          let h = if is-chap { heading(level: lv, outlined: true, if form == "journal" and chapter > 1 and chapter < chap-total { upper(x.body) } else { x.body }) } else { heading(level: lv, numbering: none, outlined: lv <= 2 and not appendix, if lv == 1 and not appendix { upper(x.body) } else { x.body }) }
          if tag == none { h } else { [#h#tag] }
          if is-chap and form == "journal" and chapter > 1 and chapter < chap-total {
            let journal = journals.at(chapter - 2, default: "")
            if has(journal) {
              v(1fr)
              align(center, flat({ line(length: 2in, stroke: .5pt); v(10pt); [This #lower(doc-kind) follows the style and format of #emph(journal).] }))
              v(90pt)
            }
            next()
          }
        } else { x }
      }
    }
    if has(raw) { oni-run-in-headings(chapters(raw)) }
    [#metadata(none)<shsu-main-end>]
    if has(s("bibliography")) {
      next()
      front-title(m("bibliography_title", d: "REFERENCES"))
      render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt, hanging-indent: .5in)
    }
    if has(s("appendix")) {
      let ap = s("appendix")
      let ns = ap.at("children", default: (ap,))
      let cuts = range(ns.len()).filter(i => ns.at(i).func() == heading and ns.at(i).at("depth", default: 1) == 1)
      let count = calc.max(1, cuts.len())
      let prefix = if cuts.len() > 0 { ns.slice(0, cuts.first()) } else { () }
      for i in range(count) {
        next()
        let source = if cuts.len() > 0 { ns.at(cuts.at(i)) } else { none }
        let title = if count == 1 { [APPENDIX] } else { [APPENDIX #numbering("A", i + 1)] }
        let h = heading(level: 1, numbering: none, outlined: true, title)
        let tag = if source == none { none } else { source.at("label", default: none) }
        if tag == none { h } else { [#h#tag] }
        if source != none { flat(align(center, source.body)); parbreak() }
        if i == 0 and prefix.len() > 0 { prefix.join() }
        let body = if source == none { ap } else { ns.slice(cuts.at(i) + 1, cuts.at(i + 1, default: ns.len())).join() }
        oni-run-in-headings(chapters(body, appendix: true))
      }
    }
    if named and has(s("vita")) {
      next()
      front-title([VITA])
      s("vita")
    }
  }
}
