#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent-participate", meta.at("anonymous_consent_participate", default: "")), ("consent-publication", meta.at("anonymous_consent_publication", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let get(k, d: "") = meta.at(k, default: d)
  let mode = get("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: 0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 8.7pt, spacing: 8.7pt)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 14pt, below: 8.7pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: (x: 4pt, y: 4pt), stroke: (x: none, y: 0.5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let figure-notice = [Source artwork is not included in the main manuscript. Upload the original image separately, or choose Export mode → Figures file to view its proof.]
  show figure.where(kind: image): set figure(alt: "Figure legend; original artwork supplied separately.") if mode == "manuscript"
  show figure.where(kind: image): it => context {
    if mode != "manuscript" { it }
    else {
      let p = oni-parts(it)
      if p == none {
        if it.caption != none { it.caption }
      } else {
        if p.number != none or p.title != none { block(width: 100%, [#p.number. #p.title]) }
        if p.body.func() == grid {
          show image: none
          show figure.where(kind: "oni-subfigure"): set figure(alt: "Panel supplied separately.")
          p.body
        }
        if p.translated != none { block(width: 100%, p.translated) }
        if p.note != none { block(width: 100%, p.note) }
        p.footnotes
      }
      block(width: 100%, above: 4pt, figure-notice)
    }
  }
  let field(label, value) = {
    if has(value) { block(width: 100%, [*#label:* #value]) }
  }
  let section(k, title, numbered: false) = {
    if has(s(k)) {
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) {
        heading(numbering: if numbered { "1.1" } else { none }, title)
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
      let moved = str(get("present_address_author")).split(regex("\\s*;\\s*")).filter(has)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => numbering("a", orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
          if a.at("corresponding", default: false) { super("*") }
          if has(s("present-address")) and a.name in moved { super("1") }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(numbering("a", i + 1)) #u]) }
      for a in authors {
        if has(a.at("email", default: "")) { field(a.name, link("mailto:" + a.email, a.email)) }
      }
    }
    if named {
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      for a in contacts { field("Corresponding author", a.name) }
      field("Correspondence address", get("correspondence_address"))
      field("Telephone", get("correspondence_phone"))
      section("correspondence", [Correspondence])
      if has(s("present-address")) { block(width:100%, [#if has(get("present_address_author")) {super("1")} *Present or permanent address:* #s("present-address")]) }
    }
  }
  let print-abstract() = {
    let fields = (
      ("abstract-objective", [Study objective]), ("abstract-design", [Design]), ("abstract-setting", [Setting]),
      ("abstract-participants", [Patients]), ("abstract-interventions", [Interventions]),
      ("abstract-measurements", [Measurements]), ("abstract-results", [Main results]),
      ("abstract-conclusions", [Conclusions]), ("abstract-conclusion", [Conclusion]),
    )
    if has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-methods")) or fields.any(x => has(s(x.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      if has(s("abstract-background")) { [*Background:* #s("abstract-background")]; parbreak() }
      for (k, label) in fields {
        if has(s(k)) or (k == "abstract-design" and has(s("abstract-methods"))) {
          [*#label:* #if has(s(k)) {s(k)} #if k == "abstract-design" and has(s("abstract-methods")) {s("abstract-methods")}]
          parbreak()
        }
      }
    }
    if meta.keywords_list.len() > 0 {
      block(width: 100%, above: 9pt, [*Keywords:* #meta.keywords_list.join("; ")])
    }
    field("Trial registration", get("trial_registration"))
  }
  let refs(header: true) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt) }
      else { s("bib_manual") }
    }
  }
  let print-appendix() = {
    if has(s("appendix")) {
      let ap = s("appendix")
      let pieces = ap.at("children", default: (ap,))
      let starts = range(pieces.len()).filter(i => pieces.at(i).func() == heading and pieces.at(i).at("depth", default: 1) == 1)
      for i in range(calc.max(1, starts.len())) {
        let letter = numbering("A", i + 1)
        let first = if i == 0 { 0 } else { starts.at(i) }
        let last = starts.at(i + 1, default: pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(figure.where(kind: image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 { letter } else { letter + "." + n.pos().slice(1).map(str).join(".") })
          show heading.where(level: 1): h => block(width: 100%, sticky: true, strong([Appendix #letter. #if h.body != [Appendix] {h.body}]))
          show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
          show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
          set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
          if starts.len() == 0 { heading(level: 1, [Appendix]) }
          pieces.slice(first, last).join()
        }
      }
    }
  }
  let supplement-present = has(s("supplementary")) or has(s("supplementary-references"))
  let print-supplement() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(supplement: [Supplementary Fig.], numbering: "S1")
    show figure.where(kind: table): set figure(supplement: [Supplementary Table], numbering: "S1")
    section("supplementary", [Supplementary material])
    section("supplementary-references", [Supplementary references])
  }
  // Capture all manuscript images without laying out the unrelated source text.
  let artwork-capture() = {
    show figure.where(kind: image): f => context {
      let parts = oni-parts(f)
      let num = if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }
      let item = (number: num, supplement: f.supplement, parts: parts, body: f.body, title: if f.caption == none { none } else { f.caption.body })
      pdf.artifact([#metadata(item)<oni-proof-art>])
    }
    show figure.where(kind: table): none
    show table: none
    show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
    show footnote: f => context { pdf.artifact([#metadata(f.location())<oni-proof-source-note>]) }
    pdf.artifact({
      for k in ("introduction", "methods", "results", "body", "discussion", "conclusions", "tables", "figures") { s(k) }
      print-appendix()
    })
  }
  show footnote.entry: e => context if mode != "figures-file" or not query(<oni-proof-source-note>).any(x => x.value == e.note.location()) { e }
  let artwork-proof() = {
    set footnote.entry(separator: none)
    context {
      let items = query(<oni-proof-art>).map(x => x.value)
      if items.len() > 0 { heading(numbering: none)[Figures] }
      for (i, item) in items.enumerate() {
        if i > 0 { pagebreak(weak: true) }
        let p = item.parts
        let title = if p == none { item.title } else { p.title }
        align(center, if p == none { item.body } else { p.body })
        if has(title) or has(item.number) {
          block(width: 100%, above: 6pt, below: 6pt, [#if has(item.supplement) { item.supplement; [ ] }#if has(item.number) { item.number; [. ] }#title])
        }
        if p != none {
          if has(p.translated) { block(width: 100%, p.translated) }
          if has(p.note) { block(width: 100%, p.note) }
          p.footnotes
        }
      }
    }
    section("figure-legends", [Figure legends])
    artwork-capture()
  }
  if mode == "highlights" { title-line(); section("highlights", [Highlights]) }
  else if mode == "graphical-abstract" {
    title-line()
    section("graphical-abstract", [Graphical abstract])
  } else if mode == "figures-file" {
    artwork-proof()
  } else if mode == "supplement" {
    title-line()
    if supplement-present { print-supplement() }
    else {
      if has(s("body")) { s("body") }
      section("figures", [Figures])
      section("tables", [Tables])
      refs()
    }
    if supplement-present { refs(header: not has(s("supplementary-references"))) }
  } else {
    title-page()
    print-abstract()
    for (k, name) in (("introduction", [Introduction]), ("methods", [Materials and Methods]), ("results", [Results])) { section(k, name, numbered: true) }
    if has(s("body")) { s("body"); parbreak() }
    for (k, name) in (("discussion", [Discussion]), ("conclusions", [Conclusions])) { section(k, name, numbered: true) }
    for (k, name) in (("ethics", [Ethics approval]), ("consent-participate", [Informed consent]), ("consent-publication", [Consent for publication]), ("permissions", [Permissions]), ("data-availability", [Data availability])) { section(k, name) }
    if named {
      for (k, name) in (("funding", [Funding]), ("credit", [CRediT authorship contribution statement]), ("author-contributions", [Author contributions]), ("conflict-of-interest", [Declaration of competing interest]), ("competing-interests", [Competing interests])) { section(k, name) }
    }
    section("ai-disclosure", [Declaration of generative AI and AI-assisted technologies])
    if named { section("acknowledgements", [Acknowledgements]) }
    refs()
    section("tables", [Tables])
    if has(s("figure-legends")) or has(s("figures")) {
      heading(numbering: none, if mode == "manuscript" { [Figure legends] } else { [Figures and legends] })
      if has(s("figure-legends")) { s("figure-legends"); parbreak() }
      if has(s("figures")) { s("figures"); parbreak() }
    }
    if has(s("appendix")) { print-appendix() }
    if mode == "complete" {
      section("highlights", [Highlights])
      section("graphical-abstract", [Graphical abstract])
      print-supplement()
    } else {
      if has(s("highlights")) { block(width: 100%, above: 6pt, [Highlights are not included in this manuscript. Choose Export mode → Highlights to export them separately.]) }
      if has(s("graphical-abstract")) { block(width: 100%, above: 6pt, [The graphical abstract is not included here. Choose Export mode → Graphical abstract to export it separately.]) }
      if supplement-present { block(width: 100%, above: 6pt, [Supplementary material is not included in this manuscript. Choose Export mode → Supplementary material to export it separately. For independent automatic references, create a new supplement manuscript.]) }
    }
  }
}
