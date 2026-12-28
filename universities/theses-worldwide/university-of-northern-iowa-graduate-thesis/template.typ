#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let kind=m("work-type",d:"Thesis")
 let degree=m("degree",d:if kind=="Dissertation" {"Doctor of Education"}else{"Master of Arts"})
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let year=m("degree-year")
 let month=m("degree-month")
 let copyright=m("copyright-year",d:year)
 let chair=if blind {""}else{m("committee-chair")}
 let cochair=if blind {""}else{m("committee-cochair")}
 let committee=if blind {()}else{m("committee").split(regex("[;\\n]+\\s*")).filter(x=>x!="")}
 let dean=if blind {""}else{m("graduate-dean")}
 let com=if kind in ("Dissertation","Recital Abstract") {if kind=="Dissertation" {"Dissertation"}else{"Recital"}}else{"Thesis"}
 let root-style=state("uni-folio-style","i")
 let flip()=pagebreak(weak:true)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,hyphenate:false,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:3):set text(style:"italic")
 let ending(c)=if c.fields().at("text",default:"").ends-with("."){c}else{[#c.]}
 show heading.where(level:4):it=>[#strong(ending(it.body))#h(.35em)]
 show heading.where(level:5):it=>[#strong(emph(ending(it.body)))#h(.35em)]
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 let single(c)={set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c}
 let ctl(c)=block(width:100%,above:0pt,below:0pt,align(center,{set par(justify:false,first-line-indent:0pt);if c=="" {box(height:12pt)}else{c}}))
 let head(c,listed:true,old:none)=tagged-h(old,heading(c,level:1,numbering:none,outlined:listed,bookmarked:true))
 let folio(style)=context{
   let p=here().page()
   let n=if style=="1" {p - locate(<uni-body-start>).page()+1}else{p}
   align(right,box(numbering(style,n)))
 }
 let pre(c,listed:true)=head(c,listed:listed)
 let center-lines(arr)=ctl(arr.map(c=>[ #c ]).join(linebreak()))
 let spread(items,maxh:640pt)=context {
   let ink=items.map(x=>measure(x.last(),width:468pt).height).sum()
   let air=items.map(x=>x.first()).sum()
   let scale=if air>0pt {calc.min(1,calc.max(0,(maxh - ink)/air))}else{1}
   for (gap,node) in items {if gap>0pt {v(scale*gap,weak:false)};node}
 }
 spread(((0pt,ctl(strong(title))),
   (98.4pt,center-lines(([A #kind Submitted in Partial Fulfillment],[of the Requirements for the Degree of #degree]))),
   (126pt,center-lines((author,[University of Northern Iowa],[#month #year]))),
   (181.2pt,center-lines(([Copyright #copyright #if author not in (none, "") {[ by #author]}],[All Rights Reserved])))))
 set page(numbering:"i",header:folio("i"),header-ascent:24.8pt)
 counter(page).update(2)
 head([Abstract],listed:false)
 {set par(first-line-indent:0pt);s("abstract")}
 keyword-notice()
 flip()
 let role(n,r)=if n!="" {[#n, #r]}else{r}
 let rows=if not blind {
   (role(chair,[Chair, #com Committee]),..if cochair!="" {(role(cochair,[Co-Chair, #com Committee]),)}else{()},
     ..committee.map(n=>role(n,[#com Committee Member])),role(dean,[Dean, Graduate Studies]))
 }else{([Chair, #com Committee],[Dean, Graduate Studies])}
 let signed=block(width:100%,above:0pt,below:0pt,breakable:false,{
   for (i,person) in rows.enumerate(){
     if i>0{v(if rows.len()>6 {7pt}else{12.45pt},weak:false)}
     grid(columns:(72pt,324pt),column-gutter:36pt,align:left+top,
          single([#pdf.artifact(line(length:100%,stroke:.5pt))#linebreak()Date]),
          single([#pdf.artifact(line(length:100%,stroke:.5pt))#linebreak()#person]))
   }
 })
 let main=block(width:100%,above:0pt,below:0pt,{
   set par(first-line-indent:0pt,leading:15.6pt)
   grid(columns:(72pt,1fr),column-gutter:6pt,row-gutter:15.6pt,align:left+top,[This Study by:],author,[Entitled:],title)
 })
 let approved=block(width:100%,above:0pt,below:0pt,{
   set par(first-line-indent:0pt)
   [has been approved as meeting the #lower(com) requirements for the#linebreak()Degree of #degree]
 })
 spread(((0pt,main),(70pt,approved),(55.7pt,signed)))
 if not blind{
   for (k,label) in (("dedication",[Dedication]),("acknowledgements",[Acknowledgements])){
     if has(k){flip();pre(label,listed:false);s(k)}
   }
 }
 let f-count(e)=numbering(e.numbering,..e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first()
   let k=root-style.at(location)
   block(width:432pt,above:0pt,below:8.7pt,{
     set par(justify:false,leading:1.8pt,first-line-indent:0pt,spacing:1.8pt)
     grid(columns:(1fr,29pt),gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,t)),
       link(location,numbering(k,p)))
   })
 }
 flip()
 pre([Table of Contents],listed:false)
 context {
   for e in query(heading.where(outlined:true)).filter(e=>e.level<=3){
     let loc=e.location()
     row(e.body,loc,indent:if e.level>1 {(e.level - 1)*18pt}else{0pt})
   }
 }
 context {
   for (k,h) in ((table,[List of Tables]),(image,[List of Figures])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>1{
       flip()
       pre(h)
       for e in elems {
         let n=if e.numbering==none {[]}else{[#e.supplement #f-count(e) ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 set page(numbering:"1",header:folio("1"),header-ascent:24.8pt)
 counter(page).update(1)
 root-style.update("1")
 [#metadata(none) <uni-body-start>]
 set table(inset:(x:5pt,y:3pt),align:left+top,stroke:(_,y)=>(top:if y==0 {.6pt}else{none},bottom:if y==0 {.5pt}else{none}))
 show table:t=>layout(size=>{
   set align(left)
   let w=measure(t,width:size.width).width
   block(width:auto,breakable:true,below:0pt,t)
   if not t.children.any(c=>c.func() in (table.footer,table.hline)){block(width:w,height:.6pt,above:0pt,below:0pt,fill:black)}
 })
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):f=>context{
   let w=468pt
   let ht=measure(f.body,width:w).height
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:w).height+26pt}
   set block(breakable:ht+cap>648pt,above:27.6pt,below:27.6pt)
   f
 }
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:true,align(left,context{set par(justify:false,first-line-indent:0pt,leading:15.6pt);
     if c.numbering==none {emph(c.body)}
     else {[#strong([#c.supplement #numbering(c.numbering,..c.counter.at(c.location()))]) #linebreak() #emph(c.body)]}
   }))
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none{set block(above:27.6pt, below:27.6pt);f}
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
     head(if actual.starts-with(label) {title}else{[#label: #title]},old:entry)
   }
   oni-run-in-headings(payload.join())
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip()
   {show heading:set block(below:15.6pt,sticky:true);head([References])}
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let all-parts=parts(s("appendix"))
   for (i,(entry,lead,body)) in all-parts.enumerate(){
     flip()
     lead.join()
     let prefix=[Appendix #numbering("A",i+1)]
     {show heading:set block(below:15.6pt,sticky:true);head(if entry==none {prefix}else{[#prefix: #entry.body]},old:entry)}
     oni-run-in-headings(body.join())
   }
 }
}
