#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={
    let x=meta.at(k,default:d)
    if x==none or x==""{d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"HRC General Project Research"})
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",region:"NZ",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:0pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(sticky:true,above:9pt,below:5pt)
  set figure(gap:7pt)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:0pt,spacing:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:0pt,spacing:3pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:0pt,spacing:3pt)
  let fresh()=pagebreak(weak:true)
  let sec(label,c)=if has(c){heading(level:2,label);c}
  let refs()={
    if has(s("bibliography")) or has(s("maori-glossary")){
      heading(level:1,[Module 3: References])
      if has(s("bibliography")){
        render-bib(s("bibliography"),size:10pt,leading:0pt,entry-spacing:4pt,hanging-indent:6mm)
      }
      sec([Glossary of Māori terms],s("maori-glossary"))
    }
  }
  let mode=m("document_part",d:"research")
  if mode=="references"{refs()}
  else if mode=="translation"{if has(s("body")){s("body")}else if has(m("title")){m("title")}}
  else{
    let main=if has(s("rationale")) and has(s("body")){
      [#s("rationale") #parbreak() #s("body")]
    }else if has(s("rationale")){s("rationale")}
    else{s("body")}
    let details=has(main) or ("design-methods","research-impact","maori-health","team-record").any(k=>has(s(k)))
    if has(s("abstract")){
      heading(level:1,[Section 2A: Summary of proposed research])
      s("abstract")
    }
    if details{
      fresh()
      heading(level:1,[Section 2B: Description of proposed research])
      sec([Rationale for research],main)
      sec([Research design and methods],s("design-methods"))
      sec([Research impact],s("research-impact"))
      sec([Māori health advancement],s("maori-health"))
      sec([Expertise and track record of the research team],s("team-record"))
    }
    if has(s("bibliography")) or has(s("maori-glossary")){fresh();refs()}
    if not has(s("abstract")) and not details and not has(s("bibliography")) and not has(s("maori-glossary")) and has(m("title")){m("title")}
  }
}
