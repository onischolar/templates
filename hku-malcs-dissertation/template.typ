#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let words(body) = {
  let plain(c) = {
    if c.has("text") { c.text }
    else if c.has("children") { c.children.map(plain).join() }
    else if c.has("body") { plain(c.body) }
    else { " " }
  }
  plain(body).matches(regex("[[:alnum:]]+(?:[-’'][[:alnum:]]+)*")).len()
}

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let qualifications = meta.at("prior_qualifications", default: "")
  let date = meta.at("submission_date", default: "")
  let date-line = if date != "" [in #date]
  let english = slots.at("abstract-en", default: slots.at("abstract", default: none))
  let title = if "english-title" in slots { [#slots.at("english-title") \ #meta.title] } else { meta.title }
  let middle(c) = align(center, c)
  let sect(label, body, listed: true) = {
    pagebreak(weak: true)
    heading(level: 1, numbering: none, outlined: listed)[#label]
    body
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (left: 38mm, right: 35mm, top: 25mm, bottom: 25mm), numbering: none)
  set text(font: latin-serif + zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(leading: 6pt, spacing: 8pt)
  if english != none {
    middle[
      Abstract of dissertation entitled
      #v(8pt)
      #title
      #if names.len() > 0 {
        v(8pt)
        [*Submitted by*]
        linebreak()
        names.join(", ")
      }
      #v(8pt)
      for the degree of Master of Arts \
      at The University of Hong Kong
      #if date != "" { linebreak(); date-line }
    ]
    v(12pt)
    text(lang: "en", english)
    v(8pt)
    [*Words Count:* #words(english)]
    pagebreak(weak: true)
  }
  middle[
    #block(title)
    #if names.len() > 0 {
      v(12pt)
      [by]
      v(8pt)
      names.join(", ")
      if qualifications != "" { linebreak(); qualifications }
    }
    #v(1fr)
    A dissertation submitted \
    in partial fulfillment of the requirements \
    for the Degree of Master of Arts \
    at The University of Hong Kong
    #if date != "" { v(18pt); date }
    #v(52pt)
  ]
  if names.len() > 0 {
    sect("Declaration", listed: false, [
      I declare that this dissertation represents my own work, except where due
      acknowledgement is made, and that it has not been previously included in a
      thesis, dissertation, portfolio, individual project or report submitted to
      this University or to any other institution for a degree, diploma or other qualifications.
      #v(18pt)
      Signed: #line(length: 60mm, stroke: 0.4pt) \
      #names.join(", ")
    ])
  }
  pagebreak(weak: true)
  set page(numbering: "1", number-align: center + bottom)
  counter(page).update(1)
  if "acknowledgements" in slots and not meta.is_blind {
    sect("Acknowledgements", slots.acknowledgements)
  }
  context if query(heading.where(outlined:true)).len()>0 {
    pagebreak(weak:true); outline(title:[Table of Contents],depth:3)
  }
  if "abbreviations" in slots { sect("List of Abbreviations", slots.abbreviations) }
  pagebreak(weak: true)
  slots.body
  if "glossary" in slots { sect("Glossary", slots.glossary) }
  if "appendix" in slots { sect("Appendix", slots.appendix) }
  if not meta.is_blind and "ai-transcript" in slots and "ai-explanation" in slots {
    sect("Appendix: AI tool use", [
      *Record of conversations* #parbreak() #slots.at("ai-transcript")
      #parbreak()
      *Explanation* #parbreak() #slots.at("ai-explanation")
    ])
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]) { sect("Bibliography", render-bib(slots.bibliography)) }
}
