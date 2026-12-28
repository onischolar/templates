#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).join(", ") } else { "" }
  let g(k) = meta.at(k, default: "")
  let output-mode = meta.at("output_mode", default: "thesis")
  let title-language = meta.at("title_language", default: "english")
  let document-kind = meta.at("document_kind", default: "dissertation")
  let translation = g("japanese_title")
  let translated = translation != "" and not (title-language == "japanese") and not (document-kind == "reference")
  let kind = if document-kind == "reference" { "Reference Thesis" }
    else if document-kind == "abridged" { "Doctoral Dissertation (Abridged)" } else { "Doctoral Dissertation" }
  let ja = if document-kind == "reference" { "参考論文" }
    else if document-kind == "abridged" { "博士論文（要約）" } else { "博士論文" }
  let ja-text(c) = oni-passage("ja", c)
  let next() = pagebreak(weak: true)
  let volume = g("volume_label")
  let heading-page(t, c) = { next(); heading(numbering: none)[#t]; c }
  let name-text = if title-language == "japanese" { ja-text(names) } else { text(names) }
  let title-text = if title-language == "japanese" { ja-text(meta.title) } else { text(meta.title) }
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: 30mm, numbering: none, number-align: center + bottom)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 10pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show footnote.entry: set text(size: 8pt)
  set footnote.entry(gap: 8pt)
  if output-mode == "abstract" {
    // The 2026A GPEAK abstract is a separate document: its prose is that document's body.
    set text(lang: "en")
    align(center, {
      v(35mm)
      block(text(size: 13pt)[Abstract])
      block(title-text)
      if translated { block(ja-text("（" + translation + "）")) }
      if named and names != "" { block(name-text) }
      v(64mm)
    })
    slots.body
  } else if output-mode == "spine" {
    let vertical(c) = stack(dir: ttb, spacing: 2pt, ..c.clusters().map(x => ja-text(x)))
    align(center, {
      v(1fr)
      if title-language == "japanese" { vertical(meta.title) }
      else {
        let latin = rotate(90deg, reflow: true, block(width: 116mm, meta.title))
        if translated {
          grid(columns: (auto, auto), column-gutter: 5pt, align: center + top,
            vertical("（" + translation + "）"), latin)
        } else { latin }
      }
      v(1fr)
      if named and names != "" {
        if title-language == "japanese" { vertical(names) }
        else { rotate(90deg, reflow: true, block(width: 37mm, name-text)) }
      }
      if volume != "" { v(8pt); block(volume) }
      v(8pt)
    })
  } else if output-mode == "cover" {
    align(center, {
      v(35mm)
      block(text(size: 16pt, kind))
      block(ja-text(ja))
      v(1fr)
      block(text(size: 15pt, title-text))
      if translated { block(ja-text("（" + translation + "）")) }
      v(1fr)
      if named and names != "" { block(name-text) }
      if volume != "" { v(1fr); block(volume) }
      v(.7fr)
    })
  } else {
    v(39mm)
    align(center, block(text(size: 16pt, kind)))
    v(29mm)
    pad(left: 10mm, right: 6mm, grid(
      columns: (46mm, 1fr), column-gutter: 3mm, row-gutter: 6pt,
      text(size: 16pt)[Title of Dissertation], text(size: 14pt, title-text),
      ..if translated { ([], text(size: 14pt, ja-text("（" + translation + "）"))) } else { () },
    ))
    v(28mm)
    if named {
      pad(left: 10mm, right: 6mm, grid(columns: (18mm, 1fr), column-gutter: 3mm,
        text(size: 16pt)[Name], text(size: 14pt, name-text)))
    }
    if volume != "" { v(1fr); align(center, block(volume)) }
    next()
    set page(numbering: "1")
    counter(page).update(2)
    {
      set heading(numbering: "1.1")
      slots.body
    }
    if "appendix" in slots { heading-page("Appendix", slots.appendix) }
    if named and "acknowledgements" in slots { heading-page("Acknowledgements", slots.acknowledgements) }
    if slots.bibliography != none { heading-page("References", render-bib(slots.bibliography)) }
  }
}
