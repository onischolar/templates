#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let unwrapped(c) = {
  if c.func() == figure { c.body }
  else if c.has("children") { c.children.map(unwrapped).join() }
  else { c }
}
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let flag(k) = meta.at(k, default: false)
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let line-field(c) = if c != "" { block[#c] }
  let sect(label, body) = {
    pagebreak(weak: true)
    heading(numbering: none)[#label]
    body
  }
  let label-section(label, body) = {
    heading(level: 2, numbering: none)[#label]
    body
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: 25mm, numbering: none)
  set text(font: latin-serif + zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  let lead = if flag("compact_spacing") { 3.87pt } else { 8.7pt }
  set par(leading: lead, spacing: 8pt)
  show footnote.entry: set text(size: 10pt)
  align(center, {
    v(.38fr)
    image("unsw-logo.png", width: 54mm, alt: "UNSW Sydney logo and wordmark")
    if named and "partner-logo" in slots {
      v(7pt)
      block({
        show image: set image(width: 36mm, height: 17mm, fit: "contain")
        unwrapped(slots.at("partner-logo"))
      })
    }
    v(.45fr)
    block(text(size: 24pt, weight: "bold", meta.title))
    if names.len() > 0 {
      v(14pt)
      let preferred = g("preferred_name")
      block[#names.join(", ")#if preferred != "" [ (#preferred)]]
    }
    v(14pt)
    line-field(g("degree"))
    if named {
      line-field(g("faculty"))
      line-field(g("school"))
    }
    line-field(g("submission_date"))
    if named and g("joint_institution") != "" {
      v(6pt)
      [Jointly awarded with #g("joint_institution")]
    }
    v(.7fr)
  })
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  outline(title: [Table of Contents])
  if named and ("acknowledgements" in slots or "funding" in slots or flag("rtp") or "editorial-assistance" in slots or "ai-disclosure" in slots) {
    sect("Acknowledgements", {
      if "funding" in slots or flag("rtp") {
        label-section("Scholarship and funding", {
          slots.at("funding", default: [])
          if flag("rtp") [
            #parbreak()
            This research was supported by the Commonwealth through an Australian Government Research Training
            Program Scholarship #text("[DOI: ")#link("https://doi.org/10.82133/C42F-K220")[https://doi.org/10.82133/C42F-K220]#text("].")
          ]
        })
      }
      if "editorial-assistance" in slots { label-section("Editorial assistance", slots.at("editorial-assistance")) }
      if "ai-disclosure" in slots { label-section("Use of AI and large language models", slots.at("ai-disclosure")) }
      if "acknowledgements" in slots { label-section("Personal acknowledgements", slots.acknowledgements) }
    })
  }
  if named and "dedication" in slots { sect("Dedication", slots.dedication) }
  if flag("list_tables") {
    pagebreak(weak: true)
    outline(title: [List of Tables], target: figure.where(kind: table))
  }
  if flag("list_figures") {
    pagebreak(weak: true)
    outline(title: [List of Figures], target: figure.where(kind: image))
  }
  if "abbreviations" in slots { sect("List of Abbreviations", slots.abbreviations) }
  if "symbols" in slots { sect("List of Symbols", slots.symbols) }
  if named and "research-publications" in slots {
    sect("Publications arising from the research", slots.at("research-publications"))
  }
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  slots.body
  if "examined-supplement" in slots { sect("Examined supplementary material", slots.at("examined-supplement")) }
  if slots.bibliography not in (none,[]) { sect("References", render-bib(slots.bibliography)) }
  if "appendix" in slots { sect("Appendices", slots.appendix) }
}
