#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Arts"})
let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=if names.len()==0 {""}else{names.join(", ")}
 let prog=m("program")
 let year=m("year")
 let month=m("month")
 let date=(month,year).filter(x=>x!="").join(", ")
 let phase=state("fit-roman",true)
 let flip()=pagebreak(weak:true)
 let step=if phd or m("line-spacing",d:"one-and-half")=="double"{25.3pt}else if m("line-spacing")=="single"{12.7pt}else{19pt}
 let gap=step - 11pt
 let w=403.2pt
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:(left:122.4pt,right:86.4pt,top:86.4pt,bottom:86.4pt),numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:11pt,lang:"en",region:"US",hyphenate:false,top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:0pt,leading:gap,spacing:step,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:11pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:gap,justify:false)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(size:16pt,weight:"regular",top-edge:11pt)
 show heading.where(level:1):set text(size:18pt,weight:"regular",top-edge:11pt)
 show heading.where(level:3):set text(size:14pt,weight:"regular",top-edge:11pt)
 let head(c,listed:true,target:none)=labeled(heading(c,level:1,numbering:none,outlined:listed),target:target)
 let front-head(c,listed:true)={v(18.4pt,weak:false);head(c,listed:listed);v(45.2pt - step,weak:false)}
 let flush(c,leading:1.65pt)={
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
   c
 }
 let lines(a,align-to:center,leading:1.65pt)=block(width:100%,above:0pt,below:0pt,breakable:false,align(align-to,flush(a.join(linebreak()),leading:leading)))
 let inst=[Florida Institute of Technology]
 let college=m("college")
 let top-name=if phd{"dissertation"}else{"thesis"}
 let list(v)=v.split("\n").map(line=>line.split("|").map(z=>z.replace(regex("^\\s+|\\s+$"),"")).filter(z=>z!="")).filter(x=>x.len()>0)
 let faculty=if blind{()}else{list(m("major-advisor")).map(x=>x+("Major Advisor",))+list(m("committee"))+list(m("department-head"))}
 let cover-title=if m("subtitle")==""{(title,)}else{([#title#if not title.ends-with(":"){[:]}],m("subtitle"))}
 context{
   let pieces=(
     (113.1pt,lines(cover-title)),
     (52.2pt,lines(([by],author),leading:14.3pt)),
     (39.6pt,lines(([A #top-name submitted to the #if college!=""{[#college of]}else{[Office of Graduate Programs of]}],inst,[in partial fulfillment of the requirements],[for the degree of]))),
     (39.6pt,lines((degree,[in],prog))),
     (39.6pt,lines(([Melbourne, Florida],date))),
   )
   let h=pieces.map(x=>measure(x.last(),width:w).height).sum(default:0pt)
   let g=pieces.map(x=>x.first()).sum()
   let fit=calc.max(0,calc.min(1,(615pt-h)/g))
   for (height,c) in pieces{v(height*fit,weak:false);c}
 }
 if blind or author==""{
   flip()
 }else{
   flip()
   let approved=[We the undersigned committee hereby approve the attached #top-name,]
   lines((approved,[“#title#if m("subtitle")!=""{[: #m("subtitle")] }”],[by],author,))
   context{
     let components=faculty.map(x=>
       block(width:100%,inset:(left:85.6pt),above:0pt,below:0pt,breakable:false,{
         pdf.artifact(line(length:232pt,stroke:.55pt))
         v(2pt,weak:false)
         lines(x,align-to:left)
       }))
     let required=components.map(c=>measure(c,width:w).height).sum(default:0pt)
     let extra=calc.max(4pt,calc.min(47.6pt,(542pt-required)/calc.max(1,components.len())))
     for c in components{v(extra,weak:false);c}
   }
   flip()
 }
 let front()=context{
   let start=query(<fit-abstract>).first().location().page()
   align(center,move(dy:-22.5pt,box(numbering("i",here().page()-start+3))))
 }
 let main-folio()=context{
   let start=query(<fit-body>).first().location().page()
   align(center,move(dy:-22.5pt,box(numbering("1",here().page()-start+1))))
 }
 set page(numbering:"i",footer:front(),footer-descent:18pt,margin:(left:122.4pt,right:86.4pt,top:86.4pt,bottom:108pt))
 [#metadata(none)<fit-abstract>]
 front-head([Abstract])
 let identifiers=(([#title#if m("subtitle")!=""{[: #m("subtitle")]}]),)
 if not blind{
   identifiers.push([Author: #author])
   if faculty.len()>0{identifiers.push([Advisor: #faculty.first().first()])}
 }
 for (i,x) in identifiers.enumerate(){
   if i>0{v(24.55pt,weak:false)}
   lines((x,),align-to:left)
 }
 v(26.25pt,weak:false)
 if has("abstract-en"){s("abstract-en")}else{s("abstract")}
 let row(c,l,depth:0)=context{
   let fr=phase.at(l)
   let start=query(if fr{<fit-abstract>}else{<fit-body>}).first().location().page()
   let p=numbering(if fr{"i"}else{"1"},l.page()-start+if fr{3}else{1})
   block(width:100%,above:0pt,below:gap,breakable:false,flush(
      grid(columns:(1fr,28pt),column-gutter:2pt,align:(left+top,right+bottom),
        block(inset:(left:18pt*depth),above:0pt,below:0pt,link(l,[#c#if p!=[]{h(.3em);box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) }])),
        link(l,p))))
 }
 flip();front-head([Table of Contents],listed:false)
 context{
   for h in query(heading.where(outlined:true)){
     let raw=h.body
     let b=if raw.has("children"){raw.children.map(q=>if q.func()==linebreak{[ – ]}else{q}).join()}else{raw}
     row(b,h.location(),depth:h.level - 1)
   }
 }
 context{
   for (k,h,tag) in ((image,[List of Figures],[Figure]),(table,[List of Tables],[Table])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();front-head(h)
       for e in elems{
         let n=if e.numbering==none{[]}else{[#numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#tag #n#e.caption.body],e.location())
       }
     }
   }
 }
 for (k,h) in (("abbreviations",[LIST OF ABBREVIATIONS]),("symbols",[LIST OF SYMBOLS])){
   if m(k)!=""{flip();front-head(h);m(k)}
 }
 if not blind and has("acknowledgements"){flip();front-head([Acknowledgement]);s("acknowledgements")}
 if not blind and m("dedication")!=""{flip();front-head([Dedication]);m("dedication")}
 set page(numbering:"1",footer:main-folio(),footer-descent:18pt)
 show footnote.entry: it=>pad(bottom:12pt,it)
 [#metadata(none)<fit-body>]
 counter(page).update(1)
 phase.update(false)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:8pt)
 show figure.where(kind:table):set align(left)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,flush(strong(c))))
 }else{c}
 show figure.where(kind:table):f=>context{
   let h=if f.caption==none{40pt}else{measure(flush(f.caption.body),width:w).height+20pt}
   set block(breakable:measure(f.body,width:w).height+h>590pt,above:step,below:step)
   set table(stroke:(x,y)=>(top:if y==0{.55pt}else{none},bottom:.4pt))
   f
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:step,below:step,f)
 }else{set place(clearance:calc.max(step,place.clearance.to-absolute()));f}
 set math.equation(numbering:"(1)",supplement:[Equation])
 let parts(c)={
   let body=()
   let h=none
   let all=()
   let useful(x)=x.func() not in (parbreak,metadata,(context []).func()) and x not in ([],[ ])
   for e in if c.has("children"){c.children}else{(c,)}{
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1{
       let marker=none
       let j=body.len() - 1
       while j>=0{
         let x=body.at(j)
         if x.func()==(context []).func(){marker=x;let removed=body.remove(j);break}
         if useful(x){break}
         j -= 1
       }
       if h!=none or body.any(useful){all.push((h,body))}
       h=e;body=if marker==none {()}else{(marker,)}
     }else{body.push(e)}
   }
   if h!=none or body.any(useful){all.push((h,body))}
   all
 }
 for (i,(h,c)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   if h!=none{
     v(31.1pt,weak:false)
     if c.len()>0 and c.first().func()==(context []).func(){c.first()}
     head([Chapter #str(i+1) #linebreak()#h.body],target:h.at("label",default:none))
   }
   (if h!=none and c.len()>0 and c.first().func()==(context []).func(){c.slice(1)}else{c}).join()
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();v(31.1pt,weak:false);head(m("references-title",d:"References"));v(45.2pt - step,weak:false)
   render-bib(s("bibliography"),size:11pt,leading:gap,entry-spacing:step,hanging-indent:36pt)
 }
 if has("appendix"){
   let app-parts=parts(s("appendix"))
   if app-parts.len()>1 and app-parts.first().first()==none {
     let prefix=app-parts.first().last()
     let (h,c)=app-parts.at(1)
     let anchored=c.len()>0 and c.first().func()==(context []).func()
     let combined=if anchored{(c.first(),)+prefix+c.slice(1)}else{prefix+c}
     app-parts=((h,combined),)+app-parts.slice(2)
   }
   for (i,(h,c)) in app-parts.enumerate(){
     flip()
     v(31.1pt,weak:false)
     let tag=if app-parts.len()==1{[Appendix]}else{[Appendix #numbering("A",i+1)]}
     if h!=none and c.len()>0 and c.first().func()==(context []).func(){c.first()}
     head(if h==none{tag}else{[#tag #linebreak()#h.body]},target:if h==none{none}else{h.at("label",default:none)})
     (if h!=none and c.len()>0 and c.first().func()==(context []).func(){c.slice(1)}else{c}).join()
   }
 }
}
