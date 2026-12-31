#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("ethics-considerations","ethics-considerations-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

  show: oni-academic-defaults
  let blind = meta.is_blind
  let venue = meta.at("venue", default: "standard")
  let venue-conference = venue != "standard"
  let conext = venue == "conext"
  let serif=if conext{("Linux Libertine O",)+latin-serif}else{latin-serif}
  let sans=if conext{("Linux Biolinum O",)+latin-sans}else{latin-sans}
  let export-file = meta.at("export_file", default: "standard")
  let separate = venue in ("oopsla", "pldi", "popl")
  let include-appendix = export-file == "complete" or not separate
  let supplement = export-file == "supplement"
  let small-journal = meta.at("format",default:"fse")=="acmsmall"
  let line-pref=meta.at("line_numbers",default:"default")
  let line-numbers=if line-pref=="on" {true}else if line-pref=="off"{false}else if venue-conference { blind } else if small-journal{false}else{blind}
  let authors = if blind { () } else { meta.authors }
  let field(k, fallback: "") = {
    let v = meta.at(k, default: "")
    if v == "" or v == none { fallback } else { v }
  }
  let names = authors.map(a => a.name)
  let short = field("running_title", fallback: meta.title)
  let title-header = if short.clusters().len() > 72 { short-word(short, 72, suffix:"…") } else { short }
  let article = if blind { "" } else { field("publication_id") }
  let id-prefix = if article != "" { article + ":" } else { "" }
  let footer = if blind { "" } else { field("publication_footer") }
  let running = context {
    let p = counter(page).get().first()
    if p > 1 {
      set text(font: serif, size: 8pt)
      let people = if blind { "Anon." } else if names.len() == 0 { "" } else {
        names.first().split(" ").last() + if names.len() > 1 { " et al." } else { "" }
      }
      let folio = id-prefix + str(p)
      if calc.even(p) { [#folio #h(1fr) #people] } else { [#title-header #h(1fr) #folio] }
    }
  }
  set document(title: meta.title, author: names)
  set page(width: 486pt, height: 720pt, margin: if venue-conference { (x: (486pt - 139.1mm) / 2, top: 84pt, bottom: 720pt - 84pt - 200.3mm) } else { (x: 46pt, top: 84pt, bottom: 50pt) },
    header: running, header-ascent: 14.65pt, numbering: none,
    footer: if footer != "" {
      context align(if calc.even(counter(page).get().first()) { left } else { right }, text(size: 8pt, footer))
    })
  set text(font: serif, lang: "en", size: 10pt, top-edge: .8em, bottom-edge: -.2em, hyphenate: true)
  set par(justify: true, leading: 2pt, spacing: 2pt, first-line-indent: 10pt)
  set par.line(numbering: if line-numbers { n => text(font: serif, size: 7pt, fill: rgb("#ff0000"), str(n)) } else { none },
    number-align: left, number-clearance: 19pt)
  set heading(numbering: "1.1", supplement: [Section])
  show heading: set text(font: sans, size: 10pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set block(above: 9pt, below: 3pt, sticky: true)
  show heading.where(level: 2): set block(above: 9pt, below: 3pt, sticky: true)
  show heading.where(depth: 3): it => context {
    let n = if it.numbering != none { [#numbering(it.numbering, ..counter(heading).at(it.location())) ] } else { [] }
    text(font: sans, size: 10pt, style: "italic")[#n#it.body. ]
  }
  show heading.where(depth: 4): it => [#h(10pt)#emph[#it.body.] ]

  set enum(numbering: "(1)")
  set math.equation(numbering: "(1)")
  show figure: set par.line(numbering: none)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(justify: false, first-line-indent: 0pt)
  show figure.caption: set align(center)
  show table: set par(first-line-indent: 0pt, leading: 2pt)
  set table(inset: (x: 3pt, y: 3pt))
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1pt)
  show link: it => { show regex("\\S{45,}"): x => x.text.clusters().chunks(10).map(c => c.join()).join(sym.zws); it }
  if supplement {
    if meta.title != "" { block(below: 9pt, text(font: sans, size: 14.4pt, weight: "bold", meta.title)) }
    if slots.at("appendix", default: []) != [] {
      set heading(numbering: "A.1", supplement: [Appendix])
      counter(heading).update(0)
      oni-run-in-headings(slots.appendix, levels: (3, 4))
    }
    if slots.at("bibliography",default:none) not in (none,[],[ ]) {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:8pt,leading:1pt,entry-spacing:0pt)
    } else if slots.at("bib_manual",default:none) not in (none,[],[ ]) {
      heading(numbering:none)[References]
      slots.bib_manual
    }
  } else {
  {
    set par(first-line-indent: 0pt)
    block(below: 9pt, text(font: sans, size: 14.4pt, top-edge: .744em, weight: "bold", meta.title))
    if blind { block(below: 6pt, text(font: sans, size: 11pt, [ANONYMOUS AUTHOR(S)])) }
    else {
      let units = authors.map(a => a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")).dedup()
      for unit in units {
        let group = authors.filter(a => a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ") == unit)
        block(spacing: 2pt, [
          #text(font: sans, size: 11pt, upper(group.map(a => a.name).join(", ", last: " and ")))#if unit != "" and unit != none { [,#h(.25em)#text(size: 9pt, unit)] }
        ])
      }
      if names.len() > 0 { v(6pt) }
    }
    set text(size: 9pt)
    if slots.at("abstract", default: []) != [] { block(below: 5pt, slots.abstract) }
    if slots.at("abstract-en", default: []) != [] { block(below: 5pt, slots.at("abstract-en")) }
    let ccs = field("ccs_concepts")
    if ccs != "" { block(above: 3pt, below: 3pt, [CCS Concepts: #ccs.split(";").map(c => [• #c]).join([; ])]) }
    if meta.keywords_list.len() > 0 { block(above: 3pt, below: 3pt, [Additional Key Words and Phrases: #meta.keywords_list.join(", ")]) }
    if not blind {
      let reference = field("reference_format")
      if reference != "" { block(above: 4pt, below: 4pt, [#strong[ACM Reference Format:] #linebreak() #reference]) }

    }
  }
  if names.len() > 0 {
    place(bottom + left, float: true, clearance: 6pt, block(width: 100%, {
      set text(size: 8pt)
      set par(first-line-indent: 0pt, leading: 1pt, spacing: 1pt, justify: false)
      line(length: 48pt, stroke: .4pt)
      [Authors’ Contact Information: #authors.map(a => {
        let email = a.at("email", default: "")
        let unit = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
        let parts = ([#a.name],)
        if unit not in ("", none) { parts.push([#unit]) }
        if email not in ("", none) { parts.push(link("mailto:" + email, email)) }
        parts.join([, ])
      }).join([; ]).]
    }))
  }
  oni-run-in-headings(slots.body, levels: (3, 4))
  if slots.at("ai-use", default: []) != [] { heading(numbering: none, [AI Use]); slots.at("ai-use") }
  let data = slots.at(if blind { "data-availability-blind" } else { "data-availability" }, default: [])
  if not conext and data != [] { heading(numbering: none, [Data Availability]); data }
  let ethics=slots.at("ethics-considerations",default:[])
  if ethics not in (none,[],[ ]) {heading(numbering:none,[Ethical Considerations]);ethics}

  if not blind and slots.at("acknowledgements", default: []) != [] { heading(numbering: none, [Acknowledgments]); slots.acknowledgements }
  if slots.at("bibliography", default: []) not in ([],none) {
    heading(numbering: none, [References])
    render-bib(slots.bibliography, size: 8pt, leading: 1pt, entry-spacing: 0pt)
  }
  if include-appendix and slots.at("appendix", default: []) != [] {
    set heading(numbering: "A.1", supplement: [Appendix])
    counter(heading).update(0)
    oni-run-in-headings(slots.appendix, levels: (3, 4))
  }
  if conext and data not in (none,[],[ ]) {
    if slots.at("appendix",default:[])==[] {counter(heading).update(0)}
    set heading(numbering:"A.1",supplement:[Appendix])
    heading[Artifact Availability]
    data
  }
  if not include-appendix and slots.at("appendix",default:none) not in (none,[],[ ]) { block(width:100%,above:6pt,text(style:"italic")[Appendix not included in this venue submission. Select Complete reading copy to inspect it, or Separate appendix where permitted.]) }
  }
}
