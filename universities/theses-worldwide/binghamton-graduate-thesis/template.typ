#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let masters=m("degree_type",d:"doctoral")=="masters"
 let noun=if masters {"thesis"}else{"dissertation"}
 let degree=m("degree",d:if masters {"Master of Arts"}else{"Doctor of Philosophy"})
 let year=m("year")
 let authors=if blind {()}else{m("authors",d:()).map(a=>a.name)}
 let person=authors.join(", ")
 let title=m("title")
 let shown=upper(title)
 let double=15.6pt
 let short=1.8pt
 let next()=pagebreak(weak:true)
 let phase=state("binghamton-folio","i")
 set document(title:title,author:authors)
 set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),justify:false,leading:double,spacing:double)
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:double,below:double,sticky:true)
 show heading.where(level:1):set align(center)
 show link:set text(fill:black)
 let single(x)={set par(first-line-indent:0pt,justify:false,leading:short,spacing:short);x}
 let row(x)=block(width:100%,above:0pt,below:0pt,align(center,single(x)))
 let h1(t,listed:false)=heading(t,level:1,outlined:listed)
 let names=if blind {()}else{m("previous_degrees").split(regex("\\n+\\s*")).filter(x=>x!="")}
 let accept=if blind {""}else{m("acceptance")}
 let statement(first)=row([#first#linebreak() the degree of #degree#linebreak() in the Graduate School of #linebreak() Binghamton University #linebreak() State University of New York #linebreak() #year])
 let cover-title= context {
   let tw(x)=measure(box(x)).width
   let words=shown.split(" ")
   let fit(rem,max,lines)={
     if rem.len()==0 {lines}else{
       let k=range(1,rem.len()+1).rev().find(i=>tw(rem.slice(0,i).join(" "))<=max)
       if k==none {none}else{
         let a=rem.slice(0,k).join(" ")
         fit(rem.slice(k),tw(a),lines+(a,))
       }
     }
   }
   let lines=fit(words,468pt,())
   let size=if lines==none {measure(block(width:468pt,single(shown))).height}else{lines.len()*13.8pt}
   let gap=if size>28pt {double}else{short}
   block(width:100%,above:0pt,below:0pt,align(center,{
     set par(first-line-indent:0pt,leading:gap,spacing:gap)
     if lines==none {shown}else{lines.map(x=>[ #x ]).join(linebreak())}
   }))
 }
 v(72pt,weak:false)
 cover-title
 v(1fr)
 row([BY])
 v(double);row(upper(person))
 if names.len()>0{v(double);row(names.map(x=>[ #x ]).join(linebreak()))}
 v(1fr)
 row(upper(noun));v(double)
 statement([Submitted in partial fulfillment of the requirements for])
 next()
 v(1fr)
 let holder=if blind {""}else{m("copyright_name",d:person)}
 row([© Copyright by #holder #year]);v(double);row([All Rights Reserved]);v(16pt,weak:false)
 let folio(kind)=context align(center,counter(page).display(kind))
 set page(numbering:"i",footer:folio("i"),footer-descent:7.2pt)
 counter(page).update(3)
 let roster=if blind {()}else{m("committee").split(regex("\\n+\\s*")).filter(x=>x!="").map(x=>x.split(regex("\\s*\\|\\s*")))}
 v(1fr)
 statement([Accepted in partial fulfillment of the requirements for])
 if accept!=""{v(double);row(accept)}
 for member in roster {
   v(double)
   row(member.map(x=>[ #x ]).join(linebreak()))
 }
 next()
 v(72pt,weak:false);h1([Abstract]);s("abstract")
 if not blind and has("dedication"){
   next();v(1fr);align(center,{set par(first-line-indent:0pt);s("dedication")});v(1fr)
 }
 if not blind and has("acknowledgements"){next();v(72pt,weak:false);h1([Acknowledgements]);s("acknowledgements")}
 let ai=m("ai_usage",d:"unconfirmed")
 if ai in ("none","used"){
   next();v(1fr)
   {
    set par(first-line-indent:0pt,leading:short,spacing:double)
    if ai=="none"{[I declare that no generative artificial intelligence (AI) tools or services were used in the research, writing, analysis, or any other aspect of this #noun.]}
    else{[I declare that generative artificial intelligence (AI) tools were used in this #noun as follows:];parbreak();s("ai-usage")}
   }
   v(1fr)
 }
  if not blind and has("ai-usage") and ai!="used" {
   block(width:100%,above:6pt,below:6pt,[AI-use details have been entered. Select Used under AI usage to include them in the declaration.])
 }
 next();v(72pt,weak:false);{show heading:set block(below:short,sticky:true);h1([Table of Contents])}
 let linked(target,table-list:false)={
   show outline.entry: e=>context{
     let entry-page=e.page()
     let c=e.body()
     block(width:100%,above:0pt,below:if table-list {13.8pt}else{5pt},breakable:false,{
       set text(weight:"regular")
       let loc=e.element.location()
       if not table-list {link(loc,e.indented(e.prefix(),[#c #box(width:1fr,pdf.artifact(repeat[.])) #entry-page]))}
       else {
        let item=e.element
        let prefix=if item.numbering==none {[]}else{[#item.supplement #numbering(item.numbering,..item.counter.at(loc)). ]}
        link(loc,[#prefix#c #box(width:1fr,pdf.artifact(repeat[.])) #entry-page])
       }
     })
   }
   single(outline(title:none,target:target,indent:18pt))
 }
 {show heading:set block(below:short,sticky:true);linked(heading.where(outlined:true))}
 context {
   for (k,h) in ((table,[List of Tables]),(image,[List of Figures])){
     let q=figure.where(kind:k)
     if query(q).any(e=>e.outlined and e.caption!=none){
       next();v(72pt,weak:false);h1(h,listed:true);linked(q,table-list:true)
     }
   }
 }
 if has("abbreviations"){next();v(72pt,weak:false);h1([List of Abbreviations],listed:true);s("abbreviations")}
 set page(numbering:"1",footer:folio("1"),footer-descent:7.2pt)
 counter(page).update(1)
 phase.update("1")
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:short,spacing:short,justify:false)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 set figure.caption(separator:[. ])
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(c)))
 show figure.where(kind:image):f=>context{
   if f.placement==none {block(above:27.6pt,below:27.6pt,f)}
   else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show quote.where(block:true):set par(leading:short,spacing:short)
 show footnote.entry:set par(first-line-indent:0pt,leading:short,spacing:double)
 set math.equation(numbering:"(1)")
 let chap=counter("binghamton-chapter")
 {
   show heading.where(level:2):set block(above:27.6pt,below:double,sticky:true)
   show heading.where(level:1): e=>{
     chap.step()
     context {if chap.get().first()>1{next()};v(72pt,weak:false);e}
   }
   s("body")
 }
 if has("appendix") {
   next()
   let content=s("appendix")
   let nodes=if content.has("children"){content.children}else{(content,)}
   let root(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
   let parts=nodes.filter(root)
   let first=nodes.position(root)
   if parts.len()==0{v(55.2pt,weak:false);h1([Appendix A],listed:true)}
   let appendix=counter("binghamton-appendix")
   show heading.where(level:1): e=>{
     appendix.step()
     context {
       if appendix.get().first()>1{next()}
       v(55.2pt,weak:false)
       e
     }
   }
   set heading(numbering:(..n)=>[Appendix #numbering("A",n.pos().first()):])
   counter(heading).update(0)
   if first==none{content}else{
     let intro=nodes.slice(0,first)
     if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
     nodes.at(first);intro.join();nodes.slice(first+1).join()
   }
 }
 if has("notes"){next();v(41.4pt,weak:false);h1([Notes],listed:true);{set par(leading:short,spacing:double);s("notes")}}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   next();v(62.4pt,weak:false)
   h1((bibliography:[Bibliography],works-cited:[Works Cited],references:[References]).at(m("references_title"),default:[Bibliography]),listed:true)
   render-bib(s("bibliography"),size:12pt,leading:short,entry-spacing:double,hanging-indent:36pt)
 }
}
