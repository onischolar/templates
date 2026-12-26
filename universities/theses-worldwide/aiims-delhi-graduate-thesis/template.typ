#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let setting(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let filled(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let degree-key = setting("degree", default: "phd")
  let phd = degree-key == "phd"
  let degree = (phd: "Doctor of Philosophy", md: "Doctor of Medicine", ms: "Master of Surgery", mds: "Master of Dental Surgery", dm: "Doctorate of Medicine", mch: "Master of Chirurgiae").at(degree-key)
  let candidate = if named and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let institution = [All India Institute of Medical Sciences, New Delhi]
  let guide = if named { setting("guide") } else { "" }
  let co-guides = if named and filled(setting("co_guide")) { setting("co_guide").split(regex(";\\s*")) } else { () }
  let base = 12pt
  let step = 20.7pt
  set document(title: if filled(meta.title) { meta.title } else { [Thesis] }, author: if filled(candidate) { (candidate,) } else { () })
  set text(font: latin-serif, size: base, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: if phd { (left: 40mm, right: 27mm, top: 30mm, bottom: 25mm) } else { (inside: 25.4mm, outside: 25.4mm, top: 18mm, bottom: 25mm) }, numbering: none, header: none, footer: none, footer-descent: 12mm)
  set par(first-line-indent: if phd { 12pt } else { 0pt }, leading: step - base, spacing: step - base, justify: true)
  let title-text(body, size: 12pt, weight: "bold", font: latin-serif, style: "normal") = align(center, text(size: size, weight: weight, font: font, style: style, body))
  let emblem(width) = {
    if setting("emblem", default: "no") == "yes" and filled(slot("emblem")) {
      show figure: it => it.body
      block(width: width, slot("emblem"))
    }
  }
  {
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 8pt, justify: false)
    v(if phd { 0mm } else { 19mm })
    title-text(if phd { meta.title } else { upper(meta.title) }, size: 18pt)
    v(2fr)
    if setting("emblem", default: "no") == "yes" and filled(slot("emblem")) {
      align(center, emblem(if phd { 44mm } else { 37mm }))
    }
    v(1fr)
    if phd {
      title-text([Thesis submitted to], size: 14pt, weight: "regular")
      title-text(institution, size: 14pt, weight: "regular")
      title-text([For the award of the degree of], size: 14pt, weight: "regular")
      v(15mm)
      title-text(upper(degree), size: 14pt)
    } else {
      title-text([Thesis submitted to the faculty of the], font: latin-sans)
      if filled(setting("department")) { title-text(setting("department"), font: latin-sans) }
      title-text(institution, font: latin-sans)
      title-text([in partial fulfilment of the requirement for the degree of], font: latin-sans)
      title-text(upper(degree), font: latin-sans)
      if filled(setting("specialty")) { title-text([(#upper(setting("specialty")))], font: latin-sans) }
    }
    v(2fr)
    grid(columns: (1fr, 1fr), column-gutter: 12mm, align: (left + top, right + top), text(weight: if phd { "regular" } else { "bold" }, if phd { setting("month_year") } else { upper(setting("month_year")) }), text(weight: if phd { "regular" } else { "bold" }, if phd { candidate } else { upper(candidate) }))
    if not phd { align(left, strong([AIIMS, NEW DELHI])) }
    v(13mm)
  }
  pagebreak()
  set heading(numbering: none)
  show heading: set text(weight: "bold", size: if phd { 14pt } else { 18pt }, top-edge: 12pt)
  show heading: set par(first-line-indent: 0pt, leading: step - base, spacing: step - base, justify: false)
  show heading: set block(above: step - base, below: step - base, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 12pt)
  let head-rule() = {
    if not phd {
      line(length: 100%, stroke: (paint: rgb("#856500"), thickness: 1.5pt))
      v(4.3pt)
    }
  }
  let front(title, body, start: true, outlined: false) = {
    if start { pagebreak(weak: true) }
    heading(numbering: none, outlined: outlined, title)
    head-rule()
    body
  }
  let certificate-letterhead() = {
    set par(first-line-indent: 0pt, leading: 2pt, spacing: 3pt, justify: false)
    if setting("emblem", default: "no") == "yes" and filled(slot("emblem")) {
      grid(columns: (18mm, 1fr), align: (left + top, right + top), emblem(18mm), text(size: 11pt, weight: "bold", [ALL INDIA INSTITUTE OF MEDICAL SCIENCES #linebreak() ANSARI NAGAR, NEW DELHI – 110029 (INDIA)]))
    } else {
      align(right, text(size: 11pt, weight: "bold", [ALL INDIA INSTITUTE OF MEDICAL SCIENCES #linebreak() ANSARI NAGAR, NEW DELHI – 110029 (INDIA)]))
    }
    if filled(setting("date")) { align(right, [Dated: #setting("date")]) }
    v(10mm)
    if filled(setting("department")) { title-text(setting("department"), size: 14pt) }
    line(length: 100%, stroke: 1pt)
  }
  if named {
    certificate-letterhead()
    heading(numbering: none, outlined: false, [Certificate])
    if filled(slot("certificate")) {
      slot("certificate")
    } else {
      [We certify that the thesis entitled #strong(meta.title) represents original work completed by #candidate at the All India Institute of Medical Sciences, New Delhi under our supervision.]
    }
    v(18mm)
    title-text([Chief #if phd { [Supervisor] } else { [Guide] }], size: 12pt)
    align(center, line(length: 45mm, stroke: .5pt))
    if filled(guide) { title-text(guide) }
    if filled(setting("department")) { title-text(setting("department"), weight: "regular") }
    title-text(institution, weight: "regular")
    if co-guides.len() > 0 {
      v(10mm)
      grid(columns: (1fr, 1fr), column-gutter: 10mm, row-gutter: 10mm, align: center + top, ..co-guides.map(g => {
        line(length: 42mm, stroke: .5pt)
        parbreak()
        [Co-#if phd { [Supervisor] } else { [Guide] }]
        parbreak()
        strong(g)
      }))
    }
    if phd or filled(slot("declaration")) {
      pagebreak(weak: true)
      certificate-letterhead()
      v(8mm)
      heading(numbering: none, outlined: false, [DECLARATION])
      if filled(slot("declaration")) { slot("declaration") } else {
        [I declare that this thesis, entitled #strong(meta.title), is my original work. Material from other sources has been acknowledged, and the work has not been submitted for another degree.]
      }
      v(24mm)
      align(left, block(width: 60mm, [#line(length: 55mm, stroke: .5pt) #linebreak() #candidate]))
      if filled(setting("roll_no")) { [Roll No. #setting("roll_no")] }
      if filled(setting("department")) { parbreak(); setting("department") }
    }
    if filled(slot("dedication")) {
      pagebreak(weak: true)
      align(center + horizon, text(size: 18pt, style: "italic", slot("dedication")))
    }
    if filled(slot("acknowledgements")) { front([ACKNOWLEDGEMENTS], slot("acknowledgements")) }
  }
  if filled(slot("abbreviations")) { front([ABBREVIATIONS], slot("abbreviations")) }
  if filled(slot("body")) {
    front(if phd { [TABLE OF CONTENTS] } else { [CONTENTS] }, {
      set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
      show outline.entry.where(level: 1): set text(weight: if phd { "bold" } else { "regular" })
      show outline.entry: e => {
        let target = e.element
        link(target.location(), block(width: 100%, pad(left: (e.level - 1) * 1.4em, {
          if target.numbering != none {
            let num = counter(heading).at(target.location())
            numbering(target.numbering, ..num)
            h(4pt)
          }
          target.body
          box(width: 1fr)
          e.page()
        })))
      }
      outline(title: none, target: heading.where(outlined: true), depth: if phd { 5 } else { 2 }, indent: 1.4em)
    })
  }
  context {
    if query(figure.where(kind: image)).len() > 0 { front([LIST OF FIGURES], { set par(first-line-indent: 0pt, leading: 3pt, spacing: 5pt); outline(title: none, target: figure.where(kind: image)) }) }
    if query(figure.where(kind: table)).len() > 0 { front([LIST OF TABLES], { set par(first-line-indent: 0pt, leading: 3pt, spacing: 5pt); outline(title: none, target: figure.where(kind: table)) }) }
  }
  if not phd and (filled(slot("abstract")) or filled(slot("body"))) {
    set page(numbering: "1", footer: context align(right, counter(page).display("1")))
    if filled(slot("abstract")) { front([ABSTRACT], slot("abstract"), outlined: true) }
  }
  if phd and filled(slot("abstract")) {
    front([ABSTRACT], {
      slot("abstract")
      if filled(meta.keywords) { parbreak(); [*Keywords:* #meta.keywords] }
    })
  }
  if filled(slot("body")) or filled(slot("bibliography")) or filled(slot("appendix")) {
    pagebreak(weak: true)
    if phd { counter(page).update(1) }
  }
  set page(numbering: "1", footer: context align(right, counter(page).display("1")))
  set figure(numbering: if phd { n => [#counter(heading).get().first().#n] } else { "1" }, gap: 8pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table: set text(size: 11pt)
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set math.equation(numbering: if phd { n => [(#counter(heading).get().first().#n)] } else { "(1)" })
  let chapter(it) = {
    pagebreak(weak: true)
    if phd {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    if phd { it } else { upper(it); head-rule() }
  }
  if filled(slot("body")) {
    counter(heading).update(0)
    set heading(numbering: if phd { "1.1.1.1.1" } else { none })
    show heading.where(level: 1): it => chapter(it)
    slot("body")
  }
  if filled(slot("bibliography")) {
    if phd {
      pagebreak(weak: true)
      heading(level: 1, numbering: "1.", [REFERENCES])
      render-bib(slot("bibliography"))
    } else {
      front([BIBLIOGRAPHY], render-bib(slot("bibliography")), outlined: true)
    }
  }
  if filled(slot("publications")) {
    if phd { pagebreak(weak: true); counter(page).update(1); set page(numbering: "i", footer: auto); front([AWARD AND PUBLICATION], slot("publications"), outlined: true, start: false) } else { front([PUBLICATIONS], slot("publications"), outlined: true) }
  }
  if filled(slot("appendix")) {
    pagebreak(weak: true)
    if phd {
      if not filled(slot("publications")) { counter(page).update(1) }
    }
    set page(numbering: if phd { "i" } else { "1" }, footer: if phd { auto } else { context align(right, counter(page).display("1")) })
    counter(heading).update(0)
    set heading(numbering: "A.1.1", supplement: [Annexure])
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    show heading.where(level: 1): it => {
      pagebreak(weak: true)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      if phd { it } else { upper(it); head-rule() }
    }
    slot("appendix")
  }
}
