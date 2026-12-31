#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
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
  set text(font: ("Times New Roman",) + latin-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set par.line(numbering: n => text(size: 8pt, str(n)), numbering-scope: "document") if main and meta.at("line_numbers", default: false)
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
  show table.cell: set par(justify: false, leading: 15.6pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let capture-art(body, source-only: false) = {
    show figure: f => context {
      let p = oni-parts(f)
      if f.kind not in (image, table) { if not source-only {f} }
      else {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind: f.kind, body: if p==none {f.body}else{p.body}, title: if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title}, translated: if p==none {none}else{p.translated}, note: if p==none {none}else{p.note}, alt: f.body.at("alt",default:none), n: n, numbering: f.numbering, supplement: f.supplement))<oni-submission-art>])
        if not source-only {
          block(width: 100%, above: 6pt, below: 6pt)[
            #if f.kind == table {[Insert Table]} else {[Insert Figure]} #n here.
          ]
        }
      }
    }
    show table: t => {
      pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, alt: none, n: none, numbering: none, supplement: [Table]))<oni-submission-art>#if not source-only {block(above:6pt,below:6pt)[Insert unnumbered table here.]}])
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
      if item.kind==table {caption;item.body} else {align(center,item.body);caption;block[Alt text: #if item.alt==none or item.alt=="" or item.alt==item.title {[Not provided]} else {item.alt}]}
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
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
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
        if has(a.at("present_address",default:"")) { [, Present address: #a.present_address] }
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
      for (k,l) in (("acknowledgements",[Acknowledgments]),("funding",[Funding]),("conflict-of-interest",[Declaration of conflicting interest]),("ethics",[Ethical approval]),("consent",[Consent to participate]),("data-availability",[Data availability])) {pair(l,s(k))}
    }
  }
  let abstract-block() = {
    let parts = (
      (("abstract-background","abstract-importance"),[Importance]),
      (("abstract-objective",),[Objective]),
      (("abstract-design","abstract-methods"),[Design]),
      (("abstract-setting",),[Setting]),
      (("abstract-participants",),[Participants]),
      (("abstract-intervention",),[Intervention or Exposures]),
      (("abstract-measures",),[Main Outcome Measures]),
      (("abstract-results",),[Results]),
      (("abstract-conclusions","abstract-conclusion"),[Conclusions]),
      (("abstract-relevance",),[Relevance]),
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
    field([Key Messages],s("key-messages"))
  }
  let method-notes(level: 2) = {
    field([Ethical approval], s(if named {"ethics"} else {"anonymous-ethics"}), level: level)
    field([Consent], s(if named {"consent"} else {"anonymous-consent"}), level: level)
  }
  let print-body() = {
    let contents=s("body")
    let kids=if has(contents) {contents.at("children",default:(contents,))} else {()}
    let parts=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion]))
    let used=()
    let active=none
    for el in kids {
      if el.func()==heading and el.depth==1 {
        if active=="methods" {method-notes()}
        active=none
        let found=parts.position(p=>p.last()==el.body)
        if found!=none {
          active=parts.at(found).first()
          used.push(active)
          el
          if has(s(active)) {s(active);parbreak()}
        } else {el}
      } else {el}
    }
    if active=="methods" {method-notes()}
    for (k,l) in parts {
      if k not in used and (has(s(k)) or (k=="methods" and (has(s(if named {"ethics"} else {"anonymous-ethics"})) or has(s(if named {"consent"} else {"anonymous-consent"}))))) {
        heading(numbering:none,l)
        if has(s(k)) {s(k);parbreak()}
        if k=="methods" {method-notes()}
      }
    }
    field([Appendix],s("appendix"))
  }
  let supplement-content() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image): set figure(numbering:"1", supplement:[eFigure])
    show figure.where(kind:table): set figure(numbering:"1", supplement:[eTable])
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let supplement-present = ("supplementary","supplementary-references").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined:false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    show footnote.entry: entry => context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    if has(meta.title) { strong(meta.title); parbreak() }
    capture-art({print-body();s("tables");s("figures")}, source-only:true)
    print-deferred()
    field([Figure legends],s("figure-legends"))
  } else if mode == "cover" {
    if named {title-page();field([Cover letter], s("cover-letter"))}
  } else if mode == "title-page" {
    title-page()
  } else {
    title-page()
    if has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-objective")) { pagebreak(weak:true) }
    abstract-block()
    capture-art({print-body();s("tables");s("figures")})
    if named {
      for (k,l) in (("acknowledgements",[Acknowledgments]),("author-contributions",[Author contributions]),("credit",[CRediT])) { field(l,s(k)) }
    }
    if named {
      heading(numbering:none,outlined:false)[Statements and Declarations]
      for (k,l) in (("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("conflict-of-interest",[Declaration of conflicting interest]),("funding",[Funding]),("data-availability",[Data availability])) {
        heading(level:2,numbering:none,outlined:false,l)
        if has(s(k)) { s(k) }

        else { [ ] }
        parbreak()
      }
    } else if ("anonymous-ethics","anonymous-consent","anonymous-consent-publication","anonymous-data-availability").any(k=>has(s(k))) {
      heading(numbering:none,outlined:false)[Statements and Declarations]
      for (k,l) in (("anonymous-ethics",[Ethical considerations]),("anonymous-consent",[Consent to participate]),("anonymous-consent-publication",[Consent for publication]),("anonymous-data-availability",[Data availability])) {
        if has(s(k)) {field(l,s(k),level:2)}
      }
    }
    field([AI disclosure],s("ai-disclosure"))
    refs()
    print-deferred()
    field([Figure legends],s("figure-legends"))
    if supplement-present {
      if complete {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately.] }
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))} else {block(above:8pt)[The cover letter is supplied separately.]}
    }
  }
}
