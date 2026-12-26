#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let filled(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let degree-kind = get("degree", default: "phd")
  let phd = degree-kind == "phd"
  let degree = (phd: "Doctor of Philosophy", mtech: "Master of Technology", msc: "Master of Science").at(degree-kind)
  let candidate = if named and meta.authors.len() > 0 {
    if phd { meta.authors.first().name } else { meta.authors.map(a => a.name).join(", ") }
  } else { "" }
  let collective = not phd and named and meta.authors.len() > 1
  let supervisor = if named { get("supervisor") } else { "" }
  let institution = [INDIAN INSTITUTE OF TECHNOLOGY ROORKEE]
  let line-height = 18pt
  set document(title: if filled(meta.title) { meta.title } else { [Thesis] }, author: if filled(candidate) { (candidate,) } else { () })
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set page(width: 210mm, height: if phd { 280mm } else { 297mm }, margin: (left: 35mm, right: 12.5mm, top: 25mm, bottom: 12.5mm), numbering: none, header: none, footer: none, footer-descent: 5mm)
  set par(leading: line-height - 12pt, spacing: line-height - 12pt, justify: true, first-line-indent: 12pt)
  let center-text(body, size: 12pt, weight: "bold", style: "normal") = align(center, text(size: size, weight: weight, style: style, body))
  let seal(width) = {
    if get("emblem", default: "no") == "yes" and filled(slot("emblem")) {
      show figure: it => it.body
      block(width: width, slot("emblem"))
    }
  }
  {
    set par(leading: 4pt, spacing: 4pt, justify: false, first-line-indent: 0pt)
    v(8mm)
    center-text(upper(meta.title), size: if phd { 12pt } else { 16pt })
    v(2fr)
    if phd {
      center-text([A thesis submitted for the award of the degree of], weight: "regular")
      center-text(upper(degree))
    } else {
      center-text(if degree-kind == "mtech" { [M.Tech. Dissertation] } else { [M.Sc. Dissertation] })
    }
    v(1fr)
    center-text([by], weight: "regular", style: "italic")
    v(1fr)
    if filled(candidate) { center-text(upper(candidate)) }
    if named and filled(get("enrollment")) { center-text([Enrolment No. #get("enrollment")]) }
    v(2fr)
    if filled(slot("emblem")) { align(center, seal(44.45mm)) }
    v(1fr)
    if filled(get("department")) { center-text(upper(get("department")), size: 14pt) }
    center-text(institution, size: 14pt)
    center-text([ROORKEE – 247 667 (INDIA)], size: 14pt)
    if filled(get("month_year")) { center-text(upper(get("month_year")), size: 14pt) }
    v(8mm)
  }
  if phd {
    pagebreak()
    align(center + horizon, text(size: 12pt, [© INDIAN INSTITUTE OF TECHNOLOGY ROORKEE, #get("year") ALL RIGHTS RESERVED]))
  }
  pagebreak(weak: true)
  counter(page).update(if phd { 3 } else { 2 })
  set page(numbering: "i", footer: auto)
  set heading(numbering: none)
  show heading: set text(size: 14pt, weight: "bold", top-edge: 12pt)
  show heading: set par(leading: 6pt, spacing: 6pt, first-line-indent: 0pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 12pt)
  let front(title, content, outlined: true, start: true) = {
    if start { pagebreak(weak: true) }
    heading(numbering: none, outlined: outlined, title)
    content
  }
  if named {
    if filled(slot("emblem")) and get("emblem", default: "no") == "yes" {
      grid(columns: (19.05mm, 1fr), column-gutter: 3mm, align: top, seal(19.05mm), center-text([#institution #linebreak() ROORKEE], size: 16pt))
    } else {
      center-text([#institution #linebreak() ROORKEE], size: 16pt)
    }
    v(12mm)
    heading(numbering: none, outlined: true, underline([CANDIDATE'S DECLARATION]))
    if filled(slot("declaration")) {
      slot("declaration")
    } else {
      [#(if collective { "We certify" } else { "I certify" }) that the thesis entitled #strong(upper(meta.title)), submitted in fulfilment of the requirements for the degree of #degree, records original work carried out at the Indian Institute of Technology Roorkee.]
      if filled(supervisor) { [ The work was undertaken under the supervision of #supervisor.] }
      parbreak()
      [This work has not previously been submitted for any other degree at this or another institution.]
    }
    v(18mm)
    if collective {
      for a in meta.authors {
        align(right, block(width: 55mm, [#line(length: 55mm, stroke: .5pt) #linebreak() #a.name]))
      }
    } else {
      align(right, block(width: 55mm, [#line(length: 55mm, stroke: .5pt) #linebreak() #candidate]))
    }
    v(10mm)
    [The supervisor(s) certify the above declaration to the best of their knowledge.]
    v(18mm)
    align(right, block(width: 55mm, [#line(length: 55mm, stroke: .5pt) #linebreak() #supervisor #linebreak() Supervisor(s)]))
    [Date: #get("signed_date")]
  }
  if filled(slot("abstract")) {
    front([Abstract], {
      slot("abstract")
      if filled(meta.keywords) {
        parbreak()
        [*Keywords:* #meta.keywords]
      }
    })
  }
  if named and filled(slot("acknowledgements")) { front([Acknowledgement], slot("acknowledgements")) }
  if filled(slot("abbreviations")) or filled(slot("symbols")) {
    front([List of Abbreviations], {
      if filled(slot("abbreviations")) { slot("abbreviations") }
      if filled(slot("symbols")) { parbreak(); slot("symbols") }
    })
  }
  if filled(slot("body")) {
    front([Table of Contents], {
      set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 4pt)
      outline(title: none, target: heading.where(outlined: true), depth: 4, indent: 1.5em)
    }, outlined: false)
  }
  context {
    if query(figure.where(kind: image)).len() > 0 {
      front([List of Figures], { set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 4pt); outline(title: none, target: figure.where(kind: image)) })
    }
    if query(figure.where(kind: table)).len() > 0 {
      front([List of Tables], { set par(first-line-indent: 0pt, justify: false, leading: 3pt, spacing: 4pt); outline(title: none, target: figure.where(kind: table)) })
    }
  }
  if filled(slot("body")) or filled(slot("bibliography")) or filled(slot("appendix")) {
    pagebreak(weak: true)
    counter(page).update(1)
  }
  set page(numbering: "1", footer: auto)
  set figure(numbering: n => [#counter(heading).get().first().#n], gap: 8pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table: set text(size: 11pt)
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set math.equation(numbering: n => [(#counter(heading).get().first().#n)])
  let chapter(h) = {
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    h
  }
  if filled(slot("body")) {
    counter(heading).update(0)
    set heading(numbering: "1.1.1.1")
    show heading.where(level: 1): h => chapter(h)
    slot("body")
  }
  if filled(slot("bibliography")) {
    front([References], render-bib(slot("bibliography")))
  }
  if filled(slot("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    set heading(numbering: "A.1.1.1", supplement: [Appendix])
    set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
    set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
    show heading.where(level: 1): h => chapter(h)
    slot("appendix")
  }
}
