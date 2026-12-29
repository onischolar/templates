#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let size = if meta.at("body_size", default:"11")=="12" {12pt} else {11pt}
  let leading = size * (3.5 / 11)
  set document(author: (), title: meta.title)
  set page(paper:"a4", margin:(x:25mm,top:15mm+67pt,bottom:15mm),
    background:[
      #place(top+left,dx:25mm,dy:49.1pt,image("ncn-wordmark.png",width:259.85pt,height:21.55pt))
      #place(top+right,dx:-25mm,dy:35.35pt,image("nsfc-mark.png",width:38.25pt,height:38.25pt))
    ],
    foreground:pdf.artifact(place(top+left,dy:812.25pt,
      block(width:210mm,context pad(right:25mm,align(right,text(font:latin-sans.slice(1),size:11pt,top-edge:11pt,bottom-edge:0pt,str(counter(page).get().first()))))))))
  set text(font:latin-sans.slice(1), lang:"en", size:size, top-edge:size, bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:true)
  set heading(numbering:none)
  show heading: set text(size:size,weight:"bold")
  show heading: set block(above:leading,below:leading,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,above:0pt,below:leading,sticky:true,[
    #place(dx:-12.2pt,text(weight:"bold")[III.])
    #block(width:100%,height:size+1.6pt,above:0pt,below:0pt,fill:rgb("#DBE5F1"),pad(left:18pt,text(weight:"bold")[DESCRIPTION OF THE RESEARCH PROJECT]))
  ])
  let sections = (
    ("objectives","Objectives and tasks"),
    ("background","Current state of knowledge in the field and preliminary work"),
    ("methods","Work Programme, including proposed research methods"),
    ("cooperation","Added value of international cooperation, the importance of Chinese-Polish cooperation"),
    ("results","Expected results"),
    ("references","References"),
  )
  let body=slots.at("body",default:[])
  for (i, (key, name)) in sections.enumerate() {
    block(width:100%,above:leading,below:leading,sticky:true,
      text(weight:"bold",hyphenate:false,grid(columns:(21.3pt,1fr),str(i+1)+".",name)))
    if i==0 and body != [] {body}
    if key in slots {slots.at(key)}
    if key=="references" and "bibliography" in slots {render-bib(slots.bibliography)}
  }
}
