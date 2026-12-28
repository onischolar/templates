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
  set page(paper:"a4",margin: 2.5cm,numbering:"1",number-align:right)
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
  set table(align: center+top,inset:4pt)
  show table.cell: set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(k,label) = if has(s(k)) { heading(label); s(k); parbreak() }
  let safe(k,label) = section(if named { k } else { "anonymous-"+k },label)
  let field(label,v) = if has(v) { block(width:100%)[#strong(label) #v] }
  show figure.caption: set text(size:10pt,weight:"regular")
  let title-page() = {
    block(width:100%,align(center,strong(meta.title)))
    if has(g("title_pt")) { block(width:100%,align(center,strong(g("title_pt")))) }
    if named { for a in authors {
      block(width:100%,align(right,[#a.name #if has(a.at("orcid",default:"")) { link("https://orcid.org/"+a.orcid) }]))
      for u in a.affiliation_list { if has(u.at("name",default:"")) { block(width:100%,align(right,u.name)) } }
      if has(a.at("email",default:"")) { block(width:100%,align(right,a.email)) }
    } }
  }
  let abstracts() = {
    section("abstract",[Abstract])
    field([Index terms:],meta.keywords_list.join("; "))
    if has(s("abstract-pt")) { heading([Resumo]); { set text(lang:"pt",region:"BR"); s("abstract-pt") }; parbreak() }
    field([Termos para indexação:],g("keywords_pt"))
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
  let record(f, external: false) = context {
    let p = oni-parts(f)
    let n = if f.numbering==none{none}else{f.counter.at(f.location()).first()}
    pdf.artifact([#metadata((kind: f.kind, n: n, external: external, target: f.at("label", default: none), numbering: f.numbering, supplement: f.supplement, body: if p==none{f.body}else{p.body}, title: if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}, translated: if p==none{none}else{p.translated}, note: if p==none{none}else{p.note}, footnotes: if p==none{none}else{p.footnotes}))<agrotech-art>])
    if mode != "artwork" and not external {
      block(width: 100%, above: lead, below: lead, align(center, [#[Insert] #f.supplement #numbering(f.numbering, n) #[here.]]))
    }
  }
  let artwork() = context {
    let items=query(<agrotech-art>).map(x=>x.value)
    if items.len()==0{ [No figures or tables are present in this manuscript.] }
    for (j,i) in items.enumerate() {
      if j>0 { pagebreak(weak: true) }
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      let cap = if i.n!=none or i.title!=none { block(width: 100%, above: 6pt, below: 6pt, sticky: i.kind == table)[#if i.n!=none{strong([#i.supplement #numbering(i.numbering,i.n). ])}#i.title] }
      if i.kind == table { cap; i.body } else { i.body; cap }
      if i.translated != none { block(i.translated) }
      if i.note != none { block(i.note) }
      i.footnotes
    }
  }
  show footnote.entry: e=>context { if not query(<agrotech-hidden-note>).any(x=>x.value==e.note.location()) { e } }
  if mode=="cover-letter" {
    if named { title-page(); section("cover-letter",[Cover letter]); for a in authors { v(18pt); line(length:55%); block(a.name) } }
  } else if mode=="artwork" {
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context { pdf.artifact([#metadata(f.location())<agrotech-hidden-note>]) }
      show figure.where(kind:image): record
      show figure.where(kind:table): record
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<agrotech-art>])
      show image:t=>pdf.artifact([#metadata((kind:image,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<agrotech-art>])
      pdf.artifact({ abstracts(); put-inline(s("body")); appendix() })
    }
    artwork()
  } else {
    title-page()
    abstracts()
    put-inline(s("body"))
    appendix()
    if named {
      if has(s("body")) or has(s("author-contributions")) { heading([Author Contribution]); s("author-contributions"); parbreak() }
      if has(s("acknowledgements")) or has(s("funding")) { heading([Acknowledgments]); s("acknowledgements"); if has(s("funding")) { parbreak();s("funding") } }
    }
    references-list()
    if named and mode=="complete" { section("cover-letter",[Cover letter]) }
    else if named and has(s("cover-letter")) { block([The cover letter is available in its separate export.]) }
  }
}
