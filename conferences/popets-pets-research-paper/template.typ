#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let b = meta.is_blind
  let authors = if b { () } else { meta.authors }
  let names = authors.map(a => a.name)
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let vol = if b or not has(g("volume")) { "YYYY" } else { g("volume") }
  let issue = if b or not has(g("issue")) { "X" } else { g("issue") }
  let pub = [Proceedings on Privacy Enhancing Technologies #vol#[(#issue)]]
  let title = if has(g("running_title")) { g("running_title") } else { meta.title }
  let author-head = if b { [Anonymous Author(s)] } else if has(g("running_authors")) { g("running_authors") } else if names.len() > 2 { [#names.first() et al.] } else { names.join(", ") }
  let face = ("Linux Libertine O",) + latin-serif
  let sans = ("Linux Biolinum O",) + latin-sans
  let first-page = if b { 1 } else { int(g("first_page", default: 1)) }
  let line-mode = g("line_numbers", default: "default")
  let numbered = if line-mode == "on" { true } else if line-mode == "off" { false } else { b }
  set document(title: meta.title, author: names)
  set page(paper: "us-letter", margin: (x:54pt, top:82pt, bottom:86pt), columns:2, numbering:none,
    header: context if here().page() > 1 {
      set text(font:sans, size:7pt)
      set par(justify:false, first-line-indent:0pt)
      grid(columns:(1fr,1fr), align:(left,right), column-gutter:12pt,
        if calc.even(here().page()) {pub} else {title},
        if calc.even(here().page()) {author-head} else {pub})
    }, header-ascent:15pt,
    footer:context align(center,text(size:7pt,str(first-page + here().page() - 1))), footer-descent:7pt)
  set columns(gutter:24pt)
  set text(font:face, size:9pt, lang:"en", top-edge:1em, bottom-edge:0pt, hyphenate:true)
  set par(first-line-indent:10pt, leading:2pt, spacing:2pt, justify:true)
  let front = {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,text(size:17.2pt,font:sans,weight:"bold",meta.title))
    v(12pt)
    if b { align(center,text(size:12pt)[Anonymous Author(s)]) }
    else {
      for row in authors.chunks(3) {
        grid(columns:row.map(_ => 1fr), column-gutter:11pt, ..row.map(a => align(center,{
          set text(size:10pt)
          text(size:12pt,a.name)
          let unit = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) { u.name_en } else { u.name }).filter(has).join("; ")
          if has(unit) { linebreak(); unit }
          if has(a.at("email",default:"")) { linebreak(); link("mailto:"+a.email,a.email) }
        })))
        v(8pt)
      }
    }
    if not b and has(s("teaser")) { s("teaser") }
    if b and has(s("teaser-blind")) { s("teaser-blind") }
    [#metadata(none)<popets-front-end>]
  }
  place(top+left, scope:"parent", float:true, clearance:4pt, block(width:100%,front))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt, leading:1.5pt)
  context {
    let end = query(<popets-front-end>)
    if end.len()>0 {
      let printed = query(footnote.entry).map(e => e.note.location())
      let notes = query(selector(footnote).before(end.first().location())).filter(n => n.location() not in printed)
      if notes.len()>0 {
        place(bottom+left,float:true,block(width:100%,{
          set text(size:8pt)
          set par(first-line-indent:0pt,leading:1.5pt)
          for n in notes { block[#counter(footnote).at(n.location()).first(). #n.body] }
        }))
      }
    }
  }
  // The copyright/footer block is required in both submission and publication.
  place(bottom+left,scope:"column",float:true,clearance:4pt,block(width:100%,{
    set text(size:7pt,hyphenate:true)
    set par(first-line-indent:0pt,leading:1pt,spacing:1pt,justify:false)
    line(length:100%,stroke:.45pt)
    grid(columns:(1fr,63.6pt),column-gutter:4.8pt,align:(left+top,right+top),
      [This work is licensed under the Creative Commons Attribution 4.0 International License. To view a copy of this license, visit #link("https://creativecommons.org/licenses/by/4.0/") or send a],
      link("https://creativecommons.org/licenses/by/4.0/",image("cc-by.svg",width:63.6pt,alt:"Creative Commons Attribution 4.0 International License")))
    [letter to Creative Commons, PO Box 1866, Mountain View, CA 94042, USA.]
    linebreak()
    emph([#pub, #if b or not has(g("last_page")) { [#first-page–#context (first-page + counter(page).final().first() - 1)] } else { [#first-page–#g("last_page")] }])
    linebreak()
    [© #vol Copyright held by the owner/author(s).]
    linebreak()
    if b or not has(g("doi")) { [https://doi.org/XXXXXXX.XXXXXXX] }
    else { link("https://doi.org/"+g("doi").replace(regex("^https?://doi\\.org/"),"")) }
  }))
  set par.line(numbering:if numbered {n=>text(str(n),size:6pt,fill:red)} else {none},number-clearance:16pt,numbering-scope:"document")
  show table: set par.line(numbering:none)
  show figure.caption: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading: item => context {
    let n = if item.numbering==none { [] } else { [#counter(heading).display(item.numbering)#h(1em)] }
    if item.level>=3 { text(size:9pt,style:"italic",[#n#item.body. ]) }
    else {
      block(width:100%,above:7.5pt,below:3pt,sticky:true,{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
        text(size:11pt,weight:"bold",[#n#item.body])
      })
    }
  }
  let section(t,x)= { heading(t,numbering:none,outlined:false);x }
  if has(s("abstract")) { section([Abstract],s("abstract")) }
  if meta.keywords_list.len()>0 { section([Keywords],meta.keywords_list.join(", ")) }
  show figure.caption: set text(size:9pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show table: set text(size:8pt)
  show table: set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  let run(c) = {
    let preceding=false
    for x in c.at("children",default:(c,)) {
      if x.func()==heading and x.depth>=3 {parbreak();x;preceding=true}
      else if not preceding or x.func() not in (parbreak,linebreak) {x;preceding=false}
    }
  }
  run(slots.body)
  if not b and (has(s("acknowledgements")) or has(s("anonymous-acknowledgements"))) {
    heading(numbering:none,outlined:false)[Acknowledgments]
    if has(s("acknowledgements")) {s("acknowledgements")}
    if has(s("anonymous-acknowledgements")) {s("anonymous-acknowledgements")}
  }
  section([Ethical Considerations],if has(s(if not meta.is_blind {"ethics-considerations"} else {"anonymous-ethics-considerations"})) {s(if not meta.is_blind {"ethics-considerations"} else {"anonymous-ethics-considerations"})} else {none})
  section([Open Science],{
    if has(s("open-science")) {s("open-science")}
    if has(s("data-availability")) {s("data-availability")}
  })
  section([AI Use],if has(s("ai-use")) {s("ai-use")} else {none})
  if slots.bibliography not in (none,[],[ ]) { section([References],render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt)) }
  else if has(s("bib_manual")) { section([References],s("bib_manual")) }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}
