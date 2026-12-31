#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { ("ai-disclosure","ethics","consent","consent-publication","data-availability").fold(slots, (out, key) => out + ((key): slots.at(key + "-blind", default: none))) } else { slots }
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
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 0.85em, bottom-edge: -0.15em)
  set par(justify: false, first-line-indent: 0pt, leading: 8.7pt, spacing: 8.7pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level:1): it => upper(it)
  show heading.where(level: 2): set text(style: "normal", weight:"bold")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(style: "normal", weight: "regular")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(stroke:0.5pt, align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, leading: 8.7pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let capture-art(body, only:false) = {
    show figure:f=>context {
      if f.kind!=image and not only {return f}
      if f.kind not in (image,table) {return}
      let p=oni-parts(f)
      if p==none {return if not only {f}}
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,n:n,numbering:f.numbering,supplement:f.supplement))<submission-art>])
      if not only {[Figure #numbering(f.numbering,n) is submitted separately. Select Export mode → Separate artwork.]}
    }
    if only {
      show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,n:none,numbering:none,supplement:[Table]))<submission-art>])
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    } else {body}
  }
  let replay-art(legends:false)=context {
    for (i,item) in query(<submission-art>).map(x=>x.value).enumerate() {
      if not legends and i>0 {pagebreak(weak:true)}
      let title=if item.n!=none {block(width:100%,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])}
      if legends {title} else if item.kind==table {title;item.body} else {align(center,item.body);title}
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
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt) }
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
      for (k,l) in (
        ("acknowledgements", [Acknowledgments]),
        ("funding", [Funding]),
        ("conflict-of-interest", [Conflict of interest]),
        ("author-contributions", [Author contributions]),
        ("credit", [CRediT]),
      ) { pair(l, s(k)) }
    }
  }
  let abstract-block() = {
    let parts = (
      (("abstract-background", "abstract-objective",), [Introduction]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusions", "abstract-conclusion",), [Discussion]),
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
    field([Ethical approval], s("ethics"), level: level)
    field([Consent], s("consent"), level: level)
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
  let print-appendices() = context {
    let material = s("appendix")
    if not has(material) { return }
    let saved = counter(heading).get()
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns=args.pos()
      if ns.len()==1 { "Appendix " + numbering("1",ns.first()) }
      else { numbering("1"+".1",..ns) }
    },supplement:[Appendix])
    let parts = material.at("children",default:(material,))
    if not parts.any(it=>it.func()==heading and it.depth==1) { heading[Additional details] }
    material
    counter(heading).update(saved)
  }
  let supplement-content() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image): set figure(numbering:"S1")
    show figure.where(kind:table): set figure(numbering:"S1")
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
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    if has(meta.title) { strong(meta.title); parbreak() }
    capture-art({print-body();print-appendices()},only:true)
    replay-art()
    for k in ("tables", "figures", "figure-legends") {
      if has(s(k)) { s(k); parbreak() }
    }
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
  } else {
    if named { 
      title-page()
      if has(s("abstract")) or has(s("body")) or has(s("abstract-background")) or has(s("abstract-objective")) { pagebreak(weak:true) }
    } else if has(meta.title) { block(width:100%, sticky:true, below:12pt,text(size:16pt, weight:"bold", meta.title)) }
    pair([Précis],s("precis"))
    abstract-block()
    if has(s("quick-points")) { block(width:100%,stroke:0.6pt,inset:9pt,above:10pt,below:12pt, { pair([Quick Points],s("quick-points")) }) }
    if main {capture-art(print-body())} else {print-body()}
    field([Consent for publication],s("consent-publication"))
    field([AI disclosure],s("ai-disclosure"))
    field([Data availability],s("data-availability"))
    refs()
    if main {replay-art(legends:true)}
    if has(s("tables")) {
      for it in s("tables").at("children",default:(s("tables"),)) {
        if it.func() == figure or it.func() == table { pagebreak(weak:true) }
        it
      }
      parbreak()
    }
    if has(s("figures")) {
      if main {[Select Export mode → Separate artwork to export figures.]} else {s("figures")}
    }
    field([Figure legends],s("figure-legends"))
    if main {capture-art(print-appendices())} else {print-appendices()}
    if supplement-present {
      if complete {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately. Select Export mode → Supplementary material.] }
    }
    if named and has(s("cover-letter")) { block(above:8pt)[Select Export mode → Cover letter to export the separate submission letter.] }
  }
}
