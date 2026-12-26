#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.name)}
 let author=names.join(", ")
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Arts"})
 let department=m("department")
 let year=m("year")
 let supervisor=if blind{""}else{m("supervisor")}
 let readers=if blind{()}else{m("readers").split(regex("\\n+\\s*")).filter(x=>x!="")}
 let rep=if blind or not phd {""}else{m("graduate-representative")}
 let short=1.8pt
 let lead=if m("spacing",d:"single")=="one-and-half" {8.7pt}else{short}
 let next()=pagebreak(weak:true)
 let format=state("miami-ohio-folio","i")
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:lead,below:lead,sticky:true)
 show link:set text(fill:black)
 let single(c)={set par(first-line-indent:0pt,leading:short,spacing:short);c}
 let group(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
 let group-title(c)=block(width:100%,above:0pt,below:0pt,align(center,{
   set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
   text(size:14pt,c)
 }))
 let pre(c,listed:true,offset:0pt,after:lead)={
   if offset>0pt{v(offset,weak:false)}
   show heading:set text(size:14pt)
   show heading:set block(above:0pt,below:after,sticky:true)
   align(center,heading(c,level:1,numbering:none,outlined:listed))
 }
 let fol(style)=context align(center,box(counter(page).display(style)))
 context {
   let fulltitle=group-title(upper(title))
   let min-title=if phd {46.8pt}else{30.4pt}
   let fill=calc.max(0pt,min-title - measure(fulltitle,width:468pt).height)
   let lead-name=if supervisor!="" {([#supervisor, #(if phd {"Director"}else{"Advisor"})],)}else{()}
   let rep-name=if rep!="" {([#rep, Graduate School Representative],)}else{()}
   let names-role=lead-name + readers.map(x=>[#x, Reader]) + rep-name
   let approval=block(width:100%,above:0pt,below:0pt,align(left,single(names-role.join(linebreak()))))
   let blocks=((0pt,fulltitle),(if phd {66.9pt}else{34.4pt},group(author)),
     (if phd {29.5pt}else{50.1pt},group(text(size:if phd {12pt}else{14pt},weight:"bold",if phd {[A DISSERTATION]}else{[A THESIS]}))),
     (if phd {43.1pt}else{41.5pt},group([Presented to the Faculty of Miami University in partial#linebreak() fulfillment of the requirements#linebreak() for the degree of])),
     (29.7pt,group(degree)),(if phd {15.8pt}else{29.7pt},group(if department=="" {[]}else if department.starts-with("Department of ") {department}else{[Department of #department]})),
     (if phd {34.1pt}else{66.2pt},group([The Graduate School#linebreak() Miami University#linebreak() Oxford, Ohio])),
     (15.7pt,group(year)))
   let maxspace=if phd {610pt}else{625pt}
   let hard=blocks.map(x=>measure(x.last(),width:468pt).height).sum()+measure(approval,width:468pt).height+fill
   let soft=blocks.map(x=>x.first()).sum()
   let scale=calc.min(1,calc.max(0,(maxspace - hard)/soft))
   for (i,(gap,c)) in blocks.enumerate(){
     if i==1{v(fill)}
     if gap>0pt {v(scale*gap)}
     c
   }
   if names-role.len()>0 {v(1fr);approval;v(if phd{39pt}else{24pt},weak:false)}
 }
 next()
 v(if phd {237.4pt}else{213.3pt},weak:false)
 group(strong([© #year]))
 v(8.8pt);group(author)
 v(if phd {11.8pt}else{8.8pt});group([All Rights Reserved])
 set page(numbering:"i",footer:fol("i"),footer-descent:6pt)
 counter(page).update(3)
 pre([ABSTRACT],listed:false,offset:12.9pt,after:if phd {26pt}else{29.8pt})
 pad(left:18pt,single(s("abstract")))
 next()
 let row(e,desc,ind:0pt)=context{
   let l=e.location()
   let p=numbering(format.at(l),counter(page).at(l).first(default:1))
   block(width:100%,above:0pt,below:lead,breakable:false,{
     set par(first-line-indent:0pt,leading:lead)
     grid(columns:(1fr,24pt),column-gutter:7pt,
       link(l,pad(left:ind,[#desc #box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) ])),
       align(right,link(l,p)))
   })
 }
 let special=state("miami-ohio-appendix-title",[])
 pre([TABLE OF CONTENTS],listed:false,offset:if phd {0pt}else{15.2pt})
 context {
   for e in query(heading.where(outlined:true)){
     let title=special.at(e.location())
     row(e,if title==[] {e.body}else{title+e.body},ind:(e.level - 1)*18pt)
   }
 }
 context {
   for (kind,label) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
     let entries=query(figure.where(kind:kind)).filter(e=>e.outlined and e.caption!=none)
     if entries.len()>0 {
       next();pre(label,offset:if phd {0pt}else{15.2pt})
       for e in entries{
         let n=if e.numbering==none {[]}else{[#e.supplement #numbering(e.numbering,..e.counter.at(e.location())). ]}
         row(e,[#n#e.caption.body])
       }
     }
   }
 }
 if not blind and has("dedication"){next();pre([DEDICATION],offset:if phd {26.7pt}else{17.5pt});s("dedication")}
 if not blind and has("acknowledgements"){next();pre([ACKNOWLEDGEMENTS],offset:if phd {26.7pt}else{17.5pt});s("acknowledgements")}
 set page(numbering:"1",footer:fol("1"),footer-descent:6pt)
 counter(page).update(1)
 format.update("1")
 set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,leading:short,spacing:short,justify:false)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,single(c)))
 show figure.where(kind:image):f=>context {
   let gap=text.size + par.leading
   if f.placement==none {block(above:gap,below:gap,f)}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:short,spacing:short)
 set math.equation(numbering:"(1)")
 let first=counter("miami-ohio-chapter")
 {
  set par(first-line-indent:36pt)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1): e=>{
    first.step()
    context {if first.get().first()>1 {next()};e}
  }
  s("body")
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
   next()
   heading(level:1,[References])
   render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:36pt)
 }
 if has("appendix"){
   set par(first-line-indent:36pt)
   show heading:set block(above:lead+6pt,below:lead,sticky:true)
   next()
   let c=s("appendix")
   let nodes=if c.has("children"){c.children}else{(c,)}
   let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
   if not nodes.any(top) {heading(level:1,[Appendix A])}
   let app=counter("miami-ohio-app")
   show heading.where(level:1): e=>{
     app.step()
     context {
       let n=app.get().first()
       if n>1 {next()}
       let prefix=[Appendix #numbering("A",n): ]
       special.update(prefix)
       block(width:100%,above:0pt,below:lead,sticky:true,strong(prefix+e.body))
       special.update([])
     }
   }
   if nodes.any(top){
     let first=nodes.position(top)
     let prefix=nodes.slice(0,first)
     if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
     nodes.at(first);prefix.join();nodes.slice(first+1).join()
   }else{c}
 }
}
