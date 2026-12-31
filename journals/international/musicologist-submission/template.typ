#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Cambria",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  if present("abstract"){block(width:100%,{set text(font:("Tahoma",)+latin-sans,size:11pt,style:"italic");set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:true);s("abstract")})}
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  if has(meta.title){block(width:100%,below:lead,align(center,strong(upper(meta.title))))}
  if named{
    for a in people{
      block(width:100%,align(center,a.name))
      for u in a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.name}).filter(has).dedup(){block(width:100%,align(center,u))}
      if has(a.at("email",default:"")){block(width:100%,align(center,a.email))}
    }
  }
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
  section("Notes","notes")
  if present("bibliography") or present("bib_manual"){
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  section("Supplementary material","supplement")
}
