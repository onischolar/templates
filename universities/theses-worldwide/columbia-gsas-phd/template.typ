#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let front(t, c) = { pagebreak(weak: true); heading(numbering: none)[#t]; c }
  let optional(t, k) = { if k in slots { front(t, slots.at(k)) } }
  let index(t, target) = context {
    if query(target).any(x => x.outlined) {
      front(t, {
        set par(leading: 0pt, spacing: 12pt)
        outline(title: none, target: target)
      })
    }
  }
  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: 1in, numbering: none, footer-descent: 6pt)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 15.6pt)
  show quote.where(block: true): set par(leading: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 0pt)
  set footnote.entry(gap: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set par(leading: 0pt)

  align(center, {
    set par(leading: 4pt, spacing: 4pt)
    v(.75fr)
    block[#meta.title]
    if names.len() > 0 { v(.7fr); block(text(size: if names.len() > 8 { 11pt } else { 12pt }, names.join(", "))) }
    v(.95fr)
    block[
      Submitted in partial fulfillment of the \
      requirements for the degree of \
      Doctor of Philosophy \
      under the Executive Committee \
      of the Graduate School of Arts and Sciences
    ]
    v(.65fr)
    block[COLUMBIA UNIVERSITY]
    if g("conferral_year") != "" { block[#g("conferral_year")] }
    v(.65fr)
  })
  if named and names.len() > 0 {
    pagebreak(weak: true)
    align(center, {
      set par(leading: 0pt, spacing: 1pt)
      v(1fr)
      block[© #g("copyright_year")]
      block[#names.join(", ")]
      let c = g("cc_license")
      if c in ("by", "by-sa", "by-nd", "by-nc", "by-nc-sa", "by-nc-nd") {
        block(link("https://creativecommons.org/licenses/" + c + "/4.0/")[CC #upper(c) 4.0])
      } else { block[All Rights Reserved] }
    })
  }
  pagebreak(weak: true)
  align(center, {
    block[ABSTRACT]
    block[#meta.title]
    if names.len() > 0 { block[#names.join(", ")] }
  })
  {
    show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract.")
    show figure.where(kind: table): set figure(alt:"Table omitted from the abstract.")
    show figure.where(kind: image): _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.]); show figure.where(kind: table): _ => block(width:100%, above:4pt, below:4pt, [Table omitted from the abstract in this format. Move it to the main text.])
    show image: _ => block(width:100%, above:4pt, below:4pt, [Figure omitted from the abstract in this format. Move it to the main text.])
    let omitted-raw-table=label("oni-abstract-raw-table-0")
    show table: _ => [#metadata(none)#omitted-raw-table]
    slots.at("abstract", default: [])
    context if query(omitted-raw-table).len()>0 {
      block(width:100%, above:4pt, below:4pt, [Uncaptioned table omitted from the abstract in this format. Move it to the main text.])
    }
  }
  pagebreak(weak: true)
  set page(numbering: "i", number-align: center + bottom)
  counter(page).update(1)
  front("Table of Contents", outline(title: none, indent: 15pt))
  index("List of Charts, Graphs, Illustrations", figure.where(kind: image).or(figure.where(kind: table)).or(figure.where(kind: "illustration")).or(figure.where(kind: "plate")))
  if named {
    optional("Acknowledgments", "acknowledgements")
    optional("Dedication", "dedication")
  }

  pagebreak(weak: true)
  set page(numbering: "1")
  counter(page).update(1)
  if named { optional("Preface", "preface") }
  {
    set par(first-line-indent:(amount:36pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show table.cell:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show footnote.entry:set par(first-line-indent:0pt)
    show quote.where(block:true):set par(first-line-indent:0pt)
    set heading(numbering: (..n) => if n.pos().len() == 1 {
      [Chapter #n.pos().first():]
    } else { numbering("1.1", ..n) })
    show heading.where(level: 1): h => { pagebreak(weak: true); h }
    slots.body
  }
  if "landscape-chart" in slots {
    pagebreak(weak: true)
    align(center + horizon, rotate(-90deg, reflow: true,
      block(width: 8.5in, height: 6.25in, slots.at("landscape-chart"))))
  }
  if "endnotes" in slots {
    front("Endnotes", {
      set par(leading: 0pt, spacing: 12pt)
      slots.endnotes
    })
  }
  if slots.bibliography != none { front("References", render-bib(slots.bibliography, leading: 0pt, entry-spacing: 12pt)) }
  if "appendix" in slots {
    pagebreak(weak: true)
    heading(numbering: none)[Appendices]
    counter(heading).update(0)
    set heading(supplement: [Appendix], numbering: (..n) => {
      let nums = n.pos().filter(x => x > 0)
      if nums.len() == 1 { [Appendix #numbering("A", nums.first())] }
      else { numbering("A.1", ..nums) }
    })
    show heading.where(level: 1): h => context {
      if counter(heading).at(h.location()).first() > 1 { pagebreak(weak: true) }
      h
    }
    slots.appendix
  }
}
