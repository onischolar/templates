#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let decl-empty(k)={
    if k=="ethics" {
      if meta.at("ethics_status",default:"unspecified")=="not-required"{[Ethical approval was not required for this study.]}
      else{[Not applicable]}
    }else if k in ("conflicts","conflict-of-interest","competing-interests"){
      if meta.at("conflict_status",default:"unspecified")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
      else{[Not applicable]}
    }else if k=="funding"{
      if meta.at("funding_status",default:"unspecified")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]}
      else{[Not applicable]}
    }else{[Not applicable]}
  }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  set footnote.entry(separator:none) if mode in ("artwork",)
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: latin-serif, lang: "en", size: 12pt)
  set par(justify: false, first-line-indent: 0pt, leading: 14.4pt, spacing: 14.4pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, leading: 5pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let capture-art(body, source-only: false, tables:true, table-end:false) = {
    show figure: f => context {
      let p = oni-parts(f)
      if f.kind not in (image, table) or (f.kind==table and not tables and not source-only) { if not source-only {f} }
      else {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind: f.kind, body: if p==none {f.body}else{p.body}, title: if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title}, translated: if p==none {none}else{p.translated}, note: if p==none {none}else{p.note}, n: n, numbering: f.numbering, supplement: f.supplement))<oni-submission-art>])
        if not source-only {
          block(width: 100%, above: 6pt, below: 6pt)[
            #if f.kind == table and table-end {[Table #n appears after References.]} else { [#if f.kind == table {[Table]} else {[Figure]} #n is submitted separately. Select Export mode → Separate artwork.] }
          ]
        }
      }
    }
    show table: t => if not tables and not source-only {t} else {
      pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, n: none, numbering: none, supplement: [Table]))<oni-submission-art>#if not source-only {block(above:6pt,below:6pt)[#if table-end {[Unnumbered table appears after References.]}else{[Unnumbered table is submitted separately. Select Export mode → Separate artwork.]}]}])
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
  let print-deferred(kind:none, legends:false) = context {
    for (i,item) in query(<oni-submission-art>).map(m=>m.value).filter(v=>kind==none or v.kind==kind).sorted(key:v=>if legends and v.kind==image {1}else{0}).enumerate() {
      let only-legend=legends and item.kind==image
      let caption = if item.n != none {block(width:100%,above:8pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])}
      if not only-legend and (mode!="artwork" or i>0) {pagebreak(weak:true)}
      if only-legend {caption} else if item.kind==table {caption;item.body} else {align(center,item.body);caption}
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
      pagebreak(weak:true)
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 14.4pt, entry-spacing: 14.4pt) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 16pt, weight: "bold", meta.title)) }
    let degrees = meta.at("author_degrees", default: "").split(";")
    let jobtitles = meta.at("author_titles", default: "").split(";")
    if authors.len() > 0 {
      for (i, a) in authors.enumerate() {
        let tags = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
        let degree = degrees.at(i, default: "")
        [#a.name#if has(degree) { [, #degree] }#if has(tags) { super(tags) }]
        let job = jobtitles.at(i, default: "")
        if has(job) { [, #job] }
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
      for a in authors.filter(a => a.at("corresponding", default:false)) {
        pair([Correspondence], [#a.name#if has(a.at("email", default:"")) { [, #a.email] }])
      }
      if authors.any(a => has(a.at("orcid", default:""))) {
        pair([ORCID], authors.filter(a => has(a.at("orcid", default:""))).map(a => [#a.name: #a.orcid]).join([; ]))
      }
    }
    if named {
      for (k,l) in (("correspondence_address",[Address]),("correspondence_phone",[Telephone]),("running_title",[Running title]),("word_count",[Word count]),("abstract_word_count",[Abstract word count]),("figure_table_count",[Figures and tables])) {
        pair(l, meta.at(k, default:""))
      }
      pair([Acknowledgments], s("acknowledgements"))
      pair([Author contributions], s("author-contributions"))
      pair([CRediT], s("credit"))
      heading(numbering:none,outlined:false)[Statements and Declarations]
      for (k,l) in (("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("conflict-of-interest",[Declaration of conflicting interest]),("funding",[Funding]),("data-availability",[Data availability])) {
        heading(level:2,numbering:none,outlined:false,l)
        if has(s(k)) { s(k) } else {decl-empty(k)}
        parbreak()
      }
    }
  }
  let abstract-block() = {
    let parts = (
      (("abstract-background",), [Background]),
      (("abstract-objective",), [Aims]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusions", "abstract-conclusion",), [Conclusions]),
    )
    if has(s("abstract")) or parts.any(((keys, label)) => keys.any(k => has(s(k)))) {
      heading(numbering: none, outlined: false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys,label) in parts {
        let values = keys.filter(k => has(s(k))).map(s)
        if values.len() > 0 { pair(label, values.join([ ])) }
      }
    }
    pair([Trial registration], meta.at("trial_registration", default:""))
    if meta.keywords_list.len() > 0 { pair([Keywords], meta.keywords_list.join("; ")) }
  }
  let method-notes(level: 2) = {
    field([Ethical considerations], s("anonymous-ethics"), level:level)
    field([Informed consent], s("anonymous-consent"), level:level)
  }
  let print-body() = {

    let contents = s("body")
    let titles = ([Methods], [METHODS], [Method], [Materials and Methods], [Materials and methods], [Design and methods], [Methods/Methodology], [Methodology])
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
    if not has(s("methods")) and not in-body { method-notes(level:1) }
    field([Results], s("results"))
    field([Discussion], s("discussion"))
    field([Conclusion], s("conclusions"))
  }
  let supplement-content() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image): set figure(numbering:"S1")
    show figure.where(kind:table): set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Appendix], s("appendix"))
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let supplement-present = ("appendix","supplementary","supplementary-references").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined:false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    show footnote.entry: entry => context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    if has(meta.title) { strong(meta.title); parbreak() }
    capture-art(print-body(),source-only:true)
    print-deferred()
    for k in ("tables", "figures", "figure-legends") {
      if has(s(k)) { s(k); parbreak() }
    }
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
  } else {
    if complete or named {
      title-page()
      if has(s("abstract")) or has(s("body")) or has(s("abstract-background")) or has(s("abstract-objective")) { pagebreak(weak:true) }
    } else if has(meta.title) { block(width:100%, sticky:true, below:12pt,text(size:16pt, weight:"bold", meta.title)) }
    abstract-block()
    if ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-conclusion").any(k=>has(s(k))) and has(s("body")) { pagebreak(weak:true) }
    if main {capture-art(print-body(), table-end:true)} else {print-body()}
    field([AI disclosure],s("ai-disclosure"))
    refs()
    if main {print-deferred(legends:true)}
    if has(s("tables")) {
      for it in s("tables").at("children",default:(s("tables"),)) {
        if it.func() == figure or it.func() == table { pagebreak(weak:true) }
        it
      }
      parbreak()
    }
    if has(s("figures")) {
      if main { block(above:8pt)[Figures are submitted separately. Select Export mode → Separate artwork.] }
      else { s("figures"); parbreak() }
    }
    if has(s("figure-legends")) { pagebreak(weak:true); field([Figure legends],s("figure-legends")) }
    if supplement-present {
      if complete {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately. Select Export mode → Supplementary material.] }
    }
    if named and has(s("cover-letter")) { block(above:8pt)[Select Export mode → Cover letter to export the separate submission letter.] }
  }
}
