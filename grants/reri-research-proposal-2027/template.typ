
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let m(k, d: none) = meta.at(k, default: d)
  let ok(x) = x not in (none, "", [], [ ], ())
  let named = if m("is_blind", d: false) { () } else { m("authors", d: ()) }
  let show-structure = ("research_objective", "methodology", "data_sets", "third_party_data", "timetable").any(k => ok(s(k)))
  let size = 12pt
  let pitch = 27.6pt
  let lead = pitch - size
  set document(title: m("title", d: ""), author: named.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, header: none, footer: none, numbering: none)
  set text(font: latin-serif, lang: "en", region: "US", size: size, top-edge: size, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: 0pt, justify: false)
  set heading(numbering: "1.1", outlined: false)
  show heading: hd => context {
    let index = if hd.numbering == none { [] } else { counter(heading).at(hd.location()) }
    let mark = if hd.numbering == none { [] } else { [#numbering(hd.numbering, ..index)#h(.55em)] }
    block(width: 100%, sticky: true, above: lead + 5pt, below: lead, strong([#mark#hd.body]))
  }
  set math.equation(numbering: "(1)")
  show raw.where(block: true): oni-raw-block
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set block(breakable:true)
  set figure(gap: 6pt, numbering: "1")
  show figure.where(kind: image): f => {
    if f.placement == none { block(above: pitch, below: pitch, f) }
    else { set place(clearance: calc.max(pitch.to-absolute(), place.clearance.to-absolute())); f }
  }
  show figure.caption: c => block(width: 100%, sticky: c.kind == table, align(left, c))
  set table(align: left + top, inset: (x: 5pt, y: 4pt), stroke: .4pt)
  show table.cell: set par(first-line-indent: 0pt, justify: false)
  let contact-line(p) = {
    let addresses = p.affiliation_list.map(a => {
      let e = a.at("name_en", default: "")
      if ok(e) { e } else { a.name }
    }).filter(ok).dedup()
    let phone = p.at("phone", default: p.at("telephone", default: ""))
    let email = p.at("email", default: "")
    let identity = (strong(p.name),) + addresses + (if ok(phone) { "Phone: " + str(phone) }, if ok(email) { "Email: " + str(email) })
    par(identity.filter(ok).join(" • "))
  }
  block(width: 100%, sticky: true, below: lead, strong(m("title", d: "")))
  for a in named { contact-line(a) }
  if named.len() > 0 and ok(m("contacts")) { m("contacts") }
  if ok(s("abstract")) {
    heading(numbering: none)[Abstract]
    s("abstract")
  }
  pagebreak(weak: true)
  let prose(c) = {
    set par(first-line-indent: (amount: 12pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show footnote.entry: set par(first-line-indent: 0pt)
    c
  }
  let section(title, k) = if ok(s(k)) {
    heading(numbering: none, title)
    prose(s(k))
  }
  if show-structure {
    section([1. Research Objective], "research_objective")
    section([2. Methodology], "methodology")
    if ok(s("data_sets")) or ok(s("third_party_data")) {
      heading(numbering: none)[3. Data Sets and Availability]
      if ok(s("data_sets")) { prose(s("data_sets")) }
      section([Third-Party Data Acquisition], "third_party_data")
    }
    section([4. Research Project Timetable], "timetable")
  }
  if show-structure { set heading(numbering:none); prose(s("body")) } else { prose(s("body")) }
  if named.len() > 0 and ok(s("acknowledgements")) { section([Acknowledgements], "acknowledgements") }
  if slots.at("bib_entries", default: ()).len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(numbering: none)[References]
    {set par(first-line-indent:0pt,hanging-indent:.5in,leading:lead,spacing:lead); slots.at("bib_manual", default: none)}
    for entry in slots.at("bib_entries") {
      let target=entry.at("target",default:none)
      let index=entry.at("label",default:none)
      block(width:100%,above:0pt,below:lead,breakable:false,{
        set par(first-line-indent:0pt,hanging-indent:.5in)
        let item=if index==none {entry.body}else{[#index #entry.body]}
        if target==none {par(item)}else{[#par(item)#label(target)]}
      })
    }
  }
  if ok(s("appendix")) { prose(s("appendix")) }
}
