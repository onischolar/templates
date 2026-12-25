#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, fallback: "") = {
    let value = meta.at(k, default: fallback)
    if value in (none, "") { fallback } else { value }
  }
  let src(k) = slots.at(k, default: [])
  let has(c) = c not in (none, "", [], [ ])
  let present(k) = has(src(k))
  let named = not meta.is_blind
  let people = if named { meta.authors.map(a => a.name) } else { () }
  let signer = if people.len()==0 { "" } else { people.join(", ") }
  let phd = get("degree_type", fallback: "doctoral") == "doctoral"
  let work = if phd { "Dissertation" } else { "Thesis" }
  let degree = get("degree_name", fallback: if phd { "Doctor of Philosophy" } else { "Master of Science" })
  let field = get("major")
  let year = get("year")
  let rows(s) = s.split("\n").map(str.trim).filter(has)
  let chairs = if named { rows(get("chairs")) } else { () }
  let committee = if named { rows(get("committee")) } else { () }
  let chair-role = if chairs.len() > 1 { "Co-Chair" } else { "Chair" }
  let chair-lines = chairs.map(n => [#n, #chair-role])
  let committee-lines = chair-lines + committee.map(n => [#n])
  let copyright-year = get("copyright_year", fallback: year)
  let use-copyright = meta.at("copyright", default: true) == true
  let other-copyrights = if named { rows(get("other_copyrights")) } else { () }
  let has-bib = present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let eligible = has-bib or present("body") or present("introduction") or present("abstract") or present("appendix") or present("bibliography")
  let width = 468pt
  let seq(c) = if c.has("children") { c.children } else { (c,) }
  let major-heading(c) = c.func() == heading and (c.fields().at("level", default: auto) == 1 or (c.fields().at("level", default: auto) == auto and c.fields().at("depth", default: 1) == 1))
  let next() = pagebreak(weak: true)
  let double = 15.6pt
  let single = 1.8pt
  let text-line(c, where: center, gap: 0pt, leading: single) = block(width: 100%, above: 0pt, below: gap, sticky: true, {
    set par(leading: leading, spacing: leading, first-line-indent: 0pt, justify: false)
    align(where, c)
  })
  let one(c) = {
    set par(leading: single, spacing: single, first-line-indent: 0pt, justify: false)
    c
  }
  set document(title: meta.title, author: people, keywords: meta.at("keywords", default: ()))
  set text(font: latin-serif, size: 12pt, weight: "regular", lang: "en", region: "US", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: double, spacing: double, first-line-indent: (amount: 36pt, all: true), justify: false)
  show link: set text(fill: black)
  show quote.where(block: true): set par(leading: single, spacing: single, first-line-indent: 0pt)
  show footnote.entry: it => one(it)
  set page(paper: "us-letter", margin: 1in, header: none, footer: none, numbering: none)

  // This manuscript title page is in the count as i, but the separate copyright leaf is not.
  page(paper: "us-letter", margin: 1in, header: none, footer: none, numbering: none, context {
    show strong: x => x.body
    show emph: x => x.body
    let measured-title = measure(block(width: width, one(meta.title))).height
    let name-height = measure(block(width: width, one(signer))).height
    let longer = calc.max(0pt, measured-title - 12pt) + calc.max(0pt, name-height - 12pt)
    let rows-extra = calc.max(0, committee-lines.len() - 3)
    let slack = calc.max(19.2pt, 98.4pt - longer - rows-extra * 13.8pt)
    v(54.24pt)
    text-line([UNIVERSITY OF CALIFORNIA,\ IRVINE], gap: 57.12pt)
    text-line(meta.title, gap: 29.28pt)
    text-line(upper(work), gap: 29.52pt)
    text-line([submitted in partial satisfaction of the requirements\ for the degree of], gap: 29.52pt)
    text-line(upper(degree), gap: 15.6pt)
    if has(field) { text-line([in #field], gap: 29.28pt) }
    else { v(41.28pt) }
    text-line([by], gap: 29.52pt)
    if has(signer) { text-line(signer, gap: slack) }
    else { v(12pt + slack) }
    if committee-lines.len() > 0 {
      text-line([#work Committee:], where: right, gap: 1.8pt)
      text-line(committee-lines.join(linebreak()), where: right)
    }
    v(1fr)
    if has(year) { text-line(year) }
    v(29.76pt)
  })
  if eligible or named {
    page(paper: "us-letter", margin: 1in, header: none, footer: none, numbering: none, {
      if (use-copyright or other-copyrights.len() > 0) and named {
        v(1fr)
        if other-copyrights.len() > 0 {
          text-line(other-copyrights.join(linebreak()), gap: 15.6pt)
        }
        if use-copyright and has(signer) {
          text-line([#if other-copyrights.len() > 0 { [All other materials ] }© #copyright-year #signer])
        }
        v(29.76pt)
      }
    })
  }

  let folio(style) = context place(top + center, dy: 7.68pt, counter(page).display(style))
  let section-title(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  show heading: it => {
    block(width: 100%, above: 14.64pt, below: 15.6pt, sticky: true, {
      set text(size: 14pt, weight: "bold", top-edge: 12.96pt, bottom-edge: 0pt)
      set par(leading: double, spacing: double, first-line-indent: 0pt)
      align(if it.level == 1 { center } else { left }, it)
    })
  }
  let entries(c) = {
    set text(size: 12pt, top-edge: 1em)
    set par(leading: single, spacing: single, first-line-indent: 0pt)
    show outline.entry: x => block(above: 4pt, below: 4pt, x)
    c
  }
  let fig-index = figure.where(kind: image, outlined: true)
  let table-index = figure.where(kind: table, outlined: true)
  let list-page(t, selector) = context {
    if query(selector).len() > 0 {
      section-title(t)
      entries(align(right, [Page]))
      entries(outline(title: none, target: selector))
      next()
    }
  }
  let preliminary(k, t) = {
    if present(k) {
      section-title(t)
      src(k)
      next()
    }
  }

  if eligible {
    set page(numbering: "i", footer-descent: 0pt, footer: folio("i"))
    counter(page).update(2)
    if named and present("dedication") {
      section-title([DEDICATION], listed: false)
      align(center, src("dedication"))
      next()
    }
    context if query(heading.where(outlined:true)).any(h=>h.level<=4){
      section-title([TABLE OF CONTENTS], listed: false)
      entries(align(right, [Page]))
      entries(outline(title: none, target: heading.where(outlined: true), depth: 4, indent: 18pt))
      next()
    }
    if present("symbols") {
      section-title([LIST OF SYMBOLS])
      one(src("symbols"))
      next()
    }
    list-page([LIST OF FIGURES], fig-index)
    list-page([LIST OF TABLES], table-index)
    for (k, t) in (("illustrations", [LIST OF ILLUSTRATIONS]), ("formulae", [LIST OF FORMULAE]), ("nomenclature", [LIST OF TERMS])) {
      if present(k) {
        section-title(t)
        one(src(k))
        next()
      }
    }
    if named {
      section-title([ACKNOWLEDGMENTS])
      if present("acknowledgements") { src("acknowledgements") }
      next()
      if phd {
        section-title([VITA])
        if has(signer) { text-line(strong(signer), gap: 13.8pt) }
        if present("biography") { src("biography") }
        next()
      }
    }
    if present("abstract") {
      section-title([ABSTRACT OF THE #upper(work)])
      text-line(meta.title, gap: single)
      text-line([by], gap: single)
      if named and has(signer) { text-line(signer, gap: single) }
      text-line([#degree#if has(field) { [ in #field] }], gap: single)
      text-line([University of California, Irvine#if has(year) { [, #year] }], gap: if named and chairs.len() > 0 { single } else { 27.6pt })
      if named and chairs.len() > 0 { text-line(chair-lines.join(linebreak()), gap: 27.6pt) }
      src("abstract")
      next()
    }

    if present("introduction") or present("body") or present("bibliography") or present("appendix") {
      set page(numbering: "1", footer-descent: 0pt, footer: folio("1"))
      counter(page).update(1)
      show ref: it => {
        let el = it.element
        if el != none and el.func() == heading and el.level == 1 and el.numbering != none and it.supplement == auto and it.form == "normal" {
          let number = counter(heading).at(el.location()).first()
          let kind = if repr(numbering(el.numbering, number)).contains("APPENDIX") { "Appendix" } else { "Chapter" }
          link(el.location(), [#kind #if kind == "Appendix" { numbering("A", number) } else { number }])
        } else { it }
      }
      set table(align: left + top)
      show table.cell: set par(leading: single, spacing: single, first-line-indent: 0pt)
      set figure(gap: 8pt)
      show figure.where(kind: table): set figure.caption(position: top)
      show figure.where(kind: image): set figure.caption(position: bottom)
      show figure.caption: it => block(width: 100%, sticky: it.kind == table, align(left, one([#it.supplement #it.counter.display(it.numbering): #it.body])))
      show figure.where(kind: image): it => {
        if it.placement == none { block(above: 27.6pt, below: 27.6pt, it) }
        else { set place(clearance: 27.6pt); it }
      }
      show figure.where(kind: table): f => context {
        set block(above: 27.6pt, below: 27.6pt, breakable: true)
        let table-body = f.body.fields().at("children", default: (f.body,)).first()
        let head = table-body.fields().at("children", default: ()).first(default: none)
        if f.caption == none or head == none or head.func() != table.header { f } else {
          // Native table, with the caption and repositioned top line as artifacts.
          let cols = table-body.columns.len()
          let equal = table-body.columns.all(x => x == auto)
          let tw = if equal { width } else { measure(table-body,width:width).width }
          set table(stroke: (_,y) => (bottom:if y==0 {.5pt} else {none}))
          show table.cell: cell => context {
            let header = cell.y == 0
            let carry = header and here().page() > f.location().page()
            let id = numbering(f.numbering, ..f.caption.counter.at(f.location()))
            let legend = block(width: tw, above: 0pt, below: 0pt,
              one([#f.supplement #id: #f.caption.body (continued)]))
            let reserve = if carry {measure(legend, width: tw).height + 8pt} else {0pt}
            block(width: if equal {tw * cell.colspan / cols} else {auto}, above: 0pt, below: 0pt, {
              if header and cell.x == 0 {
                if carry { place(top + left, pdf.artifact(legend)) }
                place(top + left, dy:reserve,pdf.artifact(line(length:tw,stroke:.5pt)))
              }
              if carry {v(reserve,weak:false)}
              one(cell)
            })
          }
          f
        }
      }
      if present("introduction") {
        let intro-content=src("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
    }}else{section-title([INTRODUCTION]);intro-content}
      }
      if present("body") {
        if present("introduction") { next() }
        counter(heading).update(0)
        set heading(numbering: (..n) => {
          let ns = n.pos()
          if ns.len() == 1 { [CHAPTER #ns.first():] } else { numbering("1.1", ..ns) }
        })
        // The stock Markdown output contains the actual native headings and attached labels.
        for c in seq(src("body")) {
          if major-heading(c) { next() }
          c
        }
      }
      if has-bib {
        next()
        section-title([REFERENCES])
        render-bib(src("bibliography"), size: 12pt, leading: single, entry-spacing: double, hanging-indent: 36pt)
      }
      if present("appendix") {
        next()
        show figure.where(kind: table): set figure(outlined: false)
        show figure.where(kind: image): set figure(outlined: false)
        counter(heading).update(0)
        set heading(numbering: (..n) => {
          let ns = n.pos()
          if ns.len() == 1 { [APPENDIX #numbering("A", ns.first()):] } else { numbering("A.1", ..ns) }
        })
        let group = seq(src("appendix"))
        let first = group.position(major-heading)
        if first == none { section-title([APPENDIX]); group.join() } else {
          for (i,c) in group.enumerate() {
            if i < first { continue }
            if major-heading(c) { next() }
            if i == first {
              let prefix=group.slice(0,i)
              if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
              c
              prefix.join()
            } else { c }
          }
        }
      }
    }
  }
}
