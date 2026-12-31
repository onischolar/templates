#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd {"Dissertation"}else{"Thesis"}
 let degree=m("degree",d:if phd {"Doctor of Education"}else{"Master of Arts"})
 let program=m("program")
 let dept=m("department")
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let date=m("degree-date")
 let year=m("copyright-year",d:date.split(" ").last(default:""))
 let credentials=if blind {()}else{m("credentials").split(regex("[;\\n]+\\s*")).filter(x=>x!="")}
 let chair=if blind {""}else{m("committee-chair")}
 let committee=if blind {()}else{m("committee").split(regex("[;\\n]+\\s*")).filter(x=>x!="")}
 let director=if blind {""}else{m("department-head")}
 let dean=if blind {""}else{m("graduate-dean")}
 let root-style=state("app-state-phase","i")
 let left-margin=if phd {1in}else{1.25in}
 let margins=(left:left-margin,right:1in,top:1in,bottom:1in)
 let prelim=(left:1.25in,right:1in,top:1in,bottom:1in)
 let flip()=pagebreak(weak:true)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:prelim,numbering:none,header:none,footer:none)
 set text(font:latin-serif,hyphenate:false,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading.where(level:1):set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:2):set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:3):set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(left)
 show heading.where(level:3):set align(left)
 show heading.where(level:3):set text(style:"italic")
 let ending(c) = if c.fields().at("text",default:"").ends-with("."){c}else{[#c.]}
 show heading.where(level:4):h=>{strong(ending(h.body));text(weight:"regular")[ ]}
 show heading.where(level:5):h=>{strong(emph(ending(h.body)));text(weight:"regular")[ ]}
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 let single(c)={set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c}
 let ctl(c)=block(width:100%,above:0pt,below:0pt,align(center,single(if c=="" {box(height:12pt)}else{c})))

 let preserve-heading(old, new) = { let tag=if old==none{none}else{old.at("label",default:none)}; if tag==none{new}else{[#new#tag]} }
 let head(c,listed:true,source:none)=preserve-heading(source,heading(c,level:1,numbering:none,outlined:listed,bookmarked:true))
 let folio(style)=context align(center,box(counter(page).display(style)))
 let pre(c,listed:true)={
   v(82pt,weak:false)
   show heading:set block(above:0pt,below:29.4pt,sticky:true)
   head(c,listed:listed)
 }
 let center-lines(arr)=ctl(arr.map(x=>[ #x ]).join(linebreak()))
 let spread(pairs,maxh:640pt,w:450pt)=context {
   let items=pairs.map(((gap,val))=>(gap,val))
   let ink=items.map(x=>measure(x.last(),width:w).height).sum()
   let air=items.map(x=>x.first()).sum()
   let scale=calc.min(1,calc.max(0,(maxh - ink)/air))
   for (gap,node) in items {if gap>0pt {v(scale*gap,weak:false)};node}
 }
 spread(((72pt,ctl(upper(title))),
   (110.4pt,center-lines(([A #noun],[by],upper(author)))),
   (84.6pt,center-lines(([Submitted to the School of Graduate Studies],[at Appalachian State University],[in partial fulfillment of the requirements for the degree of],upper(degree)))),
   (123.9pt,center-lines((date,..if phd and program!="" {(program,)}else{()},dept)))))
 flip()
 let signer(n,role)=block(width:100%,above:0pt,below:0pt,breakable:false,{
   pdf.artifact(line(length:210pt,stroke:.45pt))
   v(0pt,weak:false)
   single([#n #linebreak() #role])
 })
 let rows=((chair,[Chairperson, #noun Committee]),..committee.map(x=>(x,[Member, #noun Committee])),
      (director,if phd {[Director, #program]}else{[Chairperson, #dept]}),
      (dean,[Associate Vice Provost and Dean, Cratis D. Williams School of Graduate Studies]))
 let signed=block(width:100%,above:0pt,below:0pt,{
   for (i,(n,role)) in rows.enumerate(){
      if i>0 {v(if rows.len()>5 {15pt}else{29pt},weak:false)}
      signer(n,role)
   }
 })
 spread(((26.8pt,ctl(upper(title))),(70.8pt,center-lines(([A #noun],[by],upper(author),date))),
   (70.8pt,block(width:100%,above:0pt,below:0pt,single([APPROVED BY:]))),(35pt,signed)))
 flip()
 v(206.2pt,weak:false)
 center-lines(([Copyright #if author not in (none, "") {[by #author ]}#year],[All Rights Reserved]))
 set page(margin:margins,numbering:"i",footer:folio("i"),footer-descent:21pt)
 counter(page).update(4)
 v(82pt,weak:false)
 head([Abstract])
 ctl(upper(title))
 v(13.8pt,weak:false)
 center-lines((author,..credentials))
 if chair!="" {v(27.6pt);ctl([#(if phd {"Dissertation Committee Chairperson"}else{"Chairperson"}): #chair])}
 v(29.4pt,weak:false)
 s("abstract")
 keyword-note
 if not blind {
   for (k,label) in (("acknowledgements",[Acknowledgments]),("dedication",[Dedication])){
     if has(k){flip();pre(label);s(k)}
   }
 }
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
 pre([Table of Contents],listed:false)
 context {
   for e in query(heading.where(outlined:true)){
     let loc=e.location()
     row(e.body,loc,indent:if e.level>1 {36pt+(e.level - 2)*9pt}else{0pt})
   }
 }
 context {
   for (k,h) in ((table,[List of Tables]),(image,[List of Figures])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0 and m(if k==table {"table-list"}else{"figure-list"},d:true){
       flip()
       pre(h)
       for e in elems {
         let n=if e.numbering==none {[]}else{[#e.supplement #f-count(e). ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 if has("foreword") or has("ai-disclosure"){flip();pre([Foreword]);s("foreword");if has("ai-disclosure"){parbreak();s("ai-disclosure")}}
 set page(numbering:"1",footer:folio("1"),footer-descent:21pt)
 counter(page).update(1)
 root-style.update("1")
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):f=>context{
   let w=if phd {468pt}else{450pt}
   let ht=measure(f.body,width:w).height
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:w).height+26pt}
   set block(breakable:ht+cap>648pt)
   f
 }
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:true,align(left,single(context{
     if c.numbering==none {emph(c.body)}
     else {[#strong([#c.supplement #numbering(c.numbering,..c.counter.at(c.location()))]) #linebreak() #emph(c.body)]}
   })))
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none{block(above:27.6pt,below:27.6pt,f)}
   else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt)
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
 for (i,(entry,lead,payload)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   lead.join()
   if entry!=none{
     let title=entry.body
     let label="Chapter "+str(i+1)
     let actual=title.fields().at("text",default:"")
     head(if actual.starts-with(label) {title}else{[#label: #title]},source:entry)
   }
   oni-run-in-headings(payload.join())
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip()
   {show heading:set block(below:29.4pt,sticky:true);head([References])}
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let all-parts=parts(s("appendix"))
   for (i,(entry,lead,body)) in all-parts.enumerate(){
     flip()
     lead.join()
     let prefix=if all-parts.len()>1 {[Appendix #numbering("A",i+1)]}else{[Appendix]}
     {show heading:set block(below:29.4pt,sticky:true);head(if entry==none {prefix}else{[#prefix: #entry.body]},source:entry)}
     oni-run-in-headings(body.join())
   }
 }
 if not blind and has("biography"){
   flip();{show heading:set block(below:29.4pt,sticky:true);head([Vita])};s("biography")
 }
}
