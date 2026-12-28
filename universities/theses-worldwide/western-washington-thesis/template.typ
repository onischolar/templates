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
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let title=m("title")
 let degree=m("degree",d:"Master of Science")
 let doctoral=degree=="Doctor of Education"
 let noun=if doctoral {"Dissertation"} else {"Thesis"}
 let flip()=pagebreak(weak:true)
 let centered(c)=block(width:100%,above:0pt,below:0pt,align(center,{
   set par(leading:3.65pt,spacing:3.65pt,first-line-indent:0pt,justify:false)
   c
 }))
 let spaced(pairs)=context {
   let entries=pairs.map(((gap,body))=>(gap,centered(if body=="" {box(height:12pt)}else{body})))
   let content-height=entries.map(e=>measure(e.at(1),width:6.5in).height).sum()
   let air=entries.map(e=>e.first()).sum()
   let scale=if air>0pt {calc.min(1,calc.max(0,(645pt-content-height)/air))}else{1}
   for (gap,entry) in entries {if gap>0pt {v(gap*scale,weak:false)};entry}
 }

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the CEDAR submission form.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
 set heading(numbering:none)
 show heading: set text(size:12pt,weight:"bold")
 show heading: set par(justify:false,first-line-indent:0pt,leading:15.6pt)
 show heading: set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(left)
 show heading.where(level:3):set align(left)
 show heading.where(level:4):set align(left)
 let front-h(t,listed:true)=heading(t,level:1,numbering:none,outlined:listed,bookmarked:true)
 let folio(style,first) = context {
   let p=counter(page).get().first()
   if p>=first {block(width:100%,align(center,numbering(style,p)))}
 }
 let members=if blind {()}else{m("committee",d:"").split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")}
 spaced((
   (13.7pt,strong(title)),(29pt,[By]),(15.3pt,author),
   (29pt,[Accepted in Partial Completion #linebreak() of the Requirements for the Degree #linebreak() #degree]),
   (57pt,[ADVISORY COMMITTEE]),
   (29pt,if not blind and m("chair")!="" {[#m("chair"), Chair]}else{[]}),
   ..members.map(n=>(42.6pt,n)),
   (56.2pt,[GRADUATE SCHOOL]),(29pt,if blind {[]}else{m("dean")}),
 ))
 flip()
 let auth=m("authorization-access",d:"draft")
 let allowed-campus=degree=="Master of Fine Arts"
 let selected=auth=="standard" or (auth=="campus" and allowed-campus) or (auth=="custom" and has("library-authorization"))
 let work=lower(noun)
 let degree-kind=if doctoral {"a doctorate"} else {"a master’s"}
 let access-clause=if auth=="campus" and allowed-campus {
   "for access by the Western community and visitors to Western Libraries facilities"
 } else { "in any and all forms, including electronic format" }
 let standard-disclosure=(
   "In presenting this " +
      work +
      " in partial fulfillment of the requirements for " +
      degree-kind +
      " degree at Western Washington University, I grant to Western Washington University the non-exclusive royalty-free right to archive, reproduce, distribute, and display the " +
      work +
      " " +
      access-clause +
      ", via any digital library mechanisms maintained by WWU.",
   "I represent and warrant this is my original work, and does not infringe or violate any rights of others. I warrant that I have obtained written permissions from the owner of any third party copyrighted material included in these files.",
   "I acknowledge that I retain ownership rights to the copyright of this work, including but not limited to the right to use all or part of this work in future works, such as articles or books.",
   "Library users are granted permission for individual, research and non-commercial reproduction of this work for educational purposes only. Any further digital posting of this document requires specific permission from the author.",
   "Any copying or publication of this " + work + " for commercial purposes, or for financial gain, is not allowed without my written permission.",
 )
 centered(strong(if doctoral [Doctoral Dissertation] else [Master’s Thesis]))
 v(24pt)
 {
   set par(justify:false,leading:3.65pt,spacing:11.65pt)
   if not selected {
     text(size:10pt,weight:"bold",[DRAFT — Library authorization not selected]);parbreak()
   }
   if auth=="custom" and has("library-authorization") {s("library-authorization");parbreak()}
   else {for para in standard-disclosure {para;parbreak()}}
   if selected and not blind {
     m("authorization-signature")
     if m("authorization-date")!="" {linebreak(); m("authorization-date")}
   }
 }
 flip()
 spaced(((0pt,strong(title)),
   (97.2pt,[A #noun #linebreak() Presented to #linebreak() the Faculty of #linebreak() Western Washington University]),
   (81.8pt,[In Partial Fulfillment #linebreak() of the Requirements for the Degree #linebreak() #degree]),
   (81.8pt,[by #linebreak() #author #linebreak() #m("graduation-date")]),
 ))
 set page(numbering:"i",footer:folio("i",4),footer-descent:20.4pt)
 counter(page).update(4)
 v(18pt,weak:false)
 front-h([Abstract])
 s("abstract")
 keyword-notice()
 if not blind and has("acknowledgements"){
    flip()
    v(18pt,weak:false)
    front-h([Acknowledgements])
    s("acknowledgements")
 }
 flip()
 front-h([Table of Contents],listed:false)
 v(20pt)
 {
   set par(leading:6.6pt,spacing:6.6pt)
   outline(title:none,depth:4,indent:12pt)
 }
 context {
   let figs=selector(figure.where(kind:table)).or(figure.where(kind:image))
   if query(figs).any(f=>f.outlined) {
     flip()
     front-h([List of Tables and Figures])
     v(20pt)
     set par(leading:3.65pt,spacing:3.65pt)
     outline(title:none,target:figs)
   }
 }
 set page(numbering:"1",footer:folio("1",2),footer-descent:20.4pt)
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(justify:false,first-line-indent:0pt,leading:3.65pt,spacing:3.65pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):f=>context {
   if f.placement==none {block(above:27.6pt,below:27.6pt,f)}
   else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(left,{
     set text(size:12pt,style:"italic")
     set par(justify:false,first-line-indent:0pt,leading:3.65pt)
     c
   }))
 }else{c}
 show quote.where(block:true):set par(leading:3.65pt)
 set math.equation(numbering:"(1)")
 {
   set par(spacing:27.6pt)
   show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)):set block(above:27.6pt,below:27.6pt,sticky:true)
   show quote.where(block:true):set par(spacing:3.65pt)
   let chapters=counter("wwu-main-headings")
   show heading.where(level:1): h=>{
     chapters.step()
     context { if chapters.get().first()>1 {flip()}else{v(18pt,weak:false)};h }
   }
   s("body")
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
   flip()
   front-h([Works Cited])
   render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.27cm)
 }
 if has("appendix") {
   flip()
   let raw=s("appendix")
   let nodes=if raw.has("children") {raw.children}else{(raw,)}
   let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
   let n=0
   if not nodes.any(top) {front-h([Appendix A])}
   let k=nodes.position(top);let prefix=if k!=none and k>0{nodes.slice(0,k)}else{()}

   for x in (if k!=none{nodes.slice(k)}else{nodes}) {
     if top(x) {
       n+=1
       if n>1 {flip()}
       keep-label(x,front-h([Appendix #numbering("A",n): #x.body]))
       if n==1{prefix.join()}
     }else{x}
   }
 }
 if not blind and has("author-bio") {flip();front-h([Curriculum Vita]);s("author-bio")}
}
