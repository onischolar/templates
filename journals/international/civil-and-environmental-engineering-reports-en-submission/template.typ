#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(x)=x not in ("",none,[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let T(c,z:11pt,w:"regular",style:"normal")=text(c,font:latin-serif,size:z,weight:w,style:style,top-edge:z,bottom-edge:0pt,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let title=p("short_title")
 let surnames=if named{p("running_surnames")}else{""}
 let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:25mm,top:62mm,bottom:25mm),header-ascent:30.85pt,header:context{
  let n=counter(page).get().first()
  set par(leading:2pt,spacing:2pt,justify:false)
  if n>1{
   let leftside=calc.even(n)
   let htext=if leftside{surnames}else if ok(title){title}else{meta.title}
   grid(columns:(24pt,1fr,24pt),align:horizon,
    if leftside{T(str(n),z:9pt)}else{[]},align(center,T(htext,z:9pt)),
    if leftside{[]}else{align(right,T(str(n),z:9pt))})
  }
 })
 set text(font:latin-serif,size:11pt,lang:"en",top-edge:11pt,bottom-edge:0pt)
 set par(leading:1.65pt,spacing:1.65pt,justify:true)
 show footnote.entry:set text(size:10pt,top-edge:10pt)
 block(width:100%,height:69.65pt,{
  place(top+left,dy:-6.6pt,line(length:100%,stroke:.75pt))
  place(top+center,dy:-4.95pt,T([CIVIL AND ENVIRONMENTAL ENGINEERING REPORTS],z:13pt))
  place(top+left,dy:16.6pt,line(length:100%,stroke:.75pt))
  place(top+left,dx:3.6pt,dy:20.65pt,T([E-ISSN 2450-8594],z:11pt))
  if ok(p("article_type")){
   place(top+left,dx:285.35pt,dy:54.85pt,block(width:166pt,T(p("article_type"),z:9pt,style:"italic")))
  }
 })
 v(42pt)
 B(align(center,T(upper(meta.title),z:13pt,w:"bold")),sticky:true)
 if authors.len()>0{
  let list(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
  let all=authors.map(list).flatten()
  let names=all.map(u=>u.name).dedup()
  let idx(k)=str(names.position(x=>x==k)+1)
  let addr(k)={let u=all.find(v=>v.name==k and ok(v.at("name_en",default:"")));if u==none{k}else{u.name_en}}
  let ca=authors.filter(a=>a.at("corresponding",default:false))
  B(align(center,authors.map(a=>{
   let links=list(a).map(u=>u.name).dedup().map(idx)
   let em=a.at("email",default:"")
   let addrs=list(a).map(u=>addr(u.name)).dedup()
   let marker=a in ca
   [#a.name#if links.len()>0{super(links.join(","))}#if marker{
    footnote([Corresponding author: #a.name#if addrs.len()>0{[, #addrs.join("; ")]}#if ok(em){[, #mail(em)]}#if ok(p("corresponding_tel")){[, #p("corresponding_tel")]}])
   }]
  }).join(", ")),above:30pt,below:2pt,sticky:names.len()>0)
  for k in names{B(align(center,T([#super(idx(k))#addr(k)],z:10pt)),below:1.5pt)}
 }
 if ok(s("abstract")){
  B(align(center,T([Abstract],z:10pt)),above:30pt,below:6pt,sticky:true)
  {set text(size:10pt,top-edge:10pt);set par(leading:1.5pt,spacing:1.5pt);s("abstract")}
 }
 let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
 if kw.len()>0{
  B(grid(columns:(20mm,1fr),T([Keywords:],z:10pt,w:"bold"),T(kw.join(", "),z:10pt)),above:6pt)
 }
 let sect(c,k)=B(T(if k==1{upper(c)}else{c},z:12pt,w:"bold"),above:if k==1{18pt}else{12pt},below:if k==1{6pt}else{2pt},sticky:true)
 set heading(numbering:"1.1.")
 show heading:it=>context{
  let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) ]}
  if it.level==1 and it.numbering!=none{counter(math.equation).update(0)}
  sect((if it.level==2 and it.numbering!=none{box(width:10mm,n)}else{n})+it.body,it.level)
 }
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:table):set align(left)
 show figure.where(kind:image):set figure(supplement:[Fig.])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context{
  let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())). ]}
  align(if it.kind==table{left}else{center},T(n+it.body,z:10pt))
 }
 set figure(gap:3pt)
 show table:set text(size:10pt,top-edge:10pt)
 set table(inset:3pt,stroke:.45pt)
 let eqn(k)=context{
  let h=counter(heading).get()
  let c=h.first()
  if c>0{[(#c.#k)]}else{[(#k)]}
 }
 set math.equation(numbering:eqn,number-align:right)
 show math.equation.where(block:true):set block(above:6pt,below:6pt)
 show ref:it=>if it.element!=none and it.element.func()==math.equation and it.element.numbering!=none{
  let el=it.element
  let h=counter(heading).at(el.location()).first()
  let k=counter(math.equation).at(el.location()).first()
  link(el.location(),if h>0{[(#h.#k)]}else{[(#k)]})
 }else{it}
 if ok(s("body")){{set par(first-line-indent:(amount:10mm,all:false));s("body")}}
 if named and (ok(s("acknowledgements")) or ok(p("funding"))){
  sect([Additional Information],1)
  if ok(p("funding")){p("funding")}
  if ok(s("acknowledgements")){s("acknowledgements")}
 }
 let bib=slots.at("bib_entries",default:())
 if bib.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){
  sect([References],1)
  {set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt);slots.at("bib_manual",default:none)}
  if bib.len()>0{oni-bib-default(mode:"grid",entries:bib,hanging-indent:17pt,leading:1.65pt,entry-spacing:1.65pt)}
 }
 if ok(s("appendix")){sect([Appendix],1);s("appendix")}
}
