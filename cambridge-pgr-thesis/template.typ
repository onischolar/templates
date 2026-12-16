#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let checklist = "https://www.cambridgestudents.cam.ac.uk/files/pgr_thesis_submission_checklist.pdf"
  let h(t) = heading(numbering: none)[#t]
  let front(t, c) = { pagebreak(weak: true); h(t); c }
  let optional(t, k) = { if k in slots { front(t, slots.at(k)) } }
  let index(t, kind) = context {
    let selector = figure.where(kind: kind)
    if query(selector).any(x => x.outlined) { front(t, outline(title: none, target: selector)) }
  }
  let declaration = slots.at("declaration", default: [
    #link(checklist)[Insert the exact Cambridge declaration and confirm it before submission.]
  ])
  let details = {
    if "preface" in slots { slots.preface; parbreak() }
    for (name, key) in (("Collaboration", "collaboration"), ("Use of Generative AI", "genai-disclosure"),
      ("Independent Ethical Review", "ethics-review")) {
      if key in slots {
        heading(level: 2, numbering: none, outlined: false)[#name]
        slots.at(key)
      }
    }
  }

  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: 25mm, numbering: none, footer-descent: 0pt)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 9pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  align(center, {
    v(.85fr)
    block(text(size: 22pt, weight: "bold", meta.title))
    if names.len() > 0 {
      v(.55fr)
      block(text(size: if names.len() > 8 { 12pt } else { 15pt }, names.join(", ")))
    }
    if named and g("college") != "" { v(.45fr); block[#g("college")] }
    if g("submission_date") != "" { v(.45fr); block[#g("submission_date")] }
    if g("degree") != "" { v(.45fr); block[This thesis is submitted for the degree of #g("degree")] }
    v(.8fr)
  })
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  if named {
    // Both electronic stages use the identical front matter; this opening preface leaf is only the required declaration.
    declaration
  }
  front("Abstract", slots.at("abstract", default: []))
  optional("Approved Additional Materials", "approved-materials")
  if named and ("preface" in slots or "collaboration" in slots or "genai-disclosure" in slots or "ethics-review" in slots) {
    front("Preface", details)
  }
  if named { optional("Acknowledgements", "acknowledgements") }
  front("Table of Contents", outline(title: none))
  index("List of Tables", table)
  index("List of Figures", image)
  optional("List of Abbreviations", "abbreviations")
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  {
    set heading(numbering: "1.1")
    show heading.where(level: 1): v => { pagebreak(weak: true); v }
    slots.body
  }
  if slots.bibliography != none { front("References", render-bib(slots.bibliography)) }
  if "appendix" in slots { front("Appendices", slots.appendix) }
}
