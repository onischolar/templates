
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let T(c,z:11pt,w:"regular",style:"normal")=text(c,font:zh-serif,size:z,weight:w,style:style,top-edge:z,bottom-edge:0pt,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(left:56.9pt,right:51.1pt,y:56.9pt),columns:2)
 set columns(gutter:14.17pt)
 set text(font:zh-serif,size:11pt,lang:"en",top-edge:11pt,bottom-edge:0pt)
 set par(leading:1.65pt,spacing:1.65pt,justify:true)
 place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,{
  B(align(center,{set par(leading:7.7pt,spacing:7.7pt,justify:false);T(meta.title,z:24pt,w:"bold")}),below:20.4pt,sticky:true)
  if authors.len()>0{
   let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
   let us=authors.map(units).flatten()
   let ns=us.map(u=>u.name).dedup()
   let lab(n)=str(ns.position(x=>x==n)+1)
   let addr(n)={let u=us.find(v=>v.name==n and ok(v.at("name_en",default:"")));if u==none{n}else{u.name_en}}
   let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
   B(align(center,T(authors.map(a=>{
    let mark=units(a).map(u=>u.name).dedup().map(lab)+(if a.at("corresponding",default:false){("*",)}else{()})
    [#a.name#if mark.len()>0{super(mark.join(","))}]
   }).join(", "),z:14pt)),below:13.8pt,sticky:true)
   for n in ns{
    let em=authors.filter(a=>units(a).any(u=>u.name==n) and ok(a.at("email",default:""))).map(a=>a.email).dedup()
    B(align(center,{set par(leading:0pt,spacing:0pt,justify:false);T([#super(lab(n)) #addr(n)#if em.len()>0{[ (#em.map(mail).join(", "))]}],z:10pt,style:"italic")}))
   }
   let ca=authors.filter(a=>a.at("corresponding",default:false))
   if ca.len()>0{
    B(align(center,T([*Corresponding author:* #ca.map(a=>[#a.name#if ok(a.at("email",default:"")){[, #mail(a.email)]}]).join("; ")],z:10pt)),above:3pt)
   }
  }
  v(23.5pt)
 }))
 let sec(c,z:10pt)=B(T(c,z:z,w:"bold"),above:12.65pt,below:1.65pt,sticky:true)
 set heading(numbering:"1.1")
 show heading:it=>context{
  let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())).#h(.7em)]}
  B(T(n+it.body,z:if it.level==1{11pt}else{10pt},w:"bold",style:if it.level>1{"italic"}else{"normal"}),above:12.65pt,below:11pt,sticky:true)
 }
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context{
  let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())). #h(.35em)]}
  align(center,T(n+it.body,z:10pt,style:"italic"))
 }
 show table:set text(size:10pt,top-edge:10pt)
 set table(inset:3pt,stroke:.5pt)
 set math.equation(numbering:"(1)",number-align:right)
 {
  if ok(s("abstract")){
   set text(size:10pt,top-edge:10pt,weight:"bold")
   set par(leading:1.55pt,spacing:1.55pt,first-line-indent:(amount:9.9pt,all:true))
   [#emph([Abstract]) – #s("abstract")]
  }
  let kw=meta.at("keywords_list",default:())
  if kw.len()>0{
   B({set par(first-line-indent:(amount:9.9pt,all:true));T([#emph([Keywords]) – #kw.join(", ")],z:10pt,w:"bold")},above:11.55pt)
  }
  if ok(s("body")){
   set par(first-line-indent:(amount:14.2pt,all:true))
   s("body")
  }
  if named and ok(s("acknowledgements")){
   sec([Acknowledgements])
   set text(size:10pt,top-edge:10pt,style:"italic")
   s("acknowledgements")
  }
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){
   sec([References])
   set text(size:10pt,top-edge:10pt)
   set par(leading:1.55pt,spacing:1.55pt)
   slots.at("bib_manual", default: none)
   if bib.len()>0{oni-bib-default(mode:"grid",entries:bib,hanging-indent:18pt,leading:1.55pt,entry-spacing:1.55pt)}
  }
  if ok(s("appendix")){sec([Appendix],z:11pt);s("appendix")}
 }
}
