#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 show:oni-academic-defaults
  show std.heading: set text(size:11pt)
 set document(title:meta.title,author:())
 set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:none,footer-descent:22%,
 footer:align(left,block(inset:(left:135.7pt),text(font:latin-sans,size:9pt,context counter(page).display("1")))))
 set text(font:latin-serif,lang:"en",size:11pt,top-edge:11pt,bottom-edge:0pt)
 set par(leading:4.6pt,spacing:4.6pt,first-line-indent:0pt)
 let content(k)=slots.at(k,default:[])
 let has(x)=x!=none and x!=[] and x!=[ ] and x!=""
 let prose(c)=if has(c) {
    set par(first-line-indent: (amount: 22pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  } else { c }
  let h(n, caption)=block(sticky:true,width:100%,above:0pt,below:8.1pt,
   text(size:12pt,weight:"bold",grid(columns:(29pt,1fr),[#n.],[#caption])))
 let prompt(mark,topic,k:none,indent:17.85pt)={
   block(sticky:k!=none and has(content(k)),width:100%,above:0pt,below:0pt,[
    #text(size:11pt)[#box(width:indent)[#mark]] #text(style:"italic",size:11pt,topic)
   ])
   if k!=none and has(content(k)) {
     block(width:100%,above:4.6pt,below:4.6pt,inset:(left:17.85pt),prose(content(k)))
   }
 }
 show figure.where(kind:image): it=>context{
   let gap=text.size+par.leading
   if it.placement==none {set block(above:gap, below:gap);it}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 h("7","Project Description")
 prompt("o","Project objectives and scientific issues targeted")
 prompt("▪","Relevance regarding the topic of the call",k:"body")
 prompt("▪","State of the art (current level of technology/knowledge) and research gap",k:"state-of-art")
 prompt("▪","Merits and significance of the proposed joint research",k:"significance")
 prompt("o","Work program")
 prompt("▪","Overall strategy, methodologies and key activities",k:"strategy")
 prompt("▪","Work packages and timing",k:"work-packages")
 prompt("▪","Deliverables and milestones",k:"deliverables")
 prompt("▪","Project coordination and management",k:"management")
 prompt("o","Added value of international cooperation (description of the existing collaboration, the necessity of proposed collaboration, and collaborative arrangements defining general responsibilities and tasks assigned to each side in order to realize the project goals, i.e., what are the unique strengths and skills that each side bring to the project and the added value)",k:"cooperation")
 v(24pt)
 h("8","Networking activity plan")
 block(sticky:has(content("networking")),above:0pt,below:2pt,text(size:10.5pt,style:"italic")[Description of network activities to establish and facilitate sustainable and collaborative relationships between Chinese and overseas research community.])
 if has(content("networking")){prose(content("networking"))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}
}
