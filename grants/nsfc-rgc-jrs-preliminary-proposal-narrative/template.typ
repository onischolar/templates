#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:25mm,foreground:[
    #place(top+left,dx:25mm,dy:42pt,text(font:latin-serif,lang:"en",size:11pt,top-edge:11pt,bottom-edge:0pt)[NSFC/RGC 1a (Nov 26)])
    #place(top+left,dy:792.2pt,block(width:210mm,context align(center,text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,str(counter(page).get().first())))))
  ])
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(spacing:1.8pt,leading:1.8pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:4pt,below:4pt,sticky:true)
  show figure.where(kind:image): it => context {
    let line=text.size+par.leading
    if it.placement==none {block(above:line,below:line,it)}
    else {set place(clearance:calc.max(line.to-absolute(),place.clearance.to-absolute()));it}
  }
  let label(t)=block(width:100%,above:0pt,below:15.6pt,sticky:true,text(weight:"bold",t))
  let inset(c)=pad(left:18pt,c)
  let prose(c)={
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table:set par(first-line-indent:0pt)
    c
  }
  let body=slots.at("body",default:[])
  label("4. Project Objective(s):")
  inset([
    #block(width:100%,above:0pt,below:1.8pt,sticky:true)[Please briefly list the key objectives of the project in order of priority.]
    #for i in range(1,4) {
      let k="objective-"+str(i)
      block(width:100%,above:0pt,below:1.8pt,[
        #place(top+left)[#(str(i)+".")]
        #pad(left:17pt, if k in slots {slots.at(k)} else {box(height:12pt)})
      ])
    }
  ])
  v(46.8pt)
  label("5. Proposed Outline of Research Plan and Methodology:")
  inset([
    #block(width:100%,above:0pt,below:1.8pt,sticky:true)[Please summarise the nature of the research project and the approach to be undertaken.]
    #if body!=[] {prose(body)}
    #if "research-plan" in slots {prose(slots.at("research-plan"))}
    #if "bibliography" in slots {render-bib(slots.bibliography)}
  ])
  v(70.8pt)
  label("6. Brief Plan for Collaboration:")
  inset([
    #block(width:100%,above:0pt,below:1.8pt,sticky:true)[Please indicate the role(s) and specific tasks the Hong Kong and the Chinese Mainland collaborators are each responsible for.]
    #if "collaboration" in slots {prose(slots.at("collaboration"))}
  ])
}
