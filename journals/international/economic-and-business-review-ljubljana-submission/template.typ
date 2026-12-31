#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(table-align: left)
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  let au = meta.authors
  let mode = meta.at("export_part", default: "main")
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  let field(title, key) = if has(s(key)) { heading(numbering: none, title); s(key) }
  let short-title = {
    let words = meta.title.split(" ")
    let chosen = ()
    for word in words {
      if (chosen + (word,)).join(" ").len() <= 50 { chosen.push(word) }
      else { break }
    }
    if chosen.len() == 0 { words.first() } else { chosen.join(" ") }
  }
  let running = if has(g("running_head")) { g("running_head") } else { short-title }
  set page(paper: "a4", margin: 25.4mm, header: context {
    set text(size: 10pt)
    align(right, {
      if has(running) { running; h(10pt) }
      counter(page).display("1")
    })
  })
  set text(font: latin-serif, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set par(justify: false, leading: 1.8pt, spacing: 1.8pt, first-line-indent: (amount: 12.7mm, all: false))
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  set table(align: left + top)
  show figure: set align(left)
  show figure.where(kind: image): set figure.caption(position: top)
  show figure: set block(above: 8pt, below: 8pt)
  let table-note-number(n) = {
    let notes = query(footnote.entry).map(it => it.note)
    let own = notes.position(it => it.numbering == table-note-number and counter(footnote).at(it.location()).first() == n)
    let k = if own == none { n } else { notes.slice(0, own + 1).filter(it => it.numbering == table-note-number).len() }
    numbering("a", k)
  }
  let main-note-number(n) = {
    let notes = query(footnote.entry).map(it => it.note)
    let own = notes.position(it => it.numbering == main-note-number and counter(footnote).at(it.location()).first() == n)
    let k = if own == none { n } else { notes.slice(0, own + 1).filter(it => it.numbering == main-note-number).len() }
    numbering("1", k)
  }
  set footnote(numbering: main-note-number)
  let raw-note-number(n) = {
    let notes = query(footnote.entry).map(it => it.note)
    let own = notes.position(it => it.numbering == raw-note-number and counter(footnote).at(it.location()).first() == n)
    let k = if own == none { n } else { notes.slice(0, own + 1).filter(it => it.numbering == raw-note-number).len() }
    numbering("a", k)
  }
  show table: set footnote(numbering: raw-note-number)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: it => if it.note.numbering == table-note-number { [] } else { it }
  let local-note = counter("ebr-table-note")
  let serial-note = counter("ebr-table-note-id")
  let table-with-notes(body) = {
    local-note.update(0)
    [#metadata(none)<ebr-table-start>]
    {
      show table: set footnote(numbering: table-note-number)
      show footnote: it => context {
        local-note.step()
        serial-note.step()
        context {
          let n = local-note.get().first()
          let key = "ebr-note-" + str(serial-note.get().first())
          [#metadata((n: n, body: it.body, key: key))<ebr-table-note>#link(label(key), super(numbering("a", n)))]
        }
      }
      body
    }
    context {
      let start = query(selector(<ebr-table-start>).before(here())).last().location()
      let notes = query(selector(<ebr-table-note>).after(start).before(here()))
      for entry in notes {
        let v = entry.value
        block(width: 100%, above: 3pt, align(left, text(size: 10pt, [#metadata(none)#label(v.key)#super(numbering("a", v.n)) #v.body])))
      }
    }
  }
  show: oni-figures.with(layout: p => {
    let cap = block(width: 100%, sticky: true, {
      set par(first-line-indent: 0pt)
      if p.number != none { strong(p.number); parbreak() }
      emph(p.title)
      if p.translated != none { parbreak(); p.translated }
    })
    if p.kind == table { p.words; cap; v(6pt); table-with-notes(p.body) }
    else { cap; v(6pt); p.body }
    if p.note != none { block(width: 100%, above: 4pt, text(size: 10pt, p.note)) }
    p.footnotes
  })

  let title() = align(center, text(size: 14pt, weight: "bold", meta.title))
  let authors() = if named {
    set par(first-line-indent: 0pt)
    for a in au {
      if has(a.name) { block(width: 100%, strong(a.name)) }
      if has(a.at("affiliation", default: "")) { block(width: 100%, a.affiliation) }
      if has(a.at("email", default: "")) { block(width: 100%, a.email) }
    }
  }
  let front() = {
    field([Abstract], "abstract")
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 4pt, [*Keywords:* #meta.keywords_list.join(", ")]) }
    if has(g("jel_codes")) { block(width: 100%, [*JEL classification:* #g("jel_codes")]) }
  }
  let private() = if named {
    field([Acknowledgments], "acknowledgements")
    field([Funding], "funding")
    field([Data Availability Statement], "data-availability")
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
    show heading.where(level: 1): it => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      it
    }
    let nr(n) = [#numbering("A", counter(heading).get().first()).#n]
    show figure.where(kind: image): set figure(numbering: nr)
    show figure.where(kind: table): set figure(numbering: nr)
    set math.equation(numbering: n => [(#nr(n))])
    s("appendix")
  }
  if mode == "title" or mode == "complete" {
    title()
    authors()
    front()
    private()
    if mode == "complete" { pagebreak(weak: true) }
  }
  if mode != "title" {
    title()
    if mode == "main" { authors() }
    front()
    if has(s("introduction")) { heading(level: 1)[Introduction]; s("introduction") }
    s("body")
    if has(s("conclusion")) { heading(level: 1)[Conclusion]; s("conclusion") }
    field([Conflict of Interest], "competing-interests")
    field([AI Disclosure], "ai-declaration")
    if mode == "main" { private() }
    if has(s("bibliography")) {
      heading(numbering: none)[References]
      render-bib(s("bibliography"))
    }
    appendix()
  }
}
