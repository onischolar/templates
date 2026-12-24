#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let m(k, fallback: "") = meta.at(k, default: fallback)
  let s(k) = slots.at(k, default: [])
  let title = m("title")
  let ks = m("keywords_list", fallback: ())
  set document(title: title,author:())
  set text(font: latin-sans, size: 12pt, lang: "en", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set page(paper: "a4", margin: (left: 60pt, top: 55.68pt, right: 55.2pt, bottom: 55.2pt), numbering: none,
    footer-descent: 14.4pt, footer: context {
      block(width: 100%, {
        line(length: 100%, stroke: .45pt + luma(207))
        v(0.5pt)
        align(right, text(size: 10pt, [#text(tracking: 3.18pt, fill: luma(103), [Postdoctoral Global Reach Program]) #text(weight: "bold")[|] #counter(page).display("1")]))
      })
    })
  set par(justify: false, first-line-indent: 0pt, leading: 1.8pt, spacing: 1.8pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 1.8pt, below: 1.8pt)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14.04pt)
  set table(align: left + top)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind:image):it=>context{let gap=text.size+par.leading;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  show figure.caption: c => if c.kind in (image, table) {
    block(width: 100%, sticky: c.kind == table, inset: 0pt, align(left,c))
  } else {c}
  let cell(label, body, last: false) = block(
    width: 431.74pt, breakable: true, above: 0pt, below: 0pt,
    inset: (left: 5.4pt, right: 5.4pt, top: 0.33pt, bottom: 22.67pt),
    stroke: (left: .48pt + luma(75), right: .48pt + luma(75), top: .48pt + luma(75), bottom: if last {.48pt + luma(75)} else {none}),
    { heading(level:2, label); body }
  )
  heading[4. RESEARCH PROPOSAL TEMPLATE (MAXIMUM 3 PAGES)]
  v(10.8pt)
  block(inset:(left:18.02pt), breakable:true, {
    cell([Title (Title)], title)
    cell([Sustainable Development Goals (SDGs)], s("sdgs"))
    cell([Abstract (100–250 words)], s("abstract"))
    cell([Background (Background)], s("background"))
    cell([Research Objective (Objective)], s("objectives"))
    cell([Novelty (Novelty)], s("novelty"))
    cell([Methodology (Method)], s("body"))
    cell([Publication Output Target (Output)], s("publication-target"))
    cell([References (Pustaka)], {
      if (slots.at("bibliography", default: none) not in (none, [], [ ])) { render-bib(s("bibliography"), size:12pt, leading:1.8pt, entry-spacing:1.8pt) }
    })
    cell([Keywords (Kata Kunci)], ks.join(", "), last:true)
  })
}
