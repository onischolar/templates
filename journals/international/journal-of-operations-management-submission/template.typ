#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let available(k) = has(s(k))
  let mode = g("document_part", d: "manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "cover", "manuscript")
  let authors = if named {g("authors", d: ())} else {()}
  let title = g("title")
  set document(title: title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 11pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: .5in, all: true), leading: 14.3pt, spacing: 14.3pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set par(first-line-indent: 0pt, leading: 14.3pt, spacing: 14.3pt)
  show heading: set block(width: 100%, above: 25.3pt, below: 14.3pt, sticky: true)
  show heading: set text(size: 11pt, weight: "bold")
  show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
  show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  set math.equation(numbering: "(1)", number-align: right)
  set figure(gap: 5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, leading: 14.3pt, spacing: 14.3pt)
  show figure.caption: set block(width: 100%, sticky: true)
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)

  let title-block(t: title) = {
    if has(t) {
      block(width: 100%, below: 11pt, sticky: true, align(center, strong(t)))
    }
  }
  let section(label, key) = {
    if available(key) {
      heading(numbering: none, label)
      s(key)
      parbreak()
    }
  }
  let ident() = {
    set par(first-line-indent: 0pt)
    if has(g("short_title")) {block([Short title: #g("short_title")])}
    for a in authors {
      block(width: 100%, sticky: true, strong(a.name))
      let units = a.at("affiliation_list", default: ()).map(u => {
        if has(u.at("name_en", default: "")) {u.name_en}
        else {u.at("name", default: "")}
      }).filter(has).dedup()
      for field in (units.join("; "), a.at("address", default: ""), a.at("email", default: ""), a.at("phone", default: ""), a.at("orcid", default: "")) {
        if has(field) {block(field)}
      }
      if a.at("corresponding", default: false) {block([Corresponding author])}
    }
    section("Contact details", "contact-details")
    section("Author note", "author-note")
  }
  let disclosures() = {
    section("Acknowledgments", "acknowledgements")
    section("Funding", "funding")
    section("Conflicts of interest", "conflicts")
    section("Author contributions", "author-contributions")
    section("Ethics", "ethics")
    section("Data availability", "data-availability")
    section("AI use declaration", "ai-declaration")
  }
  let references() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak: true)
      heading(numbering: none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"), size: 11pt, leading: 14.3pt, entry-spacing: 14.3pt)
      } else {s("bib_manual")}
    }
  }
  let appendix() = {
    if not available("appendix") {return}
    pagebreak(weak: true)
    let raw = s("appendix")
    let pieces = if raw.has("children") {raw.children} else {(raw,)}
    let cuts = range(pieces.len()).filter(i => pieces.at(i).func() == heading and pieces.at(i).at("depth", default: 1) == 1)
    counter(heading).update(0)
    set heading(supplement: [Appendix], numbering: "A.1")
    show heading.where(level: 1): h => [
      #block(width: 100%, above: 25.3pt, below: 14.3pt, sticky: true)[
        *Appendix #context counter(heading).display("A")#if h.body != [Appendix] {[: #h.body]}*
      ]
    ]
    if cuts.len() == 0 {heading(level: 1)[Appendix]}
    raw
  }

  if mode == "title" {
    title-block()
    if named {
      ident()
      disclosures()
    }
  } else if mode == "cover" {
    title-block(t: [Cover letter])
    title-block()
    if named {
      ident()
      s("cover-letter")
    }
  } else if mode == "supplement" {
    title-block(t: [Supplementary material])
    title-block()
    s("supplement")
    if available("supplement"){references()}
  } else {
    title-block()
    if named {ident()}
    section("Abstract", "abstract")
    if meta.keywords_list.len() > 0 {
      block(width: 100%, [
        #emph[Keywords:] #meta.keywords_list.join("; ")
      ])
    }
    s("body")
    section("Notes", "notes")
    if named {disclosures()}
    references()
    appendix()
    if mode == "review-copy" {section("Supplementary material", "supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Separate supplementary material to view or export it.")}
  }
}
