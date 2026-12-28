#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode=g("document_mode", d: "manuscript")
  let standalone = mode=="figures-file"
  let named = not meta.is_blind and mode in ("complete","title-page","cover-letter","manuscript")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  let mark(n) = str(n + 1)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if standalone
  show footnote.entry: entry=>if standalone {[]}else{entry}
  let art-body(item)={
    if not standalone {item.body;return}
    let serial=counter("art-note")
    serial.update(0)
    show footnote: f=>context {
      serial.step()
      context {
        let n=serial.get().first()
        [#metadata((key:item.origin,n:n,body:f.body))<art-note>#super(str(n))]
      }
    }
    item.body
    context {
      for n in query(<art-note>).map(x=>x.value).filter(x=>x.key==item.origin){
        block([#super(str(n.n)) #n.body])
      }
    }
  }
  let capture-art(body, source-only: false) = {
    show figure: f => context {
      let p = oni-parts(f)
      if f.kind not in (image, table) { if not source-only {f} }
      else {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((origin:f.location(),kind: f.kind, body: if p==none {f.body}else{p.body}, title: if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title}, translated: if p==none {none}else{p.translated}, note: if p==none {none}else{p.note}, n: n, numbering: f.numbering, supplement: f.supplement))<oni-submission-art>])
        if not source-only {
          block(width: 100%, above: 6pt, below: 6pt)[
            #if f.kind == table {[Insert Table #n here. See the table after References.]} else {[Insert Figure #n here. Submit the original using Figure proof under Export mode.]}
          ]
        }
      }
    }
    show table: t => {
      pdf.artifact([#metadata((origin:t.location(),kind: table, body: t, title: none, translated: none, note: none, n: none, numbering: none, supplement: [Table]))<oni-submission-art>#if not source-only {block(above:6pt,below:6pt)[Insert unnumbered table here. Its contents appear after References; add a caption if needed.]}])
    }
    if source-only {
      show selector(text).or(raw).or(quote):none
      show heading: none
      show ref: none
      show math.equation: none
      show footnote: f => context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show list: none
      show enum: none
      show parbreak: none
      pdf.artifact(body)
    } else {body}
  }
  let print-deferred(kind, show-body: true) = context {
    let entries=query(<oni-submission-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,item) in entries.enumerate(){
      let caption=if item.n!=none{block(width:100%,above:8pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}])}
      if show-body {
        if mode not in ("artwork","figures-file") or i>0 or (mode=="artwork" and kind==image and query(<oni-submission-art>).any(m=>m.value.kind==table)){pagebreak(weak:true)}
        if kind==table{caption;art-body(item)}else{align(center,art-body(item));caption}
      }else{caption}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
    }
  }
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
      let degrees = str(g("author_degrees")).split(regex(";\\s*"))
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if has(degree) { [, #degree] }
          let marks = units(a).map(u => mark(orgs.position(x => x == u)))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(mark(i)) #u]) }
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
    }
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      if has(g("correspondence_phone")) { [*Telephone:* #g("correspondence_phone")]; parbreak() }
      section("correspondence", [Correspondence])
    }
    if named {
      section("present-address", [Present address])
      section("acknowledgements", [Acknowledgments])
      section("author-contributions", [Author contributions])
      heading(numbering:none,outlined:false)[Statements and Declarations]
      for (k,l) in (("ethics",[Ethical considerations]),("consent-participate",[Consent to participate]),("consent-publication",[Consent for publication]),("competing-interests",[Declaration of conflicting interest]),("funding",[Funding]),("data-availability",[Data availability])) {
        heading(level:2,numbering:none,outlined:false,l)
        if has(s(k)) { s(k) }
        else { [Not applicable] }
        parbreak()
      }
      section("ai-disclosure", [AI disclosure], level: 2)
    }
    if meta.keywords_list.len() > 0 { [*Keywords:* #meta.keywords_list.join("; ")]; parbreak() }
  }
  let print-abstract() = {
    if has(s("abstract")) or has(s("abstract-trial-registration")) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      if has(s("abstract-trial-registration")) { [*Trial registration:* #s("abstract-trial-registration")]; parbreak() }
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let method-notes(level: 2) = {
    if has(g("irb_review_note")) {
      heading(numbering: none, level: level)[Ethical approval]
      g("irb_review_note")
      parbreak()
    } else if named { section("ethics", [Ethical approval], level: level) }
  }
  let print-body() = {
    let body = s("body")
    let method-titles = ([Methods], [METHODS], [Materials and Methods], [Materials and methods], [Material and Methods], [Patients and Methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    section("introduction", [Introduction])
    section("methods", [Methods])
    if has(s("methods")) { method-notes() }
    section("results", [Results])
    if has(body) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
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
    set heading(numbering: "A.1")
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(supplement: [Supplementary Figure], numbering: "1")
    show figure.where(kind: table): set figure(supplement: [Supplementary Table], numbering: "1")
    section("appendix", [Supplementary material])
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
  }
  let supplement-file() = {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      section("figures", [Figures])
      section("tables", [Tables])
    }
    refs(header: not has(s("supplementary-references")))
  }
  let cover-file() = if named { title-line(); section("cover-letter", [Cover letter]) }
  if mode == "title-page" { title-page() }
  else if mode == "cover-letter" { cover-file() }
  else if mode == "supplement" { supplement-file() }
  else if mode == "figures-file" {
    heading(numbering:none)[Figures]
    capture-art(print-body(),source-only:true)
    print-deferred(image)
    section("figures",[Figures])
  }
  else {
    if mode == "complete" and named { title-page(); pagebreak(weak: true) }
    title-line()
    if named and mode!="complete"{for a in authors{block(a.name);let u=a.affiliation_list.map(v=>v.at("name",default:"")).filter(has);if u.len()>0{block(u.join("; "))}}}
    print-abstract()
    capture-art(print-body())
    refs(fresh: true)
    print-deferred(table)
    section("tables",[Tables])
    print-deferred(image,show-body:mode=="complete")
    section("figure-legends",[Figure legends])
    if mode=="complete"{section("figures",[Figures])}
    else if has(s("figures")){block(above:8pt)[Figures are submitted separately. Select Figure proof under Export mode.]}
    if supplied {
      if mode == "complete" { pagebreak(weak: true); supplement-content() }
      else { [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a new supplement manuscript.] }
    }
    if named and has(s("cover-letter")) { section("cover-letter", [Cover letter], fresh: true) }
  }
}
