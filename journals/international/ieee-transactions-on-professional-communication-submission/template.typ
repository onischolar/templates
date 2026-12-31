#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure(numbering:"I",supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:set align(center)
  set table(stroke:(_,y)=>if y==0{(top:1.5pt,bottom:1.5pt)},inset:4pt,align:left+top)
  show table:it=>align(center,block(stroke:(bottom:1.5pt),breakable:true,it))
  show table.cell:set text(font:("Arial",)+latin-sans,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table.cell.where(y:0):set text(weight:"bold")
  // TPC does not accept author footnotes. Preserve their contents as inline parenthetical text.
  show footnote:f=>[ (#f.body)]
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>[]
  show quote.where(block:true):set block(inset:(left:0.5in))
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let abs-fields=(("Research problem","abstract-problem"),("Research questions","abstract-questions"),("Literature review","abstract-literature"),("Methodology","abstract-methodology"),("Results and Conclusions","abstract-results-conclusions"))
  if has(meta.title){block(width:100%,below:lead,align(center,strong(meta.title)))}
  if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,align(center,a.name))
      for u in a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup(){block(width:100%,align(center,u))}
      if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.orcid]))}
      if has(a.at("email",default:"")){block(width:100%,align(center,a.email))}
    }
  }
  if has(s("abstract")) or abs-fields.any(pair=>has(s(pair.at(1)))){
    heading[Abstract]
    s("abstract")
    for (title,k) in abs-fields{
      if has(s(k)){block(width:100%,[#strong[ #title:] #s(k)])}
    }
  }
  if meta.keywords_list.len()>0{block(width:100%,[*Index Terms:* #meta.keywords_list.join(", ")])}
  s("body")
  sec("Background","background")
  sec("Literature Review","literature-review")
  sec("Research Questions","research-questions")
  if has(s("research-methodology")) or has(s(if named{"ethics"}else{"ethics-blind"})){
    heading[Research Methodology]
    if has(s("research-methodology")){s("research-methodology");parbreak()}
    s(if named{"ethics"}else{"ethics-blind"})
  }
  sec("Results/Discussion","results-discussion")
  sec("Conclusions","conclusions")
  s("figures")
  s("tables")
  if has(s("appendix")){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("ai-use"))){
    heading[Acknowledgments]
    if has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if has(s("funding")){s("funding");parbreak()}
    s("ai-use")
  }else if not named{sec("AI disclosure","ai-use-blind")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  sec("Supplementary material","supplement")
}
