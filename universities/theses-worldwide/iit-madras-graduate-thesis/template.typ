#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let p(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len() > 0 {meta.authors.first().name} else {""}
  let masters = p("degree", default: "phd") == "ms"
  let degree = if masters {[MASTER OF SCIENCE by #linebreak() Research]} else {[DOCTOR OF PHILOSOPHY]}
  let approved = p("stage", default: "evaluation") == "approved"
  show: oni-academic-defaults.with(continued: (i, last) => if i > 0 {
    context {
      let chap = counter(heading).get().first()
      let hs = query(heading.where(level: 1).before(here())).filter(h => h.numbering != none)
      let app = hs.len() > 0 and hs.last().numbering == "A.1.1"
      let n = counter(figure.where(kind: table)).get().first()
      block(width: 100%, {
        align(left, [Table #if app {numbering("A", chap)} else {str(chap)}.#n (contd.)])
        v(4pt)
      })
    }
  })
  set document(title: if has(meta.title) {meta.title} else {[Thesis]}, author: if has(candidate) {(candidate,)} else {()})
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set page(paper: "a4", margin: (left: 31.7mm, right: 31.7mm, top: 25.4mm, bottom: 25.4mm), footer-descent: 9pt, numbering: none, header: none, footer: none)
  set par(first-line-indent: 0pt, leading: 12pt, spacing: 24pt, justify: true)
  let cline(body, size: 12pt, weight: "regular") = block(width: 100%, align(center, text(size: size, weight: weight, body)))
  let c-line-cover-title(title) = align(center, block(width: 100%, text(size: 20pt, weight: "bold", title)))
  let c-line-author(n) = {
    cline(emph([A Thesis #linebreak() Submitted by]))
    if has(n) {cline(upper(n), weight: "bold")}
  }
  let cover(inner: false) = {
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 0pt, justify: false)
    place(top+left, dx: -31.7mm, dy: -25.4mm, rect(width: 25mm,height: 297mm, fill: if inner {rgb("#00b8de")} else {black}, stroke: none))
    v(8mm)
    grid(columns: (40%, 60%), align: left+bottom,
      if named and p("emblem", default: "yes") == "yes" and has(s("cover-logo")) {
        show figure: f => f.body
        block(width: 33mm, s("cover-logo"))
      } else {box(height: 30mm)},
      text(size: 12pt, [
        #if has(p("department")) {[DEPARTMENT OF #upper(p("department")) #linebreak()]}
        INDIAN INSTITUTE OF #linebreak() TECHNOLOGY #linebreak() MADRAS #linebreak() CHENNAI-600 036
      ])
    )
    v(5pt)
    line(length: 100%, stroke: 1pt)
    v(16mm)
    c-line-cover-title(meta.title)
    v(1fr)
    if named and p("cover_figure", default: "yes") == "yes" and has(s("cover-image")) {
      show figure: f => f.body
      align(center, block(width: 55mm, s("cover-image")))
    }
    v(1fr)
    c-line-author(candidate)
    v(35mm)
    cline(emph([For the award of the degree #linebreak() Of]))
    cline(degree, weight: "bold")
    if has(p("month_year")) {cline(p("month_year"))}
    v(17mm)
  }
  cover()
  pagebreak()
  cover(inner: true)
  if named and has(s("quotation")) {pagebreak(); align(center, s("quotation"))}
  if named and has(s("dedication")) {pagebreak(); align(center, s("dedication"))}
  pagebreak()
  cline([THESIS CERTIFICATE], weight: "bold")
  v(8pt)
  if named {
    [This is to certify that the thesis#if has(meta.title) { [ titled #strong(meta.title)] } submitted to the Indian Institute of Technology Madras for the award of the degree #if masters {[Master of Science by Research]} else {[Doctor of Philosophy]} records the research work carried out by the candidate#if has(p("supervisor")) {[ under the supervision of #p("supervisor")]}. The contents of the thesis, in full or in part, have not been submitted to any other institution for any degree or diploma.]
    if has(p("external_institution")) {[The research was carried out at IIT Madras and #p("external_institution").]}
    if has(s("permissions")) {s("permissions")}
    v(16mm)
    grid(columns: (1fr, 1fr), align: (left, right), [Chennai 600 036 #linebreak() Date: #p("certificate_date")], [Research Scholar #linebreak() #candidate])
    v(14mm)
    align(right, [Research Guide / Co-ordinator])
  }
  v(1fr)
  text(size: 10pt, [© #if has(p("year")) {p("year")} else {str(datetime.today().year())} Indian Institute of Technology Madras])
  if named and has(s("publications")) {
    pagebreak()
    cline([List of Publications], weight: "bold")
    s("publications")
  }
  pagebreak(weak: true)
  set page(numbering: "i", number-align: bottom+center, footer: context align(center, text(size: 12pt, counter(page).display("i"))))
  counter(page).update(1)
  let chapter-format(..nums) = if nums.pos().len() == 1 {
      [CHAPTER #nums.pos().first() #linebreak()]
    } else {numbering("1.1.1", ..nums.pos())}
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 12pt, spacing: 12pt, justify: false)
  show heading: set block(above: 24pt, below: 24pt, sticky: true)
  show heading.where(level: 1): set align(center)
  let front(title, content, outlined:true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: outlined, title)
    content
  }
  if named and has(s("acknowledgements")) {front([ACKNOWLEDGEMENTS], s("acknowledgements"))}
  if has(s("abstract")) {
    front([ABSTRACT], {
      if meta.keywords.len() > 0 {
        set par(leading: 2pt, spacing: 12pt, justify: false)
        [*KEYWORDS:* #meta.keywords]
      }
      s("abstract")
    })
  }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([TABLE OF CONTENTS], {
        set par(leading: 2pt, spacing: 7pt, justify: false)
        show outline.entry.where(level: 1): e => {
          let h = e.element
          if h.func() == heading and h.numbering == chapter-format {
            let n = counter(heading).at(h.location()).first()
            link(h.location(), block(width: 100%, sticky: true, {
              strong([CHAPTER #n #h.body])
              box(width: 1fr, repeat[.])
              e.page()
            }))
          } else {e}
        }
        outline(title: none, target: heading.where(outlined: true), depth: 3, indent: 1.1em)
      }, outlined: false)
    }
  }
  context {
    if query(figure.where(kind: table)).len() > 0 {
      front([LIST OF TABLES], {
        set par(leading: 2pt, spacing: 7pt, justify: false)
        outline(title: none, target: figure.where(kind: table))
      })
    }
  }
  context {
    if query(figure.where(kind: image)).len() > 0 {
      front([LIST OF FIGURES], {
        set par(leading: 2pt, spacing: 7pt, justify: false)
        outline(title: none, target: figure.where(kind: image))
      })
    }
  }
  if has(s("glossary")) {front([GLOSSARY], s("glossary"))}
  if has(s("abbreviations")) {front([ABBREVIATIONS], s("abbreviations"))}
  if has(s("notation")) {front([NOTATION], s("notation"))}
  let chapter-number(n) = [#counter(heading).get().first().#n]
  set figure(numbering: chapter-number, gap: 12mm)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [   ])
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: set align(center)
  set table(align: left+top, stroke: .5pt, inset: (x: 5pt, y: 5pt))
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show table.cell: set text(size: 11pt)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    pagebreak(weak: true)
    counter(page).update(1)
  }
  set page(numbering: "1", number-align: bottom+center, footer: context {
    let here-page = here().page()
    let starts = query(heading.where(level: 1)).filter(h => h.numbering != none)
    if not starts.any(h => h.location().page() == here-page) {
      align(center, text(size: 12pt, counter(page).display("1")))
    }
  })
  if has(s("body")) {
    counter(heading).update(0)
    set heading(numbering: chapter-format)
    show heading.where(level: 1): set text(size: 15pt, weight: "bold")
    show heading.where(level: 2): set align(left)
    show heading.where(level: 3): set align(left)
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      show text: upper
      h
    }
    show heading.where(level: 2): h => {
      show text: upper
      h
    }
    s("body")
  }
  if has(s("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering: "A.1.1", supplement: [Appendix])
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    show heading.where(level: 1, numbering: "A.1.1"): h => {
      pagebreak(weak: true)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if has(s("bibliography")) {
    front([REFERENCES], {
      set text(size: 12pt)
      set par(leading: 2pt, spacing: 12pt, justify: false)
      render-bib(slots.at("bib_manual", default: none))
      let raw = slots.bib_entries
      let numeric = raw.any(e => e.label != none)
      let sorted = if numeric { raw } else { raw.sorted(key: e => e.at("order", default: e.index)) }
      if sorted.len() > 0 {
        oni-bib-default(mode: "grid", entries: if numeric { sorted } else { sorted.enumerate().map(((i, e)) => {
          e.label = strong([#(i + 1).])
          e
        }) })
      }
    })
  }
  if named and not approved and (has(s("vita")) or has(s("committee"))){block(width:100%,above:6pt,below:6pt,[The curriculum vitae and committee record are included in the approved thesis. Choose the approved stage after approval.])}
  if named and approved and has(s("vita")) {front([CURRICULUM VITAE], s("vita"))}
  if named and approved and has(s("committee")) {
    front(if masters {[GENERAL TEST COMMITTEE]} else {[DOCTORAL COMMITTEE]}, s("committee"))
  }
}
