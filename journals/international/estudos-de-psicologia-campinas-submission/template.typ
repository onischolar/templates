#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", (), [], [ ])
  let lang = meta.lang_code
  let tr(pt, en, es) = if lang == "en" { en } else if lang == "es" { es } else { pt }
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let mode = g("document_part", d: "main")
  let lead = 11pt * .725
  let single = 1.65pt
  show: oni-academic-defaults.with(quote-inset: (left: 4cm))
  show: oni-figures
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: 2cm, numbering: none)
  set text(font: ("Arial",) + latin-sans, size: 11pt, lang: lang, region: if lang == "pt" { "BR" } else { none }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 1.25cm, all: true), justify: true)
  set heading(numbering: none)
  show heading: set block(width: 100%, above: 12pt, below: lead, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading: set text(size: 11pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): h => strong([#h.body. ])
  show heading.where(level: 5): h => strong(emph([#h.body. ]))
  show quote.where(block: true): set block(above: 5pt, below: 5pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: single, spacing: single)
  set footnote(numbering: "1")
  show footnote.entry: set text(size: 10pt)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura]))
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla]))
  set table(align: left + top, inset: 3pt)
  show table.cell: set text(size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 7.5pt * .15, spacing: 7.5pt * .15, justify: false)
  let field(label, value) = if has(value) { block(width: 100%, below: 6pt, [#strong(label) #value]) }
  let section(k, label) = if has(s(k)) { heading(label); s(k); parbreak() }
  let safe(k, label) = if has(if named { s(k) } else { s("anonymous-" + k) }) {
    field(label, if named { s(k) } else { s("anonymous-" + k) })
  }
  let titles() = {
    let en = if lang == "en" { meta.title } else { g("title_en") }
    let pt = if lang == "pt" { meta.title } else { g("title_pt") }
    set par(first-line-indent: 0pt, leading: single, spacing: 6pt, justify: false)
    set align(left)
    if has(en) { block(sticky: true, strong(en)) }
    if has(pt) and pt != en { block(sticky: true, emph(pt)) }
    if lang not in ("en", "pt") and has(meta.title) { block(sticky: true, meta.title) }
  }
  let title-sheet() = {
    titles()
    set par(first-line-indent: 0pt, justify: false, leading: single, spacing: 6pt)
    field(tr([Cabeçalho:], [Running title:], [Título abreviado:]), g("short_title"))
    field(tr([Categoria:], [Category:], [Categoría:]), g("article_type"))
    field(tr([Temática:], [Subject:], [Tema:]), g("theme"))
    if named {
      for (i, a) in authors.enumerate() {
        block(width: 100%, below: 6pt)[#strong(a.name)#super(str(i + 1)) #if has(a.at("orcid", default: "")) { [ORCID iD #a.orcid] }]
      }
      set text(size: 10pt)
      set par(leading: 1.5pt, spacing: 6pt, first-line-indent: 0pt)
      for (i, a) in authors.enumerate() {
        let aff = a.affiliation_list.map(u => u.at("name", default: "")).filter(has).join("; ")
        if has(aff) { block([#super(str(i+1)) #aff]) }
        if has(a.at("email", default: "")) { block([#a.name: #a.email]) }
      }
      field(tr([Correspondência:], [Correspondence:], [Correspondencia:]), g("corresponding_author"))
      field(tr([Dados dos autores:], [Author details:], [Datos de autores:]), g("author_details"))
      field([Preprint:], g("preprint"))
      field(tr([Origem:], [Origin:], [Origen:]), g("thesis_origin"))
      if has(s("funding")) { field(tr([Apoio:], [Funding:], [Financiación:]), s("funding")) }
    }
    safe("competing-interests", tr([Conflito de interesses:], [Conflicts of interest:], [Conflicto de intereses:]))
    safe("data-availability", tr([Disponibilidade de dados:], [Data availability:], [Disponibilidad de datos:]))
    safe("ethics", tr([Ética:], [Ethics:], [Ética:]))
  }
  let abs-part(k, label, keys, italic: false, extra: none) = if has(s(k)) or has(keys) or has(extra) {
    block(width: 100%, sticky: true, above: 10pt, below: lead, align(center, strong(if italic { emph(label) } else { label })))
    set text(size: 10.5pt, style: if italic { "italic" } else { "normal" })
    set par(first-line-indent: 0pt, leading: 10.5pt * .725, spacing: 10.5pt * .725)
    if has(s(k)) { s(k); parbreak() }
    if has(extra) { extra; parbreak() }
    if has(keys) { block(width: 100%)[#strong(if italic { [Palavras-chave:] } else { [Keywords:] }) #keys] }
  }
  let abstracts() = {
    let enkeys = if has(g("keywords_en")) { g("keywords_en") } else if lang == "en" { meta.keywords_list.join("; ") } else { meta.keywords_en_list.join("; ") }
    let ptkeys = if has(g("keywords_pt")) { g("keywords_pt") } else if lang == "pt" { meta.keywords_list.join("; ") } else { "" }
    abs-part("abstract-en", [Abstract], enkeys, extra: if lang == "en" { s("abstract") } else { none })
    abs-part("abstract-pt", [Resumo], ptkeys, italic: true, extra: if lang == "pt" { s("abstract") } else { none })
    if lang not in ("en", "pt") and has(s("abstract")) {
      heading(tr([Resumo], [Abstract], [Resumen]))
      s("abstract")
      field(tr([Palavras-chave:], [Keywords:], [Palabras clave:]), meta.keywords_list.join("; "))
    }
  }
  let record(f, external: false) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, numbering: f.numbering, supplement: f.supplement, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<estpsi-art>])
    if mode != "artwork" and not external { block(width: 100%, above: 6pt, below: 6pt)[#f.supplement #numbering(f.numbering, n) #tr([ao final do manuscrito.], [at the end of the manuscript.], [al final del manuscrito.])] }
  }
  let record-bare(t,external:false) = pdf.artifact([
    #metadata((kind:table,n:none,numbering:none,supplement:tr([Tabela],[Table],[Tabla]),body:t,title:none,translated:none,note:none,footnotes:none))<estpsi-art>
    #if mode!="artwork" and not external {block(width:100%,above:6pt,below:6pt,tr([Tabela ao final do manuscrito.],[Table at the end of the manuscript.],[Tabla al final del manuscrito.]))}
  ])
  let artwork() = context {
    for (index,i) in query(<estpsi-art>).map(x => x.value).enumerate() {
      if mode!="artwork" or index>0 {pagebreak(weak: true)}
      set par(first-line-indent: 0pt, leading: single, spacing: single, justify: false)
      let cap = if i.n!=none {block(width: 100%, sticky: i.kind == table, above: 5pt, below: 5pt)[#strong[#i.supplement #numbering(i.numbering, i.n).] #if i.title != none { i.title }]}
      if i.kind == table { cap; i.body } else { i.body; cap }
      if i.translated != none { block(i.translated) }
      if i.note != none { block(text(size: 7.5pt, i.note)) }
      i.footnotes
    }
  }
  let refs-list() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(tr([Referências], [References], [Referencias]))
    set par(first-line-indent: 0pt, hanging-indent: 1.27cm, leading: single, spacing: 13.65pt, justify: true)
    render-bib(s("bibliography"), size: 11pt, leading: single, entry-spacing: 13.65pt, hanging-indent: 1.27cm)
  }
  let article() = {
    let c = s("body")
    if has(c) {
      let nodes = c.at("children", default: (c,))
      let first = nodes.find(x => x.func() == heading)
      show heading.where(level: 1): h => if first != none and h.body == first.body and h.body in ([Introdução], [Introduction], [Introducción]) { [] } else { h }
      oni-run-in-headings(c)
    }
    if has(s("notes")) { section("notes", tr([Notas], [Notes], [Notas])) }
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice]))
      show heading.where(level: 1): h => context {
        block(width: 100%, above: 12pt, below: lead, sticky: true)[#tr([Apêndice], [Appendix], [Apéndice]) #numbering(h.numbering, ..counter(heading).at(h.location())) — #h.body]
      }
      if not s("appendix").at("children", default: (s("appendix"),)).any(x => x.func() == heading and x.depth == 1) { heading(tr([Material adicional], [Additional material], [Material adicional])) }
      s("appendix")
    }
  }
  show footnote.entry: e => context { if not query(<estpsi-hidden-note>).any(x => x.value == e.note.location()) { e } }
  if mode == "title-page" { title-sheet() }
  else if mode == "cover-letter" { titles(); if named { s("cover-letter") } }
  else if mode == "artwork" {
    {
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak): _ => []
      show footnote: f => context { pdf.artifact([#metadata(f.location())<estpsi-hidden-note>]) }
      show figure.where(kind: image): record
      show figure.where(kind: table): record
      show table:t=>record-bare(t,external:true)
      pdf.artifact({article();s("tables");s("figures")})
    }
    artwork()
  } else {
    title-sheet()
    if ("body", "abstract", "abstract-en", "abstract-pt", "appendix", "tables", "figures", "bibliography", "notes", "acknowledgements", "author-contributions").any(k => has(s(k))) {
      pagebreak(weak: true)
      abstracts()
      {
        show figure.where(kind: image): record
        show figure.where(kind: table): record
        show table:t=>record-bare(t)
        article()
      }
      refs-list()
      if named {
        section("acknowledgements", tr([Agradecimentos], [Acknowledgements], [Agradecimientos]))
        section("author-contributions", tr([Contribuição], [Contributions], [Contribución]))
      }
      {
        show figure.where(kind: image): f => record(f, external: true)
        show figure.where(kind: table): f => record(f, external: true)
        show table:t=>record-bare(t,external:true)
        s("tables")
        s("figures")
      }
      artwork()
      if named and mode == "complete" { section("cover-letter", tr([Carta de apresentação], [Cover letter], [Carta de presentación])) }
      else if named and has(s("cover-letter")) { block(tr([A carta de apresentação está na opção de exportação própria.], [Use the separate cover letter export.], [La carta se encuentra en su exportación independiente.])) }
    }
  }
}
