#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd {"Dissertation"}else{"Thesis"}
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"})
 let program=m("program")
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let period=m("degree-date")
 let year=m("copyright-year")
 let advisor=if blind {""}else{m("supervisor")}
 let prev=if blind {()}else{m("previous-degrees",d:"").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let margins=(left:1.5in,right:1in,top:1in,bottom:1in)
 let chapter-id=state("umass-chapter-id",0)
 let root-style=state("umass-phase","i")
 let flip()=pagebreak(weak:true)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
 set text(font:latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(center)
 show heading.where(level:3):set align(center)
 show heading.where(level:4):set align(left)
 show heading.where(level:5):set align(left)
 show heading.where(level:2): h=>underline(h)
 show heading.where(level:4): h=>underline(h)
 let single(c)={set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c}
 let ctl(c)=block(width:100%,above:0pt,below:0pt,align(center,single(if c=="" {box(height:12pt)}else{c})))
 let cover-word(c)=block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false);c}))
 let spread(pairs)=context {
   let items=pairs.map(((gap,val))=>(gap,cover-word(val)))
   let ink=items.map(x=>measure(x.last(),width:6in).height).sum()
   let air=items.map(x=>x.first()).sum()
   let scale=calc.min(1,calc.max(0,(645pt-ink)/air))
   for (gap,node) in items {if gap>0pt {v(scale*gap,weak:false)};node}
 }
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed,bookmarked:true)
 let folio(style)=context align(center,move(dx:-18pt,box(counter(page).display(style))))
 spread(((23.2pt,title),(101.8pt,[A #noun Presented]),(12pt,[by]),(12pt,upper(author)),(84pt,[Submitted to the Graduate School of the #linebreak() University of Massachusetts Amherst in partial fulfillment #linebreak() of the requirements for the degree of]),(60pt,upper(degree)),(36pt,period),(60pt,program)))
 flip()
 if phd or m("masters-copyright",d:false){
   v(575.2pt,weak:false)
   ctl([© #if not blind {[Copyright by #author ]}#year#if year=="" and period!="" { [ #period.split(" ").last()] } #linebreak() All Rights Reserved])
   flip()
 }
 spread(((81.2pt,title),(56pt,[A #noun Presented]),(12pt,[By]),(12pt,upper(author))))
 v(60pt,weak:false)
 single([Approved as to style and content by:])
 let chair=if blind {""}else{m("chair")}
 let members=if blind {()}else{m("committee",d:"").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let step(b)=block(width:100%,above:0pt,below:0pt,breakable:false,{line(length:180pt,stroke:.45pt);v(0pt,weak:false);single(b)})
 context {
   let rows=(if chair!="" {[#chair, Chair]}else{[]},..members.map(n=>[#n, Member]))
   let bump=calc.max(4pt,calc.min(20pt,(255pt-rows.len()*27pt)/(rows.len()+1)))
   for text in rows {v(bump,weak:false);step(text)}
   v(bump,weak:false)
   align(right,block(width:216pt,above:0pt,below:0pt,breakable:false,{line(length:100%,stroke:.45pt);v(0pt,weak:false);single([#if not blind and m("department-head")!="" {[#m("department-head"), Department Head]} #linebreak() #program])}))
 }
 if not blind and has("dedication"){flip();head([DEDICATION],listed:false);s("dedication")}
 if not blind and has("epigraph"){flip();s("epigraph")}
 set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
 if not blind and has("acknowledgements"){
   v(47.2pt,weak:false);head([ACKNOWLEDGMENTS])
   v(16.4pt)
   s("acknowledgements");flip()
 }
 v(23.2pt,weak:false)
 {show heading:set block(below:8pt,sticky:true);head([ABSTRACT])}
 spread(((0pt,upper(title)),(12pt,upper(period)),
   (12pt,upper(author+if prev.len()>0 {", "+prev.first()}else{""})),
   ..prev.slice(calc.min(1,prev.len())).map(d=>(12pt,upper(d))),
   (12pt,if phd {[Ph.D., UNIVERSITY OF MASSACHUSETTS AMHERST]}else{[#upper(degree), UNIVERSITY OF MASSACHUSETTS AMHERST]}),
   (12pt,if advisor!="" {[Directed by: #advisor]}else{[]}),
 ))
 v(36pt)
 s("abstract")
 keyword-note
 if not blind and has("preface"){flip();head([PREFACE]);s("preface")}
 let f-count(e)=numbering(e.numbering,..e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first()
   let k=root-style.at(location)
   block(width:100%,above:0pt,below:13.8pt,{
     set par(justify:false,leading:1.8pt,first-line-indent:0pt,spacing:1.8pt)
     grid(columns:(1fr,29pt),gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,numbering(k,p)))
   })
 }
 flip()
 head([TABLE OF CONTENTS],listed:false)
 align(right,[Page])
 context {
   let on=false
   for e in query(heading.where(outlined:true)){
     let loc=e.location()
     let n=chapter-id.at(loc)
     if not on and n>0 {block(width:100%,above:8pt,below:13.8pt,single([CHAPTER]));on=true}
     let capt=if n>0 and e.level==1 {[#str(n). #e.body]}else{e.body}
     row(capt,loc,indent:if e.level>1 {36pt+(e.level - 2)*9pt}else{0pt})
   }
 }
 context {
   for (k,h,c) in ((table,[LIST OF TABLES],[Table]),(image,[LIST OF FIGURES],[Figure])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip()
       v(23.2pt,weak:false)
       head(h)
       
       for e in elems {
         let n=if e.numbering==none {[]}else{[#f-count(e) - ]}
         row([#c #n#e.caption.body],e.location())
       }
     }
   }
 }
 if has("abbreviations"){flip();head([LIST OF ABBREVIATIONS]);s("abbreviations")}
 set page(numbering:"1",footer:folio("1"),footer-descent:24pt)
 counter(page).update(1)
 root-style.update("1")
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set figure.caption(position:bottom)
 set figure.caption(separator:[ - ])
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(if c.kind==table {left}else{center},single(text(style:"italic",c))))
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none{block(above:27.6pt,below:27.6pt,f)}
   else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
 let parts(content, app:false)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let payload=()
   for e in nodes {
     if top(e){
       let marker=none
       let j=payload.len()-1
       while j>=0{
         let x=payload.at(j)
         if x.func()==(context []).func(){marker=x;let removed=payload.remove(j);break}
         if x.func()!=parbreak and x not in ([],[ ]){break}
         j -= 1
       }
       let lead=if app and h==none and groups.len()==0{payload}else{()}
       if h!=none{groups.push((h,payload))}
       payload=(if marker==none{()}else{(marker,)})+lead
       h=e
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,payload))}
   groups
 }
 for (i,(h,payload)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   chapter-id.update(i+1)
   let payload=payload
   if payload.len()>0 and payload.first().func()==(context []).func(){payload.remove(0)}
   if h!=none{
     v(71.2pt,weak:false)
     ctl(strong([CHAPTER #str(i+1)]))
     v(12pt,weak:false)
     {show heading:set block(above:0pt,below:15.6pt,sticky:true);keep-label(h,head(upper(h.body)))}
   }
   payload.join()
 }
 chapter-id.update(0)
 if has("appendix"){
   let all-parts=parts(s("appendix"),app:true)
   for (i,(h,body)) in all-parts.enumerate(){
     let body=body
     let marker=if body.len()>0 and body.first().func()==(context []).func(){body.remove(0)}else{none}
     flip()
     let prefix=if all-parts.len()>1 {[APPENDIX #numbering("A",i+1)]}else{[APPENDIX]}
     v(34.8pt,weak:false)
     if marker!=none{marker}
     keep-label(h,head(if h==none {prefix}else{[#prefix: #upper(h.body)]}))
     show heading.where(level:2): set heading(outlined:false)
     show heading.where(level:3): set heading(outlined:false)
     show heading.where(level:4): set heading(outlined:false)
     show heading.where(level:5): set heading(outlined:false)
     body.join()
   }
 }
 if has("notes"){flip();head([NOTES]);single(s("notes"))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip()
   head([BIBLIOGRAPHY])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
}
