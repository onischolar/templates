#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("consent", "anonymous-consent"), ("data-availability", "anonymous-data-availability"), ("ethics", "anonymous-ethics")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork", "graphic-image", "graphic", "category")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 0.85em, bottom-edge: -0.15em)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 16pt, below: 8pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show figure: set block(above: 10pt, below: 10pt)
  set figure(gap: 6pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set text(size: 12pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 15.6pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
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
            #if f.kind == table {[Table]} else {[Figure]} #n is submitted separately. Select Export mode → Separate artwork.
          ]
        }
      }
    }
    show table: t => {
      pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, n: none, numbering: none, supplement: [Table]))<oni-submission-art>#if not source-only {block(above:6pt,below:6pt)[Unnumbered table is submitted separately. Select Export mode → Separate artwork.]}])
    }
    if source-only {
      show text: none
      show raw:none
      show quote:q=>q.body
      show line:none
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
  let pair(label, value) = {
    if has(value) { [*#label:* #value]; parbreak() }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      pagebreak(weak: true)
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) {
      block(width: 100%, below: 10pt, sticky: true, {
        set text(size: 16pt, weight: "bold")
        set par(leading: 20.8pt)
        meta.title
      })
    }
    let degree-list = meta.at("author_degrees", default: "").split(";")
    if authors.len() > 0 {
      authors.enumerate().map(((i, a)) => {
        let degree = degree-list.at(i, default: "")
        let tags = units(a).map(u => str(orgs.position(v => v == u) + 1) ).join(",")
        [#a.name#if has(degree) { [, #degree] }#if has(tags) { super(tags) }]
      }).join([, ])
      parbreak()
    }
    if orgs.len() > 0 {
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1) ) #u]).join(linebreak())
      parbreak()
    }
    if named {
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Correspondence:* #a.name#if has(a.at("email", default: "")) { [, #a.email] }]
        parbreak()
      }
      pair([Address], meta.at("correspondence_address", default: ""))
      pair([Telephone], meta.at("correspondence_phone", default: ""))
      pair([Running title], meta.at("running_title", default: ""))
      pair([Word count], meta.at("word_count", default: ""))
      pair([Abstract word count], meta.at("abstract_word_count", default: ""))
      pair([Figures and tables], meta.at("figure_table_count", default: ""))
      pair([Reference count], meta.at("reference_count", default: ""))
      if authors.any(a => has(a.at("orcid", default: ""))) {
        pair([ORCID], authors.filter(a => has(a.at("orcid", default: ""))).map(a => [#a.name: #a.orcid]).join([; ]))
      }
      pair([Funding], s("funding"))
      pair([Previous presentation], s("previous-presentation"))
      pair([Acknowledgment], s("acknowledgements"))
      pair([Financial disclosure], s("conflict-of-interest"))
      pair([Competing interests], s("competing-interests"))
      pair([Disclaimers], s("disclaimers"))
    }
  }
  let abstract-block() = {
    let labs = (
      (("abstract-background", "abstract-objective",), [Objective]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusion", "abstract-conclusions",), [Conclusion]),
    )
    if has(s("abstract")) or labs.any(((keys, label)) => keys.any(k => has(s(k)))) {
      heading(numbering: none, outlined: false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys, label) in labs {
        let values = keys.filter(k => has(s(k))).map(s)
        if values.len() > 0 { [*#label:* #values.join([ ])]; parbreak() }
      }
    }
    pair([Trial registration], meta.at("trial_registration", default: ""))
    if meta.keywords_list.len() > 0 { pair([Keywords], meta.keywords_list.join("; ")) }
  }
  let method-notes(level: 2) = {
    field([Ethical approval], s("ethics"), level: level)
    field([Consent], s("consent"), level: level)
  }
  let print-body() = {
    let contents = s("body")
    let titles = ([Methods], [METHODS], [Method], [Materials and Methods], [Materials and methods], [Patients and Methods], [Subjects and Methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(contents) and contents.at("children", default: (contents,)).any(is-method)
    field([Introduction], s("introduction"))
    field([Methods], s("methods"))
    if has(s("methods")) { method-notes() }
    if has(contents) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in contents.at("children", default: (contents,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { contents }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    field([Results], s("results"))
    field([Discussion], s("discussion"))
    field([Conclusion], s("conclusions"))
  }
  let supplement-content() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind: image): set figure(numbering: "S1")
    show figure.where(kind: table): set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    if has(s("appendix")) {
      heading(numbering: none, outlined: false)[Appendix]
      s("appendix")
      parbreak()
    }
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let supplement-present = ("appendix", "supplementary", "supplementary-references" ).any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined: false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    set footnote.entry(separator:none)
    show footnote.entry: entry => context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    if has(meta.title) { strong(meta.title); parbreak() }
    capture-art(print-body(), source-only:true)
    print-deferred()
    for k in ("tables", "figures", "figure-legends") {
      if has(s(k)) { s(k); parbreak() }
    }
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
  } else {
    title-page()
    if has(meta.title) and (has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-objective")) or has(s("abstract-methods"))) { pagebreak(weak: true) }
    abstract-block()
    if has(s("body")) or has(s("introduction")) { pagebreak(weak: true) }
    if main {capture-art(print-body())} else {print-body()}
    if named {
      field([Author contributions], s("author-contributions"))
      field([CRediT], s("credit"))
    }
    field([Data availability], s("data-availability"))
    field([AI disclosure], s("ai-disclosure"))
    refs()
    if complete {
      for k in ("tables", "figures", "figure-legends") { if has(s(k)) { s(k); parbreak() } }
    } else if ("tables", "figures", "figure-legends").any(k => has(s(k))) {
      block(above: 8pt)[Tables and figures are supplied separately. Select Export mode → Separate artwork.]
    }
    if named and has(s("cover-letter")) {
      block(above: 8pt)[Select Export mode → Cover letter to export the separate submission letter.]
    }
    if supplement-present {
      if complete { heading(numbering: none, outlined: false)[Supplementary material]; supplement-content() }
      else { block(above: 8pt)[Additional material is supplied separately. Select Export mode → Supplementary material.] }
    }
  }
}
