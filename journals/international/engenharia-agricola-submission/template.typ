#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",(),[],[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named { meta.authors } else { () }
  let category=g("article_type",d:"Scientific Manuscript")
  let lead=15.6pt
  show: oni-academic-defaults
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:right,header-ascent:5.7mm,header:context { if here().page()==1 and category!="Scientific Manuscript" and mode in ("main","complete") { set par.line(numbering:none);align(center,strong(underline(upper(category)))) } })
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:1cm,all:true))
  set par.line(numbering:if g("line_numbers",d:"yes")=="yes" and mode in ("main","complete") { n=>text(size:9pt,str(n)) } else { none },numbering-scope:"document",number-clearance:7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):h=>block(width:100%,above:lead*2,below:lead,sticky:true,upper(h.body))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(separator:[: ])
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set align(left)
  let field(label,v)=if has(v) { block(width:100%,[#strong(label) #v]) }
  let section(k,label)=if has(s(k)) { heading(label);s(k);parbreak() }
  let safe(k,label)=section(if named { k } else { "anonymous-"+k },label)
  let title-page()={
    set par(first-line-indent:0pt)
    block(width:100%,align(center,strong(meta.title)))
    if named {
      let units=authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
      let corr=authors.position(a=>a.at("corresponding",default:false))
      let names=authors.enumerate().map(((i,a))=>{
        let n=a.affiliation_list.map(u=>units.position(x=>x==u.at("name",default:""))).filter(x=>x!=none).map(x=>str(x+1))
        [#a.name#super(n.join(","))#if i==corr or corr==none and i==0 { text("*") }#if has(a.at("orcid",default:"")) { [ #text(size:10pt,link("https://orcid.org/"+a.orcid))] }]
      })
      if names.len()>0 { names.join([, ]);parbreak() }
      for (i,u) in units.enumerate() { block(width:100%)[#super(str(i+1))#u] }
      let a=authors.at(if corr==none { 0 } else { corr },default:(:))
      if has(a.at("email",default:"")) { field([Corresponding author:],a.email) }
    }
  }
  let abstracts()={
    if has(s("abstract")) { block(width:100%)[#strong([ABSTRACT:]) #s("abstract")] }
    field([KEYWORDS:],meta.keywords_list.join(", "))
  }
  let appendix()=if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context { block(width:100%,above:lead,below:lead,sticky:true)[Appendix #numbering(h.numbering,..counter(heading).at(h.location())) — #h.body] }
    if not s("appendix").at("children",default:(s("appendix"),)).any(h=>h.func()==heading and h.depth==1) { heading([Additional material]) }
    s("appendix")
  }
  let supplementary()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    if has(s("supplementary-material")) { section("supplementary-material",[Supplementary material]) }
    appendix()
  }
  let declarations()={
    if named {
      if has(s("acknowledgements")) or has(s("funding")) { heading([Acknowledgments]);s("acknowledgements");if has(s("funding")) { parbreak();s("funding") } }
      section("author-contributions",[Authors’ Contributions])
    }
    if has(s("body")) or has(s(if named { "competing-interests" } else { "anonymous-competing-interests" })) { heading([Conflict of Interest]);s(if named { "competing-interests" } else { "anonymous-competing-interests" });parbreak() }
    safe("data-availability",[Data Availability])
  }
  let references-list()=if has(s("bibliography")) or has(s("bib_manual")) {
    heading([References])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)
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
    let found=query(<eagriinline-position>).map(m=>m.value)
    let occupied=query(<eagriinline-main>).map(m=>m.value)
    let first=art.map(chunk=>paragraphs.position(p=>found.any(m=>m.key==chunk.key and m.index==chunk.index and m.target!=none and m.target in references(p) and found.filter(x=>x.target==m.target).len()==1 and m.target not in occupied)))
    let emit(i)={
      let chunk=art.at(i)
      show figure:f=>context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none)))<eagriinline-position>])
        f
      }
      chunk.body
      parbreak()
    }
    for (i,p) in paragraphs.enumerate() {
      {
        show figure:f=>context { if f.has("label") { pdf.artifact([#metadata(f.label)<eagriinline-main>]) }; f }
        p
      }
      parbreak()
      for k in range(art.len()).filter(k=>first.at(k)==i) { emit(k) }
    }
    for i in range(art.len()).filter(i=>first.at(i)==none) { emit(i) }
  }
  if mode=="title-page" { title-page() }
  else if mode=="supplement" { title-page();supplementary();section("highlights",[Highlights]);section("graphical-abstract",[Graphical Abstract]) }
  else {
    title-page()
    abstracts()
    put-inline(s("body"))
    declarations()
    references-list()
    if has(s("appendix")) or has(s("supplementary-material")) or has(s("highlights")) or has(s("graphical-abstract")) {
      if mode=="complete" { supplementary();section("highlights",[Highlights]);section("graphical-abstract",[Graphical Abstract]) }
      else {
        heading([Supplementary material])
        block([Supplementary material and any accepted-manuscript highlights or graphical abstract are available in the Supplementary material export.])
      }
    }
  }
}
