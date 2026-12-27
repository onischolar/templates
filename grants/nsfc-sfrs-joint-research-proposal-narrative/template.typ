#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  show std.heading: set text(size:12pt)
 set document(title:meta.title,author:())
 set page(paper:"a4",margin:(x:54pt,y:72pt),numbering:none,footer-descent:10%,footer:align(center,text(font:latin-serif,size:9pt,weight:"bold",context [#counter(page).display("1") / #counter(page).final().first()])))
 set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
 set par(leading:3.6pt,spacing:3.6pt,justify:true)
 let blue=rgb("#4f81bd")
 let val(k)=slots.at(k,default:[])
 let has(x)=x!=none and x!=[] and x!=[ ] and x!=""
 let h(label)=block(sticky:true,width:100%,above:15.6pt,below:21.45pt,text(font:latin-sans,size:12pt,weight:"bold",fill:blue,label))
 show figure.where(kind:image): it=>context{
   let gap=text.size+par.leading
   if it.placement==none {block(above:gap,below:gap,it)}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 h("2. PROJECT DESCRIPTION")
 let parts=(
 ("2.1 Research Background and Objectives","(Up to 2000 words, including project objectives and scientific issues targeted, relevance regarding the topic of the call, state-of-the-art in the relevant research field at the international level, and research gap, merits and significance of the proposed joint research)","body"),
 ("2.2 Research Contents and Methods",
  "(Up to 3000 words, including research strategy, methodologies, key activities, work packages and timing, deliverables and milestones, and project coordination and management, i.e., collaborative arrangements defining general responsibilities and tasks assigned to each side in order to accomplish the project goals)",
  "methods"),
 ("2.3 Added Value of International Cooperation","(Up to 1000 words, description of the existing substantive collaboration, if any, the necessity of proposed collaboration, and the added value to each side i.e., student training, the unique strengths and skills brought to the project and the added value)","cooperation"),
 ("2.4 Innovations","(Up to 300 words, highlight major innovative points of the proposed joint research, especially those related to international collaboration)","innovations"))
 for ((label,hint,k)) in parts {
    h(label)
    block(sticky:has(val(k)),width:100%,below:12pt,text(hint))
    block(width:if k=="methods"{475.8pt}else{487.3pt},height:if has(val(k)){auto}else{41.9pt},
      stroke:.5pt,outset:(left:5.4pt,right:5.4pt),inset:(x:0pt,y:4pt),
      breakable:true,above:0pt,below:0pt,if has(val(k)){
        set par(spacing:11.6pt)
        val(k)
      }else{[]})
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}
}
