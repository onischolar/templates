#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let term = g("term")
  let year = term.match(regex("\\b[0-9]{4}\\b"))
  let emphasis = g("designated_emphasis")
  let partner = g("joint_partner")
  let degree = g("degree")
  let major = g("major")
  let chair = if named { g("chair") } else { "" }
  let dense = (names.len() > 8 or emphasis != "" or partner != "")
  let front(t, c) = { pagebreak(weak: true); heading(numbering: none)[#t]; c }
  let optional(t, k) = { if k in slots { front(t, slots.at(k)) } }
  let index(t, target) = context {
    if query(target).any(f => f.outlined) { front(t, outline(title: none, target: target)) }
  }

  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: 1in, numbering: none, footer-descent: 6pt)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 2.3pt, spacing: 9pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 0pt)
  show figure.caption: set text(size: 11pt)
  show figure.where(kind: table): set figure.caption(position: top)

  align(center, {
    set par(leading: 2.3pt, spacing: if dense { 10pt } else { 15.5pt })
    block[#meta.title]
    if names.len() > 0 {
      v(13pt)
      block[By]
      block[#names.join(", ")]
    }
    v(if dense { 14pt } else { 28pt })
    block[A dissertation submitted in partial satisfaction of the]
    block[requirements for the degree of]
    if degree != "" { block[#if partner != "" [Joint ]#degree] }
    if partner != "" { block[with #partner] }
    if major != "" { block[in]; block[#major] }
    if emphasis != "" {
      block[and the Designated Emphasis]
      block[in]
      block[#emphasis]
    }
    block[in the]
    block[Graduate Division]
    block[of the]
    block[University of California, Berkeley]
    if named and (chair != "" or "committee-members" in slots) {
      v(if dense { 13pt } else { 28pt })
      block[Committee in charge:]
      if chair != "" { v(if dense { 8pt } else { 12pt }); block[#chair] }
      if "committee-members" in slots {
        set par(leading: 14pt, spacing: 0pt)
        slots.at("committee-members")
      }
    }
    if term != "" { v(if dense { 13pt } else { 27pt }); block[#term] }
  })
  pagebreak(weak: true)
  if named and names.len() > 0 and not meta.at("no_copyright", default: false) {
    align(center, {
      v(1fr)
      block[Copyright#if year != none [ #year.text]]
      block[by]
      block[#names.join(", ")]
      v(1fr)
    })
  } else { block(height: 1pt, []) }
  pagebreak()
  set page(numbering: "1", number-align: center + bottom)
  counter(page).update(1)
  v(29pt)
  align(center, {
    set par(leading: 12pt, spacing: 15.5pt)
    show heading: set text(size: 12pt, weight: "regular")
    heading(numbering: none, outlined: false)[Abstract]
    v(9pt)
    block[#meta.title]
    if names.len() > 0 { block[by]; block[#names.join(", ")] }
    if degree != "" { block[#if partner != "" [Joint ]#degree#if major != "" [ in #major]] }
    if emphasis != "" { block[Designated Emphasis in #emphasis] }
    block[University of California, Berkeley]
    if chair != "" { block[#chair] }
  })
  v(46pt)
  slots.at("abstract", default: [])

  pagebreak(weak: true)
  set page(numbering: "i")
  counter(page).update(1)
  if named { optional("Dedication", "dedication") }
  front("Table of Contents", outline(title: none))
  index("List of Figures", figure.where(kind: image))
  index("List of Tables", figure.where(kind: table))
  index("List of Illustrations", figure.where(kind: "illustration").or(figure.where(kind: "photograph")).or(figure.where(kind: "plate")))
  optional("List of Symbols", "symbols")
  if named {
    optional("Preface", "preface")
    optional("Acknowledgments", "acknowledgements")
    optional("Curriculum Vitae", "curriculum-vitae")
  }
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  {
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    slots.body
  }
  if slots.bibliography != none { front("References", render-bib(slots.bibliography, leading: 2.3pt)) }
  if "appendix" in slots { front("Appendices", slots.appendix) }
}
