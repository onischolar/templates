#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let field(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { x }
  }
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(x => x != "") } else { () }
  let english = meta.at("lang_code", default: "fr") == "en"
  let tr(fr, en) = if english { en } else { fr }
  let pf = rgb("#112b9b")
  let blue = rgb("#0719cc")
  show: oni-academic-defaults
  show: oni-figures
  set document(title: meta.title, author: names)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: tr("fr", "en"), fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 5mm, all: true), leading: 2.4pt, spacing: 2.4pt)
  set page(paper: "a4", margin: (left: 25mm, right: 25mm, top: 15mm, bottom: 20mm), numbering: none)
  show link: set text(fill: black)
  let coverhead(c) = text(font: latin-sans, size: 11pt, fill: pf, c)
  let cv(c) = text(font: latin-sans, c)
  {
    set text(font: latin-sans, size: 11pt, lang: "fr", top-edge: 1em, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, justify: false, leading: 4pt, spacing: 4pt)
    show figure: set figure(numbering: none)
    show figure.caption: _ => none
    grid(columns: (1fr, 43mm), align: (left + top, right + top),
      if has("cover-logo") { block(width: 48mm, s("cover-logo")) } else { text(size: 13pt, weight: "bold", fill: blue, [UNIVERSITÉ PARIS SCIENCES & LETTRES]) },
      if has("partner-logo") { block(width: 43mm, s("partner-logo")) } else { [] },
    )
    v(19mm)
    block(below: 12pt, text(size: 29pt, weight: "bold", fill: blue, [Thèse de doctorat]))
    block(text(font: latin-serif, size: 29pt, style: "italic", weight: "bold", fill: blue, [de l’Université PSL]))
    v(7mm)
    if field("institution") != "" { text(size: 13pt, fill: pf, [Préparée à #field("institution")]) }
    if field("partner") != "" { linebreak(); text(size: 13pt, fill: pf, [Dans le cadre d’une cotutelle avec #field("partner")]) }
    if field("confidentiality") != "" { coverhead([Confidentielle jusqu’au #field("confidentiality")]) }
    v(1fr)
    align(center, block({
      set par(leading: 7pt, spacing: 7pt)
      text(size: 18pt, weight: "bold", meta.title)
    }))
    v(1fr)
    if names.len() > 0 or field("doctoral_school") != "" or field("specialty") != "" or field("jury") != "" or field("supervisor") != "" {
      grid(columns: (41%, 59%), column-gutter: 3mm, align: (left + top, left + top),
        {
          if names.len() > 0 {
            coverhead([Soutenue par])
            linebreak()
            text(size: 15pt, weight: "bold", names.join(", "))
          }
          if field("defense_date") != "" { linebreak(); [Le #field("defense_date")] }
          if field("doctoral_school") != "" {
            v(12mm)
            coverhead([École doctorale])
            linebreak()
            text(size: 13pt, weight: "bold", field("doctoral_school"))
          }
          if field("specialty") != "" {
            v(5mm)
            coverhead([Spécialité])
            linebreak()
            text(size: 13pt, weight: "bold", field("specialty"))
          }
        },
        if named and (field("jury") != "" or field("supervisor") != "" or field("cosupervisor") != "") {
          block(width: 100%, fill: luma(91%), inset: 3mm, {
            coverhead([Composition du jury :])
            v(4mm)
            let members = field("jury").split("\n").filter(x => x != "")
            for member in members {
              let pieces = member.split("|")
              grid(columns: (1fr, 34%), column-gutter: 2mm, align: (left + top, left + top),
                text(size: 9pt, pieces.first()),
                text(size: 8pt, style: "italic", if pieces.len() > 1 { pieces.last() } else { "" }),
              )
              v(3pt)
            }
            if field("supervisor") != "" {
              grid(columns: (1fr, 34%), column-gutter: 2mm, align: left + top,
                text(size: 9pt, field("supervisor")), text(size: 8pt, style: "italic", [Directeur de thèse]))
            }
            if field("cosupervisor") != "" {
              v(3pt)
              grid(columns: (1fr, 34%), column-gutter: 2mm, align: left + top,
                text(size: 9pt, field("cosupervisor")), text(size: 8pt, style: "italic", [Co-directeur de thèse]))
            }
          })
        } else { [] },
      )
    }
    v(4mm)
    if has("institution-logo") { block(width: 44mm, s("institution-logo")) } else { v(18mm) }
  }
  let meaningful = ("body","abstract","abstract-en","acknowledgements","bibliography","appendix","french-summary").any(has)
  if meaningful {
    pagebreak(weak: true)
    set page(numbering: "1", number-align: bottom + center)
    set heading(numbering: "1.1")
    show heading: set text(weight: "bold")
    show heading.where(level: 1): set text(size: 16pt)
    show heading.where(level: 1): set block(above: 14pt, below: 12pt)
    show heading.where(level: 2): set text(size: 14pt)
    show heading.where(level: 2): set block(above: 12pt, below: 12pt)
    show heading.where(level: 3): set text(size: 12pt)
    show heading.where(level: 3): set block(above: 12pt, below: 12pt)
    let title-page(t) = heading(level: 1, numbering: none, t)
    let section(k, t) = if has(k) { title-page(t); s(k); pagebreak(weak: true) }
    if named { section("acknowledgements", tr([Remerciements], [Acknowledgments])) }
    if has("abstract") or has("abstract-en") or field("lab") != "" {
      if has("abstract") {
        title-page([Résumé])
        s("abstract")
        if meta.keywords_list.len() > 0 { par(first-line-indent: 0pt)[*Mots clés :* #meta.keywords_list.join(", ")] }
      }
      if has("abstract-en") {
        if field("title_en") != "" { block(text(weight: "bold", field("title_en"))) }
        title-page([Abstract])
        s("abstract-en")
        let enkeys = meta.at("keywords_en_list", default: ())
        if enkeys.len() > 0 { par(first-line-indent: 0pt)[*Keywords:* #enkeys.join(", ")] }
      }
      if field("lab") != "" { block(par(first-line-indent: 0pt, field("lab"))) }
      pagebreak(weak: true)
    }
    section("french-summary", [Résumé substantiel en français])
    context if query(heading.where(outlined: true)).len() > 0 {
      outline(title: tr([Table des matières], [Table of contents]), depth: 4)
      pagebreak(weak: true)
    }
    set figure(numbering: "1", gap: 5pt)
    show figure: set block(above: 10pt, below: 10pt)
    show raw.where(block: true): set block(above: 10pt, below: 10pt)
    show figure.where(kind: image): set figure(supplement: tr([Figure], [Figure]))
    show figure.where(kind: table): set figure(supplement: tr([Tableau], [Table]))
    set figure.caption(separator: [ – ])
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.caption: set par(first-line-indent: 0pt, justify: false)
    show figure.caption: set text(size: 11pt)
    set table(inset: 4pt, align: left + top)
    set math.equation(numbering: "(1)", number-align: right)
    if has("body") { s("body") }
    if has("bibliography") {
      pagebreak(weak: true)
      title-page(tr([Bibliographie], [Bibliography]))
      render-bib(s("bibliography"), size: 12pt, leading: 2.4pt, entry-spacing: 2.4pt, hanging-indent: 5mm)
    }
    if has("appendix") {
      pagebreak(weak: true)
      title-page(tr([Annexes], [Appendices]))
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Annexe], [Appendix]))
      s("appendix")
    }
    if has("abstract") or has("abstract-en") {
      pagebreak(weak: true)
      set page(numbering: none)
      set text(font: latin-sans, size: 11pt, lang: "fr", top-edge: 1em, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, justify: false, leading: 4pt)
      show figure: set figure(numbering: none)
      show figure.caption: _ => none
      let back-label(t) = {
        text(fill: pf, size: 11pt, t)
        line(length: 100%, stroke: .9pt + pf)
        v(4mm)
      }
      back-label([RÉSUMÉ])
      if has("abstract") { s("abstract") }
      v(1fr)
      back-label([MOTS CLÉS])
      if meta.keywords_list.len() > 0 { meta.keywords_list.join(", ") }
      v(10mm)
      back-label([ABSTRACT])
      if has("abstract-en") { s("abstract-en") }
      v(1fr)
      back-label([KEYWORDS])
      let enkeys = meta.at("keywords_en_list", default: ())
      if enkeys.len() > 0 { enkeys.join(", ") }
      v(10mm)
      if has("cover-logo") { block(width: 44mm, s("cover-logo")) } else { text(weight: "bold", fill: pf, [UNIVERSITÉ PARIS SCIENCES & LETTRES]) }
    }
  }
}
