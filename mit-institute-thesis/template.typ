#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let names = authors.map(a => a.name)
  let department = if named { g("department") } else { "" }
  let dept2 = if named { g("second_department") } else { "" }
  let field = g("degree")
  let field2 = g("second_degree")
  let submit = g("submission_date")
  let conferral = g("degree_date")
  let year = conferral.match(regex("\\b[0-9]{4}\\b"))
  let guide = "https://libraries.mit.edu/distinctive-collections/thesis-specs/#labeling"
  let cc = g("cc_license")
  let allowed = ("by", "by-sa", "by-nd", "by-nc", "by-nc-sa", "by-nc-nd")
  let front(t, c) = {
    pagebreak(weak: true)
    heading(numbering: none)[#t]
    c
  }
  let optional(t, k) = { if k in slots { front(t, slots.at(k)) } }
  let index(t, kind) = context {
    let sel = figure.where(kind: kind)
    if query(sel).any(x => x.outlined) { front(t, outline(title: none, target: sel)) }
  }
  let departments = if dept2 != "" { [#department and the #dept2] } else { [#department] }
  let degrees = if field2 != "" { [#upper(field) \ and \ #upper(field2)] } else { [#upper(field)] }

  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: 1in, numbering: none, footer-descent: 28pt)
  set text(font: latin-sans.slice(0,3) + zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 0pt, spacing: 8pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 0pt)
  show figure.where(kind: table): set figure.caption(position: top)
  align(center, {
    set par(leading: 1pt, spacing: 5pt)
    block(text(size: 19pt, weight: "bold", meta.title))
    v(1fr)
    if names.len() > 0 {
      block[by]
      block(text(size: if names.len() > 6 { 10pt } else { 12pt }, names.join(" and ")))
    }
    if named and "previous-degrees" in slots { slots.at("previous-degrees") }
    v(1fr)
    if department != "" { block[Submitted to the #departments] }
    if field != "" {
      block[in partial fulfillment of the requirements for the degree#if field2 != "" [s] of]
      block[#degrees]
    }
    block[at the]
    block[MASSACHUSETTS INSTITUTE OF TECHNOLOGY]
    if conferral != "" { block[#conferral] }
    if named {
      v(1fr)
      if names.len() > 0 {
        block([
          © #if year != none [#year.text ]#names.join(" and ").
          #if cc in allowed [Licensed under #link("https://creativecommons.org/licenses/" + cc + "/4.0/")[CC #upper(cc) 4.0].] else [All rights reserved.]
        ])
      }
      if "mit-permission-legend" in slots { block(slots.at("mit-permission-legend")) }
      else { block(link(guide)[Insert the applicable MIT permission legend before submission.]) }
    }
    v(1fr)
  })
  if named and names.len() > 0 {
    v(24pt)
    set text(size: if names.len() > 6 { 10pt } else { 11pt })
    set par(leading: 0pt, spacing: 2pt)
    grid(columns: (78pt, 1fr), row-gutter: 8pt,
      ..if names.len() <= 6 {
        authors.map(a => ([Authored by:], [
          #a.name
          #if names.len() > 1 and (a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).len()>0 [\ #(a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).join("; ")] else if department != "" [\ #department]
          #if submit != "" [\ #submit]
        ])).flatten()
      } else {
        ([Authored by:], [#names.join(", ") \ #department \ #submit])
      },
      ..if "certified-by" in slots { ([Certified by:], slots.at("certified-by")) } else { () },
      ..if "accepted-by" in slots { ([Accepted by:], slots.at("accepted-by")) } else { () },
    )
  }

  pagebreak(weak: true)
  set page(numbering: "1", number-align: center + bottom)
  counter(page).update(2)
  set text(size: 12pt)
  set par(leading: 0pt, spacing: 8pt)
  align(center, {
    block(text(size: 16pt, weight: "bold", meta.title))
    if names.len() > 0 { block[by]; block[#names.join(" and ")] }
    if department != "" { block[Submitted to the #departments] }
    if field != "" {
      block[
        #if submit != "" [on #submit ]in Partial Fulfillment of the Requirements for the Degree#if field2 != "" [s] of
      ]
      block[#degrees]
    }
  })
  v(12pt)
  heading(numbering: none)[ABSTRACT]
  slots.at("abstract", default: [])
  if named and "abstract-supervisors" in slots { parbreak(); slots.at("abstract-supervisors") }

  if named {
    optional("Change of Thesis Supervisor", "supervisor-change")
    optional("Acknowledgments", "acknowledgements")
    optional("Biographical Note", "biography")
  }
  front("Table of Contents", outline(title: none))
  index("List of Figures", image)
  index("List of Tables", table)
  optional("List of Supplemental Material", "supplemental-material")
  pagebreak(weak: true)
  {
    set par(leading: if g("spacing") == "single" { 0pt } else if g("spacing") == "double" { 12pt } else { 6pt }, spacing: if g("spacing") == "double" { 12pt } else { 8pt })
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    slots.body
  }
  if slots.bibliography != none { front("References", render-bib(slots.bibliography, leading: 0pt)) }
  if "appendix" in slots { front("Appendices", slots.appendix) }
}
