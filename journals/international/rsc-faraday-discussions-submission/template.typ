#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let value(k) = meta.at(k, default: "")
  let auth = if meta.is_blind { () } else { meta.authors }
  let au(a)={let raw=auth.map(b=>b.at("affiliation_list",default:())).flatten();
a.at("affiliation_list",default:()).map(u=>{let key=u.at("name",default:"");
let v=raw.find(x=>x.at("name",default:"")==key and x.at("name_en",default:"") not in ("",none));
if v!=none{v.name_en}else{key}}).filter(v=>v not in ("",none)).dedup()}
  let units = auth.map(au).flatten().dedup()
  let contacts = auth.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let mark = numbering.with("a")
  let journal = [Faraday Discussions]
  set document(title: meta.title, author: auth.map(a => a.name))
  set page(paper: "a4", margin: (x: 42.7pt, top: 69pt, bottom: 87.9pt), header: context {
    if counter(page).get().first() > 1 {
      set text(size: 9pt, font: latin-sans)
      [PAPER #h(1fr) #journal]
    }
  }, footer: context {
    let n = counter(page).get().first()
    if n > 1 {
      set text(size: 7pt, font: latin-sans)
      if calc.odd(n) { align(right, [#journal | #n]) } else { align(left, [#n | #journal]) }
    }
  })
  set text(font: latin-sans, size: 9pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 3.6pt, spacing: 3.6pt)
  block(text(size: 16pt, journal))
  v(13pt)
  block(width: 100%, fill: rgb("#9cb8c7"), inset: (x: 8.5pt, y: 11pt), text(size: 16pt)[PAPER])
  v(24pt)
  block(sticky: true, text(size: 14.5pt, weight: "bold", meta.title))
  if auth.len() > 0 {
    block(above: 9pt, text(size: 10pt, auth.map(a => {
      let ids=au(a).map(u=>mark(units.position(b=>b==u)+1))
      [#a.name#super((if a.at("corresponding", default: false) {"*"} else {""})+ids.join(","))]
    }).join([, ], last: [ and ])))
  }
  if "abstract" in slots { block(above: 44pt, below: 16pt, text(size: 8pt, slots.abstract)) }
  if units.len() > 0 or contacts.len() > 0 {
    place(bottom + left, float: true, clearance: 9pt, block(width: 74%, {
      set text(size: 7pt, style: "italic")
      set par(justify: false, leading: 3pt, spacing: 3pt)
      line(length: 100%, stroke: 0.3pt)
      for (i, u) in units.enumerate() { [#super(mark(i + 1)) #u]; parbreak() }
      for a in contacts { [#super(text("*")) #a.name: #link("mailto:" + a.email, a.email)]; parbreak() }
    }))
  }
  set heading(numbering: none)
  show heading: set text(size: 9pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading: set par(justify: false)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind:table): f=>{
    if f.caption!=none{block(width:100%,sticky:true,below:f.gap,align(left,f.caption))}
    set align(center)
    show block:set block(breakable:true)
    f.body
  }
  show figure.caption: set figure.caption(separator: h(0.5em))
  show figure.caption: set text(size: 8pt)
  show figure.caption: set align(left)
  show figure.caption.where(kind:image): it => block(width:100%,it)
  show footnote.entry: set text(size: 7pt)
  show table: set text(size: 8pt)
  let statement(label, v) = if v != "" { heading(label); v }
  {
    set par(spacing:9.9pt)
    slots.body
  }
  if not meta.is_blind { statement([Author contributions], value("contributions")) }
  statement([Conflicts of interest], value(if meta.is_blind {"anonymous_conflicts"} else {"conflicts"}))
  statement([Data availability], value(if meta.is_blind {"anonymous_data"} else {"data"}))
  if not meta.is_blind and "acknowledgements" in slots { heading[Acknowledgements]; slots.acknowledgements }
  if slots.bibliography != none and slots.bibliography != [] {
    heading[Notes and references]
    if "notes" in slots { slots.notes }
    render-bib(slots.bibliography, size: 8pt, leading: 3pt, entry-spacing: 3pt, hanging-indent: 10pt)
  }
  if "notes" in slots and (slots.bibliography == none or slots.bibliography == []) { heading[Notes]; slots.notes }
  if "appendix" in slots { heading[Appendix]; slots.appendix }
}
