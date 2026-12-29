#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let next() = pagebreak(weak: true)
  let running = state("cadmo.running", [])
  let chapter-no = state("cadmo.chapter", "")
  let number(n) = {
    let c = chapter-no.get()
    if c == "" { str(n) } else { [#c.#n] }
  }
  let margin = (left: 40mm, right: 40mm, top: 45mm, bottom: 43mm)
  let head = context {
    if query(heading.where(level: 1)).any(h => h.location().page() == here().page()) == false {
      let title = running.get()
      if title != [] {
        align(right, text(size: 11pt, title))
        line(length: 100%, stroke: .5pt)
      }
    }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: margin, numbering: none, number-align: right + bottom,
    header-ascent: 16pt, footer-descent: 27pt)
  set text(font: latin-serif + zh-serif, size: 11pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 2.6pt, spacing: 9.4pt, first-line-indent: 0pt)
  show heading: set text(font: latin-sans + zh-sans)
  show heading.where(level: 2): set text(size: 14pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, weight: "bold")
  show heading.where(level: 4): set text(size: 11pt, weight: "bold")
  show heading.where(level: 2): set block(above: 13pt, below: 7pt)
  show heading.where(level: 3): set block(above: 11pt, below: 5pt)
  show heading.where(level: 4): set block(above: 9pt, below: 4pt)
  show figure.caption: set text(font: latin-sans + zh-sans, size: 9pt)
  show figure.caption: set figure.caption(separator: [: ])
  show figure.where(kind: image): set figure(numbering: number)
  show figure.where(kind: table): set figure(numbering: number)
  show math.equation.where(block: true): set math.equation(numbering: n => [(#number(n))])
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 9pt)
  show heading.where(level: 2): h => {
    if h.numbering != none {
      let n = counter(heading).at(h.location())
      running.update([#numbering(h.numbering, ..n). #h.body])
    }
    h
  }
  show heading.where(level: 1): h => {
    if h.numbering != none {
      let n = counter(heading).at(h.location()).first()
      running.update([])
      chapter-no.update(numbering(h.numbering, n))
      counter(math.equation).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      align(center, text(size: 14pt, [#h.supplement #numbering(h.numbering, n)]))
    } else { running.update(h.body) }
    block(width: 100%, sticky: true)[
      #line(length: 100%, stroke: .6pt)
      #v(12pt)
      #align(center, text(size: 21pt, weight: "bold", h.body))
      #v(12pt)
      #line(length: 100%, stroke: .6pt)
    ]
    v(20pt)
  }

  {
    set text(font: latin-sans + zh-sans)
    move(dx: -24pt, image("ETHlogo.png", width: 2in, alt: "ETH Zurich"))
    v(.65fr)
    align(center, par(justify: false, first-line-indent: 0pt, text(size: 25pt, weight: "bold", meta.title)))
    v(1in)
    align(center, text(size: 14pt, if g("degree_type") == "bachelor" { "Bachelor Thesis" } else { "Master Thesis" }))
    if names.len() > 0 { align(center, text(size: 14pt, names.join(", "))) }
    if g("submission_date") != "" { align(center, text(size: 14pt, g("submission_date"))) }
    v(1fr)
    align(right, {
      if named and g("advisors") != "" { block[Advisors: #g("advisors")] }
      let dept = g("department")
      block[#(if dept == "" { "Department of Computer Science" } else { dept }), ETH Zürich]
    })
  }
  next()
  set page(numbering: "i")
  counter(page).update(1)
  if named and "acknowledgements" in slots {
    heading(numbering: none, outlined: false)[Acknowledgments]
    s("acknowledgements")
    next()
  }
  if "abstract" in slots {
    {
      set page(numbering: none, header: none, footer: none)
      set text(size: 10pt)
      align(center, text(weight: "bold", [Abstract]))
      block(above: 10pt, inset: (x: 14pt), s("abstract"))
      next()
    }
  }
  heading(numbering: none, outlined: false)[Contents]
  outline(title: none, depth: 3, indent: 15pt)
  next()
  set page(numbering: "1", header: head)
  counter(page).update(1)
  running.update([])
  {
    set heading(supplement: [Chapter], numbering: (..ns) => numbering("1.1", ..ns.pos()))
    show heading.where(level: 1): h => { next(); h }
    show heading.where(level: 4): set heading(numbering: none)
    slots.body
  }
  if slots.bibliography != none {
    next()
    heading(numbering: none)[Bibliography]
    render-bib(slots.bibliography)
  }
  if "appendix" in slots {
    next()
    counter(heading).update(0)
    set heading(supplement: [Appendix], numbering: "A.1")
    show heading.where(level: 1): h => { next(); h }
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    if nodes.any(top){
      let first=nodes.position(top)
      let prefix=nodes.slice(0,first)

      nodes.at(first);prefix.join();nodes.slice(first+1).join()
    }else{heading(level:1,[Supplemental Material]);a}
  }
  if named {
    next()
    // Native declaration reproduces the school’s current printable form. Nothing is signed or pre-selected.
    set page(margin: (left: 25mm, right: 25mm, top: 12mm, bottom: 20.5mm), numbering: none, header: none, footer: none)
    set text(font: latin-sans, lang: "en", size: 9.5pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
    set par(justify: false, first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    show link: set text(fill: blue)
    let fixed(body) = block(width: 100%, above: 0pt, below: 0pt, body)
    let line-row() = block(width: 100%, height: 19.8pt, above: 0pt, below: 0pt,
      align(bottom, pad(left: 5.4pt, right: 5.4pt, pdf.artifact(line(length: 100%, stroke: .45pt)))))
    let double-rows() = grid(columns: (1fr, 1fr), column-gutter: 6pt, row-gutter: 0pt,
      ..range(4).map(_ => (line-row(), line-row())).flatten())
    let option(body) = grid(columns: (22pt, 1fr), column-gutter: 6pt, align: left + top,
      pad(left: 7pt, top: 1pt, pdf.artifact(rect(width: 6pt, height: 6pt, stroke: .5pt))), body)
    image("ETHlogo.png", width: 195pt, alt: "ETH Zurich")
    v(9pt)
    {
      show heading.where(level: 1): it => fixed(text(size: 12pt, weight: "bold", it.body))
      heading(level: 1, numbering: none, outlined: false, bookmarked: true)[Declaration of originality]
    }
    v(6pt)
    fixed([The signed declaration of originality is a component of every written paper or thesis authored during the course of studies. #strong[In consultation with the supervisor], one of the following two options must be selected:])
    v(10pt)
    fixed(option([I hereby declare that I authored the work in question independently, i.e. that no one helped me to author it. Suggestions from the supervisor regarding language and content are excepted. I used no generative artificial intelligence technologies#super[1].]))
    v(9pt)
    fixed(option([I hereby declare that I authored the work in question independently. In doing so I only used the authorised aids, which included suggestions from the supervisor regarding language and content and generative artificial intelligence technologies. The use of the latter and the respective source declarations proceeded in consultation with the supervisor.]))
    v(11pt)
    fixed(strong[Title of paper or thesis:])
    v(4pt)
    pad(x: 5.7pt, block(width: 100%, height: 35pt, stroke: .48pt))
    v(9pt)
    fixed(strong[Authored by:])
    fixed(text(size: 8pt, style: "italic")[If the work was compiled in a group, the names of all authors are required.])
    v(9pt)
    fixed(grid(columns: (1fr, 1fr), column-gutter: 6pt, strong[Last name(s):], strong[First name(s):]))
    v(4pt)
    double-rows()
    v(7pt)
    fixed([With my signature I confirm the following:])
    v(3pt)
    list(marker: [−], indent: 7pt, body-indent: 5pt, spacing: 3.5pt,
      [I have adhered to the rules set out in the #link("https://ethz.ch/content/dam/ethz/associates/ethlibrary-dam/documents/ETH_Zurich_Citation-Guidelines.pdf")[Citation Guidelines].],
      [I have documented all methods, data and processes truthfully and fully.],
      [I have mentioned all persons who were significant facilitators of the work.])

    v(9pt)
    fixed([I am aware that the work may be screened electronically for originality.])
    v(9pt)
    fixed(grid(columns: (1fr, 1fr), column-gutter: 6pt, strong[Place, date], strong[Signature(s)]))
    double-rows()
    v(4pt)
    pad(left: 80mm, text(size: 8pt, style: "italic")[If the work was compiled in a group, the names of all authors are required. Through their signatures they vouch jointly for the entire content of the written work.])
    v(1fr)
    pdf.artifact(line(length: 144pt, stroke: .5pt))
    v(4pt)
    text(size: 9pt)[#super[1] For further information please consult the ETH Zurich websites, e.g. #link("https://ethz.ch/en/the-eth-zurich/education/ai-in-education.html")[https://ethz.ch/en/the-eth-zurich/education/ai-in-education.html] and #link("https://library.ethz.ch/en/researching-and-publishing/scientific-writing-at-eth-zurich.html")[https://library.ethz.ch/en/researching-and-publishing/scientific-writing-at-eth-zurich.html] (subject to change).]
  }
}
