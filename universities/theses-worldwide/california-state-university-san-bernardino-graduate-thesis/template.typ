#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let authors = names.join(", ")
  let kind = get("document_kind", d: "thesis")
  let kind-title = if kind == "dissertation" { "Dissertation" } else if kind == "project" { "Project" } else { "Thesis" }
  let title = upper(meta.title)
  let committee = if meta.is_blind { () } else { get("committee").split("\n").filter(x => x != "") }
  let sz = 12pt
  let lead = 15.6pt
  let single = 1.8pt
  let body-step = sz + lead
  let margin-spec = (top: 1.25in, bottom: 1.25in, left: 1.5in, right: 1in)
  let word(n) = ("ZERO", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE", "TEN", "ELEVEN", "TWELVE", "THIRTEEN", "FOURTEEN", "FIFTEEN", "SIXTEEN", "SEVENTEEN", "EIGHTEEN", "NINETEEN", "TWENTY").at(n, default: str(n))
  let chapter-num(..ns) = [Chapter #word(ns.pos().first())]
  let seq(c) = if c.has("children") { c.children.map(seq).flatten() } else { (c,) }
  let is-top(c) = c.func() == heading and { let l = c.fields().at("level", default: auto); if l == auto { c.fields().at("depth", default: 1) == 1 } else { l == 1 } }
  let body = if has(at("body")) { seq(oni-run-in-headings(at("body"), levels: (4,))) } else { () }
  let app = if has(at("appendix")) { seq(oni-run-in-headings(at("appendix"), levels: (4,))) } else { () }
  let folio(fmt) = context align(center, counter(page).display(fmt))
  let divider() = pdf.artifact(line(length: 2in, stroke: .45pt))
  let institution() = {
    [A #kind-title]
    linebreak()
    [Presented to the]
    linebreak()
    [Faculty of]
    linebreak()
    [California State University,]
    linebreak()
    [San Bernardino]
  }
  let list-names() = {
    if names.len() > 4 {
      grid(columns: (1fr, 1fr), align: center, row-gutter: lead, column-gutter: 12pt, ..names)
    } else {
      for a in names { a; linebreak() }
    }
  }
  set document(title: meta.title, author: names)
  show: oni-academic-defaults
  set page(paper: "us-letter", margin: margin-spec, header: none, footer: none)
  set text(font: ("Arial",) + latin-sans, size: sz, top-edge: sz, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  align(center, {
    title
    v(1fr)
    divider()
    v(1fr)
    institution()
    v(1fr)
    divider()
    v(1fr)
    [In Partial Fulfillment]
    linebreak()
    [of the Requirements for the Degree]
    if has(get("degree_name")) {
      linebreak()
      get("degree_name")
    }
    if has(get("program")) {
      linebreak()
      [in]
      linebreak()
      get("program")
      if has(get("concentration")) { [:]; linebreak(); get("concentration") }
    }
    v(1fr)
    divider()
    v(1fr)
    [by]
    linebreak()
    list-names()
    if has(get("graduation")) { get("graduation") }
  })
  if has(at("body")) or has(at("abstract")) or has(at("appendix")) or has(at("bibliography")) or has(at("bib_manual")) {
    pagebreak(weak: true)
    align(center, {
      title
      v(1fr)
      divider()
      v(1fr)
      institution()
      v(1fr)
      divider()
      v(1fr)
      [by]
      linebreak()
      list-names()
      if has(get("graduation")) { get("graduation"); linebreak() }
      [Approved by:]
      if committee.len() > 0 {
        v(1fr)
        for m in committee { m; parbreak() }
      }
      v(1fr)
    })
    if has(authors) and has(get("copyright_year")) {
      pagebreak(weak:true)
      v(2.75in)
      align(center, [© #get("copyright_year") #authors])
    }
    pagebreak(weak:true)
    set page(numbering:"i", footer: folio("i"), footer-descent: 24pt)
    counter(page).update(3)
    set par(first-line-indent: (amount:.5in, all:true), leading:lead, spacing:lead, justify:false)
    let major(n,c,outlined:true) = {
      pagebreak(weak:true)
      {
        show heading:set text(size:sz,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
        show heading.where(level:1): it => block(width:100%,above:0pt,below:lead,sticky:true,align(center,it.body))
        heading(level:1,numbering:none,outlined:outlined,n)
      }
      c
    }
    if has(at("abstract")) { major([ABSTRACT],at("abstract")) }
    if not meta.is_blind and has(at("acknowledgements")) { major([ACKNOWLEDGMENTS],at("acknowledgements")) }
    if not meta.is_blind and has(at("dedication")) {
      pagebreak(weak:true)
      context {
        let next = counter(page).get().first()
        {
          set page(numbering:none,footer:none)
          major([DEDICATION],at("dedication"),outlined:false)
        }
        pagebreak(weak:true)
        counter(page).update(next)
      }
    }
    major([TABLE OF CONTENTS],{
      set par(first-line-indent:0pt,leading:single,spacing:lead)
      show outline.entry:e => block(above:lead,below:0pt,sticky:e.level==1,link(e.element.location(),e.indented(
        if e.element.supplement == [Appendix] {[APPENDIX #numbering("A",counter(heading).at(e.element.location()).first()): ]}
        else if e.element.numbering == none { [] }
        else if e.level==1 {[CHAPTER #word(counter(heading).at(e.element.location()).first()): ]}
        else { [] },
        [#if e.level==1{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
      )))
      outline(title:none,depth:int(get("toc_depth",d:"2")),indent:.5in)
    },outlined:false)
    for (k,n) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])) {
      context {
        let target = figure.where(kind:k,outlined:true)
        if query(target).len()>0 {
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:lead)
            show outline.entry:e => block(above:lead,below:0pt,link(e.element.location(),e.indented(
              [#e.prefix(). ],
              [#e.body() #box(width:1fr,repeat([.],gap:.07em)) #e.page()]
            )))
            outline(title:none,target:target)
          })
        }
      }
    }
    pagebreak(weak:true)
    set page(numbering:"1",footer:folio("1"))
    counter(page).update(1)
    set heading(numbering:chapter-num)
    show heading.where(level:1):set heading(supplement:[Chapter])
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    show heading.where(level:6):set heading(numbering:none)
    show heading:set text(size:sz,weight:"regular")
    show heading.where(level:1):set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading.where(level:2):set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading.where(level:3):set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading.where(level:5):set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading.where(level:6):set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading.where(level:5):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:6):set block(width:100%,above:lead,below:lead,sticky:true)
    show heading.where(level:1):it => block(width:100%,above:0pt,below:2*lead+sz,sticky:true,align(center,{
      set par(first-line-indent:0pt,leading:lead)
      [CHAPTER #context word(counter(heading).get().first()):]
      linebreak()
      upper(it.body)
    }))
    show heading.where(level:2):it => block(width:100%,above:lead+body-step,below:lead,sticky:true,align(center,it.body))
    show heading.where(level:3):it => block(width:100%,above:lead,below:lead,sticky:true,align(left,underline(it.body)))
    show heading.where(level:4):it => [#underline(it.body). ]
    show heading.where(level:5):set text(style:"italic")
    show heading.where(level:6):set text(style:"italic",weight:"regular")
    set figure(numbering:"1",gap:6pt)
    set figure.caption(separator:[. ])
    show figure:set block(above:body-step,below:body-step)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set block(width:100%,below:4pt)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set math.equation(numbering:"(1)")
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    counter(heading).update(0)
    for node in body {
      if is-top(node) { pagebreak(weak:true) }
      node
    }
    if has(at("appendix")) {
      pagebreak(weak:true)
      counter(heading).update(0)
      {
        set figure(outlined:false)
        set heading(numbering:"A",supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:1):it => {
          v(2.75in)
          block(width:100%,above:0pt,below:0pt,align(center,{
            set par(first-line-indent:0pt,leading:lead)
            [APPENDIX #context counter(heading).display("A")]
            linebreak()
            upper(it.body)
          }))
          pagebreak(weak:true)
        }
        if not app.any(is-top){heading(level:1,[Supplementary Material])}
        for node in app {
          if is-top(node){pagebreak(weak:true)}
          node
        }
      }
    }
    if has(at("bib_manual")) or has(at("bibliography")) {
      let ref-name = if get("bibliography_heading") == "works-cited" { [WORKS CITED] } else if get("bibliography_heading") == "bibliography" { [BIBLIOGRAPHY] } else {[REFERENCES]}
      major(ref-name,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        if has(at("bibliography")) {render-bib(at("bibliography"),hanging-indent:.5in,leading:lead,entry-spacing:lead)}
      })
    }
  }
}
