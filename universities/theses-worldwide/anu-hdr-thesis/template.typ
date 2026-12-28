#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let crop-wrapper(c) = {
  if c.func() == figure { c.body }
  else if c.has("children") { c.children.map(crop-wrapper).join() }
  else { c }
}
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let flag(k) = meta.at(k, default: false)
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.join(", ")
  let d = g("degree")
  let date = g("submission_date")
  let year = date.match(regex("\\b[0-9]{4}\\b"))
  let b4 = flag("paper_b4")
  let sect(label, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed)[#label]
    body
  }
  set document(title: meta.title, author: names)
  set page(width: if b4 { 250mm } else { 210mm }, height: if b4 { 353mm } else { 297mm },
    margin: 25mm, footer-descent: 25pt, numbering: none)
  set text(font: latin-sans.slice(0, 3) + zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(leading: if flag("double_spacing") { 15.6pt } else { 8.7pt }, spacing: 8pt)
  show quote.where(block: true): set par(leading: 0pt)
  show footnote.entry: set par(leading: 0pt)
  show footnote.entry: set text(size: 9pt)
  align(center, {
    v(1.2fr)
    block(text(size: 23pt, weight: "bold", meta.title))
    v(13pt)
    if names.len() > 0 { block[#author] }
    v(13pt)
    if d != "" [A thesis submitted for the degree of #d of The Australian National University.]
    else [The Australian National University]
    if date != "" { v(8pt); block[#date] }
    v(1.8fr)
    if names.len() > 0 {
      [
        © Copyright by #author#if year != none [ #year.text] \
        All Rights Reserved
      ]
    }
  })
  if named {
    sect("Declaration", listed: false, [
      #if "author-contributions" in slots { slots.at("author-contributions") } else [
        I declare that this thesis is my own original work except where otherwise acknowledged.
      ]
      #if "thesis-length" in slots [
        #parbreak()
        Thesis length: #slots.at("thesis-length")
      ]
      #v(18pt)
      #if "candidate-signature" in slots {
        block({
          show image: set image(width: auto, height: 9mm, fit: "contain")
          crop-wrapper(slots.at("candidate-signature"))
        })
      } else { line(length: 55mm, stroke: .4pt) }
      #linebreak()
      Candidate signature
    ])
  }
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  if named and ("acknowledgements" in slots or "funding" in slots or "editorial-assistance" in slots or "ai-disclosure" in slots or flag("rtp")) {
    sect("Acknowledgements", {
      if "acknowledgements" in slots { slots.acknowledgements; parbreak() }
      if "funding" in slots { slots.funding; parbreak() }
      if flag("rtp") [
        This research was supported by the Commonwealth through an Australian Government Research Training
        Program Scholarship #text("[DOI: ")#link("https://doi.org/10.82133/C42F-K220")[https://doi.org/10.82133/C42F-K220]#text("].")
      ]
      if "editorial-assistance" in slots { parbreak(); slots.at("editorial-assistance") }
      if "ai-disclosure" in slots { parbreak(); slots.at("ai-disclosure") }
    })
  }
  let a = slots.at("abstract", default: slots.at("abstract-en", default: none))
  if a != none {
    sect("Abstract", {
      show emph: x => x.body
      show strong: x => x.body
      show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract.")
      show figure.where(kind: table): set figure(alt:"Table omitted from the abstract.")
      show figure.where(kind: image): _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.]); show figure.where(kind: table): _ => block(width:100%, above:4pt, below:4pt, [Table omitted from the abstract in this format. Move it to the main text.])
      show image: _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.])
      let omitted-raw-table=<oni-abstract-raw-table>
      show table: _ => [#metadata(none)#omitted-raw-table]
      a
      context if query(omitted-raw-table).len()>0 {
        block(width:100%,above:4pt,below:4pt,[Uncaptioned table omitted from the abstract in this format. Move it to the main text.])
      }
    })
  }
  context if query(heading.where(outlined:true)).len()>0{
    pagebreak(weak:true);outline(title:[Table of Contents]);pagebreak(weak:true)
  }
  set page(numbering: "1")
  counter(page).update(1)
  { set par(spacing: if flag("double_spacing") { 15.6pt } else { 8.7pt }); slots.body }
  if "appendix" in slots { sect("Appendices", slots.appendix) }
  if slots.at("bibliography",default:none) not in (none,[],[ ]) { sect("Bibliography", render-bib(slots.bibliography, leading: 0pt, entry-spacing: 6pt)) }
}
