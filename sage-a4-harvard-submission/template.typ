#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let list = if meta.is_blind { () } else { meta.authors }
  let split(u) = u.split(regex(";\\s*")).filter(v => v != "")
  let catalog = meta.at("affiliations", default: ()).map(a =>
    if repr(a).starts-with("\"") { a } else { a.name })
  let expand(u) = {
    if u == "" { () }
    else if u in catalog { (u,) }
    else {
      let known = catalog.sorted(key: x => 0 - x.len()).find(x => u.starts-with(x + ", "))
      if known == none { split(u) } else { (known,) + expand(u.slice(known.len() + 2)) }
    }
  }
  let memberships(a) = expand(a.at("affiliation", default: ""))
  let units = list.map(memberships).flatten().dedup()
  let number(u) = str(units.position(v => v == u) + 1)
  let names = list.map(a => {
    let nums = memberships(a).dedup().map(number)
    [#a.name#if units.len() > 1 and nums.len() > 0 { super(nums.join(",")) }]
  })
  let journal = get("journal_name")
  let short = if meta.is_blind { "" } else { get("short_author") }
  let m = 18mm
  let col = 85mm
  let gap = 4.2mm
  set document(title: meta.title, author: list.map(a => a.name))
  set text(font: latin-serif, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: if meta.at("double_space", default: false) { 10pt } else { 2.2pt },
    spacing: 5pt, first-line-indent: 0pt)
  let header-code = context {
    let current = counter(page).get().first()
    if current > 1 {
      set text(font: latin-sans, size: 9.5pt)
      grid(columns: (1fr, 1fr), align: (left, right),
        if calc.odd(current) { short } else { str(current) },
        if calc.odd(current) { str(current) } else { journal })
      v(2pt)
      line(length: 100%, stroke: .45pt)
    }
  }
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: none
  set page(paper: "a4", margin: (left: m, right: m, top: m, bottom: m), header: header-code, header-ascent: 40%, columns: 2)
  set columns(gutter: gap)
  let front = block(width: 100%, {
    if journal != "" { align(right, text(font: latin-sans, size: 7pt, journal)); v(7pt) }
    block(sticky: true, below: 15pt, text(font: latin-sans, weight: "bold", size: 17pt, meta.title))
    if names.len() > 0 {
      block(sticky: true, below: 11pt,
        text(font: latin-sans, weight: "bold", size: 11.5pt, names.join(", ", last: " and ")))
    }
    if "abstract" in slots {
      block(above: 3pt, below: 8pt, text(font: latin-sans, size: 9.5pt)[#strong[Abstract] #linebreak() #slots.abstract])
    }
    if meta.keywords_list.len() > 0 {
      block(below: 8pt, text(font: latin-sans, size: 9.5pt)[#strong[Keywords] #linebreak() #meta.keywords_list.join(", ")])
    }
    v(5pt)
  })
  context {
    if measure(front, width: 174mm).height < 219mm {
      place(top, scope: "parent", float: true, clearance: 0pt, front)
    } else {
      set page(columns: 1)
      front
    }
  }
  show footnote: f => context {
    let i = query(selector(<sage-note-body>).before(here())).len() + 1
    [#metadata(f.body) <sage-note-body>#super(str(i))]
  }
  let head-style(h) = {
    set text(font: latin-sans, size: if h.level <= 2 { 11.5pt } else { 10pt },
      weight: if h.level == 1 { "bold" } else { "regular" },
      style: if h.level == 2 { "italic" } else { "normal" })
    h
  }
  set heading(numbering: if meta.at("numbered_sections", default: false) { "1.1" } else { none })
  show heading: h => block(sticky: true, above: 8pt, below: 4pt, head-style(h))
  show heading.where(level: 4): set heading(numbering: none)
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, justify: false)
  show figure.caption: set text(font: latin-sans, size: 8.5pt)
  show figure.caption: set align(left)
  show figure.caption: it => block(width:100%,sticky:it.kind==table,it)
  set figure.caption(separator: [. ])
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(font: latin-sans, size: 8.5pt)
  show regex("[!-~]{45,}"): s => s.text.clusters().chunks(9).map(x => x.join("")).join(sym.zws)
  let contacts = list.filter(a => a.at("corresponding", default: false))
  let group(key, title) = {
    if key in slots {
      heading(numbering: none, outlined: false, title)
      slots.at(key)
    }
  }
  {
    if units.len() > 0 or contacts.len() > 0 {
      place(bottom + right, scope: "parent", float: true, clearance: 8pt,
        block(width: col, {
          set text(font: latin-sans, size: 7.6pt)
          set par(justify: false, leading: 3pt, spacing: 2pt)
          line(length: 100%, stroke: .45pt)
          for u in units {
            [#if units.len() > 1 { super(number(u)) }#u]
            parbreak()
          }
          for a in contacts {
            strong[Corresponding author:]
            linebreak()
            [#a.name#if a.at("address", default: "") != "" { [, #a.address] }]
            let mail = a.at("email", default: "")
            if mail != "" { linebreak(); [Email: #link("mailto:" + mail, mail)] }
            parbreak()
          }
        }))
    }
    slots.body
    if not meta.is_blind {
      group("acknowledgements", [Acknowledgements])
      group("conflicts", [Declaration of conflicting interests])
      group("funding", [Funding])
    }
    group("supplement", [Supplemental material])
    context {
      let notes = query(<sage-note-body>)
      if notes.len() > 0 or "endnotes" in slots {
        heading(numbering: none, outlined: false)[Notes]
        for (i, note) in notes.enumerate() { block([#(i + 1). #note.value]) }
        slots.at("endnotes", default: [])
      }
    }
    if slots.bib_entries.len() > 0 {
      heading(numbering: none, outlined: false)[References]
      render-bib(slots.bibliography, size: 8.5pt, leading: 3pt, entry-spacing: 2pt, hanging-indent: 10pt)
    }
    if not meta.is_blind {
      group("biography", [Author biography])
      group("author-biographies", [Author biographies])
    }
    if "appendix" in slots {
      set heading(numbering: none)
      context {
        let next-head = query(selector(heading.where(level: 1, outlined: true)).after(here())).at(0, default: none)
        let has-title = next-head != none and lower(repr(next-head.body)).contains("appendix")
        if not has-title { heading(numbering: none, outlined: false)[Appendix] }
      }
      slots.appendix
    }
    }
}
