#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"review-copy")
  let named=not meta.is_blind and mode=="review-copy"
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5pt,spacing:8pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:16pt,below:8pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,strong(text(size:14pt,meta.title)))}
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  title()
  if mode!="abstract" and named{
    block(authors.map(a=>a.name).join(", "))
    for a in authors{
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
    }
  }
  sect("Abstract","abstract")
  if mode!="abstract"{
    if has(g("subject_area")){block([#strong[Subject Area:] #g("subject_area")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
    if mode in ("research","review-copy"){
      sect("Introduction","introduction")
      sect("Methods and Results","methods-and-results")
      sect("Discussion/Theoretical Implications","discussion-implications")
    }
    if mode in ("symposium","review-copy"){
      sect("Supporting Summary","supporting-summary")
      if available("body"){sect(if mode=="symposium"{"Supporting Summary Text"}else{"Research Draft Notes"},"body")}
      refs()
    }else if available("body"){
      sect("Research Draft Notes","body")
    }
    if mode in ("research","review-copy"){
      if mode=="research" and (available("bibliography") or available("bib_manual")){
        heading(numbering:none)[Reference notes for drafting]
        if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt)}
        else{s("bib_manual")}
      }
    }
    if mode=="review-copy"{
      sect("Additional figures","figures")
      sect("Additional tables","tables")
      sect("Appendix","appendix")
      sect("Supplementary material","supplement")
    }
  }
}
