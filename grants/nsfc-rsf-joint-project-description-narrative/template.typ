#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let size=if meta.at("body_size", default:"12")=="11" {11pt}else{12pt}
  let lead=size*.5
  let body-leading=size*.15
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:90pt,y:72pt),
    foreground:[
      #place(top+left,dx:90pt,dy:47.5pt,text(font:zh-sans,size:10pt,top-edge:10pt,bottom-edge:0pt)[附件 #text(font:latin-serif)[1]])
      #place(top+left,dx:90pt,dy:779.5pt,text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)[Table_R06])
      #place(top+left,dx:219.6pt,dy:779.5pt,context text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)[Page #counter(page).get().first() of #counter(page).final().first()])
    ])
  set text(font:latin-serif,lang:"en",size:size,top-edge:size,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading: set text(size:size,weight:"bold")
  show heading: set block(above:lead,below:lead,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(above:0pt,below:size+lead*2,sticky:true,text(weight:"bold")[Project Description])
  let heads=(
    ("background","State of the art and preliminary work"),
    ("project-publications","Project-related publications"),
    ("objectives","Objectives"),
    ("methods","Work programme including proposed research methods"),
    ("data-handling","Data handling"),
    ("cooperation","Added value of international cooperation"),
    ("references","References"),
  )
  let body=slots.at("body",default:[])
  for (i,(key,name)) in heads.enumerate() {
    block(width:100%,above:if i==0 {0pt}else{size+2*lead},below:lead,sticky:true,
      text(weight:"bold",size:if i==0 {10.5pt}else{size},hyphenate:false,name))
    if i==0 and body!=[] {
      set par(leading:body-leading,spacing:body-leading+5pt)
      body
    }
    if key in slots {
      set par(leading:body-leading,spacing:body-leading+5pt)
      slots.at(key)
    }
    if key=="references" and "bibliography" in slots {render-bib(slots.bibliography)}
  }
}
