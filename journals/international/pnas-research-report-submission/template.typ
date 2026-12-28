#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let m(key, default: "") = meta.at(key, default: default)
  let affiliation(u) = numbering("a", units.position(x => x == u) + 1)
  let pnas-color = rgb("#283d56")
  let has-classification = m("classification") != ""
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: authors.map(a => a.name))
  let full-opening = "opening" in slots
  set page(columns: if full-opening { 1 } else { 2 }, width: 585pt, height: 782.64pt, margin: (left: 37pt, right: 37pt, top: 55pt, bottom: 40pt),
    footer: context {
      set text(font: latin-sans, size: 7pt, fill: pnas-color)
      let pg = counter(page).get().first()
      let count = [#pg of #counter(page).final().first()]
      let link-text = if m("doi") != "" { "https://doi.org/" + m("doi") } else { "pnas.org" }
      if calc.odd(pg) { [#strong[PNAS] #h(9pt) #link-text #h(1fr) #count] }
      else { [#count #h(9pt) #link-text #h(1fr) #strong[PNAS]] }
    })
  set text(font: latin-serif, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 10pt, justify: true, leading: 1.3pt, spacing: 6.2pt)
  set par.line(numbering: i => text(font: latin-sans, size: 5.6pt, str(i)),
    number-margin: left, number-clearance: 10pt)
  set heading(numbering: none)
  show heading: set text(font: latin-sans, size: 10pt, weight: "bold")
  show heading: set block(above: 9pt, below: 4pt, sticky: true)
  show heading.where(level: 2): set text(size: 9pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 8.5pt, style: "italic")
  show figure: set par.line(numbering: none)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: latin-sans, size: 8pt)
  show figure.caption: set align(left)
  set figure.caption(separator: [. ])
  set math.equation(numbering: "[1]", number-align: right)
  set table(inset: (x: 2pt, y: 2.4pt))
  show table: set text(font: latin-sans, size: 7.7pt)
  show regex("[!-~]{41,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  let statement(k, title) = {
    if k in slots { block(above: 5pt)[#strong(title) #slots.at(k)] }
  }
  let front = block(width: 100%, {
  block(sticky: true, below: 16pt, {
    set text(font: latin-sans, size: 7.4pt, weight: "bold", fill: pnas-color)
    box(baseline: 1pt, stack(dir: ttb, spacing: 1pt,
      text(size: 22pt, fill: rgb("#222222"))[PNAS],
      line(length: 60pt, stroke: 3pt + rgb("#20659a"))))
    h(22pt)
    text(fill: rgb("#ad553b"))[RESEARCH ARTICLE]
    if has-classification { h(9pt); text(fill: black)[|]; h(8pt); text(fill: black, upper(m("classification"))) }
    v(10pt)
    text(size: 15pt, fill: black, meta.title)
    if authors.len() > 0 {
      v(9pt)
      text(size: 8pt, fill: black, weight: "regular",
        authors.map(a => {
          let aff = affiliations(a).map(affiliation)
          let note = if a in contacts { str(contacts.position(x => x == a) + 1) } else { "" }
          [#a.name#if aff.len() > 0 or note != "" { super((aff + (note,)).filter(x => x != "").join(",")) }]
        }).join(", ", last: ", and "))
    }
  })
  let opening = {
      set text(font: latin-sans, size: 8.6pt)
      set par(first-line-indent: 0pt, leading: 2.7pt)
      if "abstract" in slots {
        show footnote: f => [(#f.body)]
        block(below: 10pt, strong(slots.abstract))
      }
      if meta.keywords.len() > 0 { block(below: 7pt, meta.keywords.split(", ").join(" | ")) }
      slots.at("opening", default: [])
    }
  let rail = context {
      set text(font: latin-sans, size: 8pt)
      set par(first-line-indent: 0pt, justify: false, leading: 2.2pt)
      let significance = if "significance" in slots {
        block(fill: rgb("#e9f2f8"), inset: 10pt, below: 9pt, {
          text(size: 9.5pt, weight: "bold", fill: pnas-color)[Significance]
          v(4pt)
          slots.significance
        })
      }
      significance
      if authors.len() > 0 {
        let spacious = if full-opening {
          calc.max(0pt, calc.min(190pt,
            measure(opening, width: 337pt).height - measure(significance, width: 154pt).height - 70pt))
        } else { 0pt }
        v(spacious)
        set text(size: 6.5pt)
        if units.len() > 0 {
          block(below: 4pt)[#strong[Author affiliations:] #units.map(u => [#super(affiliation(u))#u]).join("; ")]
        }
        if full-opening { line(length: 100%, stroke: .35pt); v(4pt) }
        statement("author-contributions", "Author contributions:")
        statement("funding", "Funding:")
        statement("competing-interests", "Competing interests:")
        for a in contacts {
          let mail = a.at("email", default: "")
          if mail != "" { block[#super(str(contacts.position(x => x == a) + 1))To whom correspondence may be addressed. Email: #link("mailto:" + mail, mail).] }
        }
      }
    }
  grid(columns: (337pt, 1fr), gutter: 20pt, align: top + left, opening, rail)
  v(3pt)
  })
  let article = {
  slots.body
  if "methods" in slots { 
    let section-content = slots.methods
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if section-titled {
      for it in section-nodes {
        if it.func() == heading and it.depth == 1 {
          { set heading(outlined:false); it }
        } else { it }
      }
    } else { heading(level: 1, outlined: false)[Materials and Methods]; section-content }
  }
  statement("data-availability", "Data, Materials, and Software Availability.")
  slots.at("code-availability", default: [])
  if not meta.is_blind { statement("acknowledgements", "ACKNOWLEDGMENTS.") }
  if slots.at("bibliography",default:none) not in (none,[]){
    render-bib(slots.bibliography, size: 7.3pt, leading: 2pt, entry-spacing: 2pt)
  }
  if "appendix" in slots {
    heading(level: 1, outlined: false)[Supporting Information]
    slots.appendix
  }
  }
  if full-opening {
    front
    pagebreak(weak: true)
    set page(columns: 2)
    article
  } else {
    place(top, scope: "parent", float: true, front)
    article
  }
}
