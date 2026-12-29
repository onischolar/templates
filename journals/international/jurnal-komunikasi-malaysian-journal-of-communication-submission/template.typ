#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  let m(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], (), [ ])
  let ms = meta.lang_code == "ms"
  let tr(en, malay) = if ms { malay } else { en }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = m("export_mode", default: "main")
  let complete = mode == "complete"
  let face = ("Calibri",) + latin-sans
  let lead = 1.8pt
  let margin = 25.4mm
  let aff(a) = a.affiliation_list.map(u => u.name).filter(has).dedup()
  let field(label, value) = if has(value) {
    heading(numbering: none, label)
    value
    parbreak()
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  show: oni-academic-defaults.with(quote-inset: (left:35.45pt, right:42.55pt))
  show: oni-figures
  set page(paper: "a4", margin: margin, footer: context {
    if counter(page).get().first() > 1 { align(right, counter(page).display("1")) }
  })
  set text(font: face, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: tr("en", "ms"), region: if ms { "MY" } else { "GB" })
  set par(first-line-indent: (amount: 1.25cm, all: false), leading: lead, spacing: lead, justify: true)
  set heading(numbering: none)
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set text(size: 12pt, weight: "regular")
  show heading: set block(width: 100%, sticky: true, above: 13.8pt, below: 7pt)
  show heading.where(level: 1): h => context block(width: 100%, sticky: true, above: 13.8pt, below: 7pt,
    align(center, [#if h.numbering != none { [#counter(heading).display(h.numbering) ] }#upper(h.body)]))
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3).or(heading.where(level: 4)): set text(size: 12pt, style: "italic")
  show heading.where(level: 5).or(heading.where(level: 6)): set text(size: 10pt, style: "italic")
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: tr([Figure], [Rajah]))
  show figure.where(kind: table): set figure(supplement: tr([Table], [Jadual]))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, below: if c.position == top { 3pt } else { 0pt }, align(center, c))
  show figure: set block(above: 7pt, below: 7pt)
  set table(align: left + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(size: 10pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)
  // The current journal manuscript template explicitly prohibits footnotes. The complete copy preserves them.
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if not complete
  show footnote.entry: it => if complete { it } else { none }
  show footnote: it => if complete { it } else {
    text(style: "italic", tr([ (Footnotes are not accepted. See Complete manuscript to review this note before incorporating it into the text.) ], [ (Nota kaki tidak diterima. Lihat Dokumen lengkap untuk menyemak nota ini sebelum memasukkannya ke dalam teks.) ]))
  }
  let title-lines() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 13.8pt, align(center, text(size: 14pt, meta.title))) }
    if named and authors.len() > 0 {
      block(width: 100%, below: 7pt, align(center, {
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        for a in authors {
          [#upper(a.name)#if a.at("corresponding", default: false) { [\*] }]
          if aff(a).len() > 0 { parbreak(); emph(aff(a).join("; ")) }
          if has(a.at("email", default: "")) { parbreak(); link("mailto:" + a.email, a.email) }
          parbreak()
        }
      }))
    }
  }
  let abs(body, label, secondary-title, keys) = {
    if has(secondary-title) { block(width: 100%, sticky: true, above: 6pt, below: 8pt, align(center, text(size: 12pt, style: "italic", secondary-title))) }
    if has(body) {
      block(width: 100%, sticky: true, above: 6pt, below: 5pt, align(center, text(size: 12pt, label)))
      {
        set text(size: 11pt)
        set par(first-line-indent: 0pt, leading: 1.65pt, spacing: 1.65pt, justify: true)
        body
      }
    }
    if keys.len() > 0 { block(width: 100%, above: 6pt, below: 8pt, text(size: 11pt, [#strong(if label == [ABSTRAK] { [Kata kunci:] } else { [Keywords:] }) #emph(keys.join(", "))])) }
  }
  let combine(a,b) = if has(a) and has(b) { [#a#parbreak()#b] } else if has(a) { a } else { b }
  let malay-keys = if has(m("keywords_ms")) { m("keywords_ms").split(regex("\\s*;\\s*")).filter(has) } else { () }
  let abstracts() = {
    if ms {
      abs(combine(s("abstract"), s("abstract-ms")), [ABSTRAK], none, (meta.keywords_list + malay-keys).dedup())
      abs(s("abstract-en"), [ABSTRACT], m("title_en"), meta.keywords_en_list)
    } else {
      abs(combine(s("abstract"), s("abstract-en")), [ABSTRACT], none, (meta.keywords_list + meta.keywords_en_list).dedup())
      if has(s("abstract-ms")) or has(m("title_ms")) or malay-keys.len()>0 { abs(s("abstract-ms"), [ABSTRAK], m("title_ms"), malay-keys) }
    }
  }
  let references() = if has(s("bibliography")) {
    pagebreak(weak: true)
    heading(numbering: none, tr([References], [Rujukan]))
    render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 1.25cm)
  }
  let appendices() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => if ns.pos().len() == 1 { [#tr([Appendix], [Lampiran]) #numbering("A", ns.pos().first())] } else { numbering("A.1", ..ns.pos()) }, supplement: tr([Appendix],[Lampiran]))
    let app-part(items) = if items.len() > 0 { context {
      let a = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = a + str(n)
      set figure(numbering: num)
      set math.equation(numbering: n => [(#num(n))])
      items.join()
    }}
    let parts = s("appendix").at("children", default: (s("appendix"),))
    let run = ()
    if not parts.any(x => x.func() == heading and x.depth == 1) { heading[ ]; counter(figure.where(kind:image)).update(0); counter(figure.where(kind:table)).update(0); counter(math.equation).update(0) }
    for x in parts {
      if x.func() == heading and x.depth == 1 {
        app-part(run)
        run = ()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        x
      } else { run.push(x) }
    }
    app-part(run)
  }
  let acknowledgements() = if named {
    heading(numbering: none, tr([Acknowledgement], [Penghargaan]))
    if has(s("acknowledgements")) { s("acknowledgements"); parbreak() }
    if has(s("funding")) { s("funding"); parbreak() }
  }
  let bios() = if named {
    heading(numbering: none, tr([Biodata], [Biodata]))
    for a in authors {
      block(width:100%, sticky:true, emph(a.name))
      if aff(a).len()>0 { aff(a).join("; "); parbreak() }
      if has(a.at("email", default:"")) { link("mailto:"+a.email, a.email); parbreak() }
    }
    if has(m("author_phone")) { [#tr([Telephone:], [Telefon:]) #m("author_phone")]; parbreak() }
    if has(s("author-biographies")) { s("author-biographies"); parbreak() }
    if has(s("author-contacts")) { s("author-contacts"); parbreak() }
  }
  let ethics-meta = if named { m("ethics_statement") } else { m("ethics_statement_blind") }
  let ethics-slot = if named { s("ethics") } else { s("ethics-blind") }
  let ethics() = {
    if has(ethics-meta) { ethics-meta; parbreak() }
    if has(ethics-slot) { ethics-slot; parbreak() }
  }
  let plain(c) = if c.func() == text { c.text } else if c.has("children") { c.children.map(plain).join("") } else if c.has("body") { plain(c.body) } else { "" }
  let main-body() = {
    let body = s("body")
    let items = if has(body) { body.at("children", default: (body,)) } else { () }
    let in-method = false
    let done = false
    // Ethics belongs to the methodology section; preserve actual heading nodes and labels.
    show heading.where(level: 3): set heading(numbering: (..n) => numbering("a.", n.pos().last()))
    show heading.where(level: 4): set heading(numbering: (..n) => numbering("i.", n.pos().last()))
    for x in items {
      if x.func() == heading and x.depth == 1 {
        if in-method and not done { if has(s("methods")) { s("methods"); parbreak() }; ethics(); done = true }
        in-method = lower(plain(x.body)) in ("method", "methods", "methodology", "metodologi", "kaedah", "kaedah kajian")
      }
      x
    }
    if in-method and not done { if has(s("methods")) { s("methods"); parbreak() }; ethics(); done = true }
    if not done and has(s("methods")) { field(tr([Methodology],[Metodologi]), s("methods")); ethics(); done = true }
    if not done and (has(ethics-meta) or has(ethics-slot)) { heading(numbering:none, tr([Methodology – Ethics approval],[Metodologi – Kelulusan etika])); ethics() }
    if has(s("figures")) { s("figures") }
    if has(s("tables")) { s("tables") }
  }
  if mode == "title-page" {
    title-lines()
    if named and has(m("author_phone")) { [#tr([Telephone:], [Telefon:]) #m("author_phone")] }
  } else if mode == "biodata" {
    title-lines()
    if named { acknowledgements(); bios() }
  } else if mode == "reviewers" {
    title-lines()
    if named { field(tr([Suggested reviewers], [Penyemak yang dicadangkan]), s("reviewers")) }
  } else {
    title-lines()
    abstracts()
    main-body()
    if complete {
      acknowledgements()
      bios()
      if named { field(tr([Suggested reviewers], [Penyemak yang dicadangkan]), s("reviewers")) }
    } else if named {
      if has(s("acknowledgements")) or has(s("funding")) or has(s("author-biographies")) or has(s("author-contacts")) or has(m("author_phone")) { block(tr([Acknowledgement and biodata are supplied in the Biodata and acknowledgement export.], [Penghargaan dan biodata terdapat dalam eksport Biodata dan penghargaan.])) }
      if has(s("reviewers")) { block(tr([Suggested reviewers are supplied in their own export.], [Penyemak yang dicadangkan berada dalam eksport berasingan.])) }
    }
    references()
    appendices()
  }
}
