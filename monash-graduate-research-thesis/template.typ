#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let contents(c) = {
  if c.func() == figure { c.body }
  else if c.has("children") { c.children.map(contents).join() }
  else { c }
}

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let flag(k) = meta.at(k, default: false)
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.join(", ")
  let year = g("year")
  let degree = g("degree")
  let signed-line(key, label) = {
    let line-mark() = line(length: 55mm, stroke: .4pt)
    [#label: #if key not in slots { line-mark() }]
    if key in slots {
      v(5pt)
      block({
        show image: set image(width: auto, height: 9mm, fit: "contain")
        show image.where(alt: none): set image(alt: if key == "student-signature" { "Student signature" } else { "Main supervisor signature" })
        contents(slots.at(key))
      })
    }
  }
  let field(c) = if c != "" { block[#c] }
  let part(label, body, size: 14pt, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed)[#text(size: size, label)]
    body
  }
  let no-prior = [and contains no material which has been accepted for the award of any other degree
    or diploma at any university or equivalent institution and that, to the best of my knowledge
    and belief, this thesis contains no material previously published or written by another person,
    or any use of generative artificial intelligence technologies, except where due reference
    is made in the text of the thesis.]
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: 20mm, footer: align(right, context text(size: 11pt)[Page | #counter(page).display("1")]))
  set text(font: latin-sans.slice(0, 3) + zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(leading: 1.8pt, spacing: 13.8pt)
  align(center, {
    image("monash-logo.jpg", width: 100%, alt: "Monash University logo and wordmark")
    v(.55fr)
    block(text(size: 14pt, meta.title))
    if names.len() > 0 {
      set par(leading: 1.8pt, spacing: 1.8pt)
      block[#author]
      field(g("prior_degrees"))
    }
    v(1fr)
    if degree != "" [
      A thesis submitted for the degree of #degree at \
      Monash University#if year != "" [ in #year]
    ] else [
      Monash University#if year != "" [ in #year]
    ]
    if named { field(g("academic_unit")) }
    v(.68fr)
  })
  part("Copyright notice", [
    © The author#if year != "" [ #year].
    #if named and flag("confirm_copyright_permissions") [
      #parbreak()
      I certify that I have made all reasonable efforts to secure copyright permissions for third-party
      content included in this thesis and have not knowingly added copyright content to my work
      without the owner’s permission.
    ]
  ], listed: false)
  let abstract = slots.at("abstract", default: slots.at("abstract-en", default: none))
  if abstract != none { part("Abstract", abstract, size: 12pt) }
  if named and not flag("published_works") {
    part("Declaration", [
      This thesis is an original work of my research #no-prior
      #v(18pt)
      #signed-line("student-signature", [Signature])
      #v(9pt)
      Print Name: #author
      #v(9pt)
      Date: #slots.at("student-date", default: line(length: 40mm, stroke: .4pt))
    ], listed: false)
  }
  if named and "publication-list" in slots { part("Publications during enrolment", slots.at("publication-list")) }
  if named and flag("published_works") {
    part("Thesis including published works declaration", {
      set text(size: 11pt)
      set par(leading: 1.65pt, spacing: 8pt)
      [I hereby declare that this thesis contains no material which has been accepted for the award of any other degree
      or diploma at any university or equivalent institution and that, to the best of my knowledge
      and belief, this thesis contains no material previously published or written by another person,
      or any use of generative artificial intelligence technologies, except where due reference
      is made in the text of the thesis.]
      parbreak()
      slots.at("publication-overview", default: [])
      slots.at("publication-contributions", default: [])
      slots.at("publication-renumbering", default: [])
      parbreak()
      [Student name: #author]
      signed-line("student-signature", [Student signature])
      [ Date: #slots.at("student-date", default: line(length: 40mm, stroke: .4pt))]
      parbreak()
      [I hereby certify that the above declaration correctly reflects the nature and extent of the student’s
      and co-authors’ contributions to this work. In instances where I am not the responsible author I
      have consulted with the responsible author to agree on the respective contributions of the authors.]
      parbreak()
      [Main Supervisor name: #slots.at("publication-supervisor", default: [])]
      signed-line("supervisor-signature", [Main Supervisor signature])
      [ Date: #slots.at("supervisor-date", default: line(length: 40mm, stroke: .4pt))]
    }, listed: false)
  }
  if named and ("acknowledgements" in slots or flag("rtp") or "funding" in slots or "editorial-assistance" in slots or "ai-disclosure" in slots) {
    part("Acknowledgements", {
      slots.at("editorial-assistance", default: [])
      slots.at("ai-disclosure", default: [])
      slots.at("acknowledgements", default: [])
      slots.at("funding", default: [])
      if flag("rtp") [
        #parbreak()
        This research was supported by the Commonwealth through an Australian Government Research Training
        Program Scholarship #text("[DOI: ")#link("https://doi.org/10.82133/C42F-K220")[https://doi.org/10.82133/C42F-K220]#text("].")
      ]
    })
  }
  pagebreak(weak: true)
  outline(title: [Table of Contents])
  pagebreak(weak: true)
  set text(font: latin-serif + zh-serif)
  set par(leading: 6pt, spacing: 8pt)
  slots.body
  let has(c)=if c in (none,[],[ ]){false}else if c.has("children"){c.children.any(has)}else if c.func() in (metadata,parbreak,(context []).func()){false}else if c.has("text"){c.text.match(regex("\\S"))!=none}else{true}
  if slots.at("bib_entries",default:()).len()>0 or has(slots.at("bibliography",default:none)) { part("References", render-bib(slots.bibliography)) }
  if "appendix" in slots { part("Appendices", slots.appendix) }
}
