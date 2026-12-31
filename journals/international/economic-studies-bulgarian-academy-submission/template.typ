#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  let au = meta.authors
  let jel = meta.at("jel_codes", default: "")
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  set page(paper: "a4", margin: (x: 40mm, y: 55mm), footer-descent: 6mm, footer: context {
    let n = counter(page).get().first()
    align(if calc.odd(n) { right } else { left }, text(size: 8pt, str(n)))
  })
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 1.5pt, spacing: 6pt, first-line-indent: 0pt)
  set heading(numbering: "1.1.")
  show heading: set block(above: 12pt, below: 12pt, sticky: true)
  show heading: set text(size: 10pt, weight: "bold")
  show heading.where(level: 2): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 3): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 4): set text(size: 10pt, weight: "regular", style: "italic")
  show footnote.entry: set text(size: 9pt, style: "italic")
  set footnote.entry(separator: line(length: 40%, stroke: 0.5pt))
  show figure: set align(center)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: center + horizon)
  show: oni-figures.with(layout: p => {
    block(width: 100%, sticky: true, align(center, {
      set text(size: 10pt, weight: "bold", style: "italic")
      set par(justify: false)
      if p.number != none { [#p.number. #p.title] } else { p.title }
      if p.translated != none { parbreak(); p.translated }
    }))
    v(6pt)
    p.body
    if p.note != none { v(3pt); align(center, text(size: 8pt, style: "italic", p.note)) }
    p.footnotes
  })
  if named and au.len() > 0 {
    block(width: 100%, {
      set text(size: 10pt, style: "italic")
      set par(spacing: 0pt, leading: 1.5pt)
      for (i, a) in au.enumerate() {
        let details = (a.name, a.at("affiliation", default: ""), a.at("email", default: ""), if has(a.at("orcid", default: "")) { "ORCID: " + a.orcid } else { "" }).filter(has)
        [#a.name#if details.len() > 1 or (i == 0 and has(s("author-note"))) {
          footnote({ details.join(", "); if i == 0 and has(s("author-note")) { [; #s("author-note")] } })
        }]
        linebreak()
      }
    })
  }
  if named and au.len() == 0 and has(s("author-note")) { block(width: 100%, text(size: 9pt, style: "italic", s("author-note"))) }
  block(width: 100%, above: 9pt, below: 12pt, align(center, par(justify: false, first-line-indent: 0pt, text(size: 12pt, weight: "bold", upper(meta.title)))))
  block(width: 100%, inset: (x: 28.3pt), below: 12pt, {
    set text(size: 9pt, style: "italic")
    set par(leading: 1.35pt, spacing: 0pt)
    if has(s("abstract")) { [*Abstract:* #s("abstract")]; parbreak() }
    if meta.keywords_list.len() > 0 { [*Keywords:* #meta.keywords_list.join("; ")]; parbreak() }
    if has(jel) { [*JEL:* #jel] }
  })
  if has(s("introduction")) { heading(level: 1)[Introduction]; s("introduction") }
  s("body")
  if has(s("conclusion")) { heading(level: 1)[Conclusion]; s("conclusion") }
  for (k, title) in (
    ("acknowledgements", "Acknowledgments"),
    ("funding", "Funding"),
    ("author-contributions", "Contribution of individual authors"),
    ("competing-interests", "Conflict of Interests"),
    ("ai-declaration", "Declaration of Generative AI and AI-assisted technologies in the writing process"),
  ) {
    let compulsory = k in ("author-contributions", "competing-interests", "ai-declaration")
    if (compulsory or has(s(k))) and (named or k == "ai-declaration") {
      heading(level: 1, numbering: none, title)
      if has(s(k)) { s(k) }
      else if k == "competing-interests" and meta.at("conflict_status", default: "") == "none" {
        [The authors declare no competing interests.]
      } else if k == "ai-declaration" and meta.at("ai_status", default: "") == "none" {
        [The authors did not use generative AI or AI-assisted technologies in preparing this manuscript.]
      }
    }
  }

  if has(s("bibliography")) {
    heading(level: 1, numbering: none)[References]
    render-bib(s("bibliography"), size: 8pt, leading: 1.2pt, entry-spacing: 0pt, hanging-indent: 10mm)
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
    s("appendix")
  }
}
