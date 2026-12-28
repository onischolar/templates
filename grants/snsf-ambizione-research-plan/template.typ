#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"plan")
  set document(title:if has(m("title")){m("title")}else{"SNSF Ambizione Research Plan"})
  set page(paper:"a4",margin:25mm,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:7.25pt,spacing:7.25pt,first-line-indent:0pt,justify:false)

  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(sticky:true,above:12pt,below:6pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")){if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:10pt,leading:7.25pt,entry-spacing:7.25pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}

  if mode=="working" {title()}
  if mode=="plan" {
    sec("abstract","1. Summary")
    if has(s("state-of-research")) or has(s("competences")) or has(s("plan")) or has(s("body")){heading(level:1,[2. Proposed Research])}
    sec("state-of-research","2.1 Current state of research in the field")
    sec("competences","2.2 Current state of personal research and required competences for the project")
    sec("plan","2.3 Detailed research plan")
    if has(s("body")){s("body")}
    sec("schedule","2.4 Schedule and milestones")
    sec("impact","2.5 Relevance and impact")
    sec("career","2.6 Relevance for personal career development")
    refs("3. Bibliography")
  }
  else {
    sec("abstract","1. Summary")
    if has(s("state-of-research")) or has(s("competences")) or has(s("plan")) or has(s("body")){heading(level:1,[2. Proposed Research])}
    sec("state-of-research","2.1 Current state of research in the field")
    sec("competences","2.2 Current state of personal research and required competences for the project")
    sec("plan","2.3 Detailed research plan")
    if has(s("body")){s("body")}
    sec("schedule","2.4 Schedule and milestones")
    sec("impact","2.5 Relevance and impact")
    sec("career","2.6 Relevance for personal career development")
    refs("3. Bibliography")
  }
}
