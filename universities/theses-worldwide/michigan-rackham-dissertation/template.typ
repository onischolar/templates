#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let bare-app=[Appendix#metadata("oni-bare-appendix")]
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let tight(c) = {
    set par(leading: 0pt, spacing: 0pt, first-line-indent: 0pt)
    c
  }
  let next() = pagebreak(weak: true)
  let start() = { next(); v(1in) }
  let part(t, c, listed: true) = {
    start()
    align(center, heading(numbering: none, outlined: listed)[#t])
    c
  }
  let opt(t, k, tight-mode: false) = {
    if k in slots { part(t, if tight-mode { tight(s(k)) } else { s(k) }) }
  }
  let media(t, k) = context {
    let target = figure.where(kind: k)
    if query(target).filter(x => x.outlined).len() > 1 {
      part(t, tight(outline(title: none, target: target)))
    }
  }
  show outline.entry: e=>if e.element.func()==heading and e.element.body==bare-app { link(e.element.location(), e.indented(e.prefix(), [#text(" ")#box(width:1fr,e.fill) #text("\u{2060}")#e.page()])) } else { e }
  let app-heading = heading.where(supplement: [Appendix]).and(heading.where(level: 1))
  let degree = if g("degree_name") == "" { "Doctor of Philosophy" } else { g("degree_name") }
  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: 1in, numbering: none, number-align: center + bottom, footer-descent: 6pt)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 1em, bottom-edge: 0pt, fill: black)
  set par(leading: 6pt, spacing: 6pt)
  show heading: set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 12pt, weight: "bold")
  show link: x => {
    if repr(x.dest).starts-with("\"http") { underline(text(fill: rgb("#0000ee"), x)) } else { x }
  }
  show list: x => tight(x)
  show enum: x => tight(x)
  show terms: x => tight(x)
  show table: x => tight(x)
  show figure.caption: x => tight(text(size: 11pt, x))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "illustration"): set figure(supplement: [Illustration])
  // Ordinary Markdown image descriptions become captions upstream. Use their
  // author-supplied words as alternative descriptions when the image has none.
  let plain(c) = if c.has("text") { c.text } else if c.has("children") {
    c.children.map(plain).join()
  } else if c.has("body") { plain(c.body) } else { "" }
  show figure.where(kind: image).or(figure.where(kind: "illustration")): f => {
    let alt = if f.caption == none { "" } else { plain(f.caption.body) }
    if alt != "" and f.alt == none {
      show image.where(alt: none): set image(alt: alt)
      f
    } else { f }
  }
  show math.equation: set text(size: 12pt)
  show footnote.entry: x => tight(text(size: 10pt, x))
  set footnote.entry(gap: 10pt)

  v(1.5in)
  align(center, {
    block(meta.title)
    v(12pt)
    if named and names.len() > 0 {
      block[by]
      block(names.join(", "))
    }
    v(22pt)
    let opening = "A dissertation submitted in partial fulfillment"
    stack(dir: ttb, spacing: 3pt,
      opening, [of the requirements for the degree of], degree,
      if g("program_name") != "" { [(#g("program_name"))] } else { [] },
      [in The University of Michigan], g("conferral_year"))
  })
  if named and "committee" in slots {
    v(20pt)
    block[Doctoral Committee:]
    pad(left: 18pt, tight(s("committee")))
  }
  if named and "frontispiece" in slots {
    start()
    align(center, s("frontispiece"))
  }
  if named and (names.len() > 0 or ("legal_name","umich_email","orcid").any(k => g(k) != "")) {
    start()
    align(center, {
      let legal = if g("legal_name") == "" { names.join(", ") } else { g("legal_name") }
      block(legal)
      if g("umich_email") != "" { block[#g("umich_email")] }
      if g("orcid") != "" { block[ORCID iD: #link("https://orcid.org/" + g("orcid"), g("orcid"))] }
      if g("copyright_year") != "" { v(24pt); block[© #legal #g("copyright_year")] }
    })
  }
  next()
  set page(numbering: "i")
  counter(page).update(2)
  if named {
    opt("Dedication", "dedication")
    opt("Acknowledgements", "acknowledgements")
    opt("Preface", "preface")
  }
  part("Table of Contents", tight(outline(title: none, indent: 16pt)), listed: false)
  media("List of Tables", table)
  media("List of Figures", image)
  media("List of Illustrations", "illustration")
  context {
    if query(app-heading).len() > 1 { part("List of Appendices", tight(outline(title: none, target: app-heading))) }
  }
  opt("List of Abbreviations", "abbreviations", tight-mode: true)
  opt("List of Acronyms", "acronyms", tight-mode: true)
  opt("List of Symbols", "symbols", tight-mode: true)
  part("Abstract", {
    show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract.")
    show figure.where(kind: table): set figure(alt:"Table omitted from the abstract.")
    show figure.where(kind: image): _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.]); show figure.where(kind: table): _ => block(width:100%, above:4pt, below:4pt, [Table omitted from the abstract in this format. Move it to the main text.])
    let omitted-raw-table=label("oni-abstract-raw-table-0")
    show table: _ => [#metadata(none)#omitted-raw-table]
    show image: _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.])
    s("abstract")
    context if query(omitted-raw-table).len()>0 {
      block(width:100%, above:4pt, below:4pt, [Uncaptioned table omitted from the abstract in this format. Move it to the main text.])
    }
  })
  next()
  set page(numbering: "1")
  counter(page).update(1)
  {
    set par(first-line-indent: (amount: 36pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show footnote.entry: set par(first-line-indent: 0pt)
    let unit = if "recitals" in slots { "Recital" } else { "Chapter" }
    set heading(numbering: (..ns) => {
      let n = ns.pos()
      if n.len() == 1 { [#unit #n.first()] } else { numbering("1.1", ..n) }
    })
    show heading.where(level: 1): h => { start(); align(center, h) }
    if "chapter-references" in slots {
      show heading.where(level: 2): h => {
        if h.body in ([References], [Bibliography]) {
          start()
          align(center, text(size: 14pt, h.body))
        } else { h }
      }
      slots.body
    } else { slots.body }
  }
  if "appendix" in slots {
    set par(first-line-indent: (amount: 36pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show footnote.entry: set par(first-line-indent: 0pt)
    next()
    counter(heading).update(0)
    set heading(supplement: [Appendix], numbering: (..ns) => {
      let n = ns.pos().filter(x => x > 0)
      if n.len() == 1 { [Appendix #numbering("A",n.first())] } else { numbering("A.1", ..n) }
    })
    show heading.where(level: 1): h => { start(); align(center, if h.body==bare-app{context counter(heading).display(h.numbering);v(1.5pt)}else{h}) }
    let app=s("appendix")
    let xs=app.at("children",default:(app,))
    let k=xs.position(x=>x.func()==heading and x.depth==1)
    if k==none{heading(depth:1,bare-app);xs.join()}
    else{
      let prefix=xs.slice(0,k);let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      if anchored{anchor}
      xs.at(k)
      (if anchored{prefix.slice(0,-1)}else{prefix}).join()
      xs.slice(k+1).join()
    }
  }
  opt("Endnotes", "endnotes", tight-mode: true)
  if slots.bibliography != none {
    part(if "bibliography-heading" in slots { "Bibliography" } else { "References" },
      render-bib(slots.bibliography, leading: 0pt, entry-spacing: 12pt))
  }
}
