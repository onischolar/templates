#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let print = get("edition") == "print"
  let doctoral = get("document_kind") == "dissertation"
  let kind = if doctoral { [Thèse] } else { [Mémoire] }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","introduction","conclusion").any(k => has(at(k)))
  set page(paper: "us-letter", margin: (left: 40mm, right: 25mm, top: 25mm, bottom: 25mm))
  set text(font: latin-serif, size: 12pt, lang: "fr", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 6pt, spacing: 8pt, first-line-indent: 0pt, justify: true)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(width: 100%, above: 22pt, below: 10pt, sticky: true)
  show heading.where(level: 1): set align(center)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show figure.caption: set align(center)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure(supplement: [Tableau])
  show figure.where(kind: image): set figure(supplement: [Figure])
  set table(align: left + top)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  if work and print { v(1pt, weak: false); pagebreak() }
  counter(page).update(1)
  align(center, block(width: 100%, {
    text(weight: "bold", upper(meta.title))
    if has(get("subtitle")) { parbreak(); get("subtitle") }
    v(1fr)
    kind
    if has(get("degree")) { parbreak(); [présenté#if doctoral { [e] } en vue de l’obtention du grade de #get("degree")] }
    if has(name) { v(1fr); [par #name] }
    v(1fr)
    if has(get("department")) { get("department"); parbreak() }
    if has(get("faculty")) { get("faculty"); parbreak() }
    [Université de Moncton]
    if has(get("date")) { parbreak(); get("date") }
  }))
  [#metadata(none) <moncton-title>]
  if work {
    pagebreak(weak: true)
    set page(numbering: "i", footer: none, header: context align(right, counter(page).display("i")), header-ascent: 50%)
    set heading(numbering: none, outlined: true)
    let front(t,b,listed:true) = {
      pagebreak(weak:true)
      heading(level:1, numbering:none, outlined:listed,t)
      b
    }
    if has(get("committee")) or has(get("advisor")) {
      front([Composition du jury], {
        if has(get("advisor")) { [#get("advisor"), direction de recherche]; parbreak() }
        for m in get("committee").split(";").filter(s => s != "") { m; parbreak() }
      }, listed: false)
    }
    for (t,k) in (([Dédicace],"dedication"),([Remerciements],"acknowledgements"),([Sommaire],"abstract")) {
      if has(at(k)) { front(t, at(k)) }
    }
    front([Table des matières], {
      grid(columns: (1fr, auto), gutter: 8pt, link(<moncton-title>, [Page de titre #box(width: 1fr, repeat[.])]), [i])
      outline(title:none, depth:3)
    }, listed:false)
    context {
      for (t,k) in (([Liste des tableaux],table),([Liste des figures],image)) {
        if query(figure.where(kind:k)).len()>0 { front(t, outline(title:none,target:figure.where(kind:k))) }
      }
    }
    if has(at("abbreviations")) { front([Liste des abréviations et des symboles], at("abbreviations")) }
    pagebreak(weak:true)
    counter(page).update(1)
    metadata("moncton-body")
    set page(numbering:"1", header:context {
      if counter(page).get().first() != 1 { align(right,counter(page).display("1")) }
    })
    set par(first-line-indent: (amount: 10mm, all:true))
    if has(at("introduction")) { heading(level:1,numbering:none,[Introduction]); at("introduction") }
    set heading(numbering:"1.1.1")
    show heading.where(level:1): h => {
      pagebreak(weak:true)
      align(center, block(width:100%, h))
    }
    at("body")
    if has(at("conclusion")) { heading(level:1,numbering:none,[Conclusion]); at("conclusion") }
    if has(at("bibliography")) or has(at("bib_manual")) {
      heading(level:1,numbering:none,[Références])
      if has(at("bibliography")) { render-bib(at("bibliography"), hanging-indent:10mm,leading:6pt,entry-spacing:6pt) } else { at("bib_manual") }
    }
    if has(at("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show heading.where(level:1): set heading(supplement: [Annexe])
      at("appendix")
    }
    if print {
      set page(numbering:none,header:none)
      pagebreak(weak:true)
      v(1pt,weak:false)
    }
  }
}
