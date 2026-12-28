#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(x) = x not in (none, [], "", [ ])
  let named = not meta.is_blind
  let au = meta.authors
  let mode = meta.at("export_part", default: "main")
  set document(title: meta.title, author: if named { au.map(a => a.name) } else { () })
  let field(title, key) = if has(s(key)) { heading(numbering: none, title); s(key) }
  set page(paper: "a4", margin: (x: 20mm, y: 25mm))
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, top-edge: 1em, bottom-edge: 0pt, lang: meta.lang_code)
  set list(marker: [–])
  set par(justify: true, leading: 1.5pt, spacing: 3pt, first-line-indent: 0pt)
  let special(h) = h.level == 1 and lower(number-text(h.body)) in ("introduction", "conclusion", "conclusions", "references", "notations", "appendix")
  let chapter-number(h) = {
    let n = query(selector(heading.where(level: 1)).before(h.location(), inclusive: true)).filter(k => k.numbering == "1.1." and not special(k)).len()
    if h.numbering == none or special(h) or n == 0 { none }
    else { (n,) + counter(heading).at(h.location()).slice(1, calc.min(h.level, counter(heading).at(h.location()).len())) }
  }
  set heading(numbering: "1.1.")
  show heading: it => context {
    let nums = if it.numbering == "1.1." { chapter-number(it) } else { none }
    let cap = if nums != none { [#numbering("1.1.", ..nums) #it.body] }
      else if it.numbering != none and it.numbering != "1.1." { [#numbering(it.numbering, ..counter(heading).at(it.location()).slice(0, it.level)) #it.body] }
      else { it.body }
    let sz = (11.5pt, 11.5pt, 10pt).at(calc.min(2, it.level - 1))
    block(width: 100%, above: 18pt, below: 9pt, sticky: true, {
      set text(size: sz, weight: "bold")
      set par(first-line-indent: 0pt, justify: false)
      cap
    })
  }
  show ref: it => context {
    let h = it.element
    if h != none and h.func() == heading and h.numbering == "1.1." {
      let ns = chapter-number(h)
      link(it.target, if ns == none { h.body } else { [Section #numbering("1.1", ..ns)] })
    } else { it }
  }
  show figure: set align(left)
  show figure: set block(above: 6pt, below: 6pt)
  show figure.caption: it => context {
    block(width: 100%, sticky: it.kind == table, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, justify: false)
      align(left, [#if it.numbering != none { strong[#it.supplement #it.counter.display(it.numbering).] } #it.body])
    })
  }
  show table: set text(size: 9pt)
  set table(align: left + top)
  show footnote.entry: set text(size: 8pt)
  let title() = block(width: 100%, below: 12pt, align(center, text(size: 12pt, weight: "bold", upper(meta.title))))
  let authors() = if named and au.len() > 0 {
    let afs = au.map(a => a.at("affiliation_list", default: ()).map(x => x.name)).flatten().filter(x => x != "").dedup()
    let authors = au.map(a => {
      let nums = a.at("affiliation_list", default: ()).map(x => afs.position(f => f == x.name)).filter(x => x != none)
      let n = nums.map(i => str(i + 1))
      let marks = if a.at("corresponding", default: false) { n + ("*",) } else { n }
      [#a.name#if marks.len() > 0 { super(marks.join(",")) }]
    })
    block(width: 100%, above: 12pt, below: 0pt, align(center, text(size: 11pt, authors.join(", "))))
    for (i, aff) in afs.enumerate() {
      block(width: 100%, align(center, text(size: 10pt, style: "italic", [#super(str(i + 1)) #aff])))
    }
    for a in au {
      let email = a.at("email", default: "")
      let orcid = a.at("orcid", default: "")
      let corr = a.at("corresponding", default: false)
      if has(email) or has(orcid) or corr {
        block(width: 100%, align(center, text(size: 10pt, style: "italic", {
          if corr { [Corresponding author: ] }
          a.name
          if has(email) { [, #link("mailto:" + email, email)] }
          if has(orcid) {
            let u = if orcid.starts-with("https://") { orcid } else { "https://orcid.org/" + orcid }
            [, ORCID: #link(u, orcid)]
          }
        })))
      }
    }
    if has(g("correspondence_address")) {
      block(width: 100%, align(center, text(size: 10pt, style: "italic", g("correspondence_address"))))
    }
  }
  let front() = {
    let inset = 22.7pt
    if has(s("abstract")) {
      block(width: 100%, inset: (x: inset), {
        set text(size: 9pt)
        set par(first-line-indent: 0pt, leading: 1.35pt, spacing: 1.35pt)
        [*Abstract.* #s("abstract")]
      })
    }
    if meta.keywords_list.len() > 0 {
      block(width: 100%, above: 6pt, below: 0pt, inset: (x: inset), text(size: 9pt, [*Keywords:* #meta.keywords_list.join(", ")]))
    }
    
  }
  let private() = if named {
    field([Acknowledgements], "acknowledgements")
    field([Funding], "funding")
    field([Author contributions], "author-contributions")
    heading(numbering: none)[Disclosure statement]
    if has(s("competing-interests")) { s("competing-interests") }
    else if g("conflict_status") == "none" { [The authors declare no competing interests.] }
    field([Current affiliation], "author-note")
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering: (..ns) => [Appendix #numbering("A.1", ..ns.pos())])
    show heading.where(level: 1): it => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      it
    }
    let nr(n) = [#numbering("A", counter(heading).get().first()).#n]
    show figure.where(kind: image): set figure(numbering: nr)
    show figure.where(kind: table): set figure(numbering: nr)
    set math.equation(numbering: n => [(#nr(n))])
    s("appendix")
  }
  if mode == "title" or mode == "complete" {
    title()
    authors()
    front()
    private()
    if mode == "complete" { pagebreak(weak: true) }
  }
  if mode != "title" {
    v(56pt)
    title()
    if mode == "main" { authors() }
    front()
    field([Introduction], "introduction")
    s("body")
    field([Conclusions], "conclusion")
    if mode == "main" { private() }
    if has(s("bibliography")) {
      heading(numbering: none)[References]
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 1.35pt, spacing: 2pt)
      render-bib(s("bibliography"))
    }
    appendix()
  }
}
