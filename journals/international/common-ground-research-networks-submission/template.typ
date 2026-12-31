#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(if meta.is_blind and k in ("acknowledgements","funding","ai-declaration","ai-methods","consent-participate","conflicts","ethics","data-availability"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let named=not meta.is_blind
  let mode=g("document_part",d:"manuscript")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:498.95pt,height:708.5pt,margin:(left:70.55pt,right:42.5pt,top:42.5pt,bottom:42.5pt),numbering:"1",number-align:bottom+center)
  set text(font:("Sabon Next LT",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.25in,all:false),leading:1.5pt,spacing:1.5pt,justify:true)
  let sans=("Avenir Next LT Pro",)+latin-sans
  let light=("Avenir Next LT Pro Light",)+latin-sans
  set heading(numbering:none)
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(font:light,size:11pt,weight:"regular")
  show heading.where(level:3):set text(font:light,size:10.5pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(font:light,size:10.5pt,weight:"regular",style:"italic")
  show quote.where(block:true):set block(above:10pt,below:10pt)
  show quote.where(block:true):set quote(quotes:false)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(center)
  show figure.caption:set text(size:8pt)
  show figure.where(kind:table):it=>{show figure.caption:set text(size:10pt);it}
  set table(stroke:.5pt,inset:3pt)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let title()=if has(meta.title){block(above:0pt,below:8pt,width:100%,sticky:true,text(font:sans,size:15pt,weight:"bold",meta.title))}
  let head(t)=heading(numbering:none,t)
  let section(t,k)=if available(k){head(t);s(k);parbreak()}
  let required(t,k)={head(t);if available(k){s(k);parbreak()}}
  let affiliation(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).join("; ")
  let authors()=if named{
    for a in people{block(width:100%,text(font:sans,size:10pt,[#a.name#if has(affiliation(a)){[, #affiliation(a)]}]))}
  }
  let about()=if named and (people.len()>0 or available("author-note")){
    {show heading:set align(center);head([ABOUT THE AUTHORS])}
    for a in people{
      let details=("position","department","location").map(k=>a.at(k,default:"")).filter(has)
      block([#strong(a.name)#if details.len()>0 or has(affiliation(a)){[: ];details.join(", ");if has(affiliation(a)){[, #affiliation(a)]}}])
      if has(a.at("email",default:"")){block(text(font:sans,fill:luma(128),[#if a.at("corresponding",default:false){[Corresponding Author’s Email:]}else{[Email:]} #a.email]))}
      if mode=="complete" and has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if mode=="complete" and has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    if mode=="complete"{s("author-note")}
  }
  title();authors()
  if available("abstract"){block(width:100%,above:5pt,below:4pt,text(font:sans,size:8pt,fill:rgb("#3B3838"),[#strong[Abstract:] #s("abstract")]))}
  if meta.keywords_list.len()>0{block(width:100%,above:2pt,below:8pt,text(font:sans,size:8pt,fill:rgb("#3B3838"),weight:"bold",style:"italic",[Keywords: #meta.keywords_list.join(", ")]))}
  s("body");s("tables");s("figures")
  section("Acknowledgment","acknowledgements");section("Funding","funding")
  required("AI Acknowledgment","ai-declaration");if available("ai-methods"){s("ai-methods");parbreak()}
  required("Informed Consent","consent-participate")
  required("Conflict of Interest","conflicts")
  section("Ethics","ethics");section("Data Availability","data-availability");if named{section("Author Contributions","author-contributions")}
  if available("bibliography") or available("bib_manual"){
    {show heading:set align(center);head([REFERENCES])}
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  section("Appendix","appendix");section("Figure Captions","figure-legends");section("Image Credits","image-credits");section("Supplementary Material","supplement");section("Source Code","code")
  about()
}
