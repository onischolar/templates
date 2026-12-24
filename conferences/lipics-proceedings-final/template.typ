#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = meta.at(k, default: "")
  let auth = if meta.is_blind { () } else { meta.authors }
  let series = [Leibniz International Proceedings in Informatics]
  let short = if value("short_title") != "" { value("short_title") } else { meta.title }
  let nr = if meta.is_blind { "" } else { value("article_number") }
  let headline(n) = if nr != "" { nr + ":" + str(n) } else { str(n) }
  set document(title: meta.title, author: auth.map(a => a.name))
  set page(paper: "a4", margin: (inside: 90.7pt, outside: 107.7pt, top: 74pt, bottom: 109pt),
    header: context {
      let pn = counter(page).get().first()
      if pn > 1 {
        set text(font: latin-sans, size: 8pt, weight: "bold")
        let head = if calc.odd(pn) and not meta.is_blind and value("short_authors") != "" { value("short_authors") } else { short }
        if calc.odd(pn) { grid(columns: (1fr, auto), column-gutter: 8pt, [#head], [#headline(pn)]) }
        else { grid(columns: (auto, 1fr), column-gutter: 8pt, [#headline(pn)], [#head]) }
      }
    },
    footer: context {
      if counter(page).get().first() == 1 and not meta.is_blind and value("conference") != "" {
        set text(size: 7pt)
        [#value("conference") #if nr != "" [· Article No. #nr]
        #if value("editors") != "" [\\ Editors: #value("editors")]
        \\ #series]
      }
    })
  set text(font: latin-serif, size: 10pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 3pt, spacing: 3pt, first-line-indent: 15pt)
  set heading(numbering: "1.1")
  show heading: set text(font: latin-sans, weight: "bold", size: 10.5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading: set block(above: 13pt, below: 8pt, sticky: true)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt)
  show table: set text(size: 9pt)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  show footnote.entry: set text(size: 8.5pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  {
    set par(first-line-indent: 0pt, justify: false)
    block(sticky: true, below: 10pt, text(font: latin-sans, weight: "bold", size: 17.2pt, meta.title))
    for a in auth {
      block(above: 5pt, below: 3pt, sticky: a.at("affiliation", default: "") != "" or a.at("email", default: "") != "", text(size: 12pt, weight: "bold", a.name))
      let u = a.at("affiliation", default: "")
      let email = a.at("email", default: "")
      if u != "" { block(text(size: 9pt, u)) }
      if email != "" { block(text(size: 9pt, link("mailto:" + email, email))) }
      if a.at("orcid", default: "") != "" {
        let id = a.orcid
        block(text(size: 9pt, link(if id.starts-with("https://orcid.org/") { id } else {"https://orcid.org/" + id}, [ORCID: #id])))
      }
    }
    if "abstract" in slots {
      set text(size: 9pt)
      block(above: 14pt, below: 10pt, {
        grid(columns: (20pt, auto, 1fr), align: horizon,
          line(length: 100%, stroke: 0.4pt), [#h(4pt)#text(font: latin-sans, weight: "bold", size: 10.5pt)[Abstract]#h(4pt)], line(length: 100%, stroke: 0.4pt))
        v(4pt); slots.abstract
      })
    }
    let meta-field(k, title) = if value(k) != "" { block(above: 5pt, text(size: 9pt, [#text(font: latin-sans, weight: "bold", title) #value(k)])) }
    meta-field("classification", [2012 ACM Subject Classification])
    if meta.keywords_list.len() > 0 {
      block(above: 5pt, text(size: 9pt, [#text(font: latin-sans, weight: "bold")[Keywords and phrases] #meta.keywords_list.join(", ")]))
    }
    if not meta.is_blind {
      meta-field("published_doi", [Digital Object Identifier])
      meta-field("related_version", [Related Version])
      meta-field("supplementary", [Supplementary Material])
      meta-field("funding", [Funding])
      if "acknowledgements" in slots { block(above: 5pt, text(size: 9pt, [#text(font: latin-sans, weight: "bold")[Acknowledgements] #slots.acknowledgements])) }
    }
  }
  set par.line(numbering: i => text(font: latin-sans, fill: luma(90), size: 6pt, str(i)), number-margin: left, number-clearance: 6pt, numbering-scope: "document") if value("line_numbers")
  slots.body
  if slots.bibliography != none and slots.bibliography != [] {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 9pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 12pt)
  }
  if "appendix" in slots {
    heading(numbering: none)[Appendix]
    counter(heading).update(0)
    set heading(numbering: "A.1")
    slots.appendix
  }
}
