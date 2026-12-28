#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let has(x) = x not in (none, "", [], (), [ ])
  let get(k, d: "") = meta.at(k, default: d)
  let mode = get("document_mode", d: "manuscript")
  let s(k) = (if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent-participate", meta.at("anonymous_consent_participate", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: "")), ("consent-publication", meta.at("anonymous_consent_publication", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }).at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 19pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "I")
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 15.6pt, justify: false)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let field(label, value) = if has(value) { block(width: 100%, [*#label:* #value]) }
  let section(k, title) = if has(s(k)) {
    let item = s(k)
    let pieces = item.at("children", default: (item,))
    if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) {
      heading(numbering: none, title)
    }
    item
    parbreak()
  }
  let title-line() = if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 12pt, weight: "bold", meta.title)) }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      let titles = str(get("author_titles")).split(regex("\\s*;\\s*"))
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let title = titles.at(i, default: "")
          if has(title) { [, #title] }
          let marks = units(a).map(u => str(orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(str(i + 1)) #u]) }
      for a in authors {
        if has(a.at("email", default: "")) { field(a.name, link("mailto:" + a.email, a.email)) }
        if has(a.at("orcid", default: "")) { field(a.name + " ORCID", a.orcid) }
      }
    }
    if named {
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      for a in contacts { field("Corresponding author", a.name) }
      for args in (("Address", get("correspondence_address")), ("Telephone", get("correspondence_phone")), ("Post-publication corresponding author", get("post_publication_contact")), ("Prior presentation", get("presentation")), ("Preprint", get("preprint_url"))) { field(..args) }
      if has(s("correspondence")) { s("correspondence"); parbreak() }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, [*Keywords:* #meta.keywords_list.join("; ")]) }
    if named {
      for args in (("funding", [Funding]), ("conflict-of-interest", [Conflict of interest]), ("competing-interests", [Competing interests])) { section(..args) }
    }
  }
  let print-abstract() = {
    if ("research_type", "key_findings", "take_home").any(k => has(get(k))) or has(s("highlights")) {
      heading(numbering: none)[ARTICLE HIGHLIGHTS]
      for args in (("Type of Research", get("research_type")), ("Key Findings", get("key_findings")), ("Take home Message", get("take_home"))) { field(..args) }
      if has(s("highlights")) { s("highlights"); parbreak() }
    }
    if has(get("toc_summary")) {
      heading(numbering: none)[Table of Contents Summary]
      get("toc_summary")
      parbreak()
    }
    let fields = ((("abstract-background", "abstract-objective"), [Objective]), (("abstract-methods",), [Methods]), (("abstract-results",), [Results]), (("abstract-conclusions", "abstract-conclusion"), [Conclusions]))
    if has(s("abstract")) or fields.any(x => x.first().any(k => has(s(k)))) {
      heading(numbering: none)[Abstract]
      if mode == "manuscript" {
        show figure.where(kind: image): f => [Image not included: the abstract may not contain figures. It is included automatically in Export mode → Figure proof.]
        show table: t => [#metadata("abstract")<jvs-omitted-table>]
        show figure.where(kind: table): f => [Table not included: the abstract may not contain tables. It is included automatically in Export mode → Tables file.]
        if has(s("abstract")) { s("abstract"); parbreak() }
        for (keys, label) in fields {
          if keys.any(k => has(s(k))) {
            [*#label:* #for k in keys { if has(s(k)) {s(k)} }]
            parbreak()
          }
        }
      } else {
        if has(s("abstract")) { s("abstract"); parbreak() }
        for (keys, label) in fields {
          if keys.any(k => has(s(k))) {
            [*#label:* #for k in keys { if has(s(k)) {s(k)} }]
            parbreak()
          }
        }
      }
    }
  }
  let method-details() = {
    section("ethics", [Ethics approval])
    section("consent-participate", [Informed consent])
  }
  let body-with-method-details() = {
    let body = s("body")
    let parts = body.at("children", default: (body,))
    let method-level = none
    let inserted = false
    for part in parts {
      if part.func() == heading {
        if method-level != none and part.depth <= method-level and not inserted {
          method-details()
          inserted = true
        }
        if part.body in ([Methods], [Materials and Methods], [Materials and methods], [METHODS]) {
          method-level = part.depth
        }
      }
      part
    }
    if not inserted { parbreak(); method-details() }
  }
  let print-body() = {
    section("introduction", [Introduction])
    if has(s("methods")) {
      section("methods", [Methods])
      method-details()
    }
    section("results", [Results])
    if has(s("body")) {
      if has(s("methods")) { s("body"); parbreak() }
      else { body-with-method-details(); parbreak() }
    } else if not has(s("methods")) { method-details() }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    if named {
      section("author-contributions", [Author contributions])
      section("credit", [CRediT authorship contribution statement])
    }
    for args in (("data-availability", [Data availability]), ("consent-publication", [Consent for publication]), ("ai-disclosure", [AI disclosure])) { section(..args) }
    if named { section("acknowledgements", [Acknowledgements]) }
  }
  let refs(header: true) = if has(s("bibliography")) or has(s("bib_manual")) {
    if header { pagebreak(weak: true); heading(numbering: none)[References] }
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
    else { s("bib_manual") }
  }
  let print-supplement() = {
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table))) {c.update(0)}
    show figure.where(kind: image): set figure(supplement: [Supplemental Figure], numbering: "1")
    show figure.where(kind: table): set figure(supplement: [Supplemental Table], numbering: "I")
    for args in (("appendix", [Supplementary material]), ("supplementary", [Supporting information]), ("supplementary-references", [Supplementary references])) { section(..args) }
  }
  let supplement-present = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let print-tables() = {
    if has(s("tables")) {
      show figure.where(kind: table): f => {
        pagebreak(weak: true)
        f
      }
      s("tables")
    }
  }
  let separate-art(kind:none, legends-only:false) = {
    let capture(f)=context {
      let p=oni-parts(f)
      let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
      pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<separate-artwork-item>])
    }
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<separate-artwork-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):capture
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<separate-artwork-item>])
      for value in ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions","abstract-conclusion","introduction","methods","body","results","discussion","limitations","conclusions","tables","figures").map(s).filter(has) {value}
    }
    context for (index,item) in query(<separate-artwork-item>).map(m=>m.value).filter(v=>kind==none or v.kind==kind).enumerate() {
        if index>0 and not legends-only {pagebreak(weak:true)}
        let caption=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
        if item.kind==table and not legends-only {caption}
        if not legends-only {if item.kind==table {item.body} else {align(center,item.body)}}
        if item.kind!=table {caption}
        if item.translated!=none {block(item.translated)}
        if item.note!=none {block(item.note)}
        item.footnotes
    }
    if kind!=table and s("figure-legends") not in (none,"",[],[ ],()) {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context if mode not in ("artwork","figures-file","tables-file","legend-file","figures","tables") or not query(<separate-artwork-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "figures-file" {
    separate-art(kind:image)
  } else if mode == "tables-file" {
    separate-art(kind:table)
  } else if mode == "legend-file" {
    separate-art(kind:image,legends-only:true)
  } else if mode == "supplement" {
    title-line()
    if supplement-present { print-supplement() }
    else {
      if has(s("body")) { s("body") }
      section("figures", [Figures])
      print-tables()
      refs()
    }
    if supplement-present { refs(header: not has(s("supplementary-references"))) }
  } else {
    title-page()
    if ("abstract", "highlights", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "abstract-conclusions", "abstract-conclusion").any(k => has(s(k))) or ("research_type", "key_findings", "take_home", "toc_summary").any(k => has(get(k))) {
      pagebreak(weak: true)
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "ethics", "consent-participate", "data-availability", "consent-publication").any(k => has(s(k))) {
      pagebreak(weak: true)
      if mode == "manuscript" {
        show figure.where(kind: image): f => context [Figure #numbering(f.numbering,f.counter.at(f.location()).first()) is supplied separately. Choose Export mode → Figure proof; it is included automatically.]
        show table: t => pdf.artifact([#metadata("body")<jvs-omitted-table>#block(above:6pt)[Unnumbered table is in Export mode → Tables file.]])
        show figure.where(kind: table): f => context [Table #numbering(f.numbering,f.counter.at(f.location()).first()) is supplied separately. Choose Export mode → Tables file; it is included automatically.]
        print-body()
      } else { print-body() }
    }
    if mode == "manuscript" {
      context {
        let bare = query(<jvs-omitted-table>)
        if bare.len() > 0 {
          block(width: 100%, above: 8pt, [#bare.len() untitled #if bare.len() == 1 [table is] else [tables are] not included in the submission manuscript. Choose Export mode → Tables file; these tables are included automatically.])
        }
      }
    }
    refs()
    if mode == "complete" {
      if has(s("figure-legends")) { pagebreak(weak: true); section("figure-legends", [Figure Legends]) }
      if has(s("figures")) { pagebreak(weak: true); section("figures", [Figures]) }
      if has(s("tables")) { pagebreak(weak: true); print-tables() }
      if supplement-present { pagebreak(weak: true); print-supplement() }
    } else {
      if has(s("figures")) { block(width: 100%, above: 8pt, [Figures are not included in the manuscript. Choose Export mode → Figure proof to review them, and submit each original artwork file separately.]) }
      if has(s("figure-legends")) { block(width: 100%, above: 8pt, [Figure legends are submitted in a separate file. Choose Export mode → Figure legends file.]) }
      if has(s("tables")) { block(width: 100%, above: 8pt, [Tables are submitted separately. Choose Export mode → Tables file.]) }
      if supplement-present { block(width: 100%, above: 8pt, [Supporting information, including appendix material, is submitted separately. Choose Export mode → Supplementary material. For independent automatic references, create a new supplement manuscript.]) }
    }
  }
}
