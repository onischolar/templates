#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let track=m("degree-level",d:"doctoral")
 let phd=track=="doctoral"
 let noun=(doctoral:"Dissertation",masters:"Thesis",specialist:"Specialist Project").at(track,default:"Dissertation")
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Arts"})
 let key=m("keywords_list",d:())
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=if names.len()==0{""}else{names.join(", ")}
 let split(x)=x.split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")
 let chair=if blind{""}else{m("chair")}
 let members=if blind{()}else{split(m("committee"))}
 let prog=m("department")
 let year=m("year")
 let month=m("month")
 let date=(month,year).filter(x=>x!="").join(", ")
 let prelim=true
 let phase=state("wku-roman",true)
 let flip()=pagebreak(weak:true)
 let gap=15.6pt
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",hyphenate:false,top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:18pt,all:true),leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:gap,justify:false)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(weight:"regular")
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true,target:none)=labeled(heading(c,level:1,numbering:none,outlined:listed),target:target)
 let flush(c,leading:1.8pt)={
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
   c
 }
 let lines(a,align-to:center,leading:1.8pt)=block(width:100%,above:0pt,below:0pt,breakable:false,align(align-to,flush(a.join(linebreak()),leading:leading)))
 let inst=[Western Kentucky University]
 context{
   let groups=(
     (136.9pt,lines((upper(title),))),
     (112.3pt,lines(([A #noun submitted in partial fulfillment],[of the requirements for the degree],degree))),
     (112.2pt,lines(if prog==""{(inst,[Bowling Green, Kentucky])}else{(prog,inst,[Bowling Green, Kentucky])})),
     (98.4pt,lines(([By],author,[],date))),
   )
   let ink=groups.map(x=>measure(x.last(),width:468pt).height).sum()
   let gaps=groups.map(x=>x.first()).sum()
   let ratio=calc.max(0,calc.min(1,(638pt-ink)/gaps))
   for (g,c) in groups{v(g*ratio,weak:false);c}
 }
 flip()
 if not blind and title!=""{
   v(11.8pt,weak:false)
   block(width:100%,inset:(right:38pt),above:0pt,below:0pt,lines((upper(title),)))
   context{
     let people=((chair,"Chair"),)+members.map(n=>(n,"Committee Member"))
     let top=measure(lines((upper(title),)),width:430pt).height
     v(calc.max(25pt,153.7pt - (top - 39.6pt)),weak:false)
     block(width:100%,inset:(left:237pt),above:0pt,below:0pt,{
       flush([Date Recommended #box(width:if m("recommended-date")==""{95pt}else{auto},if m("recommended-date")==""{pdf.artifact(line(length:100%,stroke:.45pt))}else{m("recommended-date")})])
       v(38.9pt,weak:false)
       let extra=calc.min(40.6pt,203pt/calc.max(1,people.len()))
       for (name,role) in people{
         block(width:100%,above:0pt,below:0pt,breakable:false,{
           pdf.artifact(line(length:204pt,stroke:.55pt))
           v(0pt,weak:false)
           lines((if name==""{role}else{[#name, #role]},),align-to:left)
         })
         v(extra,weak:false)
       }
     })
   }
   place(bottom+left,dx:39pt,dy:-29pt,block(width:265pt,above:0pt,below:0pt,{
      lines(([ (Will be signed after submission to Graduate Studies.)],),align-to:left)
      pdf.artifact(line(length:220pt,stroke:.55pt))
      v(0pt,weak:false)
      lines(([Executive Director for Graduate Studies],),align-to:left)
   }))
   flip()
 }
 let front()=context{
   let start=query(<wku-abstract>).first().location().page()
   align(center,move(dy:-10.6pt,box(numbering("i",here().page()-start+3))))
 }
 let main-folio()=context{
   let start=query(<wku-main>).first().location().page()
   align(center,move(dy:3.2pt,box(numbering("1",here().page()-start+1))))
 }
 set page(numbering:"i",footer:front(),footer-descent:18pt)
 [#metadata(none)<wku-abstract>]
 head([ABSTRACT],listed:false)
 lines((upper(title),))
 v(15.6pt,weak:false)
 if has("abstract-en"){s("abstract-en")}else{s("abstract")}
 if key.len()>0{
   v(gap,weak:false)
   flush([Keywords: #key.join(", ")])
 }
 if not blind and m("dedication")!=""{
   flip();v(136.9pt,weak:false);lines((m("dedication"),))
 }
 if not blind and has("acknowledgements"){
   flip();head([ACKNOWLEDGMENTS],listed:false);s("acknowledgements")
 }
 let row(c,l,depth:0)=context{
   let fr=phase.at(l)
   let start=query(if fr{<wku-abstract>}else{<wku-main>}).first().location().page()
   let p=numbering(if fr{"i"}else{"1"},l.page()-start+if fr{3}else{1})
   block(width:100%,above:0pt,below:gap,breakable:false,flush(
      grid(columns:(1fr,28pt),column-gutter:2pt,align:(left+top,right+bottom),
        block(inset:(left:18pt*depth),above:0pt,below:0pt,link(l,[#c#if p!=[]{h(.3em);box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) }])),
        link(l,p))))
 }
 context{
   let entries=query(heading.where(outlined:true))
   if entries.len()>0{
   flip();head([TABLE OF CONTENTS],listed:false)
   for h in entries{
     let raw=h.body
     let b=if raw.has("children"){raw.children.map(q=>if q.func()==linebreak{[ – ]}else{q}).join()}else{raw}
     row(b,h.location(),depth:h.level - 1)
   }
   }
 }
 context{
   for (k,h,tag) in ((table,[LIST OF TABLES],[Table]),(image,[LIST OF FIGURES],[Figure])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();head(h)

       for e in elems{
         let n=if e.numbering==none{[]}else{[#numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#tag #n#e.caption.body],e.location())
       }
     }
   }
 }
 set page(numbering:"1",footer:main-folio(),footer-descent:18pt)
 [#metadata(none)<wku-main>]
 counter(page).update(1)
 phase.update(false)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:8pt)
 show figure.where(kind:table):set align(left)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.caption:c=>if c.kind in (table,image){
   context{
     let num=if c.numbering==none{[]}else{[ #numbering(c.numbering,..c.counter.get())]}
     block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,flush([#c.supplement#num#linebreak()#emph(c.body)],leading:15.6pt)))
   }
 }else{c}
 show figure.where(kind:table):f=>context{
   let w=468pt
   let h=if f.caption==none{18pt}else{measure(flush(f.caption.body),width:w).height+45pt}
   let long=measure(f.body,width:w).height+h>635pt
   let tb=if f.body.func()==table{f.body}else{f.body.fields().at("children",default:(f.body,)).first()}
   let tw=measure(tb,width:w).width
   set table(stroke:(_,y)=>(top:if y==0{.65pt}else{none},bottom:if y==0{.5pt}else{none}))
   block(above:27.6pt,below:27.6pt,breakable:true,{
      {
        set block(breakable:long,above:0pt,below:0pt)
        f
      }
      block(above:0pt,below:0pt,width:tw,height:0pt,place(top+left,pdf.artifact(line(length:tw,stroke:.65pt))))
   })
 }
 show figure.where(kind:image):f=>if f.placement==none{
   set block(width:100%, above:27.6pt, below:27.6pt);f
 }else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 set math.equation(numbering:"(1)",supplement:[Equation])
 let parts(c,app:false)={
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
       let lead=if app and h==none and all.len()==0{body}else{()}
       if h!=none or (not app and body.any(useful)){all.push((h,body))}
       h=e;body=(if marker==none {()}else{(marker,)})+lead
     }else{body.push(e)}
   }
   if h!=none or body.any(useful){all.push((h,body))}
   all
 }
 s("body")
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head(upper(m("references-title",d:"References")))
   render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   for (i,(h,c)) in parts(s("appendix"),app:true).enumerate(){
     flip()
     let tag=[APPENDIX #numbering("A",i+1)]
     let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
     if anchor {c.first()}
     head(if h==none{tag}else{[#tag #linebreak()#h.body]},target:if h==none{none}else{h.at("label",default:none)})
     (if anchor {c.slice(1)}else{c}).join()
   }
 }
}