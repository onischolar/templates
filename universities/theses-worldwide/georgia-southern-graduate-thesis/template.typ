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
 let noun=if phd {"Dissertation"}else{"Thesis"}
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Arts"})
 let college=m("college")
 let date=m("degree-date")
 let year=m("copyright-year",d:date.split(" ").last(default:""))
 let chair=if blind {""}else{m("committee-chair")}
 let credentials=if blind {()}else{m("credentials").split(regex("[;\\n]+\\s*")).filter(n=>n!="")}
 let committee=if blind {()}else{m("committee").split(regex("[;\\n]+\\s*")).filter(n=>n!="")}
 let kw=m("keywords_list",d:())
 let flip()=pagebreak(weak:true)
 let pitch=if m("line-spacing",d:"double")=="one-and-half" {20.7pt}else{27.6pt}
 let lead=pitch - 12pt
 set document(title:title,author:names,keywords:kw)
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(style:"italic")
 show heading.where(level:3):set text(weight:"bold")
 let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false);c}
 let span(c)=block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,leading:15.6pt);align(center,if c=="" {box(height:12pt)}else{c})})
 let lines(items)=items.map(x=>[ #x ]).join(linebreak())
 let spread(items)=context{
   let ink=items.map(a=>measure(a.last(),width:468pt).height).sum()
   let air=items.map(a=>a.first()).sum()
   let scale=if air>0pt {calc.min(1,calc.max(0,(648pt - ink)/air))}else{1}
   for (gap,node) in items{if gap>0pt{v(gap*scale,weak:false)};node}
 }
 let front-head(c,listed:true,target:none)=labeled(heading(c,level:1,numbering:none,outlined:listed,bookmarked:true),target:target)
 span(lines((upper(title),[by],upper(author))))
 if chair!="" {v(43.2pt,weak:false);span([Under the Direction of #chair])}
 v(26.8pt,weak:false)
 front-head([ABSTRACT],listed:false)
 {set par(first-line-indent:0pt);s("abstract")}
 if kw.len()>0 {v(27.6pt,weak:false);[INDEX TERMS: #kw.join(", ")]}
 flip()
 spread(((0pt,span(upper(title))),(43.2pt,span([by])),(43.2pt,span(upper(author))),
   (if credentials.len()>0 {43.2pt}else{0pt},if credentials.len()>0 {span(lines(credentials))}else{[]}),
   (if credentials.len()>0 {153.6pt}else{208.8pt},span([A #noun Submitted to the Graduate Faculty of Georgia Southern University#linebreak()in Partial Fulfillment of the Requirements for the Degree])),
   (43.2pt,span(upper(degree))),
   (if college!="" {43.2pt}else{0pt},if college!="" {span(upper(college))}else{[]})))
 flip()
 context {
   let copyright=span(lines(([© #year],upper(author),[All Rights Reserved])))
   let h=measure(copyright,width:468pt).height
   v(calc.min(551.2pt,calc.max(0pt,618.4pt - h)),weak:false)
   block(above:0pt,below:0pt,width:100%,breakable:false,copyright)
 }
 let folio=context {
   let n=here().page() - locate(<gs-approval-start>).page()+1
   align(right,box(str(n)))
 }
 set page(numbering:"1",header:folio,header-ascent:24.8pt)
 counter(page).update(1)
 [#metadata(none) <gs-approval-start>]
 let fields=block(width:100%,above:0pt,below:0pt,{
   set par(first-line-indent:0pt,leading:15.6pt)
   align(center,block(width:308pt,grid(columns:(150pt,1fr),column-gutter:5pt,row-gutter:15.6pt,
     align:(right+top,left+top),[Major Professor:],chair,[Committee:],if committee.len()>0 {lines(committee)}else{[]})))
 })
 spread(((0pt,span(upper(title))),(43.2pt,span([by])),(43.2pt,span(upper(author))),
   (70.8pt,fields)))
 v(1fr)
 block(width:100%,above:0pt,below:0pt,{
   set par(first-line-indent:0pt)
   [Electronic Version Approved:#linebreak()#date]
 })
 v(29.6pt,weak:false)
 if not blind and has("dedication"){flip();{show heading:set block(below:43.2pt,sticky:true);front-head([DEDICATION],listed:false)};s("dedication")}
 if not blind and has("acknowledgements"){flip();{show heading:set block(below:43.2pt,sticky:true);front-head([ACKNOWLEDGMENTS])};s("acknowledgements")}
 flip()
 let f-count(e)=numbering(e.numbering,..e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=location.page() - locate(<gs-approval-start>).page()+1
   block(width:100%,above:0pt,below:18.8pt,breakable:false,{
     set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
     grid(columns:(1fr,25pt),column-gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,str(p)))
   })
 }
 {
   front-head([TABLE OF CONTENTS],listed:false)
   v(12pt)
   context {
     let plain(c)=if c.has("children"){c.children.enumerate().filter(((i,x))=>not (x==[ ] and c.children.at(i+1,default:none)!=none and c.children.at(i+1).func()==linebreak)).map(((i,x))=>plain(x)).join()}else if c.func()==linebreak or c==[ ] {" "}else if c.has("child"){plain(c.child)}else{c.fields().at("text",default:"")}
     let first=true
     let in-chapter=false
     for e in query(heading.where(outlined:true)).filter(e=>e.level<=3){
       let label=plain(e.body)
       let chapter=label.starts-with("CHAPTER ")
       if e.level==1 {in-chapter=chapter}
       if chapter and first {
         block(width:100%,above:0pt,below:15.6pt,{set par(first-line-indent:0pt);[CHAPTER]})
         first=false
       }
       let out=if chapter {upper(label.slice(8))}else if label.starts-with("APPENDIX ") {upper(label)}else{e.body}
       row(out,e.location(),indent:if chapter {24pt}else if e.level>1 and in-chapter {48pt+(e.level - 2)*12pt}else if e.level>1 {24pt}else{0pt})
     }
   }
 }
 context {
   for (k,h) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();front-head(h)
       for e in elems{
         let cap=e.caption.body
         let exact=cap.fields().at("text",default:none)
         let hit=if exact==none {none}else{exact.match(regex("[.!?]\\s+[A-Z]"))}
         let first=if hit==none {cap}else{exact.slice(0,hit.start+1)}
         let label=if e.numbering==none {[]}else{[#e.supplement #f-count(e). ]}
         row([#label#first],e.location())
       }
     }
   }
 }
 if has("foreword"){flip();front-head([FOREWORD]);s("foreword")}
 flip()
 set par(leading:lead,spacing:lead)
 show heading:set par(leading:lead)
 show heading:set block(above:lead,below:lead,sticky:true)
 set table(align:left+top,stroke:.5pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.where(kind:table):set figure(supplement:[Table],gap:8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[Figure],gap:8pt)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(if c.kind==image {center}else{left},{
     set text(size:12pt)
     single(context {if c.numbering==none {c.body}else{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())). #c.body]}})
   }))
 }else{c}
 show figure.where(kind:table):f=>context{
   let height=measure(f.body,width:468pt).height
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:468pt).height+24pt}
   set block(breakable:height+cap>648pt)
   f
 }
 show figure.where(kind:image):f=>context{
   if f.placement==none {block(above:pitch,below:pitch,f)}
   else {set place(clearance:calc.max(pitch.to-absolute(),place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt)
 show quote.where(block:true):q=>block(inset:(left:36pt),{set par(first-line-indent:0pt,leading:lead);q.body})
 set math.equation(numbering:"(1)",supplement:[Equation])
 let depth(e)=e.fields().at("depth",default:e.fields().at("level",default:1))
 let top(e)=e.func()==heading and depth(e)==1
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let lead=()
   let payload=()
   let blank(n)=n in ([],[ ]) or n.func()==parbreak
   let positional=(context []).func()
   for e in nodes {
     if top(e){
       let k=payload.enumerate().filter(q=>not blank(q.last())).last(default:none)
       let marker=if k!=none and k.last().func()==positional {payload.slice(k.first())}else{()}
       if marker.len()>0{payload=payload.slice(0,k.first())}
       if h!=none {groups.push((h,lead,payload));payload=()}
       h=e
       lead=marker
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,lead,payload))}
   groups
 }
 for (i,(h,anchor,body)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   anchor.join()
   if h!=none{front-head([CHAPTER #(i+1) #linebreak()#upper(h.body)],target:h.at("label",default:none))}
   body.join()
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip()
   front-head([REFERENCES])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   for (i,(h,anchor,body)) in parts(s("appendix")).enumerate(){
     flip()
     anchor.join()
     let prefix=[APPENDIX #numbering("A",i+1)]
     let title=if h==none {prefix}else{
       if lower(h.body.fields().at("text",default:"")).starts-with("appendix"){h.body}else{[#prefix #linebreak()#upper(h.body)]}
     }
     front-head(title,target:if h==none{none}else{h.at("label",default:none)})
     body.join()
   }
 }
}
