#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  let au = meta.authors
  let mode = meta.at("export_part", default: "main")
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  let field(title, key) = if has(s(key)) { heading(numbering: none, title); s(key) }
  set page(paper: "a4", margin: 25mm)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(justify: true, leading: 1.8pt, spacing: 6pt)
  set heading(numbering: "1.1")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): it => context {
    let title = if it.numbering == "1.1" {
      [#numbering(it.numbering, ..counter(heading).at(it.location())) #upper(it.body)]
    } else { it.body }
    block(width: 100%, above: 18pt, below: 6pt, sticky: true, text(size: if it.numbering == "1.1" { 14pt } else { 12pt }, weight: "bold", title))
  }
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: 12pt, style: "italic", weight: "regular")
  show footnote: it => h(0.25em, weak: true) + [(#it.body)]
  show footnote.entry: none
  set footnote.entry(separator: [])
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Tab.])
  show figure: set align(left)
  show figure: set block(above: 8pt, below: 8pt)
  set table(align: left + top)
  show: oni-figures.with(layout: p => {
    let cap = block(width: 100%, sticky: p.kind == table, {
      set par(first-line-indent: 0pt)
      if p.number != none { [#p.number – #p.title] } else { p.title }
      if p.note != none { [ #p.note] }
      if p.translated != none { parbreak(); p.translated }
    })
    if p.kind == table { cap; v(6pt); p.body }
    else { p.body; v(6pt); cap }
    p.footnotes
  })
  let title() = block(width: 100%, below: 12pt, align(center, text(size: 14pt, weight: "bold", upper(meta.title))))
  let authors() = if named and au.len() > 0 {
    block(width: 100%, above: 6pt, below: 6pt, align(center, text(size: 14pt, weight: "bold", style: "italic", au.map(a => a.name).join(", "))))
  }
  let contact() = if named and au.len() > 0 {
    heading(numbering: none)[Contact information]
    for a in au {
      block(width: 100%, {
        strong(a.name)
        if has(a.at("affiliation", default: "")) { linebreak(); a.affiliation }
        if has(a.at("email", default: "")) { linebreak(); [E-mail: #a.email] }
        if has(a.at("orcid", default: "")) { linebreak(); [ORCID: #a.orcid] }
      })
    }
    s("author-note")
    s("biography")
  }
  let front() = {
    field([Abstract], "abstract")
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, text(style: "italic", [Keywords: #meta.keywords_list.join(", ")])) }
    if has(g("jel_codes")) { block(width: 100%, [JEL Classification: #g("jel_codes")]) }
  }
  let declarations() = {
    heading(numbering: none)[Declarations]
    let items = (
      ("ethics-approval", "Ethics approval and consent to participate", true),
      ("informed-consent", "Informed consent", false),
      ("consent-publication", "Consent for publication", false),
      ("data-availability", "Data availability", false),
      ("funding", "Funding", true),
      ("competing-interests", "Competing interests", false),
      ("author-contributions", "Authors’ contributions", true),
      ("ai-declaration", "Declaration of generative AI and AI-assisted technologies", false),
      ("registration", "Trial/study/review registration", false),
      ("acknowledgements", "Acknowledgements", true),
    )
    for (key, title, private) in items {
      block(width: 100%, above: 9pt, sticky: true, strong(title))
      let value = if private and not named { s("anonymous-" + key) } else { s(key) }
      let status = g(key.replace("-", "_") + "_status")
      if has(value) { value }
      else if status == "na" { [Not applicable.] }
      else if status == "none" {
        if key == "funding" { [This research received no specific grant from any funding agency in the public, commercial, or not-for-profit sectors.] }
        else if key == "competing-interests" { [The authors declare that they have no competing interests.] }
        else if key == "ai-declaration" { [The authors declare that no generative AI or AI-assisted technologies were used in the preparation of this manuscript.] }
      }
    }
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
    show heading.where(level: 1): it => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      it
    }
    let nr(n) = [#numbering("A", counter(heading).get().first()).#n]
    show figure.where(kind: image): set figure(numbering: nr)
    show figure.where(kind: table): set figure(numbering: nr)
    set math.equation(numbering: n => [(#nr(n))])
    s("appendix")
  }
  if mode == "title" or mode == "complete" {
    title()
    authors()
    front()
    contact()
    if mode == "title" { declarations() }
    if mode == "complete" { pagebreak(weak: true) }
  }
  if mode != "title" {
    title()
    if mode == "main" { authors() }
    front()
    if has(s("introduction")) { heading(level: 1)[Introduction]; s("introduction") }
    s("body")
    if has(s("conclusion")) { heading(level: 1)[Conclusion]; s("conclusion") }
    declarations()
    if has(s("bibliography")) { heading(numbering: none)[References]; render-bib(s("bibliography")) }
    appendix()
    if mode == "main" { contact() }
  }
}
