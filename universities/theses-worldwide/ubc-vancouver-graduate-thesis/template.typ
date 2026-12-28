#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let f(k) = meta.at(k, default: false)
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let author = names.join(", ")
  let program = if named { g("degree_program") } else { "" }
  let field = g("degree")
  let date = g("submission_date")
  let year = date.match(regex("\\b[0-9]{4}\\b"))
  let faculty = [The Faculty of Graduate and Postdoctoral Studies]
  let work = if f("doctoral") { "dissertation" } else { "thesis" }
  let folio(pattern) = context align(right, numbering(pattern, counter(page).get().first()))
  let h1(title) = heading(numbering: none)[#title]
  let front(title, body) = { pagebreak(weak: true); h1(title); body }
  let optional(title, key) = { if key in slots { front(title, slots.at(key)) } }
  let index(title, target) = context {
    if query(target).any(x => x.outlined) {
      front(title, outline(title: none, target: target))
    }
  }
  let person(key, role) = {
    if key in slots {
      block(inset: (left: 4pt), above: 5pt, below: 4pt, {
        set par(leading: 2pt, spacing: 5pt)
        slots.at(key)
        parbreak()
        if role != none { emph(role) }
      })
    }
  }

  let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
  let reserve=if has-note(slots.body) or has-note(slots.at("appendix",default:none)){14pt}else{0pt}
  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: (left: if f("binding") { 1.25in } else { 1in }, right: 1in, top: 1in, bottom: 1in+reserve),
    numbering: none, footer-descent: reserve)
  set text(font: latin-serif + zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 9pt, spacing: 15pt)
  show quote.where(block: true): set par(leading: 2pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 0pt)
  show heading: set text(font: latin-sans.slice(0, 3) + zh-serif)
  show heading.where(level: 1): set text(size: 18pt, weight: "bold")
  show heading.where(level: 2): set text(size: 14pt, weight: "bold")
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(leading: 3pt, first-line-indent: 0pt)
  show figure.caption: c => block(width:100%, above:0pt, below:0pt, sticky:c.kind==table, align(left,c))
  show figure.where(kind: table): set figure.caption(position: top)
  align(center, {
    set par(leading: 6pt, spacing: 3pt)
    v(.4fr)
    block(text(size: 16pt, weight: "bold", upper(meta.title)))
    if names.len() > 0 {
      v(.7fr); block[by]; v(.7fr)
      block(text(size: if names.len() > 8 { 10pt } else { 14pt }, author))
      if "previous-degrees" in slots { v(.4fr); slots.at("previous-degrees") }
    }
    v(1.15fr)
    block[A THESIS SUBMITTED IN PARTIAL FULFILLMENT OF \ THE REQUIREMENTS FOR THE DEGREE OF]
    if field != "" { v(.7fr); block(text(size: 14pt, upper(field))) }
    v(.7fr); block[in]; v(.55fr)
    block[#faculty]
    if program != "" { v(.45fr); block[(#program)] }
    if named and g("interdisciplinary_disciplines") != "" { block[#text("[")#g("interdisciplinary_disciplines")#text("]")] }
    v(.9fr)
    block[THE UNIVERSITY OF BRITISH COLUMBIA \ (Vancouver)]
    if date != "" { v(.6fr); block[#date] }
    if names.len() > 0 {
      v(.5fr)
      block(text(size: if names.len() > 8 { 10pt } else { 12pt }, [© #author#if year != none [, #year.text]]))
    }
  })
  pagebreak(weak: true)
  set page(numbering: "i", footer: folio("i"))
  counter(page).update(2)
  {
    set text(size: 11pt)
    set par(leading: 2pt, spacing: 6pt)
    [The following individuals certify that they have read, and recommend to #faculty for acceptance, the #work entitled:]
    block(above: 12pt, below: 12pt, inset: (left: 4pt), strong(meta.title))
    if named and names.len() > 0 [submitted by #author in partial fulfilment of the requirements for]
    if field != "" { parbreak(); [the degree of #field] }
    if program != "" { parbreak(); [in #program] }
    if named and ("committee-supervisor" in slots or "committee-co-supervisors" in slots or "committee-supervisory-members" in slots or "committee-university-examiners" in slots or "committee-additional-examiner" in slots or "committee-external-examiner" in slots) {
      block(above: 10pt, strong[Examining Committee:])
      person("committee-supervisor", [Supervisor])
      person("committee-co-supervisors", none)
      person("committee-supervisory-members", none)
      if f("doctoral") {
        person("committee-university-examiners", none)
        person("committee-external-examiner", [External Examiner])
      } else { person("committee-additional-examiner", [Additional Examiner]) }
    }
    if named and "committee-additional-members" in slots {
      block(above: 10pt, strong[Additional Supervisory Committee Members:])
      person("committee-additional-members", none)
    }
  }
  front("Abstract", {
    show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract.")
    show figure.where(kind: table): set figure(alt:"Table omitted from the abstract.")
    show figure.where(kind: image): _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.]); show figure.where(kind: table): _ => block(width:100%, above:4pt, below:4pt, [Table omitted from the abstract in this format. Move it to the main text.])
    let omitted-raw-table=label("oni-abstract-raw-table-0")
    show table: _ => [#metadata(none)#omitted-raw-table]
    show image: _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.])
    slots.at("abstract", default: [])
    context if query(omitted-raw-table).len()>0 {
      block(width:100%, above:4pt, below:4pt, [Uncaptioned table omitted from the abstract in this format. Move it to the main text.])
    }
  })
  front("Lay Summary", slots.at("lay-summary", default: []))
  front("Preface", {
    if named {
      if "preface" in slots { slots.preface; parbreak() }
      if "genai-disclosure" in slots { slots.at("genai-disclosure"); parbreak() }
      else if f("no_genai") [
        No generative artificial intelligence tools were deliberately used in the research, preparation, or writing of this thesis.
      ]
      if "preface-dissemination" in slots { parbreak(); slots.at("preface-dissemination") }
      if "preface-ethics" in slots { parbreak(); slots.at("preface-ethics") }
    }
  })
  front("Table of Contents", outline(title: none, indent: 15pt))
  index("List of Tables", figure.where(kind: table))
  index("List of Figures", figure.where(kind: image))
  optional("List of Submitted Files", "submitted-files")
  index("List of Illustrations", figure.where(kind: "illustration"))
  optional("List of Multimedia Materials", "multimedia-files")
  optional("List of Symbols", "symbols")
  optional("List of Abbreviations", "abbreviations")
  optional("List of Acronyms", "acronyms")
  optional("Glossary", "glossary")
  if named {
    optional("Acknowledgements", "acknowledgements")
    optional("Dedication", "dedication")
  }

  pagebreak(weak: true)
  set page(numbering: "1", footer: folio("1"))
  counter(page).update(1)
  {
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    slots.body
  }
  optional("Endnotes", "endnotes")
  if slots.bibliography != none { front("Bibliography", render-bib(slots.bibliography, leading: 4pt, entry-spacing: 8pt)) }
  if "appendix" in slots {
    pagebreak(weak: true)
    h1("Appendices")
    counter(heading).update(0)
    set heading(supplement: [Appendix], numbering: (..ns) => numbering("A.1", ..ns.pos().filter(v => v > 0)))
    slots.appendix
  }
  optional("Index", "back-index")
}
