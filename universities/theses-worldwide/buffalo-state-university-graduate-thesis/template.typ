#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let get(k, default: "") = meta.at(k, default: default)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let names = if meta.is_blind { () } else { meta.authors.map(a => a.name) }
  let font = if get("typeface") == "arial" { ("Arial",) + latin-sans } else { ("Times New Roman",) + latin-serif }
  let left-margin = if get("binding", default: false) { 1.5in } else { 1in }
  let size = 12pt
  let lead = 15.6pt
  let single = 1.8pt
  let author-block = names.join(linebreak())
  let seq(c) = if c.has("children") { c.children.map(seq).flatten() } else { (c,) }
  let is-top(c) = c.func() == heading and { let l = c.fields().at("level", default: auto); if l == auto { c.fields().at("depth", default: 1) == 1 } else { l == 1 } }
  let app = if has(at("appendix")) { seq(at("appendix")) } else { () }
  let folio(fmt) = context align(right, counter(page).display(fmt))
  let cover() = {
    set par(first-line-indent:0pt, leading:single, spacing:single)
    v(.45in)
    align(center,{
      [State University of New York]
      linebreak()
      [College at Buffalo]
      if has(get("department")) { linebreak(); get("department") }
      v(2em)
      meta.title
      v(1em)
      [A Thesis in]
      if has(get("program")) { linebreak(); get("program") }
      v(1em)
      [by]
      if names.len() > 0 { v(1em); author-block }
      v(1em)
      [Submitted in Partial Fulfillment]
      linebreak()
      [of the Requirements]
      linebreak()
      [for the Degree of]
      v(1em)
      get("degree_name")
      if has(get("graduation")) { linebreak(); get("graduation") }
      if not meta.is_blind and (has(get("advisor")) or has(get("department_head"))) {
        v(4em)
        [Approved by:]
        if has(get("advisor")) {
          v(4em)
          get("advisor")
          if has(get("advisor_title")) { linebreak(); get("advisor_title") }
          linebreak()
          [Chairperson of the Committee/Thesis Adviser]
        }
        if has(get("department_head")) {
          v(2em)
          get("department_head")
          if has(get("department_head_title")) { linebreak(); get("department_head_title") }
        }
      }
    })
  }
  set document(title: meta.title, author: names)
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:(top:1in,bottom:1in,left:left-margin,right:1in),header:none,footer:none)
  set text(font:font,size:size,lang:"en",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  show heading: set text(size:size,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading: set block(width:100%,above:lead+size,below:lead,sticky:true)
  show heading.where(level:1): set align(center)
  show heading.where(level:3): set text(style:"italic")
  set heading(numbering:none)
  let major(n,c,outlined:true) = {
    pagebreak(weak:true)
    heading(level:1,numbering:none,outlined:outlined,n)
    c
  }
  if has(at("abstract")) {
    if get("abstract_title",default:false) {
      set par(first-line-indent:0pt,leading:single)
      align(center,{[Abstract of Thesis];v(2em);meta.title;v(1em);author-block})
      pagebreak(weak:true)
    }
    set page(numbering:"i",header:folio("i"),header-ascent:0pt)
    major([Abstract of Thesis],at("abstract"))
    pagebreak(weak:true)
  }
  {
    set page(header:none,footer:none)
    cover()
  }
  if has(at("body")) or has(at("appendix")) or has(at("bibliography")) {
    pagebreak(weak:true)
    set page(numbering:"i",header:folio("i"),header-ascent:0pt)
    if not meta.is_blind and has(at("dedication")) { major([Dedication],at("dedication")) }
    if not meta.is_blind and has(at("acknowledgements")) { major([Acknowledgments],at("acknowledgements")) }
    major([Table of Contents],{
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry: e => block(above:if e.level==1 {8pt} else {0pt},below:0pt,sticky:e.level==1,e)
      outline(title:none,depth:4,indent:.25in)
    },outlined:false)
    for (kind,n) in ((table,[List of Tables]),(image,[List of Figures])) {
      context {
        let target=figure.where(kind:kind,outlined:true)
        if query(target).len() > 0 {
          major(n,{
            set par(first-line-indent:0pt,leading:single,spacing:single)
            outline(title:none,target:target)
          })
        }
      }
    }
    pagebreak(weak:true)
    let bottom-folio = get("body_folio") == "bottom"
    let arabic-folio(position) = context {
      let begin = query(<buffalo-state-body-first-page>)
      if begin.len() > 0 {
        align(position, str(here().page() - begin.first().location().page() + 1))
      }
    }
    set page(numbering:"1",header:if bottom-folio {none}else{arabic-folio(right)},footer:if bottom-folio {arabic-folio(center)}else{none},footer-descent:0pt)
    counter(page).update(1)
    [#metadata(none)<buffalo-state-body-first-page>]
    set figure(numbering:"1",gap:6pt)
    set figure.caption(separator:[. ])
    show figure:set block(above:lead,below:lead)
    show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single)
    show figure.caption:set block(width:100%)
    show figure.caption:set align(left)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(inset:(x:4pt,y:4pt),align:left+top)
    show table:set par(first-line-indent:0pt,leading:single,spacing:single)
    set math.equation(numbering:"(1)")
    show footnote.entry:set par(first-line-indent:0pt,leading:single,spacing:single)
    at("body")
    if has(at("bibliography")) or has(at("bib_manual")) {
      let ref-name=if get("bibliography_heading")=="works-cited" {[Works Cited]} else if get("bibliography_heading")=="bibliography" {[Bibliography]} else {[References]}
      major(ref-name,{
        set par(first-line-indent:0pt,leading:single,spacing:lead)
        if has(at("bibliography")) {render-bib(at("bibliography"),hanging-indent:.5in,leading:single,entry-spacing:lead)}
        else if has(at("bib_manual")) {at("bib_manual")}
      })
    }
    if has(at("appendix")) {
      pagebreak(weak:true)
      counter(heading).update(0)
      {
        set heading(numbering:"A",supplement:[Appendix])
        show heading.where(level:1):it => block(width:100%,above:0pt,below:lead,sticky:true,align(center,[Appendix #context counter(heading).display("A"): #it.body]))
        show heading.where(level:2):set heading(numbering:none)
        if not app.any(is-top) {heading(level:1,[Supplementary Material])}
        for node in app {if is-top(node){pagebreak(weak:true)};node}
      }
    }
    if has(at("glossary")) {major([Glossary],at("glossary"))}
    if not meta.is_blind and has(at("vita")) {
      pagebreak(weak:true)
      set page(header:none,footer:none)
      major([Vita],at("vita"),outlined:false)
    }
  }
}
