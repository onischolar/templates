#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let authors = if meta.is_blind { () } else { meta.authors }
  let au-units(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let units=authors.map(au-units).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let journal = [Applied Ontology]
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(width: 156mm, height: 234mm, margin: (x: 16mm, y: 24.5mm),
    header: context {
      let n = counter(page).get().first()
      set text(font: latin-sans, size: 8pt)
      if n > 1 {
        if calc.odd(n) {
          [#if not meta.is_blind and get("short_authors") != "" { emph(get("short_authors")) } #h(1fr) #n]
        } else { [#n #h(1fr) #emph(journal)] }
      }
      line(length: 100%, stroke: 0.5pt)
    })
  set text(font: latin-serif, lang: meta.lang_code, size: 10pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 2.5pt, spacing: 2.5pt, first-line-indent: 1em)
  set heading(numbering: none)
  show heading: set text(font: latin-sans, weight: "bold", size: 10pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set block(above: 9pt, below: 5pt, sticky: true)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: latin-sans, size: 8pt)
  show figure.caption: set align(left)
  show figure.caption: it => block(width:100%,sticky:it.kind==table,it)
  show figure.caption: set par(justify: false, first-line-indent: 0pt)
  show table: set text(font: latin-sans, size: 8pt)
  show table: set table(inset: (x: 2.5pt, y: 4pt))
  show footnote.entry: set text(font: latin-sans, size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  {
    set text(font: latin-sans)
    set par(justify: false, first-line-indent: 0pt)
    grid(columns: (1fr, 42.6mm), column-gutter: 15mm, align: top,
      text(size: 18pt, weight: "bold", meta.title), text(size: 7pt, journal))
    if authors.len() > 0 {
      block(above: 14pt, text(size: 12pt, weight: "bold", authors.map(a => {
        let u = au-units(a)
        [#a.name#if u.len()>0 { super(u.map(k=>str(units.position(x=>x==k)+1)).join(",")) }]
      }).join([, ], last: [ and ])))
    }
    if "abstract" in slots { heading[Abstract]; slots.abstract }
    if meta.keywords_list.len() > 0 { heading[Keywords]; meta.keywords_list.join(", ") }
  }
  if units.len() > 0 or contacts.len() > 0 {
    place(bottom + left, float: true, clearance: 8pt, block(width: 100%, {
      set text(font: latin-sans, size: 8pt)
      set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
      line(length: 100%, stroke: 0.4pt)
      for (i, u) in units.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
      for a in contacts { [*Corresponding author:* #a.name. #link("mailto:" + a.email, a.email)]; parbreak() }
    }))
  }
  slots.body
  let section(head, data) = if data != none and data != "" and data != [] { heading(head); data }
  if not meta.is_blind {
    section([Acknowledgements], slots.at("acknowledgements", default: none))
  }
  if not meta.is_blind {
    heading[Statements and Declarations]
    for (label,key) in (([Ethical considerations],"ethics"),([Consent to participate],"consent-participate"),([Consent for publication],"consent-publication"),([Declaration of conflicting interest],"conflicts"),([Funding statement],"funding"),([Data availability],"data-availability")) {
      if not meta.is_blind or key not in ("conflicts","funding") {
        heading(level:2,numbering:none,label)
        let value=if key=="data-availability"{get(if meta.is_blind {"anonymous_data"} else {"data"})}else if key in ("conflicts","funding"){get(key)}else{slots.at(key,default:none)}
        if value not in (none,"",[],[ ]){value}else{[Not applicable]}
        parbreak()
      }
    }
  } else {
    let items=(( [Ethical considerations], slots.at("anonymous-ethics",default:none)),([Consent to participate],slots.at("anonymous-consent",default:none)),([Consent for publication],slots.at("anonymous-consent-publication",default:none)),([Data availability],get("anonymous_data")),([AI use declaration],slots.at("anonymous-ai-declaration",default:none)))
    let present(x)=x not in (none,"",[],[ ])
    if items.any(x=>present(x.last())) {
      heading[Statements and Declarations]
      for (label,value) in items {if present(value){heading(level:2,numbering:none,label);value;parbreak()}}
    }
  }
  if not meta.is_blind {section([Author Biographies], slots.at("author-biographies", default: slots.at("biography", default: none)))}
  section([Supplemental material], slots.at("supplement", default: none))
  section([Notes], slots.at("endnotes", default: none))
  if slots.bibliography != none and slots.bibliography != [] {
    heading[References]
    render-bib(slots.bibliography, size: 9pt, leading: 2.5pt, entry-spacing: 2.5pt, hanging-indent: 11pt)
  }
  section([Appendix], slots.at("appendix", default: none))
}
