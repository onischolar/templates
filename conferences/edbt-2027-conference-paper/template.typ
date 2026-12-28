#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: [])
  let has(x) = x not in (none, "", [], [ ], ())
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let sup(a) = affiliations(a).map(u => str(units.position(x => x == u) + 1)).join(",")
  let sect(k, name) = {
    if has(s(k)) {
      heading(level: 1, numbering: none, name)
      s(k)
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper:"a4", margin:(left:54pt,right:54pt,top:82pt,bottom:84pt), columns:2, numbering:none, header:context if here().page()>1 { set text(font:("Linux Biolinum O",)+latin-sans,size:7pt); grid(columns:(1fr,1fr),align:(left,right),column-gutter:12pt,if calc.odd(here().page()){g("running_title",d:meta.title)}else{[EDBT ’27, 6–9 April 2027, Lille (France)]},if calc.odd(here().page()){[EDBT ’27, 6–9 April 2027, Lille (France)]}else{if meta.is_blind{[]}else{g("running_authors")}}) })
  set text(font: ("Linux Libertine O",) + latin-serif, size: 9pt, top-edge: 1em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: 10pt, leading: 2pt, spacing: 2pt, justify: true)
  set heading(numbering: "1.1")
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 7pt, below: 3pt, sticky: true)
  show heading.where(level: 2): set text(size: 11pt)
  show heading.where(level: 3): set text(size: 9pt, style: "italic")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(size: 9pt, style: "italic", weight: "regular")

  set figure(gap: 6pt)
  set figure.caption(separator: [: ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt, justify: false)
  show figure.caption: c => block(width: 100%, sticky: c.position == top, align(left, c))
  set table(align: left + top, inset: (x: 3pt, y: 3pt))
  show table.cell: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 8pt, below: 8pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set columns(gutter:24pt)
  let mode=g("mode",d:"review")
  let front={
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    if has(meta.title) { align(center,text(font:("Linux Biolinum O",)+latin-sans,size:17pt,weight:"bold",meta.title)) }
    if authors.len()>0 {
      v(12pt)
      for row in authors.chunks(3) {
        grid(columns:row.map(_=>1fr),column-gutter:10pt,..row.map(a=>align(center,block(width:100%,{
          text(size:12pt,a.name)
          for u in affiliations(a){block(width:100%,text(size:10pt,u))}
          if has(a.at("email",default:"")){text(size:10pt,link("mailto:"+a.email,a.email))}
        }))))
        v(8pt)
      }
    }
  }
  place(top,scope:"parent",float:true,clearance:8pt,front)
  set par.line(numbering: n=>text(size:6pt,fill:red,str(n)),numbering-scope:"document",number-clearance:12pt) if mode=="review" and g("line_numbers",d:true)
  show table: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  sect("abstract",[Abstract])
  if meta.keywords_list.len()>0{heading(numbering:none)[Keywords];meta.keywords_list.join(", ");parbreak()}
  if mode=="final" and not meta.is_blind and has(g("publication_line")){
    place(bottom+left,scope:"column",float:true,clearance:4pt,block(width:100%,{
      set text(size:7pt)
      set par(first-line-indent:0pt,justify:false,leading:2pt)
      line(length:36pt,stroke:.4pt)
      emph[EDBT ’27, Lille (France)]
      linebreak()
      g("publication_line")
    }))
  }
  s("body")
  if not meta.is_blind{sect("acknowledgements",[Acknowledgments])}
  if has(s("appendix")) {
    let ap = s("appendix")
    let pieces = ap.at("children", default: (ap,))
    let starts = range(pieces.len()).filter(i => pieces.at(i).func() == heading and pieces.at(i).at("depth", default: 1) == 1)
    for i in range(calc.max(1, starts.len())) {
      let letter = numbering("A", i + 1)
      let first = if i == 0 { 0 } else { starts.at(i) }
      let last = starts.at(i + 1, default: pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 { letter } else { letter + "." + n.pos().slice(1).map(str).join(".") })
        show heading.where(level: 1): h => block(width: 100%, sticky: true, strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
        show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
        set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
        if starts.len() == 0 { heading(level: 1, [Appendix]) }
        pieces.slice(first, last).join()
      }
    }
  }
  sect("artifacts",[Artifacts])
  if has(s("bibliography")) {
    heading(numbering: none)[References]
    render-bib(s("bibliography"), size: 8pt, leading: 2pt, entry-spacing: 2pt, hanging-indent: 1em)
  }
}
