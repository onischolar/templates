#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(if meta.is_blind and k in ("ai-disclosure","ethics","data-availability") {k + "-blind"} else {k}, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 0.85em, bottom-edge: 0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  show table.cell: set footnote(numbering: "*")
  show figure.caption: set footnote(numbering: "*")
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let section(k, title, fresh: false, level: 1) = {
    if has(s(k)) {
      if fresh { pagebreak(weak: true) }
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(level: level, numbering: none, title) }
      item
      parbreak()
    }
  }
  let title-line() = {
    if has(meta.title) { block(width: 100%, below: 16pt, sticky: true, text(size: 14pt, weight: "bold", meta.title)) }
  }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => str(orgs.position(x => x == u)+1))
          if marks.len() > 0 { super(marks.join(",")) }
          if has(a.at("orcid", default: "")) {
            let url = if a.orcid.starts-with("https://") { a.orcid } else { "https://orcid.org/" + a.orcid }
            [ (#link(url, url))]
          }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(str(i+1)) #u]) }
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) or has(s("abstract-trial-registration")) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs {
        if has(s(k)) { [*#title:* #s(k)]; parbreak() }
      }
      if has(s("abstract-trial-registration")) { [*Registration:* #s("abstract-trial-registration")]; parbreak() }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let paragraphs(c, artwork:false) = {
    if not has(c) { return () }
    let out = ([],)
    for el in c.at("children", default: (c,)) {
      if el.func() == parbreak { out.push([]) }
      else if artwork and (el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())) {out+=(el,[])}
      else { out.at(-1) += el }
    }
    out.filter(c=>c!=[])
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let label-text(c) = {
    if c == [ ] { return " " }
    if c.has("text") { return c.text }
    if c.has("children") { return c.children.map(label-text).join("") }
    if c.has("body") { return label-text(c.body) }
    ""
  }
  let legend-number(c) = {
    let m = label-text(c).match(regex("^\\s*(?:Figure|Fig\\.)\\s+([0-9]+)[.:]"))
    if m != none { int(m.captures.first()) } else { none }
  }
  let record-position(f, k, i) = context {
    let n = counter(figure.where(kind:f.kind)).at(f.location()).first()
    let p = if mode=="figures-file" and f.kind==image {oni-parts(f)} else {none}
    if f.has("label") or p!=none {
      pdf.artifact([#metadata((key:k,index:i,target:f.at("label",default:none),kind:f.kind,number:n,parts:p,supplement:f.supplement))<jogh-artwork-position>])
    }
    if mode!="figures-file" { f }
  }
  let place-art(k, i, c) = {
    show figure: f => record-position(f,k,i)
    c
    parbreak()
  }
  let print-narrative() = context {
    let keys = ("tables", "figures", "figure-legends")
    let art = keys.map(k=>paragraphs(s(k),artwork:k!="figure-legends").enumerate().map(((i,c))=>(key:k,index:i,body:c))).flatten()
    let positions = query(<jogh-artwork-position>).map(m=>m.value)
    let visited = ()
    let sections = (("introduction",[Background]), ("methods",[Methods]), ("results",[Results]), ("body",none), ("discussion",[Discussion]), ("conclusions",[Conclusions]))
    for (k, title) in sections {
      if has(s(k)) {
        let item = s(k)
        let pieces = item.at("children", default: (item,))
        if title != none and not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(numbering:none,title) }
        for paragraph in paragraphs(item) {
          {show figure:f=>record-position(f,"body",0);paragraph}
          parbreak()
          let cites = references(paragraph)
          for chunk in art {
            let token = (chunk.key,chunk.index)
            let matched = positions.any(m => (m.key,m.index)==token and m.target in cites and positions.filter(v=>v.target==m.target).len()==1)
            if chunk.key == "figure-legends" {
              let explicit = legend-number(chunk.body)
              let figures = positions.filter(m=>m.kind==image and m.number==explicit)
              matched = matched or references(chunk.body).any(t=>t in cites and positions.filter(v=>v.target==t).len()==1)
              if explicit != none and figures.len()==1 { matched = matched or (figures.first().target in cites and positions.filter(v=>v.target==figures.first().target).len()==1) }
            }
            if matched and token not in visited {
              place-art(chunk.key,chunk.index,chunk.body)
              visited.push(token)
            }
          }
        }
      }
    }
    for chunk in art {
      if (chunk.key,chunk.index) not in visited { place-art(chunk.key,chunk.index,chunk.body) }
    }
  }
  let figure-proof() = {
    set footnote.entry(separator:none)
    show footnote.entry:entry=>context{
      if not query(<jogh-source-footnote>).any(m=>m.value==entry.note.location()){entry}
    }
    title-line()
    context {
      for (i,m) in query(<jogh-artwork-position>).map(m=>m.value).filter(m=>m.parts!=none).enumerate() {
        let a=m.parts
        if i>0 {pagebreak(weak:true)}
        align(center,a.body)
        if a.title!=none {block(width:100%,[#m.supplement #m.number. #a.title])}
        if a.translated!=none {block(a.translated)}
        if a.note!=none {block(a.note)}
        if a.footnotes!=none {a.footnotes}
      }
    }
    {
      show table:none
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jogh-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(print-narrative())
    }
  }
  let print-body() = {
    print-narrative()
    section("ethics", [Ethics statement])
    section("data-availability", [Data availability])
    if named {
      section("funding", [Funding])
      section("author-contributions", [Authorship contributions])
    }
    section(if named{"competing-interests"}else{"anonymous-competing-interests"}, [Disclosure of Interest])
    if named { section("acknowledgements", [Acknowledgements]) }
    section("disclaimer", [Disclaimer])
    section("ai-disclosure", [AI disclosure])
    if named and (authors.any(a => a.at("corresponding", default: false)) or has(s("correspondence")) or has(g("correspondence_address"))) {
      heading(numbering: none)[Correspondence]
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        a.name
        parbreak()
        for u in units(a) { u; parbreak() }
        if has(a.at("email", default: "")) { link("mailto:" + a.email, a.email); parbreak() }
      }
      if has(g("correspondence_address")) { g("correspondence_address"); parbreak() }
      if has(s("correspondence")) { s("correspondence"); parbreak() }
    }
  }
  let refs(header: true, fresh: false) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let supplied = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "S1.1")
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(supplement: [Figure], numbering: "S1")
    show figure.where(kind: table): set figure(supplement: [Table], numbering: "S1")
    section("appendix", [Appendix S1])
    section("supplementary", [Text S1])
    section("supplementary-references", [Supplementary references])
  }
  if mode == "title-page" {
    title-page()
    print-abstract()
  } else if mode == "cover-letter" { if named { title-line(); section("cover-letter", [Cover letter]) } }
  else if mode == "supplement" {
    title-line()
    supplement-content()
    refs(header: not has(s("supplementary-references")))
  }
  else if mode == "figures-file" { figure-proof() }
  else {
    title-page()
    print-abstract()
    if has(s("body")) or ("introduction", "methods", "results", "discussion", "conclusions").any(k => has(s(k))) { pagebreak(weak: true) }
    print-body()
    refs(fresh: true)
    if supplied {
      if mode == "complete" { pagebreak(weak: true); supplement-content() }
      else { [Supplementary material is uploaded as one separate PDF. For independent reference numbering, create a separate supplement manuscript.] }
    }
    if named and has(s("cover-letter")) {
      if mode == "complete" { section("cover-letter", [Cover letter], fresh: true) }
      else { [Cover letter is submitted separately.] }
    }
  }
}
