#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let alphabetical(c) = {
  let plain(x) = if x.has("text") { x.text } else if x.has("children") {
    x.children.map(plain).join()
  } else if x.has("body") { plain(x.body) } else { "" }
  if not c.has("children") { return c }
  let entries = ()
  let entry = []
  for child in c.children {
    if child.func() == parbreak { entries.push(entry); entry = [] } else { entry += child }
  }
  entries.push(entry)
  entries.filter(e => plain(e) != "").sorted(key: e => lower(plain(e))).join(parbreak())
}

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let named = names.len() > 0
  let degree = g("degree")
  let year = g("award_year")
  let school = if not meta.is_blind { g("academic_unit") } else { "" }
  let holder = slots.at("rights-owner", default: names.join(", "))
  let middle(c) = align(center, c)
  let line-field(c) = if c != "" { block[#c] }
  let labelled(k, label) = if g(k) != "" { block[#label: #g(k)] }
  let next-recto() = pagebreak(weak: true, to: "odd")
  let sect(label, body) = {
    pagebreak(weak: true)
    heading(numbering: none)[#label]
    body
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: 25mm, numbering: none)
  set text(font: latin-serif + zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(leading: 15.6pt, spacing: 15.6pt)
  show quote.where(block: true): set par(leading: 0pt)
  show footnote.entry: set par(leading: 0pt)
  show table: set par(leading: 0pt)
  show heading.where(numbering: none): set align(center)
  show heading.where(numbering: none): set text(size: 12pt, weight: "bold")
  middle[
    #v(.8fr)
    #block(meta.title)
    #if named {
      v(1.05fr)
      block[by]
      v(.62fr)
      block[#names.join(", ")]
    }
    #v(1.08fr)
    #line-field(degree)
    #v(1.40fr)
    #line-field(year)
    #v(.52fr)
    #image("um-logo.png", width: 44mm, alt: "University of Macau emblem and wordmark")
    #v(.42fr)
    #line-field(school)
    University of Macau
    #v(.72fr)
  ]
  next-recto()
  middle[
    #v(.9fr)
    #block(meta.title)
    #if named { v(1.03fr); block[by]; v(.58fr); block[#names.join(", ")] }
    #if named {
      for (key, label) in (("supervisor", [SUPERVISOR]), ("co_supervisors", [CO-SUPERVISOR]), ("department", [DEPARTMENT])) {
        if g(key) != "" { v(1fr); labelled(key, label) }
      }
    }
    #v(1fr)
    #line-field(degree)
    #v(.64fr)
    #line-field(year)
    #v(.55fr)
    #line-field(school)
    University of Macau
    #v(.84fr)
  ]
  next-recto()
  if named and holder != "" {
    v(75mm)
    middle[Author’s right#if year != "" [ #year] by \ #holder]
    next-recto()
  }
  set page(binding: left, margin: (inside: 40mm, outside: 25mm, y: 25mm), numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  if not meta.is_blind and ("acknowledgements" in slots or "genai-disclosure" in slots) {
    sect("Acknowledgements", {
      slots.at("acknowledgements", default: [])
      if "genai-disclosure" in slots {
        parbreak()
        [The use of one or more generative AI tools in the preparation of this thesis/report is in compliance
        with the guidelines, rules, and regulations of the University.]
        parbreak()
        slots.at("genai-disclosure")
      }
    })
  }
  let abstract = slots.at("abstract-en", default: slots.at("abstract", default: none))
  if abstract != none { sect("Abstract", abstract) }
  sect("Declaration", [
    I declare that the thesis here submitted is original except for the source materials explicitly acknowledged
    and that this thesis as a whole, or any part of this thesis has not been previously submitted for the
    same degree or for a different degree.

    I also acknowledge that I have read and understood the Rules on Handling Student Academic Dishonesty
    and the Regulations of the Student Discipline of the University of Macau.
  ])
  pagebreak(weak: true)
  outline(title: [Table of Contents], indent: 1.6em)
  pagebreak(weak: true)
  heading(numbering: none)[List of Tables and Figures]
  outline(title: none, target: figure.where(kind: table))
  outline(title: none, target: figure.where(kind: image))
  if "glossary" in slots { sect("Glossary", alphabetical(slots.glossary)) }
  if "abbreviations" in slots { sect("List of Abbreviations", alphabetical(slots.abbreviations)) }
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  {
    set heading(numbering: (..nums) => if nums.pos().len() == 1 {
      [Chapter #nums.pos().first()]
    } else { numbering("1.1", ..nums) })
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    set par(spacing:24pt)
    slots.body
  }
  if slots.at("bibliography",default:none) not in (none, [], [ ]) { sect("References", {
    set par(leading: 0pt)
    render-bib(slots.bibliography)
  }) }
  if "appendix" in slots { sect("Appendices", slots.appendix) }
  if not meta.is_blind and "publications" in slots { sect("Author’s Publications", slots.publications) }
}
