#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-figures
  let has(v) = v not in (none, "", [], [ ], ())
  let m(k, d: "") = { let x = meta.at(k, default: d); if x == none { d } else { x } }
  let s(k) = slots.at(k, default: none)
  let named = not m("is_blind", d: false)
  let authors = if named { m("authors", d: ()).map(a => a.at("name", default: "")).filter(has) } else { () }
  let names = authors.join(", ")
  let doctoral = m("degree", d: "PhD") == "PhD"
  let degree = if has(m("degree_name")) { m("degree_name") } else if doctoral { "Doctor of Philosophy" } else { "Master of Science" }
  let kind = if doctoral { "Dissertation" } else { "Thesis" }
  let font = m("font_style", d: "serif")
  let fnt = if font == "sans" { ("Arial",) + latin-sans } else if font == "mono" { ("Courier",) + mono-stack } else { ("Times New Roman",) + latin-serif }
  let sz = if m("font_size", d: "12") == "10" { 10pt } else { 12pt }
  let single = sz * 1.15
  let lead = single * 2 - sz
  let numbered = m("heading_style", d: "numbered") == "numbered"
  let rom = m("chapter_numbers", d: "arabic") == "roman"
  let chap-no(n) = numbering(if rom { "I" } else { "1" }, n)
  let next() = pagebreak(weak: true)
  let folio(style) = context align(center, counter(page).display(style))
  let flat(c, spacing: 1.8pt) = { set par(first-line-indent: 0pt, leading: single - sz, spacing: spacing, justify: false); c }
  let regular-title(t, listed: false, below: single * 3 - sz) = {
    set heading(numbering: none, outlined: listed)
    show heading: h => block(width: 100%, sticky: true, below: below, align(center, text(size: sz, weight: "regular", flat(h.body))))
    heading(t)
  }
  let tophead(t, sub: "") = {
    regular-title(t)
    if has(sub) { flat(grid(columns: (1fr, auto), align: (left, right), sub, [Page])) }
  }
  let plain(c) = if c.func() == text { c.at("text", default: "") } else { c.at("children", default: ()).map(plain).join() }
  set document(title: m("title"), author: authors)
  set page(paper: "us-letter", margin: 1in, numbering: none, header: none, footer: none)
  set text(font: fnt, size: sz, top-edge: sz, bottom-edge: 0pt, lang: "en", region: "US", fill: black)
  set par(first-line-indent: (amount: .5in, all: true), leading: lead, spacing: lead, justify: m("alignment", d: "left") == "justify")
  show heading: set text(size: sz)
  page(numbering: none, footer: none, {
    counter(page).update(1)
    align(center, flat({
      if has(m("title")) { upper(m("title")); parbreak() }
      v(65pt)
      if authors.len() > 0 {
        [A #kind by]
        v(lead)
        names
        for line in m("previous_degrees").split("\n").filter(has) { v(lead); line }
      } else { [A #kind] }
      v(70pt)
      [Submitted to the Department#if has(m("department")) { [ of #m("department")] }]
      linebreak()
      [and the faculty of the Graduate School of]
      linebreak()
      [Wichita State University]
      linebreak()
      [in partial fulfillment of]
      linebreak()
      [the requirements for the degree of]
      linebreak()
      degree
      if has(m("date")) { v(1fr); str(m("date")); v(115pt) }
    }))
  })
  let yr = if has(m("copyright_year")) { m("copyright_year") } else { m("date").split(" ").last(default: "") }
  let committee = if named { m("committee").split("\n").filter(has) } else { () }
  if named and authors.len() > 0 and (has(yr) or committee.len() > 0) {
    next()
    v(3in)
    align(center, flat({
      [© Copyright#if has(yr) { [ #yr] } by #names]
      v(lead)
      [All Rights Reserved]
    }))
  }
  next()
  set page(numbering: "i", footer: folio("i"), footer-descent: 21.2pt)
  if named and committee.len() > 0 {
    align(center, flat(upper(m("title"))))
    v(single * 3 - sz)
    flat([The following faculty members have examined the final copy of this #lower(kind) for form and content, and recommend that it be accepted in partial fulfillment of the requirement for the degree of #degree#if has(m("major")) { [, with a major in #m("major")] }.])
    v(48pt)
    for (i, member) in committee.enumerate() {
      flat([#member, Committee #if i == 0 { "Chair" } else { "Member" }])
      v(28pt)
    }
    if doctoral {
      pad(left: 45%, flat({
        if has(m("college")) { [Accepted for the #m("college")]; parbreak() }
        if has(m("college_dean")) { v(28pt); [#m("college_dean"), Dean]; parbreak() }
        if has(m("graduate_dean")) { v(45pt); [Accepted for the Graduate School]; v(28pt); [#m("graduate_dean"), Dean] }
      }))
    }
    next()
  }
  if named and has(s("dedication")) { regular-title([DEDICATION], below: 3in - sz); align(center, flat(s("dedication"))); next() }
  if has(s("epigraph")) { v(3in); align(center, flat(s("epigraph"))); next() }
  for (k, title) in (("acknowledgements", [ACKNOWLEDGMENTS]), ("abstract", [ABSTRACT]), ("preface", [PREFACE])) {
    if has(s(k)) and (k != "acknowledgements" or named) {
      regular-title(title)
      s(k)
      next()
    }
  }
  let repeat-header() = context {
    let p = here().page()
    let start = query(<wsu-running-start>).filter(x => x.location().page() <= p).last(default: none)
    if start != none {
      let v = start.value
      let stop = query(<wsu-running-end>).find(x => x.value == v.first())
      if stop != none and p <= stop.location().page() {
        if p > start.location().page() {
          place(top+left, dy: 72pt, pdf.artifact(block(width: 100%, align(center, flat([#v.first() (continued)])))))
        }
        if has(v.last()) {
          place(top+left, dy: 72pt + single * 3, pdf.artifact(flat(grid(columns: (1fr, auto), align: (left, right), v.last(), [Page]))))
        }
      }
    }
  }
  let running(t, sub: "", content) = {
    let offset = if has(sub) { single * 5 } else { single * 3 }
    let margin-top = 72pt + offset
    set page(margin: (top: margin-top, left: 1in, right: 1in, bottom: 1in), header: repeat-header(), header-ascent: margin-top)
    [#metadata((t, sub)) <wsu-running-start>]
    place(top+left, dy: -offset, block(width: 100%, above: 0pt, below: 0pt, align(center, flat(t))))
    content
    [#metadata(t)<wsu-running-end>]
    next()
  }
  context if query(heading.where(outlined: true)).len() > 0 {
    running("TABLE OF CONTENTS", sub: "Chapter", {
      set par(first-line-indent: 0pt, leading: single - sz, spacing: single - sz)
      show outline.entry: it => context {
        let el = it.element
        let loc = el.location()
        let pref = if el.numbering != none and it.level == 1 { [#chap-no(counter(heading).at(loc).first()).] } else { it.prefix() }
        let contents = if it.level == 1 { upper(it.body()) } else { it.body() }
        let row = link(loc, if el.numbering != none and it.level == 1 {
          grid(columns: (36pt, 1fr), align: (left, left), pref, [#contents #box(width: 1fr, repeat[.]) #it.page()])
        } else { it.indented(pref, [#contents #box(width: 1fr, repeat[.]) #it.page()]) })
        block(width: 100%, above: if it.level == 1 { single } else { 0pt }, below: if it.level == 1 { single } else { single - sz }, breakable: false, flat(row))
      }
      outline(title: none, indent: .5in, target: heading.where(outlined: true))
    })
  }
  for (typ, title, tag) in ((table, "LIST OF TABLES", "Table"), (image, "LIST OF FIGURES", "Figure")) {
    context if query(figure.where(kind: typ)).len() >= 2 {
      running(title, sub: tag, {
        set par(first-line-indent: 0pt, leading: single - sz, spacing: lead)
        show outline.entry: it => context {
          let loc = it.element.location()
          let n = counter(figure.where(kind: typ)).at(loc).first()
          link(loc, it.indented([#n.], it.inner()))
        }
        outline(title: none, target: figure.where(kind: typ), indent: .5in)
      })
    }
  }
  for (k, title) in (("plates", "LIST OF PLATES"), ("abbreviations", "LIST OF ABBREVIATIONS"), ("symbols", "LIST OF SYMBOLS")) {
    if has(s(k)) { running(title, s(k)) }
  }
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")) {
    next()
    set page(margin: 1in, header: none, numbering: "1", footer: folio("1"))
    counter(page).update(1)
    counter(heading).update(0)
    set par(first-line-indent: (amount: .5in, all: true), leading: lead, spacing: lead, justify: m("alignment", d: "left") == "justify")
    show: oni-academic-defaults.with(continued: (page, last) => if page == 0 { none } else { context align(center, [TABLE #counter(figure.where(kind: table)).display("1") (continued)#v(4pt)]) })
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => context {
      let n = counter(heading).at(h.location()).first()
      block(width: 100%, sticky: true, below: single * 3 - sz, align(center, flat({
        set par(leading: lead, spacing: lead, first-line-indent: 0pt)
        text(size: sz, weight: if numbered { "bold" } else { "regular" }, [CHAPTER #chap-no(n)])
        linebreak()
        text(size: sz, weight: if numbered { "bold" } else { "regular" }, upper(h.body))
      })))
    }
    show heading.where(level: 2): h => block(width: 100%, sticky: true, above: if numbered { lead } else { single * 3 - sz }, below: lead, flat(text(weight: if numbered { "bold" } else { "regular" }, h)))
    show heading.where(level: 3): h => block(width: 100%, sticky: true, above: if numbered { lead } else { single * 3 - sz }, below: lead, flat(if numbered { strong(h) } else { pad(left: .5in, underline(h.body)) }))
    show heading.where(level: 4): h => if numbered { block(width: 100%, sticky: true, above: lead, below: lead, flat(strong(h))) } else { underline(emph[#h.body. ]) }
    show heading.where(level: 5): h => if numbered { block(width: 100%, sticky: true, above: lead, below: lead, flat(strong(h))) } else { emph[#h.body. ] }
    set figure(gap: lead)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: h => context block(width: 100%, sticky: h.kind == table, align(center, flat({
      set text(weight: "regular", size: sz)
      if h.kind == table {
        [TABLE #h.counter.display(h.numbering)]
        v(lead)
        upper(h.body)
      } else {
        [#h.supplement #h.counter.display(h.numbering). #h.body]
      }
    })))
    show table.cell: set text(size: 10pt, top-edge: 10pt)
    show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    show footnote.entry: set text(size: 10pt, top-edge: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    let chapters(c, appendix: false) = {
      for x in c.at("children", default: (c,)) {
        if x.func() == heading {
          let lv = x.at("depth", default: 1)
          if lv == 1 and not appendix { next() }
          let tag = x.at("label", default: none)
          let h = if not appendix and (lv == 1 or numbered) { heading(level: lv, outlined: true, if lv == 1 { upper(x.body) } else { x.body }) } else { heading(level: lv, outlined: not appendix, numbering: none, x.body) }
          if tag == none { h } else { [#h#tag] }
        } else { x }
      }
    }
    if has(s("body")) { if numbered { chapters(s("body")) } else { oni-run-in-headings(chapters(s("body"))) } }
    let separator(t, listed: true) = {
      next()
      set page(margin: 1in, header: none)
      v(1fr)
      regular-title(t, listed: listed, below: 0pt)
      v(1fr)
      next()
    }
    if has(s("bibliography")) {
      let title = m("bibliography_title", d: "REFERENCES")
      separator(title)
      running(title, render-bib(s("bibliography"), size: sz, leading: single - sz, entry-spacing: lead, hanging-indent: .5in))
    }
    if has(s("appendix")) {
      let raw = s("appendix")
      let ns = raw.at("children", default: (raw,))
      let cuts = range(ns.len()).filter(i => ns.at(i).func() == heading and ns.at(i).at("depth", default: 1) == 1)
      let count = calc.max(1, cuts.len())
      let prefix = if cuts.len() > 0 { ns.slice(0, cuts.first()) } else { () }
      separator(if count == 1 { "APPENDIX" } else { "APPENDICES" })
      for i in range(count) {
        let source = if cuts.len() > 0 { ns.at(cuts.at(i)) } else { none }
        let title = if count == 1 { "APPENDIX" } else { "APPENDIX " + numbering("A", i+1) }
        running(title, {
          set heading(numbering: none)
          if source != none {
            let tag = source.at("label", default: none)
            let h = heading(level: if count == 1 { 1 } else { 2 }, numbering: none, outlined: count > 1, [#title#if count > 1 { [. #source.body] }])
            // The semantic title is displayed below the running appendix heading.
            show heading: it => block(width: 100%, sticky: true, above: 0pt, below: single*2 - sz, align(center, flat(upper(source.body))))
            if tag == none { h } else { [#h#tag] }
          }
          if i == 0 and prefix.len() > 0 { prefix.join() }
          let body = if source == none { raw } else { ns.slice(cuts.at(i)+1,cuts.at(i+1,default:ns.len())).join() }
          chapters(body, appendix: true)
        })
      }
    }
  }
}
