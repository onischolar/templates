#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  set footnote.entry(gap:7.25pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  if named{for a in people{
    block(width:100%,align(center,a.name))
    for v in a.at("affiliation_list",default:()){block(width:100%,align(center,v.name))}
    if has(a.at("email",default:"")){block(width:100%,align(center,a.email))}
  }}
  section("Abstract","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  s("body")
  s("figures")
  s("tables")
  if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}
  if named{
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Author note","author-note")
  }
  let ai=if named{g("ai_disclosure")}else{g("ai_disclosure_blind")}
  if has(ai){heading(numbering:none,[AI disclosure]);ai;parbreak()}
  if present("notes") or present("bib_manual"){
    heading(numbering:none,[Additional source notes])
    if present("notes"){s("notes");parbreak()}
    s("bib_manual")
  }
  section("Supplementary material","supplement")
}
