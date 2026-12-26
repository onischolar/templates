#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let ordered-publications(c) = {
  let plain(x) = if x.has("text") { x.text } else if x.has("children") {
    x.children.map(plain).join()
  } else if x.has("body") { plain(x.body) } else { "" }
  if not c.has("children") { return c }
  let entries = ()
  let entry = []
  for child in c.children {
    if child.func() == parbreak { entries.push(entry); entry = [] } else { entry += child }
  }
  entries.push(entry)
  entries.filter(e => plain(e) != "").sorted(key: e => lower(plain(e))).join(parbreak())
}

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let flag(k) = meta.at(k, default: false)
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let named = names.len() > 0
  let dual = flag("dual_phd")
  let doctoral = dual or flag("doctoral") or flag("transfer_in")
  let partner = if not meta.is_blind and dual { g("partner_university") } else { "" }
  let department = if not meta.is_blind { g("department") } else { "" }
  let partner-dept = if partner != "" { g("partner_department") } else { "" }
  let english = slots.at("abstract-en", default: slots.at("abstract", default: none))
  let univ = [The Hong Kong Polytechnic University]
  let title = meta.title
  let author = names.join(", ")
  let middle(c) = align(center, c)
  let line-if(c) = if c != "" { block[#c] }
  set document(title: title, author: names)
  set page(paper: "a4", margin: 25mm, numbering: none)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 12pt,
    top-edge: 1em, bottom-edge: 0pt)
  let lead = if flag("double_spacing") { 12pt } else { 6pt }
  set par(leading: lead, spacing: lead)
  let sect(label, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed)[#label]
    body
  }
  let sign-line = [
    #v(18pt)
    #line(length: 58mm, stroke: 0.4pt) (Signed)
    #v(8pt)
    #block(stroke: (bottom: 0.4pt), inset: (bottom: 2pt), author)
    (Name of student)
  ]
  middle[
    #v(1fr)
    #block(upper(title))
    #v(18pt)
    #if named { block(upper(author)) }
    #v(12pt)
    #if doctoral [PhD] else [MPhil]
    #v(12pt)
    #univ
    #if partner != "" [
      #v(8pt)
      This programme is jointly offered by The Hong Kong Polytechnic University and #partner
    ]
    #v(12pt)
    #line-if(g("award_year"))
    #if flag("initial_submission") [Initial Submission for Examination Purpose]
    #v(1fr)
  ]
  pagebreak(weak: true)
  middle[
    #v(1fr)
    #block(univ)
    #line-if(department)
    #line-if(partner)
    #line-if(partner-dept)
    #v(18pt)
    #block(title)
    #if named { block(author) }
    #v(18pt)
    A thesis submitted in partial fulfilment of the requirements for the degree of
    #if doctoral [Doctor of Philosophy] else [Master of Philosophy]
    #v(12pt)
    #line-if(g("initial_date"))
    #v(1fr)
  ]
  if named {
    sect("CERTIFICATE OF ORIGINALITY", listed: false, [
      I hereby declare that this thesis is my own work and that, to the best of my knowledge and belief,
      it reproduces no material previously published or written, nor material that has been accepted
      for the award of any other degree or diploma, except where due acknowledgement has been made in the text.
      #sign-line
    ])
    if flag("transfer_in") {
      sect("STATEMENT OF RESEARCH ATTRIBUTION AND INTELLECTUAL PROPERTY CLEARANCE", listed: false, [
        This thesis incorporates research conducted both prior to and during my registration
        as a PhD student at The Hong Kong Polytechnic University (PolyU).
        #if "polyu-chapters" in slots and "chief-supervisor" in slots [
          I hereby confirm that Chapters #slots.at("polyu-chapters") of this thesis were completed at PolyU under
          the supervision of #slots.at("chief-supervisor").
        ]
        #if "previous-university" in slots [
          All other content of this thesis was completed at #slots.at("previous-university"),
          and I have obtained full and proper clearance for all intellectual property (IP) and research data derived
          from or employed in the research conducted at #slots.at("previous-university").
        ]
        #sign-line
      ])
    }
  }
  if not meta.is_blind and "dedication" in slots { pagebreak(weak: true); middle(slots.dedication) }
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  if english != none { sect("Abstract", english) }
  if not meta.is_blind and "publications" in slots { sect("Publications Arising from the Thesis", ordered-publications(slots.publications)) }
  if not meta.is_blind and "acknowledgements" in slots { sect("Acknowledgements", slots.acknowledgements) }
  pagebreak(weak: true)
  outline(title: [Table of Contents])
  if flag("list_figures") {
    pagebreak(weak: true)
    outline(title: [List of Figures], target: figure.where(kind: image))
  }
  if flag("list_tables") {
    pagebreak(weak: true)
    outline(title: [List of Tables], target: figure.where(kind: table))
  }
  if "abbreviations" in slots { sect("List of Abbreviations", slots.abbreviations) }
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  {
    set heading(numbering: (..ns) => if ns.pos().len() == 1 {
      [Chapter #ns.pos().first():]
    } else { numbering("1.1", ..ns) })
    show heading.where(level: 1): it => { pagebreak(weak: true); it }
    set par(spacing:lead + (lead + 12pt) / 2)
    slots.body
  }
  if "conclusions" in slots { sect("Conclusions", slots.conclusions) }
  if "future-research" in slots { sect("Suggestions for Future Research", slots.at("future-research")) }
  if "appendix" in slots { sect("Appendices", slots.appendix) }
  if slots.bibliography not in (none,[]) { sect("References", render-bib(slots.bibliography)) }
}
