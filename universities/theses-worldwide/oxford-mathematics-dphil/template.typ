#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let bare-app=[Appendix#metadata("oni-bare-appendix")]
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let field(key, d: "") = meta.at(key, default: d)
  let use(key) = slots.at(key, default: none)
  let top = 31mm
  let bottom-margin = 37mm
  let margin = if field("bound_twoside", d: false) {
    (inside: 34mm, outside: 24mm, top: top, bottom: bottom-margin)
  } else { (left: 34mm, right: 24mm, top: top, bottom: bottom-margin) }
  let front(title, content, narrow: true) = {
    pagebreak(weak: true)
    v(15mm)
    align(center, text(size: 17pt, weight: "bold", title))
    v(5mm)
    if narrow { pad(x: 10mm, content) } else { content }
  }
  let chapter-look = h => {
    let n = context counter(heading).display(h.numbering)
    set par(leading: 8pt, spacing: 8pt)
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    v(16mm)
    block(text(size: 20pt, weight: "bold", [#h.supplement #n]))
    if h.body!=[] and h.body!=bare-app{v(8mm);block(text(size:25pt,weight:"bold",h.body))}
    v(9mm)
  }
  let index(title, kind) = context {
    let target = figure.where(kind: kind)
    if query(target).any(f => f.outlined) {
      pagebreak(weak: true)
      outline(title: title, target: target)
    }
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
  set page(paper: "a4", binding: left, margin: margin, numbering: none)
  set text(font: latin-serif.slice(4, 5) + latin-serif + zh-serif, size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8mm - 12pt, spacing: 8mm - 12pt, justify: true, first-line-indent: 1.5em)
  show quote.where(block: true): set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
  set figure(numbering: n => numbering("1.1", calc.max(1, counter(heading).get().first()), n))
  show table: set text(size: 11pt)
  show table: set par(justify: false, first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 1pt, spacing: 1pt, first-line-indent: 0pt)
  align(center, {
    set par(justify: false, first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
    v(1fr)
    block(text(size: 25pt, weight: "bold", meta.title))
    if field("logo") != "" {
      v(32mm)
      image("/" + field("logo"), width: 32mm)
      v(20mm)
    } else { v(24mm) }
    if authors.len() > 0 { block(text(size: 17pt, authors.join(", "))) }
    if named and field("college") != "" { block(text(size: 14pt, field("college"))) }
    block(text(size: 14pt, [University of Oxford]))
    v(23mm)
    [A thesis submitted for the degree of]
    parbreak()
    emph([Doctor of Philosophy])
    if field("submission_date") != "" { parbreak(); field("submission_date") }
    v(1fr)
  })
  if named and use("dedication") != none {
    pagebreak(weak: true)
    v(20mm)
    align(center, use("dedication"))
  }
  if named and use("acknowledgements") != none { front("Acknowledgements", use("acknowledgements")) }
  if named and use("statement-of-originality") != none { front("Statement of Originality", use("statement-of-originality")) }
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  {
    set par(leading: 3pt, spacing: 3pt, first-line-indent: 0pt)
    context if query(heading.where(outlined:true)).len()>0 {outline(title:[Contents])}
    if field("lists", d: true) {
      index([List of Figures], image)
      index([List of Tables], table)
    }
  }
  let abstract = slots.at("abstract", default: slots.at("abstract-en", default: none))
  if abstract != none { front("Abstract", abstract) }
  pagebreak(weak: true)
  set page(numbering: "1", number-align: center + bottom)
  counter(page).update(1)
  {
    set heading(numbering: "1.1", supplement: [Chapter])
    show heading.where(level: 1): chapter-look
    slots.body
  }
  if use("appendix") != none {
    pagebreak(weak: true)
    [#metadata(none) <thesis-appendix>]
    counter(heading).update(0)
    set heading(numbering: "A.1", supplement: [Appendix])
    set figure(numbering: n => numbering("A.1", calc.max(1, counter(heading).get().first()), n))
    show heading.where(level: 1): chapter-look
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
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    pagebreak(weak: true)
    heading(numbering: none)[Bibliography]
    render-bib(slots.bibliography, leading: 2pt, entry-spacing: 6pt)
  }
}
