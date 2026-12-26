#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=m("document_part",d:"c1")
  set document(title:if has(m("title")){m("title")}else{"Czech Science Foundation Standard Projects — Part C1"})
  set page(paper:"a4",margin:20mm,numbering:none,number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:5pt,first-line-indent:0pt,justify:false)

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

  if mode=="working" or not (("knowledge", "aims", "risk", "international", "co-organization", "readiness", "team", "data", "benefits", "communication", "body", "bibliography").any(k=>has(s(k)))) {title()}
  if mode=="c1" {
    sec("knowledge","a) Current state of knowledge and previous contribution")
    sec("aims","b) Substance, timeliness, aims, methods and schedule")
    sec("risk","c) Risks and mitigation")
    sec("international","d) International collaboration")
    sec("co-organization","e) Co-organisation participation")
    sec("readiness","f) Readiness, equipment and responsible research")
    sec("team","g) Team, roles and workload")
    sec("data","h) Research data and handling")
    sec("benefits","i) Potential benefits and applications")
    sec("communication","j) Communication of project results")
    if has(s("body")){s("body")}
    refs("k) References")
  }
  else {
    sec("knowledge","a) Current state of knowledge and previous contribution")
    sec("aims","b) Substance, timeliness, aims, methods and schedule")
    sec("risk","c) Risks and mitigation")
    sec("international","d) International collaboration")
    sec("co-organization","e) Co-organisation participation")
    sec("readiness","f) Readiness, equipment and responsible research")
    sec("team","g) Team, roles and workload")
    sec("data","h) Research data and handling")
    sec("benefits","i) Potential benefits and applications")
    sec("communication","j) Communication of project results")
    if has(s("body")){s("body")}
    refs("References")
  }
}
