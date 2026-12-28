#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k,default:none)
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",(),[],[ ])
  let mode = g("document_part",d:"main")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let lead = 15.6pt
  show: oni-academic-defaults
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin: 3cm,numbering:"1",number-align:right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1): set align(left)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:2): set align(center)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image): set figure(supplement:[Figure])
  show figure.where(kind:table): set figure(supplement:[Table])
  set figure.caption(separator:[: ])
  set table(align: left+top,inset:4pt,stroke: (_,y) => if y == 0 { (bottom:.5pt) })
  show table.cell: set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(k,label) = if has(s(k)) { heading(label); s(k); parbreak() }
  let safe(k,label) = section(if named { k } else { "anonymous-"+k },label)
  let field(label,v) = if has(v) { block(width:100%)[#strong(label) #v] }
  set par.line(numbering: if g("line_numbers",d:"yes")=="yes" and mode in ("main","complete") { n=>text(size:9pt,str(n)) } else { none },numbering-scope:"document",number-clearance:7pt)
  show heading.where(level:1): set text(weight:"bold")
  show heading.where(level:1): h=>block(width:100%,above:lead,below:lead,sticky:true,upper(h.body))
  let title-page() = {
    block(width:100%,align(center,[#strong(meta.title)#if named and (has(s("work-origin")) or has(s("funding"))) { footnote({s("work-origin"); if has(s("funding")) { parbreak();s("funding") }}) }]))
    if named {
      let units = authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
      let corr=authors.position(a=>a.at("corresponding",default:false))
      let seen=()
      for (i,a) in authors.enumerate() {
        if i>0 { [, ] }
        a.name
        for u in a.affiliation_list {
          let un=u.at("name",default:"")
          if has(un) {
            let n=units.position(x=>x==un)
            let tag=label("ceres-aff-"+str(n))
            if n not in seen {
              [#footnote({un; let email=authors.filter(b=>b.affiliation_list.any(v=>v.at("name",default:"")==un)).map(b=>b.at("email",default:"")).filter(has).dedup(); if email.len()>0 { [, #email.join("; ")] }})#tag]
              seen.push(n)
            } else { footnote(tag) }
          }
        }
        if i==corr or corr==none and i==0 { text("*") }
        if has(a.at("orcid",default:"")) { [ #text(size:9pt,link("https://orcid.org/"+a.orcid))] }
      }
      parbreak()
      let c=if corr==none { authors.at(0,default:(:)) } else { authors.at(corr) }
      if has(c.at("email",default:"")) { block([*Corresponding author:* #c.email]) }
    }
  }
  let abstracts() = {
    section("abstract",[Abstract])
    field([Keywords:],meta.keywords_list.join("; "))
    section("highlights",[Highlights])
  }
  let artwork-node(el) = el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and artwork-node(el) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has)
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let put-inline(c) = context {
    let art=("tables","figures").map(k=>groups(s(k),artwork:true).enumerate().map(((i,body))=>(key:k,index:i,body:body))).flatten()
    let paragraphs=groups(c)
    let found=query(<cropinline-position>).map(m=>m.value)
    let occupied=query(<cropinline-main>).map(m=>m.value)
    let first=art.map(chunk=>paragraphs.position(p=>found.any(m=>m.key==chunk.key and m.index==chunk.index and m.target!=none and m.target in references(p) and found.filter(x=>x.target==m.target).len()==1 and m.target not in occupied)))
    let emit(i)={
      let chunk=art.at(i)
      show figure:f=>context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none)))<cropinline-position>])
        f
      }
      chunk.body
      parbreak()
    }
    for (i,p) in paragraphs.enumerate() {
      {
        show figure:f=>context { if f.has("label") { pdf.artifact([#metadata(f.label)<cropinline-main>]) }; f }
        p
      }
      parbreak()
      for k in range(art.len()).filter(k=>first.at(k)==i) { emit(k) }
    }
    for i in range(art.len()).filter(i=>first.at(i)==none) { emit(i) }
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h=>context { block(width:100%,above:lead,below:lead,sticky:true)[Appendix #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body] }
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1) { heading([Additional material]) }
    s("appendix")
  }
  let references-list() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading([References])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let supplement() = {
    section("supplementary-material",[Supplementary material])
    appendix()
  }
  if mode=="title-page" { title-page() }
  else if mode=="author-contributions" { if named { block(strong(meta.title)); section("author-contributions",[Author Contributions]) } }
  else if mode=="supplement" { supplement() }
  else if mode=="graphical-abstract" { block(strong(meta.title)); s("graphical-abstract") }
  else {
    title-page()
    abstracts()
    put-inline(s("body"))
    if has(g("supplement_doi")) or has(s("supplementary-material")) or has(s("appendix")) {
      heading([Supplementary material])
      if has(g("supplement_doi")) { [Supplementary material is available at: #link(g("supplement_doi"))] }
      if mode=="complete" { if has(s("supplementary-material")) { parbreak(); s("supplementary-material") }; appendix() }
      else if has(s("supplementary-material")) or has(s("appendix")) { block([Supplementary content is available in the Supplementary material export.]) }
    }
    if has(s("body")) or named and (has(s("acknowledgements")) or has(s("funding")) or has(s("competing-interests"))) or not named and has(s("anonymous-competing-interests")) {
      heading([Acknowledgments, financial support, and full disclosure])
      if named { s("acknowledgements"); if has(s("funding")) { parbreak();s("funding") } }
      if has(s(if named { "competing-interests" } else { "anonymous-competing-interests" })) { parbreak();s(if named { "competing-interests" } else { "anonymous-competing-interests" }) }
    }
    if has(s("body")) or has(s(if named { "data-availability" } else { "anonymous-data-availability" })) { heading([Data Availability Statement]); s(if named { "data-availability" } else { "anonymous-data-availability" }); parbreak() }
    safe("ai-declaration",[Declaration of Use of Artificial Intelligence Tools in Scientific Writing])
    if named and (has(s("body")) or has(s("author-contributions"))) { heading([Author Contributions]); s("author-contributions"); parbreak() }
    references-list()
    if has(s("graphical-abstract")) { if mode=="complete" { section("graphical-abstract",[Graphical Abstract]) } else { block([The graphical abstract is available in its separate export.]) } }
  }
}
