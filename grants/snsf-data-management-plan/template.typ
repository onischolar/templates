#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"dmp")
  set document(title:if has(m("title")){m("title")}else{"SNSF Data Management Plan Draft"})
  set page(paper:"a4",margin:25mm,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:5pt,first-line-indent:0pt,justify:false)

  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")){if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  if mode=="working" {title()} else {align(center,text(weight:"bold")[Data Management Plan]); title()}
  if mode=="dmp" {
    if has(s("data-collection")) or has(s("data-methods")) or has(s("documentation")){heading(level:1,[1 Data collection and documentation])};sec("data-collection","1.1 Data collection, generation and reuse");sec("data-methods","1.2 Data collection methods")
    sec("documentation","1.3 Data documentation and metadata")
    if has(s("ethics")) or has(s("security")) or has(s("rights")){heading(level:1,[2 Ethics, legal and security issues])};sec("ethics","2.1 Ethical and legal requirements")
    sec("security","2.2 Data security and protection")
    sec("rights","2.3 Copyright and intellectual property")
    if has(s("storage")) or has(s("preservation")){heading(level:1,[3 Data storage and preservation])};sec("storage","3.1 Data storage and backup")
    sec("preservation","3.2 Data preservation plan")
    if has(s("sharing")) or has(s("restrictions")) or has(s("fair-repositories")) or has(s("resources")){heading(level:1,[4 Data sharing and reuse])};sec("sharing","4.1 Data sharing and repository")
    sec("restrictions","4.2 Restrictions for sensitive data")
    sec("fair-repositories","4.3 FAIR-compliant repositories")
    sec("resources","4.4 Non-commercial repositories")
    sec("no-data","Explanation when no data are generated or reused")
    if has(s("body")){s("body")}
    refs("References")
  }
  else {
    if has(s("data-collection")) or has(s("data-methods")) or has(s("documentation")){heading(level:1,[1 Data collection and documentation])};sec("data-collection","1.1 Data collection, generation and reuse");sec("data-methods","1.2 Data collection methods")
    sec("documentation","1.3 Data documentation and metadata")
    if has(s("ethics")) or has(s("security")) or has(s("rights")){heading(level:1,[2 Ethics, legal and security issues])};sec("ethics","2.1 Ethical and legal requirements")
    sec("security","2.2 Data security and protection")
    sec("rights","2.3 Copyright and intellectual property")
    if has(s("storage")) or has(s("preservation")){heading(level:1,[3 Data storage and preservation])};sec("storage","3.1 Data storage and backup")
    sec("preservation","3.2 Data preservation plan")
    if has(s("sharing")) or has(s("restrictions")) or has(s("fair-repositories")) or has(s("resources")){heading(level:1,[4 Data sharing and reuse])};sec("sharing","4.1 Data sharing and repository")
    sec("restrictions","4.2 Restrictions for sensitive data")
    sec("fair-repositories","4.3 FAIR-compliant repositories")
    sec("resources","4.4 Non-commercial repositories")
    sec("no-data","Explanation when no data are generated or reused")
    if has(s("body")){s("body")}
    refs("References")
  }
}
