#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let complete = mode == "complete"
  let title-file = mode == "title-page"
  let main = mode == "manuscript"
  let named = not meta.is_blind and (complete or title-file or main)
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1")
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 0.85em, bottom-edge: -0.15em)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 16pt, below: 8pt, sticky: true)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold", style: "italic")
  show heading.where(level: 3): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular", style: "italic")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set text(size: 11pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 15.6pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let capture-art(body, source-only: false) = {
    show figure: f => context {
      let p = oni-parts(f)
      if f.kind not in (image, table) { if not source-only {f} }
      else {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind: f.kind, body: if p==none {f.body}else{p.body}, title: if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title}, translated: if p==none {none}else{p.translated}, note: if p==none {none}else{p.note}, n: n, numbering: f.numbering, supplement: f.supplement))<oni-submission-art>])
        if not source-only {
          block(width: 100%, above: 6pt, below: 6pt)[
            #if f.kind == table {[Insert Table]} else {[Insert Figure]} #n here.
          ]
        }
      }
    }
    show table: t => {
      pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, n: none, numbering: none, supplement: [Table]))<oni-submission-art>#if not source-only {block(above:6pt,below:6pt)[Insert unnumbered table here.]}])
    }
    if source-only {
      show selector(text).or(raw).or(quote):none
      show heading: none
      show ref: none
      show math.equation: none
      show footnote: f => context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show list: none
      show enum: none
      show parbreak: none
      pdf.artifact(body)
    } else {body}
  }
  let print-deferred() = context {
    for (i,item) in query(<oni-submission-art>).map(m=>m.value).enumerate() {
      let caption = if item.n != none {block(width:100%,above:8pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])}
      if mode!="artwork" or i>0 {pagebreak(weak:true)}
      if item.kind==table {caption;item.body} else {align(center,item.body);caption}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
    }
  }
  let field(label, value, level: 1) = {
    if has(value) {
      heading(level: level, numbering: none, outlined: false, label)
      value
      parbreak()
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 16pt, weight: "bold", meta.title)) }
    if authors.len() > 0 {
      authors.map(a => {
        let marks = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
        [#a.name#if has(marks) { super(marks) }]
      }).join([, ])
      parbreak()
    }
    if orgs.len() > 0 {
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1)) #u]).join(linebreak())
      parbreak()
    }
    for a in authors.filter(a => a.at("corresponding", default: false)) {
      [*Correspondence:* #a.name#if has(a.at("email", default: "")) { [, #a.email] }]
      parbreak()
    }
    let running = meta.at("running_title", default: "")
    if named and has(running) { [*Running title:* #running]; parbreak() }
    let words = meta.at("word_count", default: "")
    if named and has(words) { [*Word count:* #words]; parbreak() }
    let address = meta.at("correspondence_address", default: "")
    if named and has(address) { [#address]; parbreak() }
  }
  let abstract-block() = {
    let labs = (
      (("abstract-background", "abstract-objective"), [Objective]),
      (("abstract-design",), [Design]),
      (("abstract-setting",), [Setting]),
      (("abstract-participants",), [Participants]),
      (("abstract-intervention",), [Intervention]),
      (("abstract-main-measures",), [Main measures]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusion", "abstract-conclusions"), [Conclusions]),
    )
    if has(s("abstract")) or labs.any(((keys, label)) => keys.any(k => has(s(k)))) {
      heading(numbering: none, outlined: false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys, label) in labs {
        for k in keys {
          if has(s(k)) { [*#label:* #s(k)]; parbreak() }
        }
      }
    }
    let trial = meta.at("trial_registration", default: "")
    if has(trial) { [*Trial registration:* #trial]; parbreak() }
    if meta.keywords_list.len() > 0 {
      [*Keywords:* #meta.keywords_list.join("; ")]
      parbreak()
    }
  }
  let method-notes(level: 2) = {
    if named {
      field([Ethical approval], s("ethics"), level: level)
      field([Consent], s("consent"), level: level)
    }
  }
  let print-body() = {
    let body = s("body")
    let titles = ([Methods], [METHODS], [Materials and Methods], [Materials and methods], [Material and Methods], [Patients and Methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    field([Introduction], s("introduction"))
    field([Methods], s("methods"))
    if has(s("methods")) { method-notes() }
    if has(body) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    field([Results], s("results"))
    field([Discussion], s("discussion"))
    if has(s("conclusions")) { s("conclusions"); parbreak() }
  }
  let declarations() = {
    field([Acknowledgements], s("acknowledgements"))
    field([Author contributions], s("author-contributions"))
    field([CRediT author statement], s("credit"))
    heading(numbering:none,outlined:false)[Statements and Declarations]
    for (k,l) in (("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-for-publication",[Consent for publication]),("conflict-of-interest",[Declaration of conflicting interest]),("funding",[Funding]),("data-availability",[Data availability])) {
      heading(level:2,numbering:none,outlined:false,l)
      if has(s(k)) { s(k) }
        else { [Not applicable] }
      parbreak()
    }
    field([Competing interests],s("competing-interests"),level:2)
  }
  let extra = ("appendix", "supplementary").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined: false)[Supplementary material]
    if has(meta.title) { text(weight: "bold", meta.title); parbreak() }
    for k in ("appendix", "supplementary") {
      if has(s(k)) { s(k); parbreak() }
    }
    field([Supplementary references], s("supplementary-references"))
    refs()
  } else if mode == "artwork" {
    set footnote.entry(separator:none)
    show footnote.entry: entry => context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    if has(meta.title) { strong(meta.title); parbreak() }
    capture-art({print-body();s("tables");s("figures")}, source-only:true)
    print-deferred()
    field([Figure legends],s("figure-legends"))
  } else if title-file {
    title-page()
    if named { declarations() }
  } else {
    title-page()
    abstract-block()
    field([Clinical messages], s("clinical-messages"))
    if has(s("highlights")) { s("highlights"); parbreak() }
    print-body()
    field([AI disclosure], s("ai-disclosure"))
    if named { declarations() }

    refs()
    if complete {
      for k in ("tables", "figures", "figure-legends") {
        if has(s(k)) { s(k); parbreak() }
      }
      if extra or has(s("supplementary-references")) {
        heading(numbering: none, outlined: false)[Supplementary material]
        for k in ("appendix", "supplementary", "supplementary-references") {
          if has(s(k)) { s(k); parbreak() }
        }
      }
    } else {
      if has(s("tables")) { s("tables"); parbreak() }
      if has(s("figure-legends")) { field([Figure legends], s("figure-legends")) }
      if has(s("figures")) { s("figures"); parbreak() }
      if extra or has(s("supplementary-references")) { block(above: 8pt)[Additional material is submitted separately.] }
    }
  }
}
