#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let plain(x) = if x.has("text") { x.text } else if x.has("children") { x.children.map(plain).join() } else if x.has("body") { plain(x.body) } else { " " }

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k) = meta.at(k, default: "")
  let flag(k) = meta.at(k, default: false)
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let partner = if named { g("joint_institution") } else { "" }
  let orcid = if named { g("orcid") } else { "" }
  let degree = g("degree")
  let programme = if flag("partial_fulfilment") { "partial" } else { "total" }
  let middle(c) = align(center, c)
  let line-field(c) = if c != "" { block[#c] }
  let sect(label, body) = {
    pagebreak(weak: true)
    heading(numbering: none)[#label]
    body
  }
  let subsection(label, body) = {
    heading(level: 2, numbering: none)[#label]
    body
  }
  let keys = if "incorporated-keys" in slots {
    plain(slots.at("incorporated-keys")).matches(regex("[A-Za-z0-9_:.+@/-]+")).map(m => m.text)
  } else { () }
  let split(ref) = keys.contains(ref.key) or keys.contains(ref.id)
  let refs = slots.at("bib_entries", default: ())
  let included = refs.filter(split)
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 30mm, y: 25mm), numbering: none)
  set text(font: latin-serif + zh-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(leading: 6pt, spacing: 8pt)
  middle({
    set text(font: latin-sans.slice(0, 3) + zh-serif, size: 20pt)
    set par(leading: 4pt, spacing: 8pt)
    v(.5fr)
    block(text(size: 30pt, meta.title))
    if "dissertation-title" in slots { block[#slots.at("dissertation-title")] }
    if "creative-title" in slots { block[#slots.at("creative-title")] }
    v(.55fr)
    if names.len() > 0 {
      layout(sz => {
        let content = block[#names.join(", ")]
        let measured = measure(content, width: sz.width).height
        let ratio = if measured > 215pt { 215pt / measured } else { 1 }
        if ratio < 1 { scale(x: ratio * 100%, y: ratio * 100%, reflow: true, content) } else { content }
      })
    }
    if orcid != "" { block[#orcid] }
    v(.35fr)
    line-field(degree)
    v(.30fr)
    line-field(g("submission_date"))
    if g("resubmission_date") != "" [Revised on #g("resubmission_date")]
    if named {
      v(.24fr)
      line-field(g("faculty"))
      line-field(g("department"))
    }
    v(.38fr)
    if degree != "" {
      if partner != "" [
        Submitted in #programme fulfilment for the jointly awarded degree of #degree
        at the University of Melbourne and #partner
      ] else [
        Submitted in #programme fulfilment for the degree of #degree
      ]
    }
    v(.50fr)
  })
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  if "english-summary" in slots { sect("English-language summary", slots.at("english-summary")) }
  let abstract = slots.at("abstract", default: slots.at("abstract-en", default: none))
  if abstract != none { sect("Abstract", abstract) }
  sect("Declaration", [
    I declare that this thesis comprises my original work except where indicated in the preface,
    and that due acknowledgement has been made in the text to all other material used.

    #if "approved-word-count" in slots [
      The thesis is #slots.at("approved-word-count") words in length as approved by the Pro Vice-Chancellor for graduate research.
    ] else [
      The thesis does not exceed the maximum word limit, exclusive of tables, maps, bibliographies and appendices.
    ]

    #slots.at("creative-declaration", default: [])
  ])
  let preface = (
    ("preface-contributions", "Publications and my contribution"),
    ("preface-prior-work", "Prior work and qualifications"),
    ("preface-digital-assistance", "Digital editorial assistance and generative AI"),
    ("preface-human-assistance", "Third-party human assistance"),
    ("preface-publications", "Incorporated publications and their status"),
  )
  if named and ("preface" in slots or preface.any(p => p.first() in slots) or included.len() > 0) {
    sect("Preface", {
      slots.at("preface", default: [])
      for (key, label) in preface {
        if key in slots { subsection(label, slots.at(key)) }
      }
      if included.len() > 0 { subsection("Incorporated publications", oni-bib-default(mode: "hanging", entries: included)) }
    })
  }
  if named and ("funding" in slots or flag("rtp_scholarship")) {
    sect("Funding acknowledgements", {
      slots.at("funding", default: [])
      if flag("rtp_scholarship") [
        #parbreak()
        This research was supported by the Commonwealth through an Australian Government Research Training
        Program Scholarship #text("[DOI: ")#link("https://doi.org/10.82133/C42F-K220")[doi.org/10.82133/C42F-K220]#text("].")
      ]
    })
  }
  if named and "acknowledgements" in slots { sect("Acknowledgements", slots.acknowledgements) }
  pagebreak(weak: true)
  outline(title: [Table of Contents])
  if flag("list_exhibits") {
    sect("List of tables, figures and illustrative material", {
      outline(title: none, target: figure.where(kind: table))
      outline(title: none, target: figure.where(kind: image))
    })
  }
  if "copyright-material" in slots { sect("Third-party copyright material", slots.at("copyright-material")) }
  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  slots.body
  if included.len() > 0 {
    if not named {
      for e in included {
        if e.target != none { [#metadata(none)#label(e.target)] }
      }
    }
    let ordinary = refs.filter(e => not split(e))
    if ordinary.len() > 0 or slots.at("bib_manual",default:none) not in (none,[]) {
      sect("References", {render-bib(slots.at("bib_manual",default:none));render-bib(oni-bib-default(mode: "hanging", entries: ordinary))})
    }
  } else if "bibliography" in slots { sect("References", render-bib(slots.bibliography)) }
  if "appendix" in slots { sect("Appendices", slots.appendix) }
}
