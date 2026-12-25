#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let master=m("degree-level",d:"doctorate")=="masters"
 let type-name=if master {"Thesis"}else{"Dissertation"}
 let people=if blind {()}else{m("authors",d:()).map(a=>a.name)}
 let author=people.join(", ")
 let title=m("title")
 let degree=m("degree",d:if master {"Master of Science"}else{"Doctor of Philosophy"})
 let major=m("major")
 let date=m("graduation")
 let year=m("copyright-year",d:date.split(" ").last(default:""))
 let advisor=if blind{""}else{m("advisor")}
 let cm=if blind{()}else{m("committee").split(regex("[;\\n]+\\s*")).filter(x=>x!="")}
 let previous=if blind{()}else{m("previous-degrees").split(regex("\\n+\\s*")).filter(x=>x!="")}
 let flipped()=pagebreak(weak:true)
 let single(x)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);x}
 let mini(x)=block(width:100%,above:0pt,below:0pt,align(center,single(x)))
 let body-lead=15.6pt
 let head(x,listed:true)=heading(level:1,outlined:listed,numbering:none,x)
 let row(x)=block(width:100%,above:0pt,below:0pt,align(center,x))
 let stack-cover(sequence,gap:body-lead)={for (i,x) in sequence.enumerate(){if i>0 {v(gap)};row(x)}}
 let folio(style)=context align(center,box(counter(page).display(style)))
 let phase=state("maine-folio","i")
 let appendix=state("maine-appendix",0)
 let chapter=counter("maine-chapter")
 set document(title:title,author:people)
 set page(paper:"us-letter",margin:1in,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:body-lead,spacing:body-lead,justify:false)
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:body-lead,below:body-lead,sticky:true)
 show heading.where(level:1):set align(center)
 show link:set text(fill:black)
 let pyramid()=context {
   let words=upper(title).split(" ")
   let w(x)=measure(box(strong(x))).width
   let walk(rest,cap,lines)={
     if rest.len()==0 {lines}else{
       let k=range(1,rest.len()+1).rev().find(i=>w(rest.slice(0,i).join(" "))<=cap)
       if k==none {none}else{
         let ln=rest.slice(0,k).join(" ")
         walk(rest.slice(k),w(ln),lines+(ln,))
       }
     }
   }
   let result=walk(words,468pt,())
   row({set par(first-line-indent:0pt);strong(if result==none {upper(title)}else{result.map(x=>[ #x ]).join(linebreak())})})
 }
 let degree-line=if major=="" {[]}else{[(in #major)]}
 {
   set par(first-line-indent:0pt)
   let roster=(if advisor=="" {()}else{([#advisor, Advisor],)})+cm
   let dense=roster.len()>5 or previous.len()>2
   let small=if dense {8pt}else{body-lead}
   pyramid()
   v(small)
   stack-cover(([By],author,..previous),gap:small)
   v(if dense {22pt}else{43.2pt})
   stack-cover(([A #upper(type-name)],[Submitted in Partial Fulfillment of the],[Requirements for the Degree of],degree,degree-line),gap:small)
   v(if dense {22pt}else{43.2pt})
   stack-cover(([The Graduate School],[The University of Maine],date),gap:small)
   if roster.len()>0{
     v(if dense {19pt}else{43.2pt});block(width:100%,above:0pt,below:0pt,[Advisory Committee:])
     for a in roster {v(small);block(above:0pt,below:0pt,inset:(left:36pt),a)}
   }
 }
 let copy=not blind and m("copyright",d:false)
 let land=has("land-acknowledgment")
 if copy or land {
   set page(numbering:"i",footer:folio("i"),footer-descent:15.2pt)
   counter(page).update(2)
   if copy{v(1fr);mini([© #year #author#linebreak()All Rights Reserved]);v(1fr)}
   if land {
     if copy{flipped()}
     head([UNIVERSITY OF MAINE GRADUATE SCHOOL LAND ACKNOWLEDGMENT],listed:false)
     s("land-acknowledgment")
   }
 } else {flipped()}
 set page(numbering:none,footer:none)
 pyramid()
 v(body-lead);mini([By #author])
 if advisor!="" {v(body-lead);mini([#type-name Advisor: #advisor])}
 v(41.4pt)
 mini([An Abstract of the #type-name Presented #linebreak() In Partial Fulfillment of the Requirements for the #linebreak() Degree of #degree #if major!="" {[#linebreak() #degree-line]} #linebreak() #date])
 v(1.8pt)
 {set par(first-line-indent:0pt);s("abstract")}
 set page(numbering:"i",footer:folio("i"),footer-descent:15.2pt)
 counter(page).update(2 + (if copy {1}else{0}) + (if land {1}else{0}))
 for (key,heading-text) in (("dedication",[DEDICATION]),("preface",[PREFACE]),("acknowledgements",[ACKNOWLEDGEMENTS])) {
   if not blind and has(key){head(heading-text);s(key);flipped()}
 }
 let list-entry(e,description,indent:0pt)=context {
   let l=e.location()
   let p=numbering(phase.at(l),counter(page).at(l).first(default:1))
   block(width:100%,above:0pt,below:13.8pt,breakable:false,{
     set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
     grid(columns:(1fr,24pt),column-gutter:6pt,
       link(l,pad(left:indent,[#description #box(width:1fr,pdf.artifact(repeat(gap:1.3pt,[.]))) ])),
       align(right,link(l,p)))
   })
 }
 let obj(e)=context{
   let l=e.location()
   let n=counter(figure.where(kind:e.kind)).at(l).first(default:1)
   let a=appendix.at(l)
   if a==0 {str(n)}else{numbering("A.1",a,n)}
 }
 let toc-prefix=state("maine-toc-prefix",[])
 head([TABLE OF CONTENTS],listed:false)
 context {
   for e in query(heading.where(outlined:true)){
     let prefix=toc-prefix.at(e.location())
     let d=if e.level==1 and prefix!=[] {[#prefix. #upper(e.body)]}else{e.body}
     list-entry(e,d,indent:(e.level - 1)*36pt)
   }
 }
 context {
   for (kind,label) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
     let es=query(figure.where(kind:kind)).filter(e=>e.outlined and e.caption!=none)
     if es.len()>0{
       flipped();head(label)
       for e in es {list-entry(e,[#e.supplement #obj(e). #e.caption.body])}
     }
   }
 }
 if has("abbreviations"){flipped();head([LIST OF ABBREVIATIONS]);s("abbreviations")}
 set page(numbering:"1",footer:folio("1"),footer-descent:15.2pt)
 counter(page).update(1)
 phase.update("1")
 set figure(gap:7pt,numbering:n=>{
   let a=appendix.get()
   if a==0 {str(n)}else{numbering("A.1",a,n)}
 })
 set figure.caption(separator:[. ])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>block(width:100%,inset:(bottom:if c.kind==table{4pt}else{0pt}),sticky:c.kind==table,align(left,single(c)))
 show figure.where(kind:image):f=>context{
   if f.placement==none {
     let legend=if f.caption==none {0pt}else{measure(single(f.caption.body),width:468pt).height+14pt}
     let broad=measure(f.body,width:468pt).height+legend>324pt
     if broad{flipped()}
     block(above:27.6pt,below:27.6pt,f)
     if broad{flipped()}
   } else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 set table(align:left+top,inset:(x:5pt,y:4pt),stroke:none)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):f=>context{
   let w=468pt
   let t=if f.body.func()==table {f.body}else{f.body.fields().at("children",default:(f.body,)).first(default:f.body)}
   let hd=t.fields().at("children",default:()).find(e=>e.func()==table.header)
   let caps=f.caption!=none and f.numbering!=none
   let size=measure(f.body,width:w).height + (if caps {measure(single(f.caption.body),width:w).height+18pt}else{0pt})
   let split=size>648pt
   if size>324pt{flipped()}
   set block(breakable:split)
   if not caps or hd==none or t.func()!=table {f}
   else {
     let nc=t.columns.len()
     let flex=t.columns.all(x=>x==auto)
     let tw=if flex and split {w}else{measure(t,width:w).width}
     let columns=if flex {range(nc).map(_=>1fr)}else{t.columns}
     let cells=hd.children.filter(e=>e.func() not in (table.hline,table.vline)).map(e=>{
       let a=e.fields()
       grid.cell(colspan:a.at("colspan",default:1),rowspan:a.at("rowspan",default:1),single(if e.func()==table.cell{a.at("body",default:[])}else{e}))
     })
     let ht=measure(grid(columns:columns,inset:(x:5pt,y:4pt),..cells),width:tw).height
     show table.cell: cell=>context{
       let header=cell.y==0
       let more=header and here().page()>f.location().page()
       let label=if more {block(width:tw,above:0pt,below:0pt,single([#f.supplement #obj(f) Continued.]))}else{[]}
       let offset=if more {measure(label,width:tw).height+8pt}else{0pt}
       block(width:if flex and split {tw*cell.colspan/nc}else{auto},above:0pt,below:0pt,{
         if header and cell.x==0 {
           if more {place(top+left,pdf.artifact(label))}
           place(top+left,dy:offset - 4pt,line(length:tw,stroke:.65pt))
           place(top+left,dy:offset+ht+2pt,line(length:tw,stroke:.5pt))
         }
         if more {v(offset,weak:false)}
         single(cell)
       })
     }
     f
   }
   if size>324pt {flipped()}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt)
 set math.equation(numbering:"(1)")
 let depth(e)=e.fields().at("depth",default:e.fields().at("level",default:1))
 let top(e)=e.func()==heading and depth(e)==1
 let groups(c)={
   let nodes=if c.has("children"){c.children}else{(c,)}
   let ret=()
   let entry=none
   let lead=()
   let content=()
   let blank(n)=n in ([],[ ]) or n.func()==parbreak
   let anchor=(context []).func()
   for e in nodes {
     if top(e){
       let k=content.enumerate().filter(q=>not blank(q.last())).last(default:none)
       let mark=if k!=none and k.last().func()==anchor {content.slice(k.first())}else{()}
       if mark.len()>0 {content=content.slice(0,k.first())}
       if entry!=none {ret.push((entry,lead,content));content=()}
       entry=e
       lead=mark
     }else{content.push(e)}
   }
   if entry!=none or content.len()>0 {ret.push((entry,lead,content))}
   ret
 }
 for (i,(entry,lead,content)) in groups(s("body")).enumerate(){
   if i>0{flipped()}
   if entry!=none{
     chapter.step()
     toc-prefix.update(str(i+1))
     row(strong([CHAPTER #str(i+1)]))
     v(body-lead)
     lead.join()
     {show heading.where(level:1):e=>block(width:100%,above:0pt,below:body-lead,sticky:true,align(center,strong(upper(e.body))));entry}
     toc-prefix.update([])
   }
   content.join()
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
   flipped();head([BIBLIOGRAPHY])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let pages=groups(s("appendix"))
   for (i,(entry,lead,content)) in pages.enumerate(){
     flipped()
     appendix.update(i+1)
     counter(figure.where(kind:table)).update(0)
     counter(figure.where(kind:image)).update(0)
     let label=if pages.len()>1 {[APPENDIX #numbering("A",i+1)]}else{[APPENDIX]}
     lead.join()
     if entry==none{head(label)}
     else{labeled(heading(level:1,numbering:none,[#label. #entry.body]),target:entry.at("label",default:none))}
     content.join()
   }
 }
 if not blind and (has("biography") or (author!="" and date!="")) {
   flipped();head([BIOGRAPHY OF THE AUTHOR])
   if has("biography"){s("biography");parbreak()}
   [#author is a candidate for the #degree degree#if major!="" {[ in #major]} from The University of Maine#if date!="" {[ in #date]}.]
 }
}
