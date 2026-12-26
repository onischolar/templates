#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd {"dissertation"}else{"thesis"}
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"})
 let title=m("title")
 let kw=m("keywords_list",d:())
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let binding=m("binding",d:false)
 let wm=if binding {6in}else{6.5in}
 let axes=(left:if binding {1.5in}else{1in},right:1in,top:1in,bottom:1in)
 let lead=if m("body-spacing",d:"double")=="one-half" {8.7pt}else{15.6pt}
 let single(c)={set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt);c}
 let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,single(if c=="" {box(height:12pt)}else{c})))
 let flip()=pagebreak(weak:true)
 set document(title:title,author:names,description:m("subject"),keywords:kw)
 set page(paper:"us-letter",margin:axes,numbering:none,header:none,footer:none)
 set text(font:latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),justify:false,leading:lead,spacing:lead)
 show link:set text(fill:rgb("#1b4c78"))
 show link:underline
 let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading:set block(above:lead,below:lead,sticky:true)
 show heading:set align(center)
 let front(c,listed:true)={
   show heading:set block(above:0pt,below:32.7pt,sticky:true)
   heading(c,level:1,numbering:none,outlined:listed,bookmarked:true)
 }
 let frontpart(label,body,listed:true)={
   front(label,listed:listed)
   {
     set par(first-line-indent:(amount:36pt,all:true),justify:false,leading:15.6pt,spacing:15.6pt)
     body
   }
 }
 context {
   let chair=if blind {""}else{m("chair")}
   let co=if blind {""}else{m("co-chair")}
   let committee=if blind {()}else{m("committee",d:"").split(regex("\\s*;\\s*")).filter(x=>x!="")}
   let lines=(
     (0pt,strong(title)),(19.6pt,[by]),(15.6pt,author),
     (57pt,[A #noun submitted to the Graduate Faculty of #linebreak() Auburn University #linebreak() in partial fulfillment of the #linebreak() requirements for the Degree of #linebreak() #degree]),
     (15.6pt,[Auburn, Alabama #linebreak() #m("graduation-date")]),
     ..if kw.len()>0 {((57pt,[Keywords: #kw.slice(0,calc.min(6,kw.len())).join(", ")]),)}else{()},
     ..if not blind and m("copyright-year")!="" and author!="" {((29.4pt,[Copyright #m("copyright-year") by #author]),)}else{()},
     (29.4pt,[Approved by]),(15.6pt,chair),
     ..if co!="" {((1.8pt,co),)}else{()},
     ..committee.map(n=>(1.8pt,n)),
   ).map(((gap,value))=>(gap,centerline(value)))
   let ink=lines.map(x=>measure(x.last(),width:wm).height).sum()
   let air=lines.map(x=>x.first()).sum()
   let scale=calc.min(1,calc.max(0,(579pt-ink)/air))
   v(68.2pt,weak:false)
   for (gap,node) in lines{if gap>0pt {v(scale*gap,weak:false)};node}
 }
 set page(numbering:"1",footer-descent:7.7pt,footer:context align(center,move(dx:if binding {-18pt}else{0pt},box(counter(page).display("1")))))
 frontpart([Abstract],s("abstract"))
 flip()
 let ai=m("ai-use",d:"draft")
 frontpart([Artificial Intelligence (AI) Use Disclosure Statement],{
   if ai=="not-used" [In the preparation of this #noun, no Artificial Intelligence (AI) tools were used.]
   else if ai=="disclosed" and (has("ai-disclosure") or m("ai-disclosure")!="") {if has("ai-disclosure"){s("ai-disclosure")}else{m("ai-disclosure")}}
   else {emph([Draft: complete the required AI-use disclosure before submission.])}
 })
 flip()
 frontpart([Digital Accessibility Disclosure Statement],{
   if has("accessibility-disclosure"){s("accessibility-disclosure")}
   else if m("accessibility-disclosure")!=""{m("accessibility-disclosure")}
   else {emph([Draft: add your disclosure after completing the accessibility checks.])}
 })
 if not blind and has("acknowledgements"){
   flip()
   frontpart([Acknowledgments],s("acknowledgements"))
 }
 let list-content(target:heading.where(outlined:true),indent:0pt,toc:false)={
   set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:15.6pt)
   show outline.entry: e=>block(above:0pt,below:if toc {15.6pt} else if e.level==1 {20.6pt}else{6.9pt},breakable:false,e)
   outline(title:none,target:target,indent:indent)
 }
 flip()
 front([Table of Contents],listed:false)
 list-content(indent:12pt,toc:true)
 context{
   for (k,h) in ((table,[List of Tables]),(image,[List of Figures])){
     let target=figure.where(kind:k)
     if query(target).any(e=>e.outlined) {flip();front(h);list-content(target:target)}
   }
 }
 if has("abbreviations") or m("abbreviations")!=""{flip();front([List of Abbreviations]);if has("abbreviations"){s("abbreviations")}else{m("abbreviations")}}
 flip()
 set table(align:left+top)
 set table.cell(breakable:false)
 show table.cell:c=>{
   set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
   if c.y==0 {align(center+top,c)}else{c}
 }
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):f=>context {
   let g=12pt+lead
   if f.placement==none {block(above:g,below:g,f)}
   else {set place(clearance:calc.max(g,place.clearance.to-absolute()));f}
 }
 set figure.caption(separator:[. ])
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(left,single(text(weight:"bold",size:12pt,c))))
 }else{c}
 set math.equation(numbering:"(1)",supplement:[Equation])
 {
   let n=counter("auburn-chapter")
   set heading(numbering:(..vs)=>{let v=vs.pos();if v.len()==1 {[Chapter #str(v.first())]}else{none}})
   counter(heading).update(0)
   show heading.where(level:2):set heading(numbering:none)
   show heading.where(level:3):set heading(numbering:none)
   show heading.where(level:4):set heading(numbering:none)
   show heading.where(level:1): e=>{
     n.step()
     context{if n.get().first()>1 {flip()};e}
   }
   show heading:set block(above:27.6pt,below:19.6pt,sticky:true)
   s("body")
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip()
   front([References])
   show par.where(hanging-indent:2em):e=>block(breakable:false,above:0pt,below:15.6pt,e)
   render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   flip()
   let raw=s("appendix")
   let nodes=if raw.has("children"){raw.children}else{(raw,)}
   let is-top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
   let first=nodes.position(is-top)
   if first!=none and first>0{
     let intro=nodes.slice(0,first)
     let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()}
     nodes=anchor+(nodes.at(first),)+intro+nodes.slice(first+1)
   }
   let n=0
   let pending=none
   if not nodes.any(is-top){front([Appendix A])}
   for e in nodes{
     if e.func()==(context []).func(){if pending!=none {pending};pending=e}
     else if is-top(e){n+=1;if n>1 {flip()};if pending!=none{pending};pending=none;{show heading:set block(above:0pt,below:32.7pt,sticky:true);original-heading(e,[Appendix #numbering("A",n): #e.body])}}
     else if pending!=none and (e in ([],[ ]) or e.func()==parbreak){}
     else {if pending!=none{pending};pending=none;e}
   }
   if pending!=none {pending}
 }
}
