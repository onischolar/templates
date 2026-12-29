#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(k) = s(k) not in (none, [])
  let blind = m("is_blind", d: false)
  let people = if blind { () } else { m("authors", d: ()) }
  let title = m("title")
  let units(a) = a.at("affiliation_list", default: ()).map(u => {
    let pt = u.at("name", default: "")
    if pt not in ("", none) { pt } else { u.at("name_en", default: "") }
  }).filter(u => u not in ("", none)).dedup()
  set document(title: title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (left: 2cm, right: 1.5cm, top: 2cm, bottom: 2cm), numbering: none, header: none, footer: none)
  set text(font: latin-sans, lang: "pt", region: "BR", fill: black, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: 0pt, leading: 8.7pt, spacing: 8.7pt)
  set align(left)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(sticky: true, above: 13.7pt, below: 8.7pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt)
  show figure.where(kind: image): set figure(supplement: [Figura])
  show figure.where(kind: table): set figure(supplement: [Tabela])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): f => context {
    let line = text.size + par.leading
    if f.placement == none { block(above: line, below: line, f) }
    else { set place(clearance: calc.max(line.to-absolute(), place.clearance.to-absolute())); f }
  }
  show figure.caption: c => block(width: 100%, above: 8.7pt, below: 8.7pt, sticky: c.kind == table, align(left, c))
  let prose(c) = {
    set par(first-line-indent: (amount: 1em, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    show footnote.entry: set par(first-line-indent: 0pt)
    c
  }
  let sec(h, k, level: 1) = if has(k) { heading(level: level, h); if k == "graphic-abstract" { set figure(numbering:none);s(k) } else { prose(s(k)) } }
  heading[1. Títulos]
  heading(level: 2)[1.1. Descritivo]
  title
  let short = m("short_title")
  if short not in ("", none) { heading(level: 2)[1.2. Curto]; short }
  if has("abstract") or has("graphic-abstract") { heading[2. Resumos] }
  sec([2.1. Resumo descritivo], "abstract", level: 2)
  sec([2.2. Resumo gráfico], "graphic-abstract", level: 2)
  sec([3. Alinhamento das atividades científicas e de gestão pública], "alignment")
  let parts = (
    ([a) Contexto das políticas públicas], "policy-context"),
    ([b) Evolução da política pública ou antecedentes], "policy-history"),
    ([c) Objetivos e resultados pretendidos], "objectives"),
    ([d) Necessidade e uso do conhecimento científico e sua interação], "knowledge-use"),
    ([e) Conhecimentos tradicionais e práticos], "traditional-knowledge"),
    ([f) Apropriação e aplicação do conhecimento científico], "implementation"),
    ([g) Contexto do conhecimento científico], "background"),
    ([h) Metodologia e delineamento científico], "body"),
    ([i) Produtos científicos], "outputs"),
    ([j) Persistência dos efeitos dos resultados], "sustainability"),
    ([k) Riscos envolvidos], "risks"),
  )
  if parts.any(p => has(p.at(1))) {
    heading[4. Projeto Científico e de Gestão Pública]
    for (h,k) in parts { sec(h,k,level:2) }
  }
  if not blind and (people.len() > 0 or has("research-team") or has("partner-team") or has("collaborators")) {
    heading[6. Equipe]
    if people.len() > 0 or has("research-team") {
      heading(level: 2)[a. Pesquisador Responsável e equipe de pesquisadores na Instituição Sede]
      for a in people {
        let u = units(a)
        [#a.name#if u.len() > 0 { [ (#u.join("; "))] }]
        parbreak()
      }
      if has("research-team") { prose(s("research-team")) }
    }
    sec([b. Responsável e equipe na Instituição Parceira], "partner-team", level: 2)
    sec([c. Participantes das Instituições Associadas e Colaboradores], "collaborators", level: 2)
  }
  if has("bibliography") and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading[7. Bibliografia]
    render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt, hanging-indent: 1.25cm)
  }
  sec([Anexos], "appendix")
}
