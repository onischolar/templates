#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let two = meta.at("layout", default: "single") == "double"
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).filter(x => x != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let emails = authors.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let serif = ("Times New Roman",) + latin-serif
  let sans = ("Arial",) + latin-sans
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(width: if two { 210mm } else { 170mm }, height: if two { 297mm } else { 250mm }, columns: if two { 2 } else { 1 }, margin: (top: if two { 25mm } else { 24mm }, bottom: if two { 20mm } else { 16mm }, x: 20mm))
  set columns(gutter: 8mm)
  set text(font: serif, size: 10pt, lang: "en", region: "US", top-edge: .8em, bottom-edge: .2em)
  set par(first-line-indent: (amount: 5mm, all: false), leading: 1.5pt, spacing: 1.5pt, justify: true)
  set heading(numbering: "1.1")
  show heading: set text(font: sans, size: 10pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 6mm, below: 3mm, sticky: true)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  set table(align: (x, y) => if x == 0 { left + top } else { center + top }, inset: (x: 3pt, y: 4pt))
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set figure(gap: 6pt)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  show figure.caption: c => context {
    let lab = if c.numbering == none { [] } else { strong[#c.supplement #c.counter.display(c.numbering).] }
    block(width: 100%, sticky: c.kind == table, align(if c.kind == table { center } else { left }, [#lab #c.body]))
  }
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
  let author(a) = {
    let given = a.at("given_name", default: "")
    let family = a.at("family_name", default: "")
    // Keep the supplied name intact. The ordinary Western order fallback is typographic only.
    let parts = a.name.split(" ")
    let formatted = if given != "" and family != "" and a.name == given + " " + family {
      [#emph(given) #family]
    } else if parts.len() > 1 {
      [#emph(parts.slice(0, -1).join(" ")) #parts.last()]
    } else { a.name }
    let ids = aff(a).map(u => str(units.position(x => x == u) + 1)).join(",")
    let mark = if emails.any(c => c.name == a.name) {"*"} else {""}
    [#formatted#if ids != "" or mark != "" { super((ids, mark).filter(x => x != "").join(",")) }]
  }
  let front = block(width: 100%, {
    set par(first-line-indent: 0pt, leading: 2.4pt, spacing: 2.4pt, justify: true)
    v(22mm)
    block(sticky: true, text(font: sans, size: 16pt, weight: "bold", meta.title))
    if authors.len() > 0 {
      v(6mm)
      block(width: 100%, {
        set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
        authors.map(author).join([, ], last: [, and ])
        if units.len() > 0 {
          v(5pt)
          set text(size: 9pt)
          units.enumerate().map(((i, unit)) => [#super(str(i + 1))#unit]).join(linebreak())
        }
      })
    }
    if "abstract" in slots or meta.keywords_list.len() > 0 {
      v(8mm)
      block(width: 100%, inset: (x: 17mm), {
        set text(size: 9pt)
        set par(first-line-indent: 0pt, leading: 1.4pt, spacing: 1.4pt, justify: true)
        if "abstract" in slots {
          [#text(font: sans, weight: "bold")[Abstract.] #slots.abstract]
        }
        if meta.keywords_list.len() > 0 {
          v(5pt)
          [#text(font: sans, weight: "bold")[Keywords:] #meta.keywords_list.join(", ")]
        }
      })
      v(10mm)
    } else {
      v(10mm)
    }
  })
  if two {
    place(top, scope: "parent", float: true, front)
  } else {
    front
  }
  if emails.len() > 0 {
    let note = block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 1.5pt, justify: false)
      line(length: 35mm, stroke: .4pt)
      v(3pt)
      [#super("*") Corresponding author: #emails.map(a => [#a.email (#a.name)]).join([; ])]
    })
    if two { place(bottom, scope: "parent", float: true, note) } else { place(bottom, float: true, note) }
  }
  slots.body
  if "acknowledgements" in slots and not meta.is_blind {
    v(6mm)
    block(text(size: 9pt, slots.acknowledgements))
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    slots.appendix
  }
  if slots.bibliography != none {
    heading(numbering: none)[References]
    render-bib(slots.bibliography, size: 10pt, leading: 1.5pt, entry-spacing: 1.5pt)
  }
}
