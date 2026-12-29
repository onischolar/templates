#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let keyword-notice(en,zh,tw)=block(width:100%,above:6pt,text(style:"italic",if meta.at("lang",default:"en-US") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}))
  let keyword-values=(meta.keywords_list+meta.keywords_en_list).dedup()
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file",)
  let named = not meta.is_blind and (mode in ("complete","title-page","cover-letter","manuscript"))
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  let mark(n) = str(n + 1)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 2.5cm, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 11pt, lang: "en", region: "GB", top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 14.3pt, spacing: 14.3pt)
  set text(hyphenate: false)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 21pt, below: 14.3pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set footnote(numbering: "a")
  show table.cell: set par(first-line-indent: 0pt, leading: 14.3pt, spacing: 14.3pt)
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
        if has(a.at("orcid", default: "")) { [, ORCID: #a.orcid] }
        parbreak()
      }
    }
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      section("correspondence", [Correspondence])
    }
    if keyword-values.len() > 0 { [*Keywords:* #keyword-values.join("; ")]; parbreak() }
    if has(g("word_count")) { [*Word count:* #g("word_count")]; parbreak() }
    if named {
      section("reflexivity", [Reflexivity statement])
      section("ethics", [Ethical approval])
      section("acknowledgements", [Acknowledgements])
      section("funding", [Funding])
      section("competing-interests", [Conflicts of interest])
      section("author-contributions", [Author contributions])
    }
  }
  let print-abstract() = section("abstract", [Abstract])
  let method-notes(level: 2) = {
    section("consent", [Informed consent], level: level)
    section("ai-disclosure", [AI disclosure], level: level)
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
    section("limitations", [Limitations], level: 2)
    section("conclusions", [Conclusion])
    section("data-availability", [Data availability])
  }
  let refs(header: true, fresh: false) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 11pt, leading: 14.3pt, entry-spacing: 14.3pt) }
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
  let capture-art(body, source-only: false, tables:true, table-end:false) = {
    show figure: f => context {
      let p = oni-parts(f)
      if f.kind not in (image, table) or (f.kind==table and not tables and not source-only) { if not source-only {f} }
      else {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind: f.kind, body: if p==none {f.body}else{p.body}, title: if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title}, translated: if p==none {none}else{p.translated}, note: if p==none {none}else{p.note}, alt: if p==none {none}else{p.body.at("alt",default:none)}, n: n, numbering: f.numbering, supplement: f.supplement))<oni-submission-art>])
        if not source-only {
          block(width: 100%, above: 6pt, below: 6pt)[
            #if f.kind == table and table-end {[Table #n appears after References.]} else { [#if f.kind == table {[Table]} else {[Figure]} #n is submitted separately. Select Export mode → Separate #if f.kind==table {[tables]}else{[figures]}.] }
          ]
        }
      }
    }
    show table: t => if not tables and not source-only {t} else {
      pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, alt: none, n: none, numbering: none, supplement: [Table]))<oni-submission-art>#if not source-only {block(above:6pt,below:6pt)[#if table-end {[Unnumbered table appears after References.]}else{[Unnumbered table is submitted separately. Select Export mode → Separate tables.]}]}])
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
  let print-deferred(kind:none, legends:false) = context {
    for (i,item) in query(<oni-submission-art>).map(m=>m.value).filter(v=>kind==none or v.kind==kind).enumerate() {
      let only-legend=legends and item.kind==image
      let caption = if item.n != none {block(width:100%,above:8pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])}
      if not only-legend and (mode not in ("figures-file","tables-file","artwork") or i>0) {pagebreak(weak:true)}
      if only-legend {caption} else if item.kind==table {caption;item.body} else {align(center,item.body);caption}
      if item.kind==image {alt-line(item.body,item.title)}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}

    }
  }
  if mode == "title-page" { if named { title-page() } }
  else if mode == "cover-letter" { cover-file() }
  else if mode == "supplement" { supplement-file() }
  else if mode == "figures-file" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    capture-art(print-body(),source-only:true)
    print-deferred(kind:image)
    section("figures", [Figures])
  }
  else if mode == "tables-file" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    capture-art(print-body(),source-only:true)
    print-deferred(kind:table)
    section("tables", [Tables])
  }
  else {
    if named { title-page() }
    else { title-line() }
    if has(s("abstract")) { pagebreak(weak: true); print-abstract() }
    if has(s("key-messages")) { pagebreak(weak: true); section("key-messages", [Key Messages]) }
    if ("body", "introduction", "methods", "results", "discussion", "limitations", "conclusions", "consent", "ai-disclosure", "data-availability").any(k => has(s(k))) {
      pagebreak(weak: true)
      if mode == "manuscript" {capture-art(print-body())} else {print-body()}
    }
    refs(fresh: true)
    if mode == "manuscript" {
      if has(s("figures")) {[Figures are supplied separately. Select Export mode → Separate figures.]}
      if has(s("tables")) { capture-art(s("tables"),source-only:true); [Tables are submitted separately.] }
      capture-art(s("figures"),source-only:true)
      print-deferred(kind:image,legends:true)
      section("figure-legends",[Figure legends])
      if supplied { [Supporting information is submitted separately. Choose Export mode → Supplementary material. For independently numbered references, create a separate supplement manuscript.] }
    } else {
      section("tables", [Tables], fresh: true)
      section("figure-legends", [Figure legends], fresh: true)
      section("figures", [Figures], fresh: true)
      if supplied { pagebreak(weak: true); supplement-content() }
      if named and has(s("cover-letter")) { section("cover-letter", [Cover letter], fresh: true) }
    }
  }
  if mode=="manuscript" and keyword-values.len()>0 {keyword-notice("Keywords belong to the separate title page. Select “Title page” to export them.","关键词属于独立题名页，请选择“题名页”导出。","關鍵詞屬於獨立題名頁，請選擇「題名頁」匯出。")}
}
