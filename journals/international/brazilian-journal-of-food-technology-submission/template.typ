#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[],[ ])
  let named=not meta.is_blind
  let authors=if named { meta.authors } else { () }
  let mode=g("document_part",d:"main")
  let lead=if g("spacing",d:"1.5")=="2" {15.6pt} else {8.7pt}
  show:oni-academic-defaults
  show:oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:right)
  set text(font:if g("font_choice")=="Arial" { ("Arial",)+latin-sans } else { ("Times New Roman",)+latin-serif },size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  set par.line(numbering:if g("line_numbers",d:"yes")=="yes" and mode in ("main","complete") { n=>text(size:9pt,str(n)) } else { none },numbering-scope:"document",number-clearance:7pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:table):f=>context { let before=counter(footnote).get().first();set footnote(numbering:n=>numbering("a",calc.max(1,n - before)));f }
  set math.equation(numbering:"(1)",number-align:left)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,v)=if has(v) { block(width:100%)[#strong(label) #v] }
  let section(k,label)=if has(s(k)) { heading(numbering:none,label);s(k);parbreak() }
  let safe(k,label)=section(if named { k } else { "anonymous-"+k },label)
  let manuscript-title()={
    block(width:100%,align(center,strong(meta.title)))
  }
  let title-page()={
    manuscript-title()
    field([Running head:],upper(g("running_title")))
    if named {
      let corr=authors.position(a=>a.at("corresponding",default:false))
      for (i,a) in authors.enumerate() {
        field([Name:],[#a.name#if i==corr or corr==none and i==0 { text("*") }])
        for u in a.affiliation_list { if has(u.at("name",default:"")) { block(u.name) } }
        field([Email:],a.at("email",default:""))
        field([ORCID:],a.at("orcid",default:""))
      }
      let a=authors.at(if corr==none {0} else {corr},default:(:))
      if has(a.at("name",default:"")) { field([Corresponding author:],a.name) }
      field([Postal address:],g("correspondence_address"))
      field([Telephone:],g("correspondence_phone"))
      if has(a.at("email",default:"")) { field([Email:],a.email) }
      section("author-contributions",[Authors’ contributions])
    }
  }
  let abstracts()={
    section("abstract",[Abstract])
    section("highlights",[Highlights])
    field([Keywords:],meta.keywords_list.join(", "))
  }
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  let appendix()=if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context { block(width:100%,above:lead,below:lead,sticky:true)[Appendix #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body] }
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1) { heading([Additional material]) }
    s("appendix")
  }
  let references-list()=if has(s("bibliography")) or has(s("bib_manual")) {
    heading([References])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)
  }
  let capture(f)=context {
    let p=oni-parts(f)
    if p==none { return f }
    let n=f.counter.at(f.location()).first()
    pdf.artifact([#metadata((n:n,numbering:f.numbering,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<bjft-image>])
    if mode=="main" {
      block(width:100%,above:lead,below:lead,sticky:true)[#strong[#f.supplement #numbering(f.numbering,n).] #if p.title!=none { p.title }]
      if p.translated!=none { block(p.translated) }
      if p.note!=none { block(p.note) }
      block([The image is available in the Figures export; submit the original image file separately.])
    }
  }
  let illustrations()=context {
    for (i,f) in query(<bjft-image>).map(x=>x.value).enumerate() {
      if i>0 { pagebreak(weak:true) }
      f.body
      block(width:100%,above:6pt,below:6pt)[#strong[#f.supplement #numbering(f.numbering,f.n).] #if f.title!=none { f.title }]
      if f.translated!=none { block(f.translated) }
      if f.note!=none { block(f.note) }
      f.footnotes
    }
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
    let found=query(<bjftinline-position>).map(m=>m.value)
    let occupied=query(<bjftinline-main>).map(m=>m.value)
    let first=art.map(chunk=>paragraphs.position(p=>found.any(m=>m.key==chunk.key and m.index==chunk.index and m.target!=none and m.target in references(p) and found.filter(x=>x.target==m.target).len()==1 and m.target not in occupied)))
    let emit(i)={
      let chunk=art.at(i)
      show figure:f=>context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none)))<bjftinline-position>])
        f
      }
      chunk.body
      parbreak()
    }
    for (i,p) in paragraphs.enumerate() {
      {
        show figure:f=>context { if f.has("label") { pdf.artifact([#metadata(f.label)<bjftinline-main>]) }; f }
        p
      }
      parbreak()
      for k in range(art.len()).filter(k=>first.at(k)==i) { emit(k) }
    }
    for i in range(art.len()).filter(i=>first.at(i)==none) { emit(i) }
  }
  let supplemental()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplementary-material",[Supplementary material])
    appendix()
  }
  set footnote.entry(separator:none) if mode=="figures"
  show footnote.entry:e=>context { if not query(<bjft-hidden-note>).any(x=>x.value==e.note.location()) { e } }
  if mode=="title-page" { title-page() }
  else if mode=="cover-letter" { if named { title-page();section("cover-letter",[Cover letter]) } }
  else if mode=="supplement" { manuscript-title();supplemental() }
  else if mode=="figures" {
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context { pdf.artifact([#metadata(f.location())<bjft-hidden-note>]) }
      show figure.where(kind:table):_=>[]
      show figure.where(kind:image):capture
      put-inline(s("body"))
    }
    illustrations()
  } else {
    if mode=="complete" { title-page(); if has(s("body")) or has(s("abstract")) { pagebreak(weak:true) } }
    manuscript-title()
    if mode=="main" and named and authors.len()>0 { block([Title page with author details is available in the separate Title page export.]) }
    abstracts()
    if mode=="main" {
      show figure.where(kind:image):capture
      put-inline(s("body"))
    } else { put-inline(s("body")) }
    if named {
      section("funding",[Funding Agency])
      section("acknowledgements",[Acknowledgements])
      if mode=="main" and has(s("author-contributions")) { block([Author contributions are available in the Title page export.]) }
    }
    safe("competing-interests",[Conflict of Interest])
    if has(s("body")) or has(s(if named {"data-availability"}else{"anonymous-data-availability"})) {
      heading(numbering:none,[Data Availability Statement]);s(if named {"data-availability"}else{"anonymous-data-availability"});parbreak()
    }
    references-list()
    if has(s("appendix")) or has(s("supplementary-material")) {
      if mode=="complete" { supplemental() } else { block([Supplementary data and appendices are available in the Supplementary material export.]) }
    }
    if named and has(s("cover-letter")) { if mode=="complete" { section("cover-letter",[Cover letter]) } else { block([The cover letter is available in its separate export.]) } }
  }
}
