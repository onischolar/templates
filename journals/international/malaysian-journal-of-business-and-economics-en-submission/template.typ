#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  let get(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in ("",none,(),[])
  let a = if get("is_blind") == true {()} else {get("authors", d: ())}
  let nm(x) = if has(x.at("name_en", default: "")) {x.name_en} else {x.name}
  let af(x) = x.at("affiliation_list", default: ()).filter(u => has(u.name))
  let listing = a.map(af).flatten()
  let unit(k) = {
    let r = listing.find(u => u.name == k and has(u.at("name_en", default: "")))
    if r == none {k} else {r.name_en}
  }
  let address = if a.len() > 0 and has(get("author_postal_addresses")) {get("author_postal_addresses").split("\n")} else {()}
  let mail(s) = link("mailto:" + s, s.replace(regex("[@._+-]"), m => m.text + str(sym.zws)))
  set document(title: meta.title, author: a.map(nm))
  set page(paper: "a4", margin: 1in)
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set par(leading: 1.8pt, spacing: 1.8pt, first-line-indent: 0pt)
  let band(c) = block(width: 100%, sticky: true, above: 12pt, below: 5pt, align(center, strong(upper(c))))
  show heading: h => if h.level == 1 {band(h.body)} else {
    block(width: 100%, sticky: true, above: 9pt, below: 4pt, align(left, emph(h.body)))
  }
  set heading(numbering: none)
  show ref: r => if r.form == "normal" and r.element != none and r.element.func() == heading {link(r.element.location(), r.element.body)} else {r}
  set table(stroke: .45pt, inset: (x: 4pt, y: 3pt))
  show table: set par(leading: 1.8pt, spacing: 1.8pt)
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure(gap: 5pt)
  align(center, text(size: 14pt, top-edge: 14pt, bottom-edge: 0pt, weight: "bold", upper(meta.title)))
  v(12pt)
  for (i,x) in a.enumerate() {
    block(width: 100%, breakable: false, below: 7pt, align(center, {
      nm(x)
      for key in af(x).map(u => u.name).dedup() {linebreak(); unit(key)}
      if i < address.len() and has(address.at(i)) {linebreak(); address.at(i)}
      if has(x.at("email", default: "")) {
        linebreak()
        if x.at("corresponding", default: false) {[Corresponding author: ]}
        mail(x.email)
      }
    }))
  }
  if "abstract" in slots {band([Abstract]); slots.abstract}
  if has(get("keywords_list")) {
    block(width: 100%, above: 6pt, [#strong[Keywords:] #get("keywords_list").join(", ")])
  }
  {
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table:set par(first-line-indent:0pt)
    slots.body
  }
  if a.len()>0 and "acknowledgements" in slots {band([Acknowledgements]); slots.acknowledgements}
  if slots.at("bibliography",default:none) not in (none,[]) {
    band([References])
    { {set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,hanging-indent:36pt);
slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(entries: slots.bib_entries, mode: "hanging", hanging-indent: 36pt, leading: 1.8pt, entry-spacing: 1.8pt)}}
  }
  if "appendix" in slots {slots.appendix}
}
