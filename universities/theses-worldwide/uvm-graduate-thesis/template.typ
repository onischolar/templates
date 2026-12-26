#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

 show:oni-academic-defaults
 let g(k,d:"")={let x=meta.at(k,default:d);if x==none or x==""{d}else{x}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let named=not g("is_blind",d:false)
 let authors=if named {g("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}else{()}
 let author=authors.join(", ")
 let doctoral=g("degree_type",d:"masters")=="doctoral"
 let kind=if doctoral {"Dissertation"} else {"Thesis"}
 let degree=g("degree",d:if doctoral{"Doctor of Philosophy"}else{"Master of Science"})
 let title=g("title")
 let width=6in
 let numbered-margins=(left:108pt,right:72pt,top:72pt,bottom:100.4pt)
 let flip()=pagebreak(weak:true)
 let folio(fmt)=context align(center,numbering(fmt,counter(page).get().first()))
 let solo(c,lead:1.8pt,spacing:1.8pt,indent:0pt)={set par(leading:lead,spacing:spacing,first-line-indent:indent,justify:false);c}
 let heading-line(t,listed:false,source:none)=align(center,preserve-heading(source,heading(t,level:1,numbering:none,outlined:listed,bookmarked:true)))
 let part(t,c,listed:true,gap:15.6pt)={
  show heading:set block(above:0pt,below:gap,sticky:true)
  heading-line(t,listed:listed)
  c
  flip()
 }
 set document(title:title,author:authors)
 set page(paper:"us-letter",margin:(left:108pt,right:72pt,top:72pt,bottom:72pt),header:none,footer:none,numbering:none)
 set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,fill:black,lang:"en",region:"US")
 set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true),justify:false)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show link:set text(fill:black)
 context {
  let committee=if named {g("committee").split("\n").map(str.trim).filter(x=>x!="")}else{()}
  let people=committee+(if named and g("dean")!="" {([#g("dean"), Dean of the Graduate College],)}else{()})
  let fields=(
   (0pt,center,upper(title)),(82.8pt,center,[A #kind Presented]),
   (41.4pt,center,[by]),(27.6pt,center,author),(27.6pt,center,[to]),
   (27.6pt,center,[The Faculty of the Graduate College]),(27.6pt,center,[of]),
   (27.6pt,center,[The University of Vermont]),(82.8pt,center,[In Partial Fulfillment of the Requirements]),
   (13.8pt,center,[for the Degree of #degree]),(13.8pt,center,if g("program")!="" {[Specializing in #g("program")]}else{""}),
   (27.6pt,center,g("graduation")),
   ..if named and (g("defense_date")!="" or people.len()>0) {
    ((69pt,right,if g("defense_date")!=""{[Defense Date: #g("defense_date")]}else{""}),(13.8pt,right,[#kind Examination Committee:]),
    ..people.enumerate().map(((i,p))=>(if i==0{27.6pt}else{13.8pt},right,p)))
   }else{()},
  )
  let groups=fields.map(((pitch,side,body))=>(pitch,block(width:width,above:0pt,below:0pt,align(side,solo(if body==""{box(height:12pt)}else{body})))))
  let heights=groups.map(x=>measure(x.last(),width:width).height)
  let free=groups.slice(1).map(x=>x.first() - 12pt).sum()
  let ratio=calc.min(1,calc.max(0,(645pt-heights.sum())/(54.4pt+free)))
  v(54.4pt*ratio,weak:false)
  for (i,(pitch,body)) in groups.enumerate() {
   if i>0 {v((pitch - 12pt)*ratio,weak:false)}
   body
  }
 }
 flip()
 if named and g("copyright_page",d:false){
  v(1fr)
  align(center,solo([© Copyright by\ #author\ #g("graduation")]))
  v(1fr)
  flip()
 }
 part([Abstract],solo(s("abstract"),spacing:15.6pt,indent:(amount:36pt,all:true)),listed:false,gap:29.4pt)
 set page(margin:numbered-margins,numbering:"i",footer:folio("i"),footer-descent:0pt)
 counter(page).update(2)
 if named and has("article-citations"){part([Citations],solo(s("article-citations"),spacing:15.6pt),gap:43.2pt)}
 if named and has("dedication"){part([Dedication],solo(s("dedication"),lead:15.6pt,spacing:15.6pt))}
 if named and has("acknowledgements"){part([Acknowledgements],solo(s("acknowledgements"),lead:15.6pt,spacing:43.2pt),gap:57pt)}
 let list(target,depth:none)={
  solo({
   show outline.entry: it=>{
    let e=it.element
    let entry=if e.func()==heading and it.level==1 and e.numbering!=none {upper(it)}else{it}
    block(above:if e.func()==heading and it.level==1{15.6pt}else{0pt},below:if it.level==1{15.6pt}else{1.8pt},solo(entry))
   }
   outline(title:none,target:target,depth:depth,indent:18pt)
  })
 }
 let page-label(label:[])=solo(block(width:100%,above:0pt,below:15.6pt,[#label#box(width:1fr)Page]))
 part([Table of Contents],{page-label();list(heading.where(outlined:true),depth:3)},listed:false)
 context {
  for (k,name,tag) in ((table,[List of Tables],[Table]),(image,[List of Figures],[Figure])){
   let sel=figure.where(kind:k)
   if query(sel).any(x=>x.outlined){part(name,{page-label(label:tag);list(sel)},gap:43.2pt)}
  }
 }
 set page(margin:numbered-margins,numbering:"1",footer:folio("1"),footer-descent:0pt)
 counter(page).update(1)
 set table(align:left+top,stroke:(x:none,y:.5pt))
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption.where(position:top):set block(sticky:true)
 show figure.caption: c=>context {
  let number=if c.numbering==none {[]}else{strong([#c.supplement #c.counter.display(c.numbering):])}
  block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(left,solo({
   if number!=[]{number;linebreak()}
   emph(c.body)
  })))
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show quote.where(block:true):it=>solo(it)
 let num(..n)={let ns=n.pos();if ns.len()==1{[CHAPTER #ns.first():]}else{numbering("1.1.",..ns)}}
 {
  set heading(numbering:num)
  counter(heading).update(0)
  show heading.where(level:1):it=>{flip();upper(align(center,it))}
  show heading.where(level:2):it=>align(center,it)
  s("body")
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
  flip()
  heading-line([References],listed:true)
  render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt)
 }
 if has("appendix") {
  flip()
  let raw=s("appendix")
  let nodes=if raw.has("children"){raw.children}else{(raw,)}
  let top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
  let i=0
  let k=nodes.position(top)
  let prefix=if k==none{()}else{nodes.slice(0,k)}

  if k==none {heading-line([Appendix A],listed:true)}
  for x in nodes.slice(if k==none{0}else{k}){
   if top(x){
    i+=1
    if i>1{flip()}
    heading-line([Appendix #numbering("A",i): #x.body],listed:true,source:x)
    if i==1{prefix.join()}
   }else{x}
  }
 }
 if has("glossary"){
  flip()
  heading-line([Glossary],listed:true)
  solo(s("glossary"),spacing:15.6pt)
 }
}
