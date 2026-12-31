#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("consent-participate","consent-participate-blind"), ("consent-publication","consent-publication-blind"), ("data-availability","data-availability-blind"), ("ethics","ethics-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let get(k, d: "") = meta.at(k, default: d)
  let mode = get("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) {u.name_en} else {u.name}).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: 0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 8.7pt, spacing: 8.7pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 14pt, below: 8.7pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let field(label, value) = {
    if has(value) { block(width: 100%, [*#label:* #value]) }
  }
  let section(k, title, level: 1) = {
    if has(s(k)) {
      let item = s(k)
      let nodes = item.at("children", default: (item,))
      if not nodes.any(el => el.func() == heading and el.at("depth", default: 1) == 1) {
        heading(level: level, numbering: none, title)
      }
      item
      parbreak()
    }
  }
  let title-line() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
  }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => str(orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(str(i + 1)) #u]) }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = authors.filter(a => has(a.at("email", default: "")))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in contacts {
        field("Corresponding author", a.name)
        if has(a.at("email", default: "")) { field("Email", link("mailto:" + a.email, a.email)) }
      }
    }
    if named {
      field("Address", get("correspondence_address"))
      section("correspondence", [Correspondence])
    }
  }
  let print-abstract() = {
    let fields = (("abstract-background", "Introduction"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or has(s("abstract-objective")) or has(s("abstract-conclusion")) or fields.any(x => has(s(x.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, label) in fields {
        let other = if k == "abstract-background" {"abstract-objective"} else if k == "abstract-conclusions" {"abstract-conclusion"} else {none}
        if has(s(k)) or (other != none and has(s(other))) {
          [*#label:* #if has(s(k)) {s(k)} #if other != none and has(s(other)) {s(other)}]
          parbreak()
        }
      }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 9pt, [*Key words:* #meta.keywords_list.join("; ")]) }
    field("Trial registration", get("trial_registration"))
  }
  let refs(header: true) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt) }
      else { s("bib_manual") }
    }
  }
  let supplement-present = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(supplement: [Supplementary Figure], numbering: "S1")
    show figure.where(kind: table): set figure(supplement: [Supplementary Table], numbering: "S1")
    section("appendix", [Supplementary material])
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
  }
  let cover-present = ("cover-letter", "author-contributions", "credit").any(k => has(s(k)))
  let cover() = {
    if named {
      section("cover-letter", [Cover letter])
      section("author-contributions", [Author contributions])
      section("credit", [CRediT authorship contribution statement])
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
  if mode == "cover-letter" {
    title-line()
    cover()
  } else if mode == "supplement" {
    title-line()
    if supplement-present { supplement() }
    else {
      if has(s("body")) { s("body") }
      section("figures", [Figures])
      section("tables", [Tables])
      refs()
    }
    if supplement-present { refs(header: not has(s("supplementary-references"))) }
  } else if mode == "figures-file" {
    heading(numbering:none)[Figures]
    export-parts(image)
    section("figure-legends", [Figure legends])
  } else {
    title-page()
    if ("abstract", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "abstract-conclusions", "abstract-conclusion").any(k => has(s(k))) or meta.keywords_list.len() > 0 {
      pagebreak(weak: true)
      print-abstract()
    }
    section("introduction", [Introduction])
    let methods-notes(level: 2) = {
      section("ethics", [Ethics approval], level: level)
      section("consent-participate", [Informed consent], level: level)
      section("consent-publication", [Consent for publication], level: level)
    }
    let body = s("body")
    let method-titles = ([Methods], [Materials and Methods], [Materials and methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    section("methods", [Materials and Methods])
    if has(s("methods")) { methods-notes() }
    section("results", [Results])
    if has(body) {
      if in-body and not has(s("methods")) {
        let after-methods = false
        for el in body.at("children", default: (body,)) {
          if after-methods and el.func() == heading and el.at("depth", default: 1) == 1 { methods-notes(); after-methods = false }
          el
          if is-method(el) { after-methods = true }
        }
        if after-methods { methods-notes() }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { methods-notes(level: 1) }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    section("data-availability", [Data availability])
    if named {
      section("funding", [Funding])
      section("competing-interests", [Competing interests])
      section("conflict-of-interest", [Conflict of interest])
    }
    section("ai-disclosure", [AI disclosure])
    if named { section("acknowledgements", [Acknowledgments]) }
    refs()
    section("tables", [Tables])
    section("figure-legends", [Figure legends])
    section("figures", [Figures])
    if supplement-present {
      if mode == "complete" { pagebreak(weak: true); supplement() }
      else { block(width: 100%, above: 6pt, [Supplementary material, including appendix content, is not included here. Choose Export mode → Supplementary material to export it separately. For independent automatic references, create a new supplement manuscript.]) }
    }
    if named and cover-present {
      if mode == "complete" { pagebreak(weak: true); cover() }
      else { block(width: 100%, above: 6pt, [Cover letter and author contribution details are separate. Choose Export mode → Cover letter to export them.]) }
    }
  }
}
