#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("consent-publication", "consent-publication-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: top + right)
  set page(width:60mm,height:50mm,margin:0pt,numbering:none) if mode=="graphical"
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
      for (k,l) in (
        ("acknowledgements", [Acknowledgments]),
        ("funding", [Funding]),
        ("conflict-of-interest", [Conflict of interest]),
        ("author-contributions", [Author contributions]),
        ("credit", [CRediT]),
        ("ethics", [Ethical approval]),
        ("consent", [Consent to participate]),
        ("data-availability", [Data availability]),
        ("permission", [Permission to reproduce material]),
      ) { pair(l, s(k)) }
    }
  }
  let abstract-block() = {
    let keys = ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
    if keys.any(k => has(s(k))) {
      heading(numbering: none, outlined: false)[Abstract]
      for k in keys { if has(s(k)) { s(k); parbreak() } }
    }
    pair([Trial registration], meta.at("trial_registration", default:""))
    pair([Editorial Perspective: significance and scope], s("editorial-significance"))
    pair([Potential impact], s("editorial-impact"))
    pair([What is known], s("editorial-known"))
    pair([What is new], s("editorial-new"))
    if meta.keywords_list.len() > 0 { pair([Keywords], meta.keywords_list.join("; ")) }
  }
  let method-notes(level: 2) = {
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
    if has(meta.title) {strong(meta.title);parbreak()}
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak): none
      show footnote: f=>context {pdf.artifact([#metadata(f.location())<proof-hidden-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
        let p=oni-parts(f)
        let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note})
        pdf.artifact([#metadata(item)<artwork-proof>])
      }
      show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none))<artwork-proof>])
      pdf.artifact({
        print-body()
        s("tables")
        s("figures")
      })
    }
    show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()) {e}
    context for (i,x) in query(<artwork-proof>).map(m=>m.value).enumerate() {
      if i>0 {pagebreak(weak:true)}
      let caption=if has(x.num) or has(x.title) {block(width:100%,sticky:x.kind==table,below:5pt)[#if has(x.supplement) {x.supplement;[ ]}#if has(x.num) {x.num;[. ]}#x.title]}
      if x.kind==table {caption;x.body}else{align(center,x.body);caption}
      if has(x.translated) {x.translated}
      if has(x.note) {x.note}
    }
    if has(s("figure-legends")) {parbreak();s("figure-legends")}
  } else if mode == "graphical" {
    show figure.where(kind:image): f=>context {
      let p=oni-parts(f)
      if p==none {return f}
      let caption-text=if p.title!=none {p.title.at("text",default:"")}else{""}
      let alt-text=p.body.at("alt",default:"")
      let caption=if p.title!=none and not(has(caption-text) and caption-text==alt-text){p.title}
      let extra={if has(caption){caption};if has(p.translated){parbreak();p.translated};if has(p.note){parbreak();p.note};p.footnotes}
      if has(extra){grid(rows:(1fr,auto),columns:1,align:center,p.body,extra)}
      else{align(center+horizon,p.body)}
    }
    if has(s("graphical-abstract")) { s("graphical-abstract") }
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
    field([AI disclosure],s("ai-disclosure"))
  } else if mode == "title-page" {
    title-page()
  } else {
    title-page()
    if has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-objective")) { pagebreak(weak:true) }
    abstract-block()
    print-body()
    field([Consent for publication],s("consent-publication"))
    if complete { field([AI disclosure],s("ai-disclosure")) }
    else if named and has(s("ai-disclosure")) { block(above:8pt)[AI disclosure belongs in the cover letter. Select Export mode → Cover letter.] }
    refs()
    if has(s("tables")) {
      s("tables")
      parbreak()
    }
    if has(s("figures")) {
      s("figures")
      parbreak()
    }
    field([Figure legends],s("figure-legends"))
    if has(s("graphical-abstract")) {
      if complete { field([Graphical abstract],s("graphical-abstract")) }
      else { block(above:8pt)[Select Export mode → Graphical abstract to export the separate graphic.] }
    }
    if supplement-present {
      if complete {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately. Select Export mode → Supplementary material.] }
    }
    if named and has(s("cover-letter")) { block(above:8pt)[Select Export mode → Cover letter to export the separate submission letter.] }
  }
}
