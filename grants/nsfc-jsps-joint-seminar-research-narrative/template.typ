#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  set document(title:meta.title,author:())
  set page(width:182mm,height:257mm,margin:(left:23.7pt,right:33.3pt,top:68.35pt,bottom:68pt),
    foreground:pdf.artifact(place(top+left,dy:666.85pt,
      block(width:182mm,context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,str(counter(page).get().first()+1)))))))
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(spacing:1.8pt,leading:1.8pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:4pt,below:4pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {set block(above:line, below:line);it}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let row(cap,label,content,top-stroke:0pt)=context {
    let inset=(left:7pt,right:7pt,top:6pt,bottom:8pt)
    let compact=measure(block(width:377pt,inset:inset,content)).height < cap
    block(width:100%,height:if compact {cap}else{auto},breakable:not compact,
      above:0pt,below:0pt,stroke:(left:.5pt,right:.5pt,bottom:.5pt,top:top-stroke),[
        #place(top+left,dy:if compact {(cap - 13.8pt * 2) / 2 - 2.4pt}else{6pt},
          block(width:81.9pt,align(center,label)))
        #pad(left:81.9pt,block(width:100%,height:if compact {cap}else{auto},
          above:0pt,below:0pt,breakable:not compact,stroke:(left:.5pt),inset:inset,content))
      ])
  }
  let prose(c)={
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table:set par(first-line-indent:0pt)
    c
  }
  let purpose={
    if "body" in slots {prose(slots.body)}
    if "purpose" in slots {prose(slots.purpose)}
    if "bibliography" in slots {render-bib(slots.bibliography)}
  }
  v(163.2pt)
  row(213pt,[Subject#linebreak()and Purpose],purpose,top-stroke:.5pt)
  row(206.2pt,[Expected#linebreak()Results],prose(slots.at("expected-results",default:[])),top-stroke:.5pt)
}
