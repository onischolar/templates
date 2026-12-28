#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"), ("ethics", "ethics-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let authors = if meta.is_blind { () } else { meta.authors }
  let memberships(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units = authors.map(memberships).flatten().dedup()
  let mark(u) = str(units.position(v => v == u) + 1)
  let names = authors.map(a => {
    let n = memberships(a).dedup().map(mark).join(",")
    let contact = a.at("corresponding", default: false)
    [#a.name#if contact or n != "" { super((if contact { "*" } else { "" }) + n) }]
  })
  let refs(title, body) = { heading(numbering: none, outlined: false, title); body }
  let labeled(k, title) = {
    if k in slots {
      block(above: 4pt, below: 2pt)[#text(weight: "bold")[#title] #slots.at(k)]
    }
  }
  let journal = "Natural Language Processing"
  let short = if meta.is_blind { "" } else { get("short_author") }
  set document(title: meta.title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 2.5pt, spacing: 5.5pt, first-line-indent: 0pt)

  let page-head = context {
    let p = counter(page).get().first()
    if p > 1 {
      grid(columns: (1fr, 1fr), align: (left, right),
        if calc.odd(p) { [] } else { [#p #h(.6em) #emph(short)] },
        if calc.odd(p) { [#emph(journal) #h(.6em) #p] } else { [] })
    }
  }
  set page(width: 174mm, height: 247mm, margin: (inside: 18mm, outside: 15mm, top: 21mm, bottom: 13mm),
    header: page-head, header-ascent: 40%)
  if journal != "" {
    block(below: 12pt, text(size: 7pt, style: "italic", journal))
  }
  let kind = get("article_type")
  if kind != "" {
    block(sticky: true, below: 9pt, text(font: latin-sans, size: 10pt, weight: "bold", upper(kind)))
  }
  block(sticky: true, below: 8pt, text(font: latin-sans, size: 17pt, weight: "bold", meta.title))
  if names.len() > 0 {
    block(sticky: true, below: 4pt, names.join(", ", last: ", and "))
    if "title-note" in slots { footnote(numbering: "*", slots.at("title-note")); counter(footnote).update(0) }
    {
      set text(size: 8pt)
      set par(justify: false, leading: 2.3pt, spacing: 1pt, first-line-indent: 0pt)
      for u in units {
        [#super(mark(u))#u]
        parbreak()
      }
      for a in authors {
        let mail = a.at("email", default: "")
        if mail != "" {
          [#a.name: #link("mailto:" + mail, mail)]
          parbreak()
        }
      }
    }
  }
  if "abstract" in slots {
    block(width: 100%, above: 10pt, below: 8pt,
      stroke: .5pt, inset: 10pt, {
        text(font: latin-sans, size: 9pt, weight: "bold")[Abstract]
        parbreak()
        text(size: 9pt, slots.abstract)
      })
  }
  if meta.keywords_list.len() > 0 {
    block(below: 10pt, text(size: 8pt)[#strong[Keywords:] #meta.keywords_list.join(", ")])
  }
  v(7pt)
  set heading(numbering: "1.1.1.")
  show heading: h => block(sticky: true, above: 8pt, below: 3pt,
    text(font: latin-sans, size: 10pt,
      weight: if h.level <= 2 { "bold" } else { "regular" },
      style: if h.level > 1 { "italic" } else { "normal" },
      h))
  show heading.where(level: 4): set heading(numbering: none)
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set align(center)
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(justify: false, first-line-indent: 0pt, leading: 4pt)
  set figure.caption(separator: [. ])
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(size: 9pt)
  show regex("[!-~]{50,}"): s => s.text.clusters().chunks(9).map(x => x.join("")).join(sym.zws)
  slots.body
  if not meta.is_blind {
    labeled("acknowledgements", "Acknowledgements")
    labeled("author-contributions", "Author Contributions")
    labeled("conflicts", "Competing Interests")
    labeled("funding", "Funding Statement")
  }
  labeled("data-availability", "Data Availability Statement")
  labeled("ethics", "Ethics statement")
  if "notes" in slots { refs([Notes], slots.notes) }
  if slots.at("bibliography",default:none) not in (none,[]) {
    refs([References], render-bib(slots.bibliography, size: 8pt, leading: 3pt, entry-spacing: 3pt))
  }
  if "appendix" in slots { refs([Appendix], slots.appendix) }
}
