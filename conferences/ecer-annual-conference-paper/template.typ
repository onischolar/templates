#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5pt,spacing:8pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:8pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  set figure(gap:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let field(t,k)=if has(g(k)){block([#strong[#t:] #g(k)])}
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  if has(meta.title){block(width:100%,below:12pt,sticky:true,strong(text(size:14pt,meta.title)))}
  if named{
    for a in authors{
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      let email=a.at("email",default:"")
      block((a.name,units.join("; "),email).filter(has).join(" — "))
    }
  }
  if mode!="long-paper"{
    field("First Choice Network","network_first")
    field("Second Choice Network","network_second")
    field("Sub-theme","subtheme")
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  sect(if mode in ("panel","symposium"){"Description"}else{"Abstract"},"abstract")
  if mode in ("proposal","complete"){
    sect("Methods / Methodology","methods")
    sect("Expected Outcomes / Results","conclusions")
    field("Intent of Publication","publication_intent")
  }
  if mode in ("symposium","complete"){sect("Symposium Description / Paper Abstracts","supporting-summary")}
  if mode in ("long-paper","complete"){
    if available("body"){s("body")}
    sect("Additional figures","figures")
    sect("Additional tables","tables")
    sect("Appendix","appendix")
    sect("Supplementary material","supplement")
  } else {
    let omitted=(("Body","body"),("Figures","figures"),("Tables","tables"),("Appendix","appendix"),("Supplementary material","supplement")).filter(x=>available(x.last())).map(x=>x.first())
    if omitted.len()>0{block(width:100%,above:6pt,text(style:"italic")[Not included in this proposal: #omitted.join(", "). Select Complete drafting copy to inspect this material.])}
  }
  refs()
}
