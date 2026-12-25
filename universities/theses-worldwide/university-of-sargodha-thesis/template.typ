#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let field(key) = if meta.at(key, default: none) == none { "" } else { str(meta.at(key)) }
  let slot(key) = slots.at(key, default: none)
  let present(key) = slot(key) not in (none, [])
  let named = not meta.is_blind
  let private(key) = if named { field(key) } else { "" }
  let people = if named { meta.authors.map(a => a.name).filter(n => n != "") } else { () }
  let author = if people.len() > 0 { people.join(", ") } else { "" }
  let names = (private("supervisor"), private("supervisor2")).filter(x => x != "")
  let degree = if field("degree_name") != "" { field("degree_name") } else {
    ("bs": "Bachelor of Science", "ms": "Master of Science", "mphil": "Master of Philosophy", "phd": "Doctor of Philosophy").at(field("degree_type"), default: "Master of Science")
  }
  let gap = 8.5pt
  let small-gap = 2pt
  let fresh() = pagebreak(weak: true)
  let plain(c) = if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join() } else if c.has("body") { plain(c.body) } else { "" }
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (left: 1.5in, right: 1in, top: 1in, bottom: 1in), numbering: none)
  set text(font: latin-serif, lang: "en", region: "US", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: gap, spacing: gap + 6pt, first-line-indent: 0pt)
  show link: set text(fill: black)
  let center-line(c, size: 18pt, bold: true) = block(width: 100%, above: 0pt, below: 0pt, {
    set par(justify: false, leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    align(center, text(size: size, weight: if bold { "bold" } else { "regular" }, c))
  })
  let logo() = if named and field("school_logo") != "" {
    align(center, image("/" + field("school_logo"), width: 55mm, alt: "University of Sargodha"))
  }
  let institution(size: 18pt, include-month: false, rule: false) = {
    if rule { line(length: 100%, stroke: 0.8pt); v(7pt) }
    for a in (field("department"), field("faculty")).filter(x => x != "") {
      center-line(upper(a), size: size)
    }
    center-line([UNIVERSITY OF SARGODHA], size: size)
    center-line([SARGODHA, PAKISTAN], size: size)
    let date = if include-month { (field("month"), field("year")).filter(x => x != "").join(" ") } else { field("year") }
    if date != "" { center-line(upper(date), size: size) }
  }
  // Binder's pattern, not a coloured paper page.
  center-line(upper(meta.title), size: 24pt)
  v(1fr)
  logo()
  v(1fr)
  if author != "" {
    center-line([BY], size: 16pt, bold: false)
    center-line(upper(author))
  }
  if private("student_id") != "" { center-line([ID: #private("student_id")]) }
  v(1.4fr)
  institution(rule: true)
  fresh()
  counter(page).update(1)
  set page(numbering: "i", number-align: center + bottom, footer-descent: 45%)
  {
    center-line(upper(meta.title), size: 20pt)
    v(1fr)
    logo()
    v(1fr)
    if author != "" { center-line(upper(author), size: 20pt) }
    if private("student_id") != "" { center-line([ID: #private("student_id")], size: 16pt) }
    if names.len() > 0 {
      v(10pt)
      center-line([SUPERVISED BY], size: 14pt, bold: false)
      for n in names { center-line(upper(n), size: 20pt) }
    }
    v(1fr)
    institution(size: 16pt, include-month: true)
  }
  fresh()
  {
    center-line(upper(meta.title), size: 20pt)
    v(1fr)
    logo()
    v(1fr)
    if author != "" { center-line(upper(author), size: 20pt) }
    if private("student_id") != "" { center-line([ID: #private("student_id")], size: 16pt) }
    if field("session") != "" { center-line([SESSION: #upper(field("session"))], size: 16pt) }
    v(14pt)
    center-line([THESIS SUBMITTED IN PARTIAL FULFILLMENT OF THE REQUIREMENTS FOR THE DEGREE OF], size: 14pt)
    center-line(upper(degree), size: 14pt)
    v(1fr)
    institution(size: 16pt)
  }
  let section(title, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: set block(above: 0pt, below: gap + 6pt, sticky: true)
    show heading: set par(justify: false, first-line-indent: 0pt)
    show heading: set text(size: 16pt, weight: "bold")
    align(center, heading(level: 1, title))
  }
  for (key, title) in (
    ("declaration", [Declaration]),
    ("supervisor-certificate", [Certificate from the Supervisors]),
    ("completion-certificate", [Research Completion Certificate]),
    ("dedication", [Dedication]),
    ("acknowledgements", [Acknowledgement]),
  ) {
    if present(key) and named {
      fresh()
      section(title)
      slot(key)
    }
  }
  if present("body") and plain(slot("body")) != "" {
    fresh()
    section([Table of Contents], listed: false)
    {
      set par(justify: false, leading: gap, spacing: gap, first-line-indent: 0pt)
      outline(title: none, depth: 4)
    }
  }
  context {
    for (k, title) in ((table, [List of Tables]), (image, [List of Figures])) {
      if query(figure.where(kind: k, outlined: true)).len() > 0 {
        fresh()
        section(title)
        set par(justify: false, leading: gap, spacing: gap, first-line-indent: 0pt)
        outline(title: none, target: figure.where(kind: k))
      }
    }
  }
  for (key, title) in (("abbreviations", [List of Abbreviations]), ("symbols", [Nomenclature]), ("publications", [List of Publications])) {
    if present(key) and (key != "publications" or named) {
      fresh()
      section(title)
      slot(key)
    }
  }
  if present("abstract") or field("sdg") != "" {
    fresh()
    section([Abstract])
    if present("abstract") { slot("abstract") }
    if field("sdg") != "" { parbreak(); strong[SDGs: ]; field("sdg") }
  }
  if present("body") or present("bibliography") or present("bib_manual") or present("appendix") {
    fresh()
    counter(page).update(1)
    set page(numbering: "1", number-align: top + right, header-ascent: 40%,
      header: context align(right, text(size: 10pt, counter(page).display("1"))))
    set heading(numbering: "1.1")
    counter(heading).update(0)
    let chapter-number(n) = [#counter(heading).get().first().#n]
    set figure(numbering: chapter-number, gap: 6pt)
    show figure.where(kind: table): set figure(supplement: [Table])
    show figure.where(kind: image): set figure(supplement: [Figure])
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: c => block(width: 100%, sticky: c.kind == table, above: 3pt, below: 3pt, {
      set par(first-line-indent: 0pt, justify: false, leading: gap, spacing: gap)
      set text(size: 12pt, weight: "regular")
      align(center, [#strong([#c.supplement #c.counter.display(c.numbering).]) #c.body])
      if c.kind == table { v(6pt) }
    })
    set table(align: left + top, inset: 4pt)
    show table.cell: set par(first-line-indent: 0pt, justify: false, leading: small-gap, spacing: small-gap)
    set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
    show math.equation.where(block: true): set math.equation(number-align: right)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: small-gap, spacing: small-gap)
    let reset-objects() = {
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
    }
    {
      show heading.where(level: 1): set heading(supplement: [Chapter])
      show heading.where(level: 1): h => {
        fresh()
        let number = counter(heading).at(h.location()).first()
        // Dedicated chapter separator as prescribed by the format guide.
        align(center + horizon, block(width: 100%, {
          center-line([Chapter #number], size: 20pt)
          v(10pt)
          center-line(h.body, size: 20pt)
        }))
        fresh()
        reset-objects()
        block(width: 100%, above: 6pt, below: gap + 6pt, sticky: true, {
          set par(first-line-indent: 0pt, justify: false)
          text(size: 16pt, weight: "bold", [#number. #h.body])
        })
      }
      let subheading(h, size) = block(width: 100%, above: gap + 6pt, below: gap + 6pt, sticky: true, {
        set par(first-line-indent: 0pt, justify: false)
        text(size: size, weight: "bold", [#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body])
      })
      show heading.where(level: 2): h => subheading(h, 14pt)
      show heading.where(level: 3): h => subheading(h, 12pt)
      show heading.where(level: 4): h => subheading(h, 12pt)
      slot("body")
    }
    if present("bibliography") or present("bib_manual") {
      fresh()
      section([References])
      set par(first-line-indent: 0pt, leading: gap, spacing: gap + 12pt)
      if present("bibliography") {
        render-bib(slot("bibliography"), size: 12pt, leading: gap, entry-spacing: gap + 12pt, hanging-indent: 0.5in)
      } else {
        slot("bib_manual")
      }
    }
    if present("appendix") {
      fresh()
      section([Appendices])
      counter(heading).update(0)
      set heading(numbering: "A.1", outlined: true)
      set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
      set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
      show heading.where(level: 1): set heading(supplement: [Appendix])
      show heading.where(level: 1): h => {
        if counter(heading).at(h.location()).first() > 1 { fresh() }
        reset-objects()
        block(width: 100%, above: 6pt, below: gap + 6pt, sticky: true, {
          set par(first-line-indent: 0pt, justify: false)
          text(size: 16pt, weight: "bold", [Appendix #numbering("A", counter(heading).at(h.location()).first()). #h.body])
        })
      }
      slot("appendix")
    }
  }
}
