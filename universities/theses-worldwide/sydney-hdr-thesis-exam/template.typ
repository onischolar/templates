#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let flag(k) = meta.at(k, default: false)
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let signers = authors.join(", ")
  let degree = g("degree")
  let year = g("submission_year")
  let school = if named { g("faculty") } else { "" }
  let sect(label, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed)[#label]
    body
  }
  let real-signature(key, label) = {
    set text(size: 10pt)
    v(9pt)
    if key in slots {
      block(breakable: false, {
        let raw(c) = {
          if c.func() == figure { c.body }
          else if c.has("children") { c.children.map(raw).join() }
          else { c }
        }
        show image: set image(width: auto, height: 9mm, fit: "contain")
        raw(slots.at(key))
      })
    } else {
      v(10pt)
      line(length: 55mm, stroke: .4pt)
    }
    [ #label]
  }
  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: 25mm, numbering: none)
  set text(font: latin-serif + zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(leading: 6pt, spacing: 8pt)
  align(center, {
    v(1fr)
    block(text(size: 24pt, weight: "bold", meta.title))
    if authors.len() > 0 { v(15pt); block[#signers] }
    v(14pt)
    if degree != "" {
      if flag("creative") [
        A thesis submitted as partial fulfilment of the requirements of the degree of #degree
      ] else [
        A thesis submitted to fulfil the requirements of the degree of #degree
      ]
    }
    v(14pt)
    if school != "" { block[#school] }
    [The University of Sydney]
    if year != "" { v(7pt); block[#year] }
    v(1fr)
  })
  if named {
    sect("Statement of originality", listed: false, [
      This is to certify that the content of this thesis is my own work.
      This thesis has not been submitted for any other degree or purpose.

      I certify that the intellectual content of this thesis is the product of my own work,
      and that all assistance received in preparing this thesis and all sources have been acknowledged.

      #if authors.len() > 0 [#signers]
      #real-signature("originality-signature", [Candidate’s handwritten signature])
    ])
  }
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  let abstract = slots.at("abstract", default: slots.at("abstract-en", default: none))
  if abstract != none { sect("Abstract", abstract) }
  if named and ("acknowledgements" in slots or "funding" in slots or "ai-disclosure" in slots or flag("rtp")) {
    sect("Acknowledgements", {
      slots.at("acknowledgements", default: [])
      if "funding" in slots { parbreak(); slots.funding }
      if flag("rtp") [
        #parbreak()
        This research was supported by The Commonwealth through an Australian Government Research
        Training Program (RTP) Scholarship DOI #link("https://doi.org/10.82133/C42F-K220")[https://doi.org/10.82133/C42F-K220].
      ]
      if "ai-disclosure" in slots {
        heading(level: 2, numbering: none)[Generative AI disclosure]
        slots.at("ai-disclosure")
      }
    })
  }
  if named and "authorship-attribution" in slots {
    sect("Authorship attribution statement", {
      slots.at("authorship-attribution")
      real-signature("candidate-attribution-signature", [Candidate’s handwritten signature and date])
      v(12pt)
      real-signature("supervisor-attribution-signature", [Lead supervisor’s handwritten signature and date])
    })
  }
  pagebreak(weak: true)
  outline(title: [Table of Contents])
  if flag("list_exhibits") {
    sect("List of figures and tables", {
      outline(title: none, target: figure.where(kind: image))
      outline(title: none, target: figure.where(kind: table))
    })
  }
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  slots.body
  if slots.at("bibliography",default:none) not in (none,[],[ ]) { sect("References", render-bib(slots.bibliography)) }
  if "appendix" in slots { sect("Appendices", slots.appendix) }
}
