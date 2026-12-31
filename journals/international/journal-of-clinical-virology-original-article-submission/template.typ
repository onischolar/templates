#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind { (("consent", meta.at("anonymous_consent", default: "")), ("competing-interests", meta.at("anonymous_competing_interests", default: "")), ("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  let mark(n) = numbering("a", n + 1)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: 0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let section(k, title, fresh: false) = {
    if has(s(k)) {
      if fresh { pagebreak(weak: true) }
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(numbering: none, title) }
      item
      parbreak()
    }
  }
  let title-line() = {
    if has(meta.title) { block(width: 100%, below: 16pt, sticky: true, text(size: 14pt, weight: "bold", meta.title)) }
  }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => mark(orgs.position(x => x == u)))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(mark(i)) #u]) }
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
    }
    if named {
      if has(g("consortium_name")) { block(width: 100%, [Collaborative group: #g("consortium_name")]) }
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      if has(s("correspondence")) { s("correspondence"); parbreak() }
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-objective", "Objectives"), ("abstract-methods", "Study design"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs {
        if has(s(k)) { [*#title:* #s(k)]; parbreak() }
      }
    }
    if has(s("abstract-trial-registration")) { [*Trial registration:* #s("abstract-trial-registration")]; parbreak() }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let print-body() = {
    section("introduction", [Introduction])
    section("methods", [Materials and Methods])
    section("results", [Results])
    if has(s("body")) { s("body"); parbreak() }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    if named { section("author-contributions", [CRediT authorship contribution statement]) }
    section("data-availability", [Data availability])
    section("ai-disclosure", [Declaration of generative AI use])
    section("competing-interests", [Conflict of Interest])
    if named { section("funding", [Funding Source]) }
    section("ethics", [Ethical Approval])
    section("consent", [Consent statement])
    if named { section("acknowledgements", [Acknowledgements]) }
  }
  let refs(fresh: false, header: true) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let supplied = ("supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "A.1")
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(numbering: "S1")
    show figure.where(kind: table): set figure(numbering: "S1")
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
  }
  let print-appendices() = {
    if has(s("appendix")) {
      pagebreak(weak: true)
      set heading(numbering: "A.1", supplement: [Appendix])
      counter(heading).update(0)
      show heading.where(level: 1): h => {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        context {
          let n = counter(heading).at(h.location()).first()
          block(width: 100%, sticky: true, [Appendix #numbering("A", n)#if h.body != [Appendix] {[. #h.body]}])
        }
      }
      let app-number(n) = [#numbering("A", counter(heading).get().first()).#n]
      set figure(numbering: app-number)
      set math.equation(numbering: n => [(#app-number(n))])
      let item = s("appendix")
      let nodes = item.at("children", default: (item,))
      if not nodes.any(h => h.func() == heading and h.at("depth", default: 1) == 1) { heading[Appendix] }
      item
    }
  }
  let image-legend(f) = context {
    let p = oni-parts(f)
    if p == none { [Image supplied separately. Choose Export mode → Figure proof to view it.] }
    else {
      block(width: 100%, above: 8pt, below: 8pt, {
        set align(left)
        if p.number != none { p.number; [. ] }
        if p.title != none { p.title } else { [Image supplied separately] }
        if p.note != none { parbreak(); p.note }
        parbreak()
        text(style: "italic", [Original image is supplied separately. Choose Export mode → Figure proof to view it.])
      })
    }
  }
  let collect-parts() = {
    show figure: f => context {
      if f.kind in (image, table) {
        let p = oni-parts(f)
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        let nr = if f.numbering == none {none} else {numbering(f.numbering, n)}
        pdf.artifact([#metadata((kind:f.kind, nr:nr,
          body:if p==none{f.body}else{p.body},
          title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},
          translated:if p==none{none}else{p.translated},
          note:if p==none{none}else{p.note}))<separate-object>])
      }
    }
    show table: t => pdf.artifact([#metadata((kind:table,nr:none,body:t,title:none,translated:none,note:none))<separate-object>])
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation): none
    show footnote: f => context {pdf.artifact([#metadata(f.location())<separate-note>])}
    show selector(list).or(enum).or(parbreak): none
    pdf.artifact({
      for k in ("introduction", "methods", "results", "body", "discussion", "conclusions", "tables", "figures") {
        if has(s(k)){s(k)}
      }
    })
  }
  let export-parts(kind, legends:false) = {
    collect-parts()
    context {
      for p in query(<separate-object>).map(x=>x.value).filter(p=>p.kind==kind) {
        let cap=if p.nr!=none or p.title!=none {
          [#if p.nr!=none {if p.kind==table {[Table]}else{[Figure]};[ #p.nr.]} #if p.title!=none {p.title}]
        } else {none}
        if legends {
          if cap!=none {block(width:100%,above:8pt,below:8pt,cap)}
        } else if p.kind==table {
          if cap!=none{block(width:100%,sticky:true,above:8pt,below:5pt,cap)}
          p.body
        }
        else {figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)}
        if p.translated!=none{p.translated}
        if p.note!=none{p.note}
      }
    }
  }
  if mode == "supplement" {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      section("tables", [Tables])
      section("figures", [Figures])
    }
    refs(header: not has(s("supplementary-references")))
  } else if mode == "figures-file" {
    heading(numbering:none)[Figures]
    export-parts(image)
  } else if mode == "tables-file" {
    heading(numbering:none)[Tables]
    export-parts(table)
  } else if mode == "highlights-file" {
    section("highlights", [Highlights])
  } else if mode == "legend-file" {
    heading(numbering:none)[Figure legends]
    export-parts(image,legends:true)
    if has(s("figure-legends")){parbreak();s("figure-legends")}
  } else {
    title-page()
    if ("abstract", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "abstract-conclusions", "abstract-trial-registration").any(k => has(s(k))) or meta.keywords_list.len() > 0 {
      parbreak()
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "funding", "ethics", "competing-interests", "data-availability", "author-contributions", "ai-disclosure").any(k => has(s(k))) {
      parbreak()
      if mode == "manuscript" {
        show figure.where(kind: image): set figure(alt: "Caption for image supplied separately.")
        show figure.where(kind: image): f => image-legend(f)
        print-body()
      } else { print-body() }
    }
    refs(fresh: true)
    if mode == "manuscript" {
      section("tables", [Tables], fresh: true)
      section("figure-legends", [Figure legends], fresh: true)
      if has(s("figures")) { block(width: 100%, above: 8pt, [Artwork is supplied separately. Choose Export mode → Figure proof to include the body and supplied figures.]) }
      if has(s("highlights")) { block(width: 100%, above: 8pt, [Highlights are submitted separately. Choose Export mode → Highlights file.]) }
      print-appendices()
      if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For an independently numbered reference list, create a separate supplement manuscript.]) }
    } else {
      section("tables", [Tables], fresh: true)
      section("figure-legends", [Figure legends], fresh: true)
      section("figures", [Figures], fresh: true)
      print-appendices()
      if supplied { pagebreak(weak: true); supplement-content() }
      section("highlights", [Highlights], fresh: true)
    }
  }
}
