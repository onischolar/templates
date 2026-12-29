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
  let lead = 15.6pt
  show: oni-academic-defaults.with(quote-inset: (left: 1.27cm))
  show: oni-figures
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set page(paper: "a4", margin: (x: 3cm, y: 2.5cm), numbering: none, header: context {
    let first = query(<psicousf-page-start>)
    if first.len() > 0 and here().page() >= first.first().location().page() {
      align(right, str(here().page() - first.first().location().page() + 1))
    }
  })
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: lang, region: if lang == "pt" { "BR" } else { none }, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 1.27cm, all: true), justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, above: 15.6pt, below: 15.6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): h => strong([#h.body. ])
  show heading.where(level: 5): h => strong(emph([#h.body. ]))
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: tr([Figura], [Figure], [Figura]))
  show figure.where(kind: table): set figure(supplement: tr([Tabela], [Table], [Tabla]))
  set table(align: left + top, inset: 4pt, stroke: (x: none, y: .5pt))
  show table.cell: c => {
    set text(weight: "regular", style: "normal")
    show strong: it => it.body
    show emph: it => it.body
    c
  }
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show quote.where(block: true): set block(above: lead, below: lead)
  show quote.where(block: true): set par(first-line-indent: 0pt)
  set footnote(numbering: "1")
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(leading: lead, spacing: lead, first-line-indent: 0pt)
  let field(label, value) = if has(value) { block(width: 100%, below: lead)[#strong(label) #value] }
  let section(k, label) = if has(s(k)) { heading(label); s(k); parbreak() }
  let safe(k, label) = if has(if named { s(k) } else { s("anonymous-" + k) }) { section(if named { k } else { "anonymous-" + k }, label) }
  let titles() = {
    let pt = if lang == "pt" { meta.title } else { g("title_pt") }
    let en = if lang == "en" { meta.title } else { g("title_en") }
    let es = if lang == "es" { meta.title } else { g("title_es") }
    set par(first-line-indent: 0pt)
    for t in (pt, en, es).filter(has).dedup() { block(width: 100%, below: lead, sticky: true, align(center, strong(t))) }
    if lang not in ("pt", "en", "es") and has(meta.title) { block(width: 100%, align(center, strong(meta.title))) }
  }
  let title-sheet(identified: false) = {
    titles()
    set par(first-line-indent: 0pt)
    field(tr([Título abreviado:], [Running title:], [Título abreviado:]), g("short_title"))
    if identified and named {
      let corr = authors.position(a => a.at("corresponding", default: false))
      for (i, a) in authors.enumerate() {
        block(width: 100%)[#strong(a.name) #if has(a.at("orcid", default: "")) { [ORCID #a.orcid] }#if i == (if corr == none { 0 } else { corr }) {
          if has(s("acknowledgements")) or has(s("funding")) { footnote({
            if has(s("acknowledgements")) { s("acknowledgements") }
            if has(s("funding")) { parbreak(); s("funding") }
          }) }
          if has(g("corresponding_author")) {
            if has(s("acknowledgements")) or has(s("funding")) { super([,]) }
            footnote(g("corresponding_author"))
          }
        }]
        for u in a.affiliation_list { if has(u.at("name", default: "")) { block(u.name) } }
        if has(a.at("email", default: "")) { block(a.email) }
      }
      if authors.len() == 0 {
        if has(s("acknowledgements")) { section("acknowledgements", tr([Agradecimentos], [Acknowledgements], [Agradecimientos])) }
        if has(s("funding")) { section("funding", tr([Apoio], [Funding], [Financiación])) }
        field(tr([Correspondência:], [Correspondence:], [Correspondencia:]), g("corresponding_author"))
      }
      field(tr([Contato editorial:], [Editorial contact:], [Contacto editorial:]), g("editor_contact"))
      field(tr([Dados dos autores:], [Author details:], [Datos de autores:]), g("author_details"))
      section("withheld-information", tr([Informações suprimidas], [Withheld information], [Información omitida]))
      section("author-contributions", tr([Contribuições dos autores], [Author contributions], [Contribuciones de autores]))
    }
  }
  let abstracts() = {
    let key(lang-key, field-key) = if has(g(field-key)) { g(field-key) } else if lang == lang-key { meta.keywords_list.join("; ") } else { if lang-key == "en" { meta.keywords_en_list.join("; ") } else { "" } }
    let any-abs = false
    for (k, lbl, kw) in (
      ("pt", [Resumo], [Palavras-chave:]),
      ("en", [Abstract], [Keywords:]),
      ("es", [Resumen], [Palabras clave:]),
    ) {
      let body = s("abstract-" + k)
      let primary = if lang == k { s("abstract") } else { none }
      let keywords = key(k, "keywords_" + k)
      if has(body) or has(primary) or has(keywords) {
        if any-abs { pagebreak(weak: true) }
        any-abs = true
        set par(first-line-indent: 0pt)
        heading(lbl)
        if has(primary) { primary; parbreak() }
        if has(body) and body != primary { body; parbreak() }
        if has(keywords) { field(kw, keywords) }
      }
    }
    if lang not in ("pt", "en", "es") and has(s("abstract")) {
      if any-abs { pagebreak(weak: true) }
      heading(tr([Resumo], [Abstract], [Resumen]))
      s("abstract")
    }
  }
  let record(f, external: false) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    pdf.artifact([#metadata((kind: f.kind, n: n, external: external, target: f.at("label", default: none), numbering: f.numbering, supplement: f.supplement, body: p.body, title: p.title, translated: p.translated, note: p.note, footnotes: p.footnotes))<psicousf-art>])
    if mode != "artwork" and not external {
      block(width: 100%, above: lead, below: lead, align(center, [#tr([Inserir], [Insert], [Insertar]) #f.supplement #numbering(f.numbering, n) #tr([aqui.], [here.], [aquí.])]))
    }
  }
  let bare-record(t,external:false,position:none)=context {
    pdf.artifact([#metadata((kind:table,n:none,external:external,target:none,numbering:"1",supplement:none,body:t,title:none,translated:none,note:none,footnotes:[]))<psicousf-art>])
    if position!=none {pdf.artifact([#metadata(position)<psicousf-bare-position>])}
  }
  let artwork() = context {
    for (index,i) in query(<psicousf-art>).map(x => x.value).enumerate() {
      if mode!="artwork" or index>0 {pagebreak(weak:true)}
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      let cap = if i.n==none{[]}else{block(width: 100%, above: 6pt, below: 6pt, sticky: i.kind == table)[#strong[#i.supplement #numbering(i.numbering, i.n).] #if i.title != none { i.title }]}
      if i.kind == table { cap; i.body } else { i.body; cap }
      if i.translated != none { block(i.translated) }
      if i.note != none { block(i.note) }
      i.footnotes
    }
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let body-with-markers(c) = context {
    let items = query(<psicousf-art>).map(x => x.value).filter(x => x.external and x.n!=none)
    let used = ()
    let groups = c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) } else { acc.slice(0,-1) + (acc.last() + el,) }
    }).filter(has)
    let marker(i) = block(width: 100%, above: lead, below: lead, align(center, [#tr([Inserir], [Insert], [Insertar]) #i.supplement #numbering(i.numbering, i.n) #tr([aqui.], [here.], [aquí.])]))
    let result = []
    for (index,paragraph) in groups.enumerate() {
      result += {show table:t=>bare-record(t,position:index);paragraph} + parbreak()
      if mode!="artwork" and query(<psicousf-bare-position>).any(m=>m.value==index) {
        result += block(width:100%,above:lead,below:lead,align(center,tr([Tabela sem título: veja as ilustrações após as referências.], [Uncaptioned table: see the illustrations after the references.], [Tabla sin título: vea las ilustraciones después de las referencias.])))
      }
      let targets = references(paragraph)
      if mode != "artwork" {
        for target in targets.dedup() {
          let matching = range(items.len()).filter(i => items.at(i).target != none and items.at(i).target == target)
          if matching.len() == 1 and matching.first() not in used {
            let i = matching.first()
            result += marker(items.at(i))
            used += (i,)
          }
        }
      }
    }
    if mode != "artwork" { for i in range(items.len()).filter(i => i not in used) { result += marker(items.at(i)) } }
    oni-run-in-headings(result)
  }
  let article() = {
    let data-label = tr([Disponibilidade de dados], [Data availability], [Disponibilidad de datos])
    let c = s("body")
    if has(c) {
      let nodes = c.at("children", default: (c,))
      let start = nodes.position(h => h.func() == heading and h.depth == 1 and h.body in ([Método], [Métodos], [Method], [Methods], [Métodos y materiales], [Material e métodos]))
      if start != none {
        let stop = range(start+1, nodes.len()).find(i => nodes.at(i).func() == heading and nodes.at(i).depth == 1)
        let end = if stop == none { nodes.len() } else { stop }
        let full = nodes.slice(0, end).join() + safe("data-availability", data-label) + nodes.slice(end).join()
        body-with-markers(full)
      } else { body-with-markers(c); safe("data-availability", data-label) }
    } else { safe("data-availability", data-label) }
    safe("ethics", tr([Ética], [Ethics], [Ética]))
    safe("competing-interests", tr([Conflitos de interesse], [Conflicts of interest], [Conflictos de interés]))
    section("notes", tr([Notas], [Notes], [Notas]))
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering: "A.1", supplement: tr([Apêndice], [Appendix], [Apéndice]))
      show heading.where(level: 1): h => context {
        block(width: 100%, above: lead, below: lead, sticky: true)[#tr([Apêndice], [Appendix], [Apéndice]) #numbering(h.numbering, ..counter(heading).at(h.location())) — #h.body]
      }
      if not s("appendix").at("children", default: (s("appendix"),)).any(x => x.func() == heading and x.depth == 1) { heading(tr([Material adicional], [Additional material], [Material adicional])) }
      s("appendix")
    }
  }
  set footnote.entry(separator:none) if mode=="artwork"
  show footnote.entry: e => context { if not query(<psicousf-hidden-note>).any(x => x.value == e.note.location()) { e } }
  if mode == "title-page" { title-sheet(identified: true) }
  else if mode == "anonymous-title" { title-sheet() }
  else if mode == "author-notes" { if named { titles(); s("author-notes") } }
  else if mode == "cover-letter" { if named { titles(); s("cover-letter") } }
  else if mode == "artwork" {
    {
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak): _ => []
      show footnote: f => context { pdf.artifact([#metadata(f.location())<psicousf-hidden-note>]) }
      show figure.where(kind: image): record
      show figure.where(kind: table): record
      article()
      show table:t=>bare-record(t,external:true)
      s("tables")
      s("figures")
    }
    artwork()
  } else {
    title-sheet(identified: named)
    if mode == "complete" and named { pagebreak(weak: true); title-sheet() }
    if ("body", "abstract", "abstract-en", "abstract-es", "abstract-pt", "appendix", "tables", "figures", "bibliography", "notes", "ethics", "data-availability", "competing-interests").any(k => has(s(k))) {
      pagebreak(weak: true)
      pdf.artifact([#metadata(none)<psicousf-page-start>])
      counter(page).update(1)
      counter(footnote).update(0)
      abstracts()
      if has(s("abstract")) or has(s("abstract-pt")) or has(s("abstract-en")) or has(s("abstract-es")) { pagebreak(weak: true) }
      {
        show figure.where(kind: image): record
        show figure.where(kind: table): record
        article()
      }
      if named { section("author-contributions", tr([Contribuições dos autores], [Author contributions], [Contribuciones de autores])) }
      if has(s("bibliography")) or has(s("bib_manual")) {
        pagebreak(weak: true)
        heading(tr([Referências], [References], [Referencias]))
        render-bib(s("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: 1.27cm)
      }
      {
        show figure.where(kind: image): f => record(f, external: true)
        show figure.where(kind: table): f => record(f, external: true)
        show table:t=>bare-record(t,external:true)
        s("tables")
        s("figures")
      }
      artwork()
      if named and mode == "complete" {
        section("author-notes", tr([Notas sobre os autores], [Author notes], [Notas sobre autores]))
        section("cover-letter", tr([Carta de apresentação], [Cover letter], [Carta de presentación]))
      } else if named and (has(s("author-notes")) or has(s("cover-letter"))) {
        block(tr([As notas sobre autores e a carta estão nas opções de exportação próprias.], [Author notes and the cover letter are available as separate exports.], [Las notas sobre autores y la carta se encuentran en sus exportaciones independientes.]))
      }
    }
  }
}
