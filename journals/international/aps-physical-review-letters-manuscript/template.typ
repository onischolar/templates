#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let blind = meta.at("is_blind", default: false)
  let authors = if blind { () } else { meta.at("authors", default: ()) }
  let aff(a) = a.at("affiliation_list", default: ()).map(u => u.name).filter(has).dedup()
  let units = authors.map(aff).flatten().dedup()
  let names = authors.map(a => {
    let nums = aff(a).map(u => str(units.position(v => v == u) + 1))
    let ids = nums.join(",")
    [#a.name#if ids != "" { super(ids) }]
  }).join([, ])
  set document(title: g("title"), author: authors.map(a => a.name))
  set page(paper: "us-letter", columns: 2, margin: (left: 54pt, right: 50pt, top: 53pt, bottom: 64pt), numbering: "1", number-align: top + right)
  set columns(gutter: 18pt)
  set text(font: latin-serif, size: 10pt, lang: "en", fill: black, top-edge: 0.9em, bottom-edge: -0.2em)
  set par(justify: true, first-line-indent: 10pt, leading: 1.5pt, spacing: 2pt)
  set heading(numbering: none)
  show heading: set text(size: 9pt, weight: "bold")
  show heading: set block(width: 100%, above: 10pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(weight: "bold")
  show heading.where(level: 2): set align(center)
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  set math.equation(numbering: "(1)", supplement: [Eq.])
  show figure.where(kind: image): set figure(supplement: [FIG.])
  show figure.where(kind: table): set figure(supplement: [TABLE], numbering: "I")
  set figure(gap: 5pt)
  show figure: set block(above: 7pt, below: 7pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt)
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 2pt)
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt)
  place(top, scope: "parent", float: true, clearance: 12pt, block(width: 100%)[
    #set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    #align(center)[
      #block(width: 100%, below: 12pt)[#text(size: 12pt, weight: "bold", g("title"))]
      #if authors.len() > 0 {
        block(width: 100%, below: 4pt, names)
        for (i, u) in units.enumerate() {
          block(width: 100%, above: 0pt, below: 2pt)[#text(size: 9pt, style: "italic")[#super(str(i + 1)) #u]]
        }
        if has(g("collaboration")) { block(width: 100%, below: 5pt)[(#g("collaboration"))] }
      }
    ]
    #if has(s("abstract")) {
      pad(x: 55pt, top: 7pt)[#set text(size: 9pt); #set par(justify: true, first-line-indent: 9pt); #s("abstract")]
    }
  ])
  if not blind and has(g("corresponding_contact")) { footnote(g("corresponding_contact")) }
  s("body")
  if not blind and has(s("acknowledgements")) {
    [#emph[Acknowledgments.—] #s("acknowledgements")]
  }
  if has(s("bibliography")) or has(s("bib_manual")) or slots.at("bib_entries", default: ()).len() > 0 {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 9pt, leading: 2pt, entry-spacing: 2pt)
  }
  if has(s("appendix")) {
    heading(numbering:none)[End Matter]
    counter(heading).update(0)
    let ap=s("appendix")
    let nodes=if ap.has("children"){ap.children}else{(ap,)}
    let main=nodes.filter(x=>x.func()==heading and x.at("depth",default:1)==1)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 {
        if main.len()==1 {[Appendix:]}
        else {[Appendix #numbering("A",n.first()):]}
      } else {numbering("A.1",..n)}
    },supplement:[Appendix])
    show heading.where(level:1): h=>{
      counter(math.equation).update(0)
      h
    }
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    if main.len()==0{
      heading(level:1,numbering:none)[Appendix]
      counter(math.equation).update(0)
    }
    ap
  }
}
