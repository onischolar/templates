#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"criteria")
  set document(title:if has(m("title")){m("title")}else{"Canada Foundation for Innovation Innovation Fund 2027"})
  set page(paper:"us-letter",margin:1in,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:5pt,first-line-indent:0pt,justify:false)
  show table.cell:set text(size:12pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2pt,spacing:3pt,justify:false)
  let sec(k,l)={if has(s(k)){if l!=""{heading(level:1,l)};s(k);parbreak()}}
  let refs(l)={if has(s("bibliography")){if l!=""{heading(level:1,l)};render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let title()=if has(m("title")){heading(level:1,m("title"))}
  let hdr=if mode=="criteria" {"Assessment criteria"}else if mode=="noi" {"Project description"}else if mode=="summary" {"Project summary"}else {"Working draft"}
  set page(header: block(width:100%,grid(columns:(1fr,1fr,1fr),gutter:8pt,align:(left,center,right),text(size:10pt,m("institution")),text(size:10pt,hdr),text(size:10pt,m("project_number")))))

  if mode=="working" or not (("research", "team", "infrastructure", "sustainability", "benefits", "overview", "requested-infrastructure", "partners", "project-summary", "body", "bibliography").any(k=>has(s(k)))) {title()}
  if mode=="criteria" {
    sec("research","Research")
    sec("team","Team")
    sec("infrastructure","Infrastructure")
    sec("sustainability","Sustainability")
    sec("benefits","Benefits")
    if has(s("body")){s("body")}
    refs("References")
  }
  else if mode=="noi" {
    sec("overview","Research activities and anticipated outcomes")
    sec("requested-infrastructure","Requested infrastructure and approximate costs")
    sec("partners","Current and planned partners and potential conflicts")
    if has(s("body")){s("body")}
  }
  else if mode=="summary" {
    sec("project-summary","Research program, infrastructure and competition objectives")
    if has(s("body")){s("body")}
  }
  else {
    sec("research","Research")
    sec("team","Team")
    sec("infrastructure","Infrastructure")
    sec("sustainability","Sustainability")
    sec("benefits","Benefits")
    if has(s("body")){s("body")}
    sec("overview","Research activities and anticipated outcomes")
    sec("requested-infrastructure","Requested infrastructure and approximate costs")
    sec("partners","Current and planned partners and potential conflicts")
    sec("project-summary","Research program, infrastructure and competition objectives")
    refs("References")
  }
}
