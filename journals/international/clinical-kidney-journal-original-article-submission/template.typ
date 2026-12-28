#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("competing-interests", meta.at("anonymous_competing_interests", default: "")), ("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  let mark(n) = numbering("a", n + 1)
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
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let section(k, title, fresh: false, level: 1) = {
    if has(s(k)) {
      if fresh { pagebreak(weak: true) }
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(numbering: none, level: level, title) }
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
      if has(s("correspondence")) { s("correspondence"); parbreak() }
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs {
        if has(s(k)) { [*#title:* #s(k)]; parbreak() }
      }
    }
    if ("key-learning-known", "key-learning-adds", "key-learning-impact").any(k => has(s(k))) {
      heading(numbering: none)[Key learning points]
      section("key-learning-known", [What was known])
      section("key-learning-adds", [This study adds])
      section("key-learning-impact", [Potential impact])
    }
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.sorted(key:x=>lower(x)).join("; ")]) }
  }
  let print-body() = {
    section("introduction", [Introduction])
    let method-notes(level: 2) = {
      section("ethics", [Ethical approval], level: level)
      section("ai-disclosure", [Declaration of generative AI use], level: level)
    }
    let body = s("body")
    let method-titles = ([Methods], [METHODS], [Material and Methods], [Material and methods], [Materials and Methods], [Materials and methods], [Patients and Methods], [Patients and methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    section("methods", [Materials and Methods])
    if has(s("methods")) { method-notes() }
    section("results", [Results])
    if has(body) {
      if in-body and not has(s("methods")) {
        let method-level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if method-level != none and el.func() == heading and el.depth <= method-level and not inserted {
            method-notes(level: method-level + 1)
            inserted = true
          }
          el
          if is-method(el) and method-level == none { method-level = el.depth }
        }
        if method-level != none and not inserted { method-notes(level: method-level + 1) }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    if named { section("acknowledgements", [Acknowledgements]); section("funding", [Funding]); section("author-contributions", [Author contributions]) }
    section("data-availability", [Data availability])
    section("competing-interests", [Conflict of interest])
  }
  let refs(fresh: false, header: true) = {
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
    show figure.where(kind: image): set figure(numbering: "S1")
    show figure.where(kind: table): set figure(numbering: "S1")
    section("appendix", [Supplementary material])
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
  }
  let image-legend(f) = context {
    let p = oni-parts(f)
    if p == none { [Image supplied separately. Choose Export mode → Full preview to view it.] }
    else {
      block(width: 100%, above: 8pt, below: 8pt, {
        set align(left)
        if p.number != none { p.number; [. ] }
        if p.title != none { p.title } else { [Image supplied separately] }
        parbreak()
        alt-line(meaningful-alt(p.body,p.title))
        if p.note != none { parbreak(); p.note }
        parbreak()
        text(style: "italic", [Original image is supplied separately. Choose Export mode → Full preview to view it.])
      })
    }
  }
  let capture-table(f,notice:false)=context {
    let p=oni-parts(f)
    if p!=none {pdf.artifact([#metadata((body:p.body,title:p.title,number:p.number,translated:p.translated,note:p.note,footnotes:p.footnotes))<alt-art>])}
    if notice {pdf.artifact([#f.supplement #f.counter.display(f.numbering) follows the references.])}
  }
  let capture-bare(t,notice:false)={
    pdf.artifact([#metadata((body:t,title:none,number:none,translated:none,note:none,footnotes:none))<alt-art>])
    if notice {pdf.artifact([Table follows the references.])}
  }
  let replay-art(kind)=context for (i,p) in query(<alt-art>).map(x=>x.value).enumerate() {
    if i>0 or mode=="manuscript" {pagebreak(weak:true)}
    if kind==table {if p.number!=none {block(width:100%,sticky:true,below:5pt)[#p.number. #p.title]};p.body}else{
      align(center,p.body)
      block(width:100%,[#p.number. #p.title])
      alt-line(meaningful-alt(p.body,p.title))
    }
    if p.translated!=none {p.translated}
    if p.note!=none {p.note}
    p.footnotes
  }
  let figures-file(kind:image)={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): none
      show table:t=>if kind==table {capture-bare(t)}
      show figure.where(kind:table):f=>if kind==table {capture-table(f)}
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<alt-hidden-note>])}
      show figure.where(kind:image):set figure(alt:"Artwork collected for the separate file.")
      show figure.where(kind:image):f=>context if kind==image {
        let p=oni-parts(f)
        if p!=none {pdf.artifact([#metadata((body:p.body,title:p.title,number:p.number,translated:p.translated,note:p.note,footnotes:p.footnotes))<alt-art>])}
      }
      pdf.artifact({for k in ("introduction","methods","results","body","discussion","conclusions",if kind==table {"tables"}else{"figures"}) {slots.at(k,default:[])}})
    }
    replay-art(kind)
  }
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<alt-hidden-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "supplement" {
    title-line()
    if supplied { supplement-content() }
    else {
      if has(s("body")) { s("body"); parbreak() }
      section("tables", [Tables])
      section("figures", [Figures])
    }
    refs(header: not has(s("supplementary-references")))
  } else if mode == "figures-file" {
    figures-file()
  } else if mode == "tables-file" {
    figures-file(kind:table)
  } else {
    title-page()
    if ("abstract", "abstract-background", "abstract-methods", "abstract-results", "abstract-conclusions", "key-learning-known", "key-learning-adds", "key-learning-impact").any(k => has(s(k))) or meta.keywords_list.len() > 0 {
      pagebreak(weak: true)
      print-abstract()
    }
    if ("body", "introduction", "methods", "results", "discussion", "conclusions", "acknowledgements", "funding", "ethics", "competing-interests", "data-availability", "author-contributions", "ai-disclosure", "tables").any(k => has(s(k))) {
      pagebreak(weak: true)
      if mode == "manuscript" {
        show figure.where(kind: image): set figure(alt: "Caption for image supplied separately.")
        show figure.where(kind: image): f => image-legend(f)
        show figure.where(kind:table):f=>capture-table(f,notice:true)
        show table:t=>capture-bare(t,notice:true)
        print-body()
        s("tables")
      } else { print-body() }
    }
    refs(fresh: true)
    if mode == "manuscript" {
      replay-art(table)
      section("figure-legends", [Figure legends], fresh: true)
      if has(s("figures")) {
        pagebreak(weak: true)
        show figure.where(kind: image): set figure(alt: "Caption for image supplied separately.")
        show figure.where(kind: image): f => image-legend(f)
        section("figures", [Figure captions and alt text])
      }
      if supplied { block(width: 100%, above: 10pt, [Supporting information is submitted separately. Choose Export mode → Supplementary material. For an independently numbered reference list, create a separate supplement manuscript.]) }
    } else {
      for (k,label) in (("tables",[Tables]),("figure-legends",[Figure legends]),("figures",[Figures])) {section(k,label,fresh:true)}
      if supplied { pagebreak(weak: true); supplement-content() }
    }
  }
}
