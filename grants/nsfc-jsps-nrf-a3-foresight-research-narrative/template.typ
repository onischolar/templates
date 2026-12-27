#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:89.85pt,right:89.85pt,top:72pt,bottom:56.7pt),
    foreground:context if counter(page).get().first()==1 {
      place(top+right,dx:-89.85pt,dy:41.4pt,text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)[(Form A)])
    })
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:3.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:4pt,below:4pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let line(t,above:19.2pt)=block(width:100%,above:above,below:3.6pt,sticky:true,text(weight:"bold",t))
  let prose(c)={
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table:set par(first-line-indent:0pt)
    c
  }
  let input(k)=if k in slots {prose(slots.at(k))}
  line("5. Descriptions of the Project",above:0pt)
  let sections=(
    ("background","(1) Research Background and Objectives"),
    ("methods","(2) Research Contents and Methods"),
    ("innovation","(3) The degree of innovation and significance"),
    ("cooperation","(4) Added Value of International Cooperation"),
    ("training","(5) Fostering young researchers"),
    ("intellectual-property","(6) Agreement on Sharing Intellectual Property"),
    ("other","(7) Others"),
  )
  for (i,(key,t)) in sections.enumerate() {
    line(t,above:if i==0 {22.3pt}else{19.2pt})
    if i==1 and "body" in slots {prose(slots.body)}
    input(key)
  }
  if "bibliography" in slots {render-bib(slots.bibliography)}
  line("6. Annual Research and Networking Plan")
  input("annual-plan")
}
