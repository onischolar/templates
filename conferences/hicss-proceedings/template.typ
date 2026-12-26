#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  set document(title: meta.title, author: authors.map(a => a.name))
  set columns(gutter: 24pt)
  set page(paper: "us-letter", columns: 2,
    margin: (left: 1in, right: 1in, top: 1in, bottom: 81pt), numbering: none)
  set text(font: latin-serif + zh-serif, lang: "en", size: 10pt,
    top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(justify: true, leading: 2pt, spacing: 2pt, first-line-indent: (amount: .25in, all: true))
  set heading(numbering: "1.1.1.")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading.where(level: 1).or(heading.where(level: 2)): set block(above: 12pt, below: 12pt, sticky: true)
  show heading.where(level: 2): set text(size: 11pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 10pt)
  show heading.where(level: 3): h => context {
    let n = counter(heading).at(h.location())
    [#strong[#numbering("1.1.1.", ..n) #h.body.] ]
  }
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(leading: 1.5pt, first-line-indent: 0pt)
  set footnote.entry(gap: 8pt, separator: line(length: 1.15in, stroke: .4pt))
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: latin-sans + zh-sans, size: 9pt, weight: "bold")
  show figure.caption: set par(justify: false, first-line-indent: 0pt, leading: 1.5pt)
  show figure.caption: it => context {
    let c = if it.numbering == none { it.body } else { [#it.supplement #it.counter.display(it.numbering). #it.body] }
    align(center, c)
  }

  place(top + left, scope: "parent", float: true, clearance: 0pt, block(width: 100%, {
    set par(first-line-indent: 0pt, justify: false, leading: 2pt, spacing: 1pt)
    v(27pt)
    align(center, text(size: 14pt, weight: "bold", meta.title))
    v(24pt)
    if authors.len() > 0 {
      let sz = if authors.len() > 9 { 9pt } else { 10pt }
      let units(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup()
      let affiliations = authors.map(units).flatten()
      let shared = affiliations.dedup().filter(x => affiliations.filter(y => y == x).len() > 1)
      let author-box(a) = align(center, {
        set text(size: sz)
        let affs=units(a)
        let indices=affs.map(aff=>shared.position(x=>x==aff)).filter(i=>i!=none)
        let email = a.at("email", default: "")
        block([#a.name#if indices.len()>0 { super(indices.map(i=>str(i+1)).join(",")) }])
        for aff in affs.filter(x=>not shared.contains(x)){block(aff)}
        if email != "" { block(underline(email)) }
      })
      let cols = calc.min(3, authors.len())
      grid(columns: (1fr,) * cols, column-gutter: 10pt, row-gutter: 8pt,
        ..authors.map(author-box))
      if shared.len() > 0 { v(4pt) }
      for (i, aff) in shared.enumerate() {
        align(center, block(text(size: sz)[#super(str(i + 1)) #aff]))
      }
      v(24pt)
    }
  }))

  if "abstract" in slots {
    align(center, text(size: 12pt, weight: "bold")[Abstract])
    {
      set par(first-line-indent: 0pt, leading: 2pt)
      emph(slots.abstract)
    }
    v(24pt)
  }
  if meta.keywords_list.len() > 0 {
    {
      set par(first-line-indent: 0pt)
      [#strong[Keywords:] #meta.keywords_list.slice(0, calc.min(5, meta.keywords_list.len())).join(", ")]
    }
  }
  let body = slots.body
  if body.has("children") {
    let start(e) = e.has("text") or e.func() in (emph, strong, link, raw, ref)
    let whitespace(e) = e.func() in (parbreak, linebreak) or e == [ ]
    let render-in(head, tail) = block({
      set par(first-line-indent: 0pt)
      [#box(head)#h(4pt)#tail.join()]
    })
    let head = none
    let tail = ()
    let flowing = false
    for e in body.children {
      if head != none {
        if flowing and e.func() == parbreak {
          render-in(head, tail)
          head = none
          tail = ()
          flowing = false
        } else if flowing or not whitespace(e) {
          tail.push(e)
          flowing = flowing or start(e)
        }
      } else if e.func() == heading and e.fields().at("level", default: e.fields().at("depth", default: 1)) == 3 {
        head = e
      } else { e }
    }
    if head != none { render-in(head, tail) }
  } else { body }
  if not meta.is_blind and "acknowledgements" in slots {
    heading(numbering: none)[Acknowledgements]
    slots.acknowledgements
  }
  if "appendix" in slots {
    heading(numbering: none)[Appendix]
    slots.appendix
  }
  if slots.bibliography != none {
    heading(numbering: none)[References]
    set text(size: 9pt)
    render-bib(slots.bibliography, leading: 1pt, entry-spacing: 0pt)
  }
}
