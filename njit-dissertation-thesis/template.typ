#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 show: oni-academic-defaults
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none or x=="" {d}else{x}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let name=names.join(", ")
 let title=m("title")
 let is-doc=m("kind",d:"dissertation")=="dissertation"
 let kind=if is-doc {"Dissertation"}else{"Thesis"}
 let degree=m("degree")
 let department=m("department")
 let yr=m("copyright_year")
 let date=m("graduation_date")
 let faculty=if blind {()}else{m("committee").split("\n").map(str.trim).filter(x=>x!="").map(x=>x.split("|").map(str.trim))}
 let flip()=pagebreak(weak:true)
 let noindent(c)={set par(first-line-indent:0pt,justify:false);c}
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let center-text(c)=align(center,noindent(c))
 let middle(c)=block(width:100%,above:0pt,below:0pt,center-text(single(c)))
 let upper-title=middle(strong(upper(title)))
 let h(t,listed:false)=center-text(heading(t,level:1,numbering:none,outlined:listed,bookmarked:true))
 let margin=(left:1.5in,right:1in,top:1in,bottom:1in)
 let folio(fmt)=context block(width:100%,align(center,{set par(first-line-indent:0pt);box(text(weight:"bold",numbering(fmt,counter(page).get().first())))}))
 set document(title:title,author:names)
 set page(paper:"us-letter",margin:margin,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:false),leading:15.6pt,spacing:15.6pt,justify:true)
 show heading:set text(size:12pt)
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show link:set text(fill:black)
 h([ABSTRACT])
 upper-title
 v(13.8pt)
 middle(strong([by]))
 middle(strong(name))
 v(52pt)
 s("abstract")
 flip()
 upper-title
 place(top+center,dy:257.8pt,block(width:100%,{
  middle(strong([by]))
  middle(strong(name))
 }))
 place(top+center,dy:528.4pt,block(width:100%,{
  middle(strong([A #kind\ Submitted to the Faculty of\ New Jersey Institute of Technology\ In Partial Fulfillment of the Requirements for the Degree of\ #degree]))
  v(16pt)
  middle(strong(department))
  v(29.4pt)
  middle(strong(date))
 }))
 v(1fr)
 if is-doc {
  flip()
  v(1fr)
  if not blind {middle([Copyright © #yr by #name])}
  v(12pt)
  middle([ALL RIGHTS RESERVED])
  v(1fr)
  flip()
 }else{pagebreak();pagebreak()}
 h([APPROVAL PAGE])
 upper-title
 v(13.8pt)
 middle(strong(name))
 v(79.6pt)
 let sig(entry)=block(width:100%,above:0pt,below:0pt,breakable:false,{
  set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  grid(columns:(1fr,57pt),column-gutter:14pt,align:left+top,
   line(length:100%,stroke:.6pt),line(length:100%,stroke:.6pt),
   [#entry.at(0,default:"")#if entry.at(1,default:"")!="" {[, #entry.at(1)]}], [Date])
  let a=entry.at(2,default:"")
  if a!="" {a}
 })
 for row in faculty {sig(row);v(if faculty.len() >= 6 {48pt}else{68.4pt})}
 flip()
 set page(numbering:"i",footer:folio("i"),footer-descent:21.4pt)
 counter(page).update(4)
 let part(t,c,listed:false,repeat:false,column:[])={
  [#metadata((label:t,repeat:repeat,column:column)) <njit-front-part>]
  h(t,listed:listed)
  if repeat {
   show outline.entry: it => block(above:0pt,below:if column==[Chapter] {20.7pt}else{1.8pt},breakable:false,context {
    let loc=it.element.location()
    let pos=here().page()
    let part=query(<njit-front-part>).filter(k=>k.location().page() <= pos).last(default:none)
    let first=query(<njit-outline-row>).filter(k=>k.location().page()==pos).first(default:none)
    [#metadata(loc) <njit-outline-row>]
    if part!=none and part.location().page() < pos and first!=none and first.value==loc {v(if column==[] {41.4pt}else{82pt},weak:false)}
    let body=if it.element.func()==heading and it.level==1 {upper(it.body())}else{it.body()}
    link(loc,it.indented(it.prefix(),[#body #box(width:1fr,it.fill) #it.page()]))
   })
   c
  } else {c}
  flip()
 }
 set page(header:context {
  let markers=query(<njit-front-part>).filter(k=>k.location().page() <= here().page())
  let last=markers.last(default:none)
  if last!=none and last.value.repeat and last.location().page() < here().page(){
   place(top+left,dy:71.2pt,block(width:100%,{center-text(single(strong([#last.value.label\ (Continued)])));if last.value.column!=[]{v(29.4pt);noindent(strong([#last.value.column#box(width:1fr)Page]))}}))
  }
 })
 part([BIOGRAPHICAL SKETCH],{
  v(27.6pt)
  let datum(l,v)=if v!=""{block(above:0pt,below:15.6pt,grid(columns:(108pt,1fr),align:left+top,single(strong(l)),single(v)))}
  datum([Author:],name)
  datum([Degree:],degree)
  datum([Date:],date)
  if not blind {
   datum([Date of Birth:],m("birth_date"))
   datum([Place of Birth:],m("birth_place"))
   if m("education")!=""{v(12pt);noindent([#strong[Undergraduate and Graduate Education:]\ #m("education")])}
   datum([Major:],m("major"))
   if has("publications"){v(12pt);noindent(strong([Presentations and Publications:]));s("publications")}
   if has("author-bio"){s("author-bio")}
  }
 })
 if not blind and has("dedication"){
  [#metadata((label:[],repeat:false,column:[])) <njit-front-part>]
  v(1fr)
  center-text(single(emph(s("dedication"))))
  v(1fr)
  flip()
 }
 part([ACKNOWLEDGMENTS],{
  v(27.6pt)
  if not blind {s("acknowledgements");if has("ai-disclosure"){parbreak();s("ai-disclosure")}}
 })
 let list-lines(sel,head)={
  v(25.1pt)
  noindent(strong([#head#box(width:1fr)Page]))
  v(15.6pt)
  single(outline(title:none,target:sel))
 }
 part([TABLE OF CONTENTS],{v(31pt);noindent(strong([Chapter#box(width:1fr)Page]));v(15.6pt);single(outline(title:none,depth:3,indent:18pt))},repeat:true,column:[Chapter])
 context {
  let tabs=figure.where(kind:table)
  let figs=figure.where(kind:image)
  if query(tabs).any(f=>f.outlined){part([LIST OF TABLES],list-lines(tabs,[Table]),listed:true,repeat:true,column:[Table])}
  if query(figs).any(f=>f.outlined){part([LIST OF FIGURES],list-lines(figs,[Figure]),listed:true,repeat:true,column:[Figure])}
 }
 if has("symbols"){part([LIST OF SYMBOLS],s("symbols"),listed:true,repeat:true)}
 set page(header:none,numbering:"1",footer:folio("1"),footer-descent:21.4pt)
 counter(page).update(1)
 set table(align:left+top,stroke:(_,y)=>(top:if y==0 {.9pt},bottom:if y==0 {.5pt}))
 show table.cell:set par(first-line-indent:0pt,justify:false)
 show figure.caption: it=>block(width:100%,above:0pt,below:0pt,sticky:it.kind==table,align(left,it))
 show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)

 show list:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show enum:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 {
  set heading(numbering:"1.1")
  counter(heading).update(0)
  show heading.where(level:1):it=>context{
   let n=counter(heading).at(it.location()).first()
   flip()
   middle(strong([CHAPTER #n]))
   v(15.6pt)
   middle(strong(upper(it.body)))
   v(15.6pt)
  }
  show heading.where(level:2):it=>center-text(it)
  show heading.where(level:3):set block(above:29.4pt,below:15.6pt,sticky:true)
  let raw=s("body")
  let nodes=if raw.has("children"){raw.children}else{(raw,)}
  let ch=0
  let after-chapter=false
  let tabs=figure.where(kind:table)
  let figs=figure.where(kind:image)
  for x in nodes {
   let level=if x.func()==heading{x.fields().at("depth",default:x.fields().at("level",default:1))}else{0}
   if level==1 {
    ch+=1
    after-chapter=true
    counter(tabs).update(0);counter(figs).update(0);counter(math.equation).update(0)
    x
   }else{
    let c=calc.max(ch,1)
    set figure(numbering:n=>numbering("1.1",c,n))
    set math.equation(numbering:n=>[(#c.#n)],number-align:right)
    if level==2 and after-chapter {pad(top:31.8pt,x)}else{x}
    if x.func() not in (parbreak,linebreak,(context []).func()) and x!=[] {after-chapter=false}
   }
  }
 }
 if has("appendix") {
  flip()
  h([APPENDIX],listed:true)
  s("appendix")
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
  flip()
  h([REFERENCES],listed:true)
  v(31pt)
  noindent(render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt))
 }
}
