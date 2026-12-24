#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let el-block(title, contents) = {
  heading(numbering: none, outlined: false, level: 1, title)
  contents
}

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let affiliations(a) = a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let leg = people.map(affiliations).flatten().dedup()
  let notes = people.filter(a => a.at("corresponding", default: false))
  let anonymous-space = 24pt
  let review = meta.at("review_spacing", default: false)
  let pitch = if review { 21.75pt } else { 14.5pt }
  let key = meta.keywords_list
  let prelims = ("graphical-abstract", "highlights").filter(s => s in slots)
  let use-aff-label = leg.len() > 0 and people.len() > 1
  let author-names = people.map(a => a.name)
  let cite-size = 12pt
  let labels = meta.at("classification_codes", default: (:))
  let indent = 17.5pt
  let a4 = meta.at("paper_size", default: "letter") == "a4"
  let mark = (i) => "*" * (i + 1)
  let email-list = people.filter(a => a.at("email", default: "") != "")
  let web-list = people.filter(a => a.at("url", default: "") != "")

  set document(title: meta.title, author: author-names)
  set page(paper: if a4 { "a4" } else { "us-letter" },
    margin: (x: ((if a4 { 210mm } else { 8.5in }) - 390pt) / 2, top: if a4 { 129pt } else { 126pt }, bottom: 120pt),
    footer-descent: 23%, footer: context {
      if counter(page).get().first() > 1 { align(center, text(size: 12pt, counter(page).display())) }
    })
  set text(font: latin-serif, size: 12pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, leading: pitch - 9.6pt, spacing: pitch - 9.6pt,
    first-line-indent: (amount: indent, all: true))
  set heading(numbering: "1.1.")
  show heading: set block(sticky: true)
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading.where(level: 1): set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): set block(above: 18pt, below: if review { 19.5pt } else { 14pt })
  show heading.where(level: 2): set text(size: 12pt, style: "italic", weight: "regular")
  show heading.where(level: 2): set block(above: if review { 23pt } else { 12pt }, below: if review { 15pt } else { 8pt })
  show heading.where(level: 3): set text(size: 12pt, style: "italic", weight: "regular")
  show heading.where(level: 3): set block(above: 12pt, below: 1pt)
  set math.equation(numbering: "(1)")
  set figure.caption(separator: [: ])
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par.line(numbering: none)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 5pt)
  set footnote.entry(gap: 5pt, clearance: 24pt, separator: line(length: 40%, stroke: 0.4pt))
  show raw.where(block: true): oni-raw-block

  if prelims.len() > 0 {
    for k in prelims {
      {
        set page(footer: none)
        set figure(numbering: none)
        show figure.caption: set par(first-line-indent: 0pt)
        set par(first-line-indent: 0pt, justify: false, leading: 4.9pt, spacing: 4.9pt)
        block(text(size: 17pt, if k == "highlights" { "Highlights" } else { "Graphical Abstract" }))
        v(12pt)
        block(strong(meta.title))
        if named and people.len() > 0 {
          v(6pt)
          block(author-names.join(", "))
        } else if not named { v(anonymous-space) }
        v(6pt)
        slots.at(k)
      }
    }
    pagebreak(weak: true)
    counter(page).update(1)
  }

  {
    set par(first-line-indent: 0pt, leading: 4.9pt, spacing: 4.9pt, justify: false)
    let title-align = if meta.at("title_left", default: false) { left } else { center }
    let title-note = named and "title-note" in slots
    align(title-align, block(width: 100%, sticky: true, text(size: 17.28pt)[#meta.title#if title-note { footnote(numbering: _ => "⋆", slots.at("title-note")) }]))
    v(18pt)
    if not named { v(anonymous-space) }
    if people.len() > 0 {
      let author-line = people.map(a => {
        let aff = if use-aff-label and affiliations(a).len()>0 { affiliations(a).map(s => numbering("a", leg.position(t => t == s) + 1)).join(",") } else { "" }
        let n = notes.position(b => b == a)
        [#a.name#if aff != "" { super(aff + if n == none { "" } else { "," }) }#if n != none { footnote(numbering: _ => mark(n), [Corresponding author]) }]
      }).join([, ])
      let front-notes = [
        #if email-list.len() > 0 {
          footnote(numbering: _ => "", [
            #emph(if email-list.len() == 1 { "Email address:" } else { "Email addresses:" })
            #email-list.map(a => [#link("mailto:" + a.email, a.email) (#a.name)]).join([, ])
          ])
        }#if web-list.len() > 0 {
          footnote(numbering: _ => "", [#emph[URL:] #web-list.map(a => link(a.url)).join([, ])])
        }#if "author-note" in slots { footnote(numbering: _ => "", slots.at("author-note")) }
      ]
      align(title-align, block(width: 100%, sticky: leg.len() > 0, author-line + front-notes))
      if leg.len() > 0 {
        v(10pt)
        align(title-align)[
          #for (i, aff) in leg.enumerate() {
            block(width: 100%, text(size: 10pt, style: "italic")[
              #if use-aff-label { super(numbering("a", i + 1)) }#aff
            ])
          }
        ]
      }
      v(30pt)
    }
    line(length: 100%, stroke: 0.4pt)
    v(6pt)
    if "abstract" in slots {
      block(sticky: true, strong[Abstract])
      v(if review { 13.25pt } else { 6pt })
      {
        set par(justify: true, leading: pitch - 9.6pt)
        slots.abstract
      }
      v(6pt)
    }
    if key.len() > 0 { block([#emph[Keywords:] #key.join(", ")]) }
    for code in ("MSC", "PACS", "JEL") {
      if code in labels { block([#emph[#code:] #labels.at(code)]) }
    }
    if key.len() > 0 or labels.len() > 0 { v(8pt) }
    line(length: 100%, stroke: 0.4pt)
  }
  counter(footnote).update(0)
  set par.line(numbering: if meta.at("line_numbers", default: false) { "1" } else { none }, number-clearance: 8pt)
  show figure: set par.line(numbering: none)
  slots.body
  if named and "acknowledgements" in slots { el-block([Acknowledgments], slots.acknowledgements) }
  for (k, t) in (("funding", [Funding]), ("competing-interests", [Declaration of competing interest]),
    ("data-availability", [Data availability]), ("credit", [CRediT authorship contribution statement])) {
    if named and k in slots { el-block(t, slots.at(k)) }
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering: (..nums) => {
      let n = nums.pos()
      if n.len() == 1 { [Appendix #numbering("A", n.first()).] }
      else { numbering("A.1", ..n) }
    })
    let doc = slots.appendix
    let parts = if doc.func() == [].func() { doc.children } else { (doc,) }
    let reset() = {
      counter(math.equation).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
    }
    let k = 0
    reset()
    for part in parts {
      if part.func() == heading and part.depth == 1 {
        k += 1
        reset()
        part
      } else {
        let index = calc.max(k, 1)
        set figure(numbering: n => numbering("A.1", index, n))
        set math.equation(numbering: n => [(#numbering("A.1", index, n))])
        part
      }
    }
  }
  if "ai-declaration" in slots {
    el-block([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process], slots.at("ai-declaration"))
  }
  if slots.bibliography != none and slots.bibliography != [] { el-block([References], render-bib(slots.bibliography, size: cite-size, leading: pitch - 9.6pt)) }
}
