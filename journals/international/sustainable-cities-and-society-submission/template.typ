#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], (), [ ])
  let part = g("document_part", d: "preview")
  let named = not meta.is_blind and part in ("title", "preview", "main",)
  let authors = if named {meta.authors} else {()}
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) {u.name_en} else {u.name}).filter(has).dedup()
  let institutions = authors.map(units).flatten().dedup()
  let marks(a) = units(a).map(u => numbering("a", institutions.position(v => v == u) + 1)).join(",")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: .85em, bottom-edge: -.15em)
  set par(first-line-indent: 0pt, leading: 9pt, spacing: 10pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 16pt, below: 8pt, sticky: true)
  show heading.where(level: 2): set text(size: 12pt, style: "italic")
  show heading.where(level: 3): set text(size: 11pt, style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular")
  show heading.where(level: 5): set text(size: 10.5pt, weight: "regular", style: "italic")
  set math.equation(numbering: "(1)")
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(stroke: (x: none, y: .45pt), inset: (x: 4pt, y: 4pt), align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let section(k, title) = if has(s(k)) {
    let c = s(k)
    let nodes = c.fields().at("children", default: (c,))
    if not nodes.any(x => x.func() == heading and x.at("depth", default: 1) == 1) {
      heading(numbering: none, title)
    }
    c
  }
  let title() = if has(meta.title) {block(width: 100%, below: 12pt, sticky: true, text(size: 17pt, weight: "bold", meta.title))}
  let title-page() = {
    title()
    if authors.len() > 0 {
      block(width: 100%, below: 6pt, authors.map(a => [#a.name#if marks(a) != "" {super(marks(a))}#if a.at("corresponding", default: false) {super("*")}]).join(", "))
      for (i,u) in institutions.enumerate() {block(width: 100%, below: 4pt, [#super(numbering("a", i + 1)) #u])}
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        block(width: 100%, below: 5pt, [*Corresponding author:* #a.name#if has(a.at("email", default: "")) {[, #a.email]}])
      }
      if has(g("correspondence_address")) {block(width: 100%, [*Correspondence address:* #g("correspondence_address")])}
    }
    section("present-addresses", [Present addresses])
    section("acknowledgements", [Acknowledgments])
    section("competing-interests", [Declaration of competing interests])
    section("funding", [Funding])
    section("author-contributions", [CRediT authorship contribution statement])
  }
  let notice(label, output) = block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [#label: Not included in this submission — export Document output → #output.]))
  let omitted-image(f) = context {
    let p = oni-parts(f)
    if p == none {return f}
    let n = counter(figure.where(kind: image)).at(f.location()).first()
    block(width: 100%, above: 6pt, below: 6pt, [
      #strong[#f.supplement #numbering(f.numbering,n).]
      #if p.title != none {p.title}
      #linebreak()
      #text(style: "italic", [Not included in this submission — upload the original source image separately.])
    ])
    if p.translated != none {block(p.translated)}
    if p.note != none {block(p.note)}
    p.footnotes
  }
  let appendix() = if has(s("appendix")) {
    let ap = s("appendix")
    let parts = ap.fields().at("children", default: (ap,))
    let starts = range(parts.len()).filter(i => parts.at(i).func() == heading and parts.at(i).at("depth", default: 1) == 1)
    for i in range(calc.max(1, starts.len())) {
      let letter = numbering("A", i + 1)
      let start = if i == 0 {0} else {starts.at(i)}
      let stop = starts.at(i + 1, default: parts.len())
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 {letter} else {letter + "." + n.pos().slice(1).map(str).join(".")})
        show heading.where(level: 1): h => block(width: 100%, above: 16pt, below: 8pt, sticky: true, strong([Appendix #letter.#if h.body != [Appendix] { [ #h.body] }]))
        show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
        show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
        set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
        if starts.len() == 0 {heading(level: 1)[Appendix]}
        parts.slice(start, stop).join()
      }
    }
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"), size: 11pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: .5in)}
    else {s("bib_manual")}
  }
  let title-details = authors.len() > 0 or has(g("correspondence_address")) or ("present-addresses", "acknowledgements", "competing-interests", "funding", "author-contributions").any(k => has(s(k)))
  if part == "title" or (named and part == "preview" and title-details) {
    title-page()
    if part == "preview" {pagebreak(weak: true)}
  }
  if part in ("preview", "main") {
    if named and part=="main"{title-page()}else{title()}
    if has(s("abstract")) {heading(numbering: none)[Abstract];s("abstract")}
    if meta.keywords_list.len() > 0 {block(width: 100%, [*Keywords:* #meta.keywords_list.join("; ")])}
    {
      show figure.where(kind: image): f => if part == "main" {omitted-image(f)} else {f}
      s("body")
      section("tables", [Tables])
      section("figures", [Figures])
      appendix()
    }
    section("data-availability", [Data availability])
    section("ai-declaration", [Declaration of generative AI and AI-assisted technologies])
    refs()
    section("figure-legends", [Figure captions])
    if part == "main" {
      if has(s("highlights")) {notice("Highlights", "Highlights")}
      if has(s("supplementary")) {notice("Supplementary material", "Supplementary material")}
    }
  }
  if part == "highlights" or (part == "preview" and has(s("highlights"))) {
    if part == "preview" {pagebreak(weak: true)}
    section("highlights", [Highlights])
  }
  if part == "supplement" or (part == "preview" and has(s("supplementary"))) {
    if part == "preview" {pagebreak(weak: true)}
    heading(numbering: none)[Supplementary material]
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    s("supplementary")
    if part == "supplement" {refs()}
  }
}
