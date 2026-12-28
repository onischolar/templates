#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align: left)
  let has(x) = x not in (none, "", [], [ ])
  let s(k) = slots.at(k, default: none)
  let m(k, default: "") = {
    let x = meta.at(k, default: default)
    if x == none { default } else { x }
  }
  let blind = m("is_blind", default: false)
  let authors = if blind { () } else { m("authors", default: ()) }
  let units = authors.map(a => {
    let us = a.at("affiliation_list", default: ()).map(u => u.at("name", default: "")).filter(has)
    if us.len() > 0 { us } else if has(a.at("affiliation", default: "")) { (a.affiliation,) } else { () }
  })
  let orgs = units.flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let article = m("article_type", default: "Original Paper")
  set document(title: m("title"), author: authors.map(a => a.at("name", default: "")))
  set page(paper: "a4", margin: (top: 26mm, bottom: 26mm, left: 19mm, right: 19mm), header: none, numbering: none, footer: context align(center, text(size: 12pt, counter(page).display("1"))))
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: 5pt, spacing: 5pt, justify: true)
  set par.line(numbering: "1", numbering-scope: "document", number-clearance: 8pt, number-align: right)
  set heading(numbering: none)
  show heading.where(level: 1): set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set block(above: 5pt, below: 5pt, sticky: true)
  show heading.where(level: 2, numbering: none): it => text(size:12pt,weight:"regular",style:"italic")[#it.body #h(1em)]
  show heading.where(level: 3): set text(size:12pt,weight:"bold")
  show heading.where(level: 4): set text(size:12pt,weight:"bold")
  show heading.where(level: 5): set text(size:12pt,weight:"bold")
  show heading.where(level: 6): set text(size:12pt,weight:"bold")
  set figure(gap: 7pt)
  show figure.where(kind: image): set figure(supplement: [Fig.], numbering: "1")
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 12pt, weight: "regular")
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption: set par.line(numbering: none)
  show figure: set block(above: 5pt, below: 5pt)
  show table: set text(font: ("Arial",) + latin-sans, size: 10pt)
  show table: set par.line(numbering: none)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set math.equation(numbering: "(1)")
  set footnote(numbering: n => range(n).map(_ => "*").join(""))
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par.line(numbering: none)
  set footnote.entry(clearance: 5pt, gap: 3pt)
  {
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
    if has(m("title")) or authors.len() > 0 {
      block(sticky: true, strong([Article Type]))
      block(width: 100%, emph(article))
      if has(m("research_field")) { block(width: 100%, m("research_field")) }
    }
    if has(m("title")) {
      v(5pt)
      block(sticky: true, strong([Title]))
      block(width: 100%, m("title"))
    }
    if authors.len() > 0 {
      v(5pt)
      block(sticky: true, strong([Authors]))
      block(width: 100%, authors.enumerate().map(((i,a)) => {
        let marks = units.at(i).map(u => str(orgs.position(x => x == u) + 1))
        [#a.at("name", default: "")#if marks.len()>0 { super(marks.join(",")) }#if a.at("corresponding", default:false) { super("*") }]
      }).join([, ], last: if authors.len() > 2 { [, and ] } else { [ and ] }))
      if orgs.len() > 0 {
        v(5pt)
        block(sticky: true, strong([Address:]))
        for (i,u) in orgs.enumerate() { block(width:100%, [#str(i+1) #u]) }
      }
    }
    if has(m("running_title")) {
      v(5pt)
      block(sticky:true, strong([Running Title]))
      block(width:100%,m("running_title"))
    }
    if contacts.any(a => has(a.at("email", default:""))) {
      v(5pt)
      block(sticky:true, strong([#text("*")E-Mail]))
      for a in contacts {
        if has(a.at("email", default:"")) { block(width:100%,a.email) }
      }
    }
    if has(m("abbreviations")) {
      v(5pt)
      block(sticky:true,strong([Abbreviations]))
      block(width:100%,m("abbreviations"))
    }
  }
  if has(s("abstract")) or m("keywords_list", default:()).len()>0 {
    pagebreak(weak:true)
    if has(s("abstract")) {
      heading(numbering:none,[Abstract:])
      s("abstract")
    }
    let kw=m("keywords_list",default:())
    if kw.len()>0 {
      heading(numbering:none,[Keywords:])
      set par(first-line-indent:0pt)
      kw.join(", ")
    }
  }
  if has(s("body")) {
    pagebreak(weak:true)
    oni-run-in-headings(s("body"), levels: (2,))
  }
  if not blind and has(s("acknowledgements")) {
    heading(numbering:none,[Acknowledgements])
    s("acknowledgements")
  }
  if has(s("conflict-of-interest")) {
    heading(numbering:none,[Conflict of interest])
    s("conflict-of-interest")
  }
  if has(s("nomenclature")) {
    heading(numbering:none,[Nomenclature])
    s("nomenclature")
  }
  if has(s("bibliography")) {
    pagebreak(weak:true)
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt,hanging-indent:36pt)
  }
  if has(s("url-cited")) {
    heading(numbering:none,[URL cited])
    s("url-cited")
  }
  if has(s("appendix")) {
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    {
      set heading(numbering:"A.1", supplement: [Appendix])
      s("appendix")
    }
  }
  if has(s("tables")) {
    pagebreak(weak:true)
    set par.line(numbering:none)
    s("tables")
  }
  context{
    let fs=query(figure.where(kind:image)).filter(f=>f.caption!=none and f.numbering!=none)
    if has(s("figure-legends")) or fs.len()>0 {
      pagebreak(weak:true)
      heading(numbering:none,[Figure legends])
      if has(s("figure-legends")){s("figure-legends")}
      else{
        for f in fs {
          let c=f.caption
          let n=numbering(f.numbering,..c.counter.at(f.location()))
          block(width:100%,link(f.location(),[#c.supplement #n. #c.body]))
        }
      }
    }
  }
  if has(s("figures")) { pagebreak(weak:true); set par.line(numbering:none); s("figures") }
  if has(s("graphical-abstract")) {
    pagebreak(weak:true)
    heading(numbering:none,[Graphical abstract])
    show figure.where(kind:image):set figure(numbering:none)
    s("graphical-abstract")
  }
  if has(s("supplementary")) { pagebreak(weak:true);heading(numbering:none,[Supplementary material]);s("supplementary") }
}
