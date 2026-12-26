#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let miccai = meta.at("submission_mode",default:"springer") == "miccai-review"
  let anonymous = meta.is_blind or miccai
  let authors = if anonymous { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(x => x != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let emails = authors.filter(a => a.at("email", default: "") != "")
  let author(a) = {
    let ids = aff(a).map(x => str(units.position(y => y == x) + 1))
    let mark = if a.at("corresponding", default: false) { "*" } else { "" }
    [#a.name#if (ids.len() > 0 and units.len() > 1) or mark != "" { super(ids.join(",") + mark) }#if a.at("orcid", default: "") != "" { super("[" + a.orcid + "]") }]
  }
  let letter = miccai or meta.at("paper", default: "a4") == "us-letter"
  set document(title: if meta.title in ("",none) { "Conference manuscript" } else { meta.title }, author: authors.map(a => a.name))
  // Word SPLNPROC2510: A4 2494/2948 twips; current LaTeX sample: Letter, 346pt text width.
  set page(paper: if letter { "us-letter" } else { "a4" }, margin: if letter { (left: 134.8pt, right: 131.4pt, top: 114pt, bottom: 130pt) } else { (x: 124.7pt, y: 147.4pt) }, numbering: none)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, lang: "en", top-edge: 0.8em, bottom-edge: 0.2em)
  set par(first-line-indent: (amount: 11.35pt, all: false), leading: 2pt, spacing: 2pt, justify: true)
  set heading(numbering: "1.1")
  show heading: set text(size: 10pt, weight: "bold")
  show heading.where(level: 1).or(heading.where(level: 2)): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1).or(heading.where(level: 2)): set block(above: 18pt, below: 8pt, sticky: true)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set block(above: 18pt, below: 12pt)
  show heading.where(level: 1): hdr => context {
    block(width: 100%, sticky: true, if hdr.numbering == none { hdr.body } else { grid(columns: (28.35pt, 1fr), numbering(hdr.numbering, ..counter(heading).at(hdr.location())), hdr.body) })
  }
  show heading.where(level: 2): hdr => context {
    block(width: 100%, sticky: true, if hdr.numbering == none { hdr.body } else { grid(columns: (28.35pt, 1fr), numbering(hdr.numbering, ..counter(heading).at(hdr.location())), hdr.body) })
  }
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 5): set heading(numbering: none)
  show heading.where(level: 6): set heading(numbering: none)
  show heading.where(level: 3): hdr => {
    [#text(size: 10pt, weight: "bold", hdr.body) #h(3pt)]
  }
  show heading.where(level: 4): hdr => {
    [#text(size: 10pt, weight: "regular", style: "italic", hdr.body) #h(3pt)]
  }
  show heading.where(level: 5): hdr => {
    [#text(size: 10pt, weight: "regular", style: "italic", hdr.body) #h(3pt)]
  }
  show heading.where(level: 6): hdr => {
    [#text(size: 10pt, weight: "regular", style: "italic", hdr.body) #h(3pt)]
  }
  set table(align: left + top, inset: (x: 2pt, y: 3pt))
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  set figure(gap: 6pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: c => context {
    let number = if c.numbering == none { [] } else { strong[#c.supplement #c.counter.display(c.numbering).] }
    let caption = [#number #c.body]
    block(width: 100%, sticky: c.kind == table, {
      set par(leading: 2pt, spacing: 2pt, justify: true, first-line-indent: 0pt)
      if measure(caption).width <= 345pt { align(center, caption) } else { caption }
    })
  }
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  block(width: 100%, sticky: true, {
    set text(size: 14pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    align(center, meta.title)
  })
  if miccai {
    v(18pt)
    let pid=meta.at("paper_id",default:"")
    block(width: 100%, align(center, [Paper ID: #if pid==""{"XXXX"}else{pid}]))
    v(10pt)
    block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      align(center, [Anonymized Authors#linebreak()#text("email@anonymized.com")])
    })
  } else if authors.len() > 0 {
    v(24pt)
    block(width: 100%, {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
      align(center, authors.map(author).join([, ], last: [ and ]))
      if units.len() > 0 {
        v(10pt)
        set text(size: 9pt)
        align(center, units.enumerate().map(((i, u)) => [#if units.len() > 1 { super(str(i + 1)); h(2pt) }#u]).join(linebreak()))
      }
      if emails.len() > 0 {
        v(3pt)
        set text(size: 9pt)
        align(center, emails.map(a => [#if a.at("corresponding", default: false) { super("*") }#a.email]).join([; ]))
      }
    })
  }
  if miccai or "abstract" in slots or meta.keywords.len() > 0 {
    v(26pt)
    pad(x: 28.35pt, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: true)
      if miccai or "abstract" in slots { [*Abstract.* #slots.at("abstract",default:[])] }
      if miccai or meta.keywords.len() > 0 {
        v(11pt)
        [*Keywords:* #if letter { meta.keywords.replace(", ", " · ") } else { meta.keywords }]
      }
    })
    v(10pt)
  }
  let run-in(body) = {
    let separated = {
      let parts = body.at("children", default: (body,))
      for (i, part) in parts.enumerate() {
        if part.func() == heading and part.at("depth", default: part.at("level", default: 1)) in (3, 4, 5, 6) {
          v(10pt, weak: true)
          let next = parts.slice(i + 1).find(x => x.func() not in (parbreak, [ ].func(), (context none).func()))
          if next != none and next.func() == heading {
            block(width: 100%, sticky: true, part)
          } else { part }
        } else { part }
      }
    }
    oni-run-in-headings(separated, levels: (3, 4, 5, 6))
  }
  run-in(slots.body)
  if miccai and slots.at("data-use-declaration",default:[])!=[] {
    heading(numbering:none)[Data Use Declaration]
    slots.data-use-declaration
  }
  if "acknowledgements" in slots and not anonymous {
    v(9pt)
    block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      [*Acknowledgments.* #slots.acknowledgements]
    })
  }
  if "disclosure" in slots and not anonymous {
    v(9pt)
    block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
      [*Disclosure of Interests.* #slots.disclosure]
    })
  }
  if "appendix" in slots {
    let chapters = slots.appendix.at("children", default: (slots.appendix,)).filter(x => x.func() == heading and x.at("depth", default: x.at("level", default: 1)) == 1)
    if chapters.len() > 1 {
      counter(heading).update(0)
      set heading(numbering: n => [Appendix #n])
      show heading.where(level: 1): hdr => context {
        block(width: 100%, sticky: true, [#numbering(hdr.numbering, ..counter(heading).at(hdr.location())) #hdr.body])
      }
      show heading.where(level: 2): set heading(numbering: none)
      run-in(slots.appendix)
    } else {
      heading(numbering: none)[Appendix]
      set heading(numbering: none)
      show heading.where(level: 1): set text(size: 10pt)
      run-in(slots.appendix)
    }
  }
  if slots.bibliography != none {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 9pt, leading: 2pt, entry-spacing: 2pt)
  }
}
