#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let bare-app=[Appendix#metadata("oni-bare-appendix")]
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let field(key, d: "") = meta.at(key, default: d)
  let use(key) = slots.at(key, default: none)
  let front-title(title, listed: true) = {
    v(32mm)
    show heading: h => align(center, text(size: 25pt, weight: "regular", h.body))
    heading(level: 1, numbering: none, outlined: listed)[#title]
    v(14mm)
  }
  let front(title, content) = { pagebreak(weak: true); front-title(title); content }
  let add(title, key, personal: false) = {
    if (not personal or named) and use(key) != none { front(title, use(key)) }
  }
  let index(title, kind) = context {
    let target = figure.where(kind: kind)
    if query(target).any(f => f.outlined) {
      front(title, outline(title: none, target: target))
    }
  }
  let part(ch, title) = {
    pagebreak(weak: true)
    [#metadata(none) <kcl-part>]
    v(1fr)
    align(center, {
      block(text(size: 25pt, weight: "bold", [Part #ch]))
      v(17mm)
      { show heading.where(level: 1): h => block(text(size: 25pt, weight: "bold", h.body)); heading(level: 1, numbering: none)[#title] }
    })
    v(1.4fr)
    pagebreak(weak: true)
  }
  let chapter(h, use-parts: false) = {
    pagebreak(weak: true)
    if use-parts {
      context {
        if field("next_part") != "" and counter(heading).get().first() == field("next_part_chapter", d: 4) {
          part(if field("first_part") == "" { "I" } else { "II" }, field("next_part"))
        }
      }
    }
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    [#metadata((chapter: h.body,)) <kcl-chapter>]
    v(29mm)
    align(center, {
      block(text(weight: "regular", [#h.supplement #context counter(heading).display(h.numbering)]))
      if h.body!=[] and h.body!=bare-app{v(12mm);block(text(size:25pt,weight:"regular",h.body))}
    })
    v(17mm)
  }
  let target-number(f) = {
    let loc = f.location()
    let chapter = calc.max(1, counter(heading).at(loc).first())
    let n = counter(figure.where(kind: f.kind)).at(loc).first()
    let app = query(<thesis-appendix>).any(a => a.location().page() <= loc.page())
    numbering(if app { "A.1" } else { "1.1" }, chapter, n)
  }
  show outline.entry: it => {
    let f = it.element
    if f.func() == figure and f.kind in (image, table) {
      link(f.location(), it.indented(target-number(f), [#it.body() #box(width: 1fr, it.fill) #it.page()]))
    } else if f.func()==heading and f.body==bare-app {
      link(f.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
    } else { it }
  }
  show ref: r => context {
    let f = query(r.target).at(0, default: none)
    if r.form != "page" and f != none and f.func() == figure and f.kind in (image, table) and f.numbering != none {
      let name = if r.supplement == auto { f.supplement } else { r.supplement }
      link(f.location(), [#name #target-number(f)])
    } else { r }
  }
  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: 1in, numbering: none)
  set text(font: latin-serif.slice(2, 4) + latin-serif + zh-serif, lang: "en", region: "GB",
    size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 9.6pt, spacing: 9.6pt, justify: true, first-line-indent: 0pt)
  let by-chapter(n) = numbering("1.1", calc.max(1, counter(heading).get().first()), n)
  set figure(numbering: by-chapter)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set par(leading: 2pt, spacing: 2pt)
  show table: set text(size: 11pt)
  show table: set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show footnote.entry: set text(size: 10pt)
  align(center, {
    if field("logo") != "" { align(right, image("/" + field("logo"), width: 42mm)) }
    v(1.2fr)
    block(text(size: 25pt, weight: "bold", meta.title))
    v(4mm)
    if authors.len() > 0 { block(text(size: 17pt, weight: "bold", authors.join(", "))) }
    if named and field("supervisor") != "" { block(text(size: 17pt, field("supervisor"))) }
    v(5mm)
    [King’s College London \ Department of Informatics]
    v(5mm)
    [A dissertation submitted for the degree of \ #emph[Doctor of Philosophy]]
    if field("submission_date") != "" { v(5mm); block[#field("submission_date")] }
    v(1.4fr)
  })
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  add("Declaration", "declaration", personal: true)
  if named and use("dedication") != none {
    pagebreak(weak: true)
    v(48mm)
    align(center, pad(x: 39mm, use("dedication")))
  }
  let abstract = slots.at("abstract", default: slots.at("abstract-en", default: none))
  if abstract != none { front("Abstract", abstract) }
  add("Acknowledgements", "acknowledgements", personal: true)
  add("Acronyms", "symbols")
  add("List of Publications", "publications", personal: true)
  context if query(heading.where(outlined:true)).len()>0 {
    pagebreak(weak:true);front-title("Contents",listed:false);outline(title:none)
  }
  index("List of Figures", image)
  index("List of Tables", table)
  pagebreak(weak: true)
  set page(numbering: "1", number-align: center + bottom, header: context {
    let marks = query(<kcl-chapter>).filter(m => m.location().page() <= here().page())
    if marks.len() > 0 and marks.last().location().page() < here().page() and not query(<kcl-part>).any(m => m.location().page() == here().page()) {
      let mark = marks.last()
      let sections = query(heading.where(level: 2)).filter(h => h.location().page() <= here().page() and h.location().page() >= mark.location().page())
      let b = if sections.len() > 0 { emph(sections.last().body) } else { [] }
      [#mark.value.chapter #h(1fr) #b]
    }
  })
  counter(page).update(1)
  if field("first_part") != "" { part("I", field("first_part")) }
  {
    set heading(numbering: "1.1", supplement: [Chapter])
    show heading.where(level: 1): h => chapter(h, use-parts: true)
    set par(first-line-indent:17.5pt)
    show heading:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    slots.body
  }
  set page(header: none)
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    front("BIBLIOGRAPHY", render-bib(slots.bibliography, leading: 9.6pt, entry-spacing: 9.6pt))
  }
  if use("appendix") != none {
    pagebreak(weak: true)
    [#metadata(none) <thesis-appendix>]
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    set figure(numbering: n => numbering("A.1", calc.max(1, counter(heading).get().first()), n))
    show heading.where(level: 1): chapter
    set par(first-line-indent:17.5pt)
    show heading:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    let app=use("appendix")
    let xs=if app.func()==[].func(){app.children}else{(app,)}
    let first=xs.position(x=>x.func()==heading and x.depth==1)
    if first==none{heading(level:1,bare-app);app}
    else if first==0{app}
    else{
      let prefix=xs.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      xs.at(first);prefix.join();xs.slice(first + 1).join()
    }
  }
}
