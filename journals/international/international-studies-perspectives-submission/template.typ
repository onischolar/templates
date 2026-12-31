#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let field(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let present(k) = has(slot(k))
  let mode = field("output_part", default: "manuscript")
  let named = mode in ("title", "complete", "manuscript",) and not meta.is_blind
  let people = if named { meta.authors } else { () }
  let lead = if field("line_spacing", default: "one-half") == "double" { 15.6pt } else { 8.7pt }
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, lang: meta.lang_code, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: .5in, all: true), leading: lead, spacing: lead, justify: false)
  set heading(numbering: none)
  show heading: set text(weight: "bold", size: 12pt)
  show heading: set block(width: 100%, sticky: true, above: lead + 10pt, below: lead)
  show heading: set par(first-line-indent: 0pt, leading: lead)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading.where(level: 5): set text(style: "italic", weight: "regular")
  show heading.where(level: 6): set text(style: "italic", weight: "regular")
  set figure(gap: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: if lead == 15.6pt { 13pt } else { 7.3pt }, spacing: if lead == 15.6pt { 13pt } else { 7.3pt })
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  let graphic-alt(c) = {
    if c==none {return ()}
    if c.func()==image {return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  show: oni-figures.with(layout:p=>{
    if p.above{p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
    let alt=meaningful-alt(graphic-alt(p.body),p.title)
    if p.kind==image and (mode!="supplement" or alt.len()>0) {block(above:4pt,[#strong[Alt text:] #if alt.len()>0{alt.join("; ")}else{[Please add a description of this figure for readers who cannot see it.]}])}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  let section(k, title) = if present(k) { heading(numbering: none, title); slot(k); parbreak() }
  let notice(en, zh, tw) = block(width: 100%, above: 6pt, below: 6pt,
    text(style: "italic", if meta.at("lang", default: "") in ("zh-TW", "zh-HK", "zh-Hant") { tw } else if meta.lang_code == "zh" { zh } else { en }))
  let bibliog() = {
    if present("bibliography") or present("bib_manual") {
      heading(numbering: none)[References]
      if present("bibliography") {
        render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
      } else { slot("bib_manual") }
    }
  }
  let heading-title() = if has(meta.title) { block(width: 100%, below: lead, align(center, strong(meta.title))) }
  let identity() = if named {
    set par(first-line-indent: 0pt)
    for a in people {
      block(width: 100%, sticky: true, strong(a.name))
      for u in a.affiliation_list {
        let name = u.at("name", default: "")
        if has(name) { name; linebreak() }
      }
      for value in (a.at("email", default: ""), a.at("address", default: ""), a.at("orcid", default: "")) {
        if has(value) { value; linebreak() }
      }
      if a.at("corresponding", default: false) { [Corresponding author]; linebreak() }
      parbreak()
    }
    if has(field("correspondence_address")) { block([#strong[Correspondence:] #field("correspondence_address")]) }
  }
  let appendix(k, label) = if present(k) {
    pagebreak(weak: true)
    let doc = slot(k)
    let nodes = doc.at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).at("depth", default: 1) == 1)
    let part(body, letter) = {
      counter(heading).update((1,))
      set heading(numbering: (..ns) => letter + "." + ns.pos().slice(1).map(str).join("."), supplement: [Appendix])
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: n => letter + str(n))
      set math.equation(numbering: n => "(" + letter + str(n) + ")")
      body
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#label A]
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let letter = numbering("A", i + 1)
        let old = nodes.at(start)
        let new = heading(numbering: none)[#label #letter: #old.body]
        let tag = old.at("label", default: none)
        if tag == none { new } else { [#new#tag] }
        let stop = cuts.at(i + 1, default: nodes.len())
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), letter)
      }
    }
  }
  if mode == "title" {
    heading-title()
    identity()
    if named {
      section("acknowledgements", [Acknowledgments])
      section("funding", [Funding])
      section("conflicts", [Declaration of interests])
      section("author-note", [Author note])
      section("author-contributions", [Author contributions])
      section("ethics-statement", [Ethics statement])
      section("transparency-statement", [Transparency statement])
      section("present-affiliation", [Present affiliation])
      section("permission", [Permissions])
    }
    return
  }
  if mode == "supplement" {
    heading(numbering: none)[Supplementary material]
    if present("supplementary") { slot("supplementary") }
    else if present("body") { slot("body") }
    slot("figures")
    slot("tables")
    appendix("appendix", [Appendix])
    bibliog()
    return
  }
  heading-title()
  if named { identity() }
  section("abstract", [Abstract])
  if meta.keywords_list.len() > 0 {
    block(width: 100%, [#strong[Keywords:] #meta.keywords_list.join("; ")])
  }
  slot("body")
  slot("figures")
  slot("tables")
  if named {
    section("author-note", [Author note])
    section("author-contributions", [Author contributions])
    section("ethics-statement", [Ethics statement])
    section("transparency-statement", [Transparency statement])
    section("present-affiliation", [Present affiliation])
    section("permission", [Permissions])
    section("funding", [Funding])
    section("conflicts", [Declaration of interests])
    section("acknowledgements", [Acknowledgments])
  }
  section("data-availability", [Data availability])
  section("ai-declaration", [AI use disclosure])
  bibliog()
  appendix("appendix", [Appendix])
  if present("supplementary") {
    notice("Supplementary material is uploaded separately. Select “Separate supplementary material” to export it.", "补充材料需另交，请选择“独立补充材料”导出。", "補充材料需另交，請選擇「獨立補充材料」匯出。")
  }
}
