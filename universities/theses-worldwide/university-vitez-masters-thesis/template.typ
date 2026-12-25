#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: parts => {
    let captions = { parts.words; parts.captions }
    if parts.above { captions; parts.body } else { parts.body; captions }
    if parts.note != none {
      block(above: 0.35em, align(left, text(size: 10pt, style: "italic", parts.note)))
    }
    parts.footnotes
  })
  let field(key) = if meta.at(key, default: none) == none { "" } else { str(meta.at(key)) }
  let slot(key) = slots.at(key, default: none)
  let has(key) = slot(key) not in (none, [])
  let named = not meta.is_blind
  let people = if named { meta.authors.map(a => a.name).filter(x => x != "") } else { () }
  let person = people.at(0, default: "")
  let private(key) = if named { field(key) } else { "" }
  let lang = if meta.at("lang_code", default: "bs") == "hr" { "hr" } else { "bs" }
  let croatian = lang == "hr"
  let choose(bs, hr) = if croatian { hr } else { bs }
  let faculty = (
    "it": "Fakultet informacijskih tehnologija",
    "business": "Fakultet poslovne ekonomije",
    "law": "Pravni fakultet",
    "health": "Fakultet zdravstvenih studija",
  ).at(field("faculty"), default: "")
  let inst = [SVEUČILIŠTE/UNIVERZITET „VITEZ“]
  let gap = 8.5pt
  let single = 2pt
  let fresh() = pagebreak(weak: true)
  let plain(c) = if c.has("text") { c.text } else if c.has("children") { c.children.map(plain).join() } else if c.has("body") { plain(c.body) } else { "" }
  set document(title: meta.title, author: if person != "" { (person,) } else { () })
  set text(font: latin-serif, lang: lang, region: if croatian { "HR" } else { "BA" }, size: 12pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set page(paper: "a4", margin: (left: 4cm, right: 2.5cm, top: 2.5cm, bottom: 2.5cm), numbering: none)
  set par(justify: true, leading: gap, spacing: gap, first-line-indent: (amount: 1.25cm, all: true))
  show link: set text(fill: black)
  let centered(c, size: 16pt, bold: false) = block(width: 100%, above: 0pt, below: 0pt, {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    align(center, text(size: size, weight: if bold { "bold" } else { "regular" }, c))
  })
  let cover(inner: false) = {
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    centered(inst)
    if faculty != "" { centered(upper(faculty)) }
    if inner and field("major") != "" { centered([SMJER: #upper(field("major"))]) }
    v(if inner { 1.6fr } else { 2.5fr })
    if person != "" { centered(upper(person)) }
    v(8mm)
    centered(upper(meta.title), size: 22pt, bold: true)
    v(8mm)
    centered([MAGISTARSKI RAD])
    if inner and private("supervisor") != "" {
      v(12mm)
      centered([MENTOR: #upper(private("supervisor"))])
    }
    v(if inner { 1.6fr } else { 2fr })
    centered(if inner and field("date") != "" { [TRAVNIK, #field("date")] } else if field("year") != "" { [Travnik, #field("year")] } else { [Travnik] })
  }
  cover()
  fresh()
  cover(inner: true)
  if named and (person != "" or has("declaration")) {
    fresh()
    {
      set par(first-line-indent: 0pt, justify: false, leading: single, spacing: 6pt)
      inst
      if faculty != "" { parbreak(); upper(faculty) }
      if field("major") != "" { parbreak(); [SMJER: #field("major")] }
      v(10pt)
      let fields = (("KANDIDAT:", person), ("MENTOR:", private("supervisor"))).filter(x => x.at(1) != "")
      if fields.len() > 0 {
        grid(columns: (auto, 1fr), align: left + top, column-gutter: 6pt, row-gutter: 8pt, ..fields.flatten())
      }
      v(1fr)
      centered(meta.title, size: 14pt, bold: true)
      v(8pt)
      centered([MAGISTARSKI RAD], size: 14pt, bold: true)
      v(1fr)
      strong[IZJAVA:]
      parbreak()
      if has("declaration") {
        if private("student_id") != "" { [Indeks broj: #private("student_id")]; parbreak() }
        slot("declaration")
      }
      else if person != "" and private("student_id") != "" {
        set par(justify: true, first-line-indent: 1.25cm, leading: single)
        [Ja, #person, magistrant Sveučilišta/Univerziteta „VITEZ“, Indeks broj: #private("student_id"), odgovorno i uz moralnu, akademsku i krivičnu odgovornost izjavljujem da sam ovaj magistarski rad izradio potpuno samostalno uz korištenje citirane literature i pomoć mentora.]
      }
      v(22mm)
      grid(columns: (1fr, 1fr), align: (left + bottom, center + top), column-gutter: 10pt,
        if field("date") != "" { [U Travniku, #field("date")] } else { [U Travniku,] },
        block(width: 100%, { [Magistrant/ica]; v(15mm); line(length: 100%, stroke: .5pt); v(4pt); [(vlastoručni potpis)] }))
    }
  }
  let section(title, listed: true) = {
    set heading(numbering: none, outlined: listed)
    show heading: set text(size: 14pt, weight: "bold")
    show heading: set block(above: 0pt, below: gap, sticky: true)
    show heading: set par(first-line-indent: 0pt, justify: false)
    heading(level: 1, title)
  }
  if has("body") or has("abstract") or has("abstract-en") or has("bibliography") or has("bib_manual") or has("appendix") or has("acknowledgements") {
    fresh()
    counter(page).update(1)
    set page(numbering: "i", number-align: right + bottom)
    if has("acknowledgements") and named {
      section([PREDGOVOR])
      slot("acknowledgements")
      fresh()
    }
    if has("abstract") {
      section([SAŽETAK])
      {
        set par(first-line-indent: 0pt, leading: single, spacing: single)
        slot("abstract")
        if meta.keywords_list.len() > 0 {
          parbreak()
          strong[Ključne riječi: ]
          meta.keywords_list.join("; ")
        }
      }
      fresh()
    }
    if has("abstract-en") {
      section([ABSTRACT])
      {
        set text(lang: "en", region: "GB")
        set par(first-line-indent: 0pt, leading: single, spacing: single)
        slot("abstract-en")
        if meta.keywords_en_list.len() > 0 {
          parbreak()
          strong[Keywords: ]
          meta.keywords_en_list.join("; ")
        }
      }
      fresh()
    }
    if has("body") and plain(slot("body")) != "" {
      section([SADRŽAJ], listed: false)
      {
        set par(first-line-indent: 0pt, leading: gap, spacing: gap, justify: false)
        show outline.entry: e => link(e.element.location(), block(width: 100%, inset: (left: (e.level - 1) * 5mm), {
          if e.element.numbering != none { e.prefix(); h(4pt) }
          if e.level == 1 { upper(plain(e.element.body)) } else { e.element.body }
          box(width: 1fr, repeat[.])
          e.page()
        }))
        outline(title: none, depth: 3)
      }
      fresh()
    }
    counter(page).update(1)
    set page(numbering: "1")
    counter(heading).update(0)
    set heading(numbering: "1.1.", supplement: [Poglavlje])
    show heading.where(level: 2): set heading(supplement: [Potpoglavlje])
    show heading.where(level: 3): set heading(supplement: [Potpoglavlje])
    show figure.where(kind: table): set figure(supplement: choose([Tabela], [Tablica]), numbering: "1", gap: 6pt)
    show figure.where(kind: image): set figure(supplement: [Slika], numbering: "1", gap: 6pt)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set text(size: 12pt, style: "italic")
    show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
    set table(align: left + top, inset: 4pt)
    show table.cell: set par(first-line-indent: 0pt, justify: false, leading: single, spacing: single)
    set math.equation(numbering: "(1)", supplement: choose([Jednačina], [Jednadžba]))
    show math.equation.where(block: true): set math.equation(number-align: right)
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(first-line-indent: 0pt, leading: single, spacing: single)
    {
      show heading.where(level: 1): h => block(width: 100%, above: gap, below: gap, sticky: true, {
        set par(first-line-indent: 0pt, justify: false)
        text(size: 14pt, weight: "bold", [#numbering(h.numbering, ..counter(heading).at(h.location())) #upper(plain(h.body))])
      })
      let lower-heading(h) = block(width: 100%, above: gap, below: gap, sticky: true, {
        set par(first-line-indent: 0pt, justify: false)
        text(size: 12pt, weight: "bold", [#numbering(h.numbering, ..counter(heading).at(h.location())) #h.body])
      })
      show heading.where(level: 2): lower-heading
      show heading.where(level: 3): lower-heading
      show heading.where(level: 4): lower-heading
      slot("body")
    }
    if has("bibliography") or has("bib_manual") {
      fresh()
      section([LITERATURA])
      set par(first-line-indent: 0pt, leading: gap, spacing: gap)
      if has("bibliography") {
        render-bib(slot("bibliography"), size: 12pt, leading: gap, entry-spacing: gap, hanging-indent: .5in)
      } else { slot("bib_manual") }
    }
    if has("appendix") {
      fresh()
      section([PRILOZI])
      counter(heading).update(0)
      set heading(numbering: "A.1", outlined: true)
      show heading.where(level: 1): set heading(supplement: [Prilog])
      show heading.where(level: 1): h => block(width: 100%, above: gap, below: gap, sticky: true, {
        set par(first-line-indent: 0pt, justify: false)
        text(size: 14pt, weight: "bold", [Prilog #numbering("A", counter(heading).at(h.location()).first()). #h.body])
      })
      slot("appendix")
    }
    context {
      for (k, title) in ((table, choose([POPIS TABELA], [POPIS TABLICA])), (image, [POPIS SLIKA])) {
        if query(figure.where(kind: k, outlined: true)).len() > 0 {
          fresh()
          section(title)
          set par(first-line-indent: 0pt, leading: gap, spacing: gap, justify: false)
          outline(title: none, target: figure.where(kind: k))
        }
      }
    }
    for (key, title) in (("abbreviations", [POPIS KRATICA]), ("symbols", [POPIS SIMBOLA]), ("index-subject", [KAZALO POJMOVA]), ("index-person", [KAZALO IMENA]), ("biography", [ŽIVOTOPIS AUTORA])) {
      if has(key) and (key != "biography" or named) {
        fresh()
        section(title)
        slot(key)
      }
    }
  }
}
