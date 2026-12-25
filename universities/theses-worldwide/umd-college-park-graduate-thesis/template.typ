#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let val(k, d: "") = { let x = meta.at(k, default: d); if x == none or x == "" { d } else { x } }
  let slot(k) = slots.at(k, default: [])
  let present(c) = c != [] and c != none
  let blind = val("is_blind", d: false)
  let names = if blind { () } else { val("authors", d: ()).map(a => a.name) }
  let who = names.join(", ")
  let kind = val("degree_type", d: "Dissertation")
  let degree = val("degree", d: if kind == "Thesis" { "Master of Science" } else { "Doctor of Philosophy" })
  let year = str(val("year"))
  let caps = upper(meta.title)
  let lines(s) = s.split("\n").filter(it => it != "")
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  let title1(body, listed: true) = heading(level: 1, numbering: none, outlined: listed, body)
  set document(title: meta.title, author: names)
  set text(font: latin-serif, size: 12pt, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0.5in, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set page(paper: "us-letter", margin: 1in, header: none, footer: none)
  let leaf(body) = page(paper: "us-letter", margin: 1in, header: none, footer: none, numbering: none, body)
  let phead(t, listed: false) = {
    set par(first-line-indent: 0pt)
    show heading: set text(size: 12pt, weight: "regular")
    align(center, title1(t, listed: listed))
  }
  if present(slot("abstract")) {
    leaf({
      v(48pt)
      phead([ABSTRACT])
      v(12.8pt)
      {
        set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
        grid(columns: (2.6in, 1fr), align: left + top, column-gutter: 10pt, row-gutter: 15.6pt,
          [Title of #kind:], caps, [], [#who#if who not in (none, "") [, ]#degree#if year != "" [, #year]],
          [#kind directed by:], if blind { [] } else { val("advisors") })
      }
      v(27.6pt)
      slot("abstract")
    })
  }
  leaf({
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
    let statement = [#kind submitted to the Faculty of the Graduate School of the \
      University of Maryland, College Park, in partial fulfillment \
      of the requirements for the degree of \
      #degree \
      #year]
    let committee = {
      if not blind {
        let chairs = lines(val("chairs"))
        let peers = lines(val("committee"))
        if chairs.len() + peers.len() > 0 {
          block(above: 0pt, below: 1.8pt, [Advisory Committee:])
          for it in chairs { block(above: 0pt, below: 1.8pt, pad(left: 0.24in, [#it, Chair])) }
          for it in peers { block(above: 0pt, below: 1.8pt, pad(left: 0.24in, [#it])) }
        }
      }
    }
    context {
      let extra = calc.max(0pt, measure(block(width: 468pt, align(center, caps))).height - 12pt) + calc.max(0pt, measure(block(width: 468pt, committee)).height - 96pt)
      let reduction = calc.min(extra / 5, 24pt)
      v(1.1in - reduction)
      align(center, caps)
      v(41.4pt - reduction)
      align(center, [by])
      v(27.6pt - reduction)
      if who not in (none, "") { align(center, who) }
      v(69pt - reduction)
      align(center, statement)
      v(1fr)
      committee
      v(84pt - reduction)
    }
  })
  if not blind and who not in (none, "") and val("copyright", d: true) {
    leaf({
      set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
      align(center + horizon, [© Copyright by \ #who \ #year])
    })
  }
  let folio(n) = context align(center, counter(page).display(n))
  set page(numbering: "i", footer: folio("i"), footer-descent: 4pt)
  counter(page).update(2)
  show heading: set block(above: 15.6pt, below: 15.6pt, sticky: true)
  let prelim(t, k) = if present(slot(k)) {
    phead(t, listed: true); slot(k); pagebreak(weak: true)
  }
  {
    prelim([Preface], "preface")
    prelim([Foreword], "foreword")
    if not blind { prelim([Dedication], "dedication"); prelim([Acknowledgements], "acknowledgements") }
    {
      set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
      phead([Table of Contents], listed: true)
      outline(title: none, target: heading.where(outlined: true))
    }
    pagebreak(weak: true)
    context {
      if query(figure.where(kind: table)).any(x => x.outlined) {
        phead([List of Tables], listed: true); outline(title: none, target: figure.where(kind: table)); pagebreak(weak: true)
      }
      if query(figure.where(kind: image)).any(x => x.outlined) {
        phead([List of Figures], listed: true); outline(title: none, target: figure.where(kind: image)); pagebreak(weak: true)
      }
    }
    prelim([List of Abbreviations], "abbreviations")
  }
  set page(numbering: "1", footer: folio("1"), footer-descent: 4pt)
  counter(page).update(1)
  show heading.where(level: 1): it => {
    set par(first-line-indent: 0pt)
    if it.numbering != none { pagebreak(weak: true); align(left, text(size: 15pt, it)) }
    else { align(center, text(size: 12pt, it)) }
  }
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, weight: "regular")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular")
  show figure.where(kind: table): set figure(numbering: "1")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: table): it => {
    set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
    show figure.caption: set block(sticky: true)
    it
  }
  show figure.where(kind: image): set figure(numbering: "1")
  show figure.where(kind: image): it => context {
    let gap = text.size + par.leading
    if it.placement == none { set block(above: gap, below: gap);it }
    else { set place(clearance: calc.max(gap.to-absolute(), place.clearance.to-absolute())); it }
  }
  show figure.caption: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  set math.equation(numbering: "(1)")
  {
    set heading(numbering: (..ns) => {
      let vs = ns.pos()
      if vs.len() == 1 { [Chapter #vs.first():] } else { numbering("1.1", ..vs) }
    })
    counter(heading).update(0)
    slot("body")
  }
  let back(t, k) = if present(slot(k)) { pagebreak(weak: true); title1(t); slot(k) }
  if present(slot("appendix")) {
    let parts(c) = if c.has("children") { c.children.map(parts).flatten() } else { (c,) }
    let is-app(c) = c.func() == heading and (c.fields().at("level", default: auto) == 1 or (c.fields().at("level", default: auto) == auto and c.fields().at("depth", default: 1) == 1))
    let original=parts(slot("appendix"))
    let k=original.position(is-app)
    let elements=if k==none{original}else{
      let prefix=original.slice(0,k);let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      (if anchored{(anchor,)}else{()})+(original.at(k),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(k+1)
    }
    let a-count = 0
    set heading(numbering: none)
    if not elements.any(is-app) { pagebreak(weak: true); title1([Appendix]) }
    for element in elements {
      if is-app(element) {
        a-count += 1; pagebreak(weak: true); original-heading(element,[Appendix #numbering("A", a-count): #element.body])
      } else { element }
    }
  }
  back([Glossary], "glossary")
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    pagebreak(weak: true)
    title1([References])
    set par(first-line-indent: 0pt, leading: 1.8pt, spacing: 15.6pt)
    render-bib(slot("bibliography"), size: 12pt, leading: 1.8pt, entry-spacing: 15.6pt)
  }
  back([Index], "index")
  if not blind and present(slot("biography")) { leaf({title1([Curriculum Vitae], listed: false); slot("biography")}) }
}
