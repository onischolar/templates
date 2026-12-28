#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let kind=m("degree-level",d:"masters")
 let phd=kind=="doctoral"
 let blind=m("is_blind",d:false)
 let people=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=people.join(", ")
 let title=m("title")
 let degree=upper(m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"}))
 let year=m("year")
 let fig-position=if m("figure-caption",d:"above")=="below" {bottom}else{top}
 let binding=m("binding",d:false)
 let margins=(top:1in,bottom:1in,left:if binding {1.5in}else{1in},right:1in)
 let measure-width=if binding {6in}else{6.5in}
 let flip()=pagebreak(weak:true)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:people,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties. Enter them in the K-REx submission form.] }) }
 set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),justify:false,leading:15.6pt,spacing:15.6pt)
 set heading(numbering:none)
 show heading:set text(size:16pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)
 show heading:set par(justify:false,first-line-indent:0pt,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(size:14pt)
 show heading.where(level:2):set align(center)
 show heading.where(level:3):set text(size:13pt)
 show heading.where(level:3):set align(left)
 show heading.where(level:4):set text(size:12pt)
 show heading.where(level:4):set align(left)
 show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,style:"italic")
 show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set align(left)
 let single(b)={set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt);b}
 let centerline(b)=block(width:100%,above:0pt,below:0pt,align(center,single(if b=="" {box(height:12pt)}else{b})))
 let heading-page(c,listed:true,target:none)=labeled(heading(c,outlined:listed,level:1,numbering:none,bookmarked:true),target:target)
 let initial-header(c,listed:true,target:none)={
   v(3pt,weak:false)
   heading-page(c,listed:listed,target:target)
 }
 let cover(abstract-cover:false)=context {
   let previous=if blind {()}else{m("previous-degrees",d:"").split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")}
   let role=if abstract-cover {[AN ABSTRACT OF A DISSERTATION]}else if phd {[A DISSERTATION]}else{[A THESIS]}
   let entries=(
     (0pt,title),(29.4pt,[by]),(29.4pt,author),
     ..if previous.len()>0 {previous.enumerate().map(((i,a))=>(if i == 0 {43.2pt}else{1.8pt},a))}else{()},
     (43.2pt,role),(if phd and not abstract-cover {29.4pt}else{43.2pt},[submitted in partial fulfillment of the requirements for the degree]),
     (43.2pt,degree),(43.2pt,[#m("department") #linebreak() #m("college")]),
     (43.2pt,[KANSAS STATE UNIVERSITY #linebreak() Manhattan, Kansas]),(29.4pt,year),
   ).map(((gap,val))=>(gap,centerline(val)))
   let major=if blind {""}else{m("major-professor")}
   let co=if blind {""}else{m("co-major-professor")}
   let approval=if abstract-cover {[]}else{block(width:100%,above:0pt,below:0pt,{
     grid(columns:(1fr,1fr),gutter:25pt,align:left+top,
       align(left,single(if co!="" {[Approved by: #linebreak() Co-Major Professor #linebreak() #co]}else{[]})),
       align(right,single([Approved by: #linebreak() #if co!="" {[Co-Major Professor (primary)]} else {[Major Professor]} #linebreak() #major])))
   })}
   let ink=entries.map(e=>measure(e.last(),width:measure-width).height).sum()+measure(approval,width:measure-width).height
   let air=entries.map(e=>e.first()).sum()+if abstract-cover {0pt}else{29.4pt}
   let scale=calc.min(1,calc.max(0,(645pt-ink)/air))
   for (gap,node) in entries {if gap>0pt {v(gap*scale,weak:false)};node}
   if not abstract-cover {v(29.4pt*scale,weak:false);approval}
 }
 if phd{
   cover(abstract-cover:true)
   flip()
   initial-header([Abstract],listed:false)
   s("abstract")
   flip()
 }
 cover()
 flip()
 if not blind and m("copyright_page",d:true) and author!="" and year!="" {
   initial-header([Copyright],listed:false);centerline([© #author #year.]);flip()
 }
 initial-header([Abstract],listed:false)
 s("abstract")
 keyword-note
 set page(numbering:"i",footer-descent:36.2pt,footer:context align(center,counter(page).display("i")))
 initial-header([Table of Contents],listed:false)
 single(outline(title:none,depth:5,indent:12pt))
 let figs=figure.where(kind:image)
 let tabs=figure.where(kind:table)
 context {
   for (kind,label) in ((figs,[List of Figures]),(tabs,[List of Tables])){
     if query(kind).any(it=>it.outlined){
       flip()
       initial-header(label)
       single(outline(title:none,depth:none,target:kind))
     }
   }
 }
 if has("abbreviations"){flip();initial-header([List of Abbreviations]);s("abbreviations")}
 if not blind {
   for (k,h) in (("acknowledgements",[Acknowledgements]),("dedication",[Dedication]),("preface",[Preface])){
     if has(k){flip();initial-header(h);s(k)}
   }
 }
 set page(numbering:"1",footer-descent:36.2pt,footer:context align(center,counter(page).display("1")))
 counter(page).update(1)
 set table(align:left+top,stroke:(_,y)=>(top:if y==0 {.75pt}else{none},bottom:if y==0 {.5pt}else{none}))
 show table:t=>layout(size=>{
   set align(left)
   let tw=measure(t,width:size.width).width
   block(width:auto,breakable:true,below:0pt,t)
   if not t.children.any(c=>c.func() in (table.footer,table.hline)) {block(width:tw,height:.75pt,above:0pt,below:0pt,fill:black)}
 })
 show table.cell: set text(size:11pt)
 show table.cell: set par(first-line-indent:0pt,justify:false,leading:2.8pt,spacing:2.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set figure.caption(position:fig-position)
 set figure.caption(separator:[.  ])
 show figure.caption:c=>if c.kind in (table,image) {
   block(width:100%,sticky:c.position==top,align(left,single(c)))
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none {block(above:27.6pt,below:27.6pt,f)}
   else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let body=()
   for n in nodes{
     if top(n) {
       if h!=none or body.any(q=>q.func()!=parbreak and q not in ([],[ ]) and q.func()!=metadata and q.func()!=(context []).func()) {groups.push((h,body))}
       h=n
       body=()
     }else{body.push(n)}
   }
   if h!=none or body.any(q=>q.func()!=parbreak and q not in ([],[ ]) and q.func()!=metadata and q.func()!=(context []).func()) {groups.push((h,body))}
   groups
 }
 let scoped(seq,n,app:false)={
   let prefix=if app {numbering("A",n)}else{str(n)}
   set figure(numbering:k=>prefix+"."+str(k))
   set figure(supplement:b=>if app {if b.func()==table {[Appendix Table]}else{[Appendix Figure]}}else{auto}) if app
   set math.equation(numbering:k=>"("+prefix+"."+str(k)+")",supplement:[Equation])
   counter(figure.where(kind:image)).update(0)
   counter(figure.where(kind:table)).update(0)
   counter(math.equation).update(0)
   seq.join()
 }
 for (i,(h,body)) in parts(s("body")).enumerate(){
   if i>0 {flip()}
   if h!=none {initial-header([Chapter #str(i+1) - #h.body],target:h.at("label",default:none))}
   scoped(body,i+1)
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
   flip()
   initial-header(if m("bibliography-heading",d:"references")=="bibliography" {[Bibliography]} else {[References]})
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   for (i,(h,body)) in parts(s("appendix")).enumerate(){
     flip()
     let l=numbering("A",i+1)
     initial-header(if h==none {[Appendix #l]} else {[Appendix #l - #h.body]},target:if h==none{none}else{h.at("label",default:none)})
     scoped(body,i+1,app:true)
   }
 }
}
