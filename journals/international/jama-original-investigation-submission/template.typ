#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let mode = meta.at("document_mode", default: "review-copy")
  let authors = if meta.is_blind { () } else { meta.authors }
  let units-raw = meta.at("affiliations", default: ()).map(x =>
    if repr(x).starts-with("\"") { x } else { x.name })
  let expand(u) = {
    if u == "" { () }
    else if u in units-raw { (u,) }
    else {
      let k = units-raw.sorted(key: x => 0 - x.len()).find(x => u.starts-with(x + ", "))
      if k == none { u.split(regex(";\\s*")).filter(x => x != "") }
      else { (k,) + expand(u.slice(k.len() + 2)) }
    }
  }
  let affiliations(a) = expand(a.at("affiliation", default: "")).dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let m(k) = meta.at(k, default: "")
  let degrees = m("author_degrees").split(";")
  let selected = if contacts.len() > 0 { contacts.first() } else { none }
  let show-part(k, title) = {
    if k in slots { let intro-content=slots.at(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(outlined:false);it}}else{it}
    }}else{heading(outlined: false, title);intro-content} }
  }
  let parts = (("abstract-importance", "Importance"), ("abstract-objective", "Objective"), ("abstract-design", "Design"), ("abstract-setting", "Setting"), ("abstract-participants", "Participants"), ("abstract-interventions", "Interventions"), ("abstract-exposures", "Exposures"), ("abstract-outcomes", "Main Outcomes and Measures"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions and Relevance"))
  let summary = (("synopsis-question", "Question"), ("synopsis-findings", "Findings"), ("synopsis-meaning", "Meaning"))
  let show-summary() = {
    if summary.any(((k, name)) => k in slots) {
      heading(outlined: false)[Key Points]
      for (k, name) in summary { if k in slots { block(above: 8pt)[#strong(name) #slots.at(k)] } }
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 0pt, all: false), justify: false, leading: 12pt, spacing: 12pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 12pt, below: 6pt)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(style: "italic")
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt)
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(size: 10.5pt)
  show table: set par(leading: 10.5pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  show figure.where(kind: image): f => f
  show regex("[!-~]{56,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 15pt, weight: "bold", meta.title)) }
    show-part("appendix", [Supplementary Appendix])
  } else {
  if meta.title != "" { block(sticky: true, below: 12pt, text(size: 15pt, weight: "bold", meta.title)) }
  if authors.len() > 0 {
    block(below: 9pt, authors.enumerate().map(((i, a)) => {
      let degree = degrees.at(i, default: "")
      let aff = affiliations(a).map(n)
      [#a.name#if degree != "" { [, #degree] }#if aff.len() > 0 { super(aff.join(",")) }]
    }).join("; "))
    for u in units { block(below: 7pt)[#super(n(u))#u] }
    if selected != none {
      let mail = selected.at("email", default: "")
      let addr = selected.at("address", default: "")
      block(above: 13pt)[#strong[Correspondence:] #selected.name#if addr != "" [; #addr]#if mail != "" [; #link("mailto:" + mail, mail)]]
    }
    slots.at("correspondence", default: [])
    if m("word_count") != "" { block(above: 12pt)[Word count: #m("word_count")] }
  }
  if not meta.is_blind and authors.len()==0 { slots.at("correspondence", default: []) }
  if (authors.len() > 0 or (not meta.is_blind and slots.at("correspondence", default: []) not in (none, [], [ ]))) and ("abstract" in slots or parts.any(((k, name)) => k in slots) or slots.body != []) { pagebreak(weak: true) }
  show-summary()
  if "abstract" in slots or parts.any(((k, name)) => k in slots) {
    heading(outlined: false)[Abstract]
    if parts.any(((k, name)) => k in slots) {
      for (k, name) in parts {
        if k in slots { block(above: 9pt)[#strong(name) #slots.at(k)] }
      }
    } else { slots.abstract }
    if m("trial_registration") != "" and "abstract-registration" not in slots { block[Trial registration: #m("trial_registration")] }
  }
  if (slots.body != [] or "introduction" in slots) and ("abstract" in slots or parts.any(((k, name)) => k in slots)) { pagebreak(weak: true) }
  set par(spacing: 18pt)
  show heading: set block(sticky: true, above: 18pt, below: 12pt)
  show-part("introduction", [Introduction])
  show-part("methods", [Methods])
  show-part("results", [Results])
  slots.body
  show-part("discussion", [Discussion])
  show-part("ethics", [Ethics approval])
  show-part("data-availability", [Data availability])
  if not meta.is_blind {
    show-part("author-contributions", [Author Contributions])
    show-part("funding", [Funding])
    show-part("acknowledgements", [Acknowledgments])
    show-part("competing-interests", [Disclosure])
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    pagebreak(weak: true)
    heading(outlined: false)[References]
    render-bib(slots.bibliography, size: 12pt, leading: 12pt, entry-spacing: 7pt)
  }
  if "figure-legends" in slots { pagebreak(weak: true); show-part("figure-legends", [Figure Legends]) }
  if "tables" in slots { pagebreak(weak: true); show-part("tables", [Tables]) }
  if mode != "manuscript" and "appendix" in slots { pagebreak(weak: true); show-part("appendix", [Supplementary Appendix]) }
  }
}
