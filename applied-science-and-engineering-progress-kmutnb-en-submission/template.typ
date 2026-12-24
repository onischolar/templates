#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(x)=x not in ("",none,[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let T(c,z:10pt,w:"regular",style:"normal")=text(c,font:zh-serif,size:z,weight:w,style:style,top-edge:z,bottom-edge:0pt,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(columns:2,width:184mm,height:260mm,margin:(x:10mm,top:25mm,bottom:20mm),
   header-ascent:24.2pt,header:align(center,T([Applied Science and Engineering Progress],z:8pt,style:"italic")))
 set text(font:zh-serif,size:10pt,lang:"en",top-edge:10pt,bottom-edge:0pt)
 set par(leading:1.55pt,spacing:1.55pt,justify:true)
 set columns(gutter:14.2pt)
 place(top,scope:"parent",float:true,clearance:0pt,{
 v(4.58pt)
 B({set par(leading:1.8pt,spacing:1.8pt,justify:false);align(left,T(meta.title,z:12pt,w:"bold"))},below:13.5pt,sticky:true)
 if authors.len()>0{
  let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
  let all=authors.map(units).flatten()
  let printed=()
  let addr(n)={let t=all.find(u=>u.name==n and ok(u.at("name_en",default:"")));if t==none{n}else{t.name_en}}
  for a in authors{
   let keys=units(a).map(u=>u.name).dedup().sorted()
   if keys not in printed{
    printed.push(keys)
    let group=authors.filter(x=>units(x).map(u=>u.name).dedup().sorted()==keys)
    B(T(group.map(x=>[#x.name#if x.at("corresponding",default:false){super("*")}]).join(", ")),sticky:keys.len()>0)
    for n in units(a).map(u=>u.name).dedup(){B(T(addr(n)),above:1.55pt,sticky:true)}
    v(11.55pt)
   }
  }
  let ca=authors.filter(a=>a.at("corresponding",default:false) and ok(a.at("email",default:"")))
  if ca.len()>0{
   B([*Corresponding author. E-mail:* #ca.map(a=>link("mailto:"+a.email,a.email.replace(regex("[@._+-]"),x=>x.text+str(sym.zws)))).join("; ")],above:1.55pt,below:11.55pt)
  }
 }
 if ok(s("abstract")){B(T([Abstract],w:"bold"),below:1.55pt,sticky:true);s("abstract")}
 let kw=meta.at("keywords_list",default:())
 if kw.len()>0{B([*Keywords:* #kw.join(", ")],above:11.55pt,below:11.55pt)}
 })
 let Section(c)=B(T(c,w:"bold"),above:11.55pt,below:11.55pt,sticky:true)
 set heading(numbering:"1.1")
 show heading:it=>context{
  let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(if it.level==1{14.2pt}else{7.1pt})]}
  B(T(n+it.body,w:if it.level<=2{"bold"}else{"regular"},style:if it.level>1{"italic"}else{"normal"}),above:11.55pt,below:11.55pt,sticky:true)
 }
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context{
  let n=if it.numbering==none{[]}else{[#strong(it.supplement+[ ]+numbering(it.numbering,..it.counter.at(it.location()))): ]}
  align(left,T(n+it.body))
 }
 show table:set text(size:10pt,top-edge:10pt)
 set table(inset:3pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
 show table:it=>block(breakable:true,stroke:(bottom:.5pt),it)
 set math.equation(numbering:"(1)",number-align:right)
 show math.equation.where(block:true):set align(left)
 show math.equation.where(block:true):set block(above:11.55pt,below:11.55pt)
 show ref:r=>if r.element!=none and r.element.func()==math.equation and r.element.numbering!=none{
  link(r.target,context [Equation #numbering(r.element.numbering,..counter(math.equation).at(r.element.location()))])
 }else{r}
 {
  if ok(s("body")){
   set par(first-line-indent:(amount:21.3pt,all:true))
   s("body")
  }
  if named and ok(s("acknowledgements")){Section([Acknowledgements]);s("acknowledgements")}
  if named and ok(p("contribution")){Section([Author Contributions]);p("contribution")}
  if named and ok(p("funding")){Section([Funding]);p("funding")}
  let coi=if named{p("coi")}else{p("coi_anonymous")}
  if ok(coi){Section([Conflict of Interest]);coi}
  let bib=slots.at("bib_entries",default:())
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
   Section([References])
   {render-bib((slots.at("bib_manual", default: none)),hanging-indent:21.3pt,leading:1.55pt,entry-spacing:1.55pt);if bib.len()>0{oni-bib-default(mode:"grid",entries:bib,hanging-indent:21.3pt,leading:1.55pt,entry-spacing:1.55pt)}}
  }
  if ok(p("nomenclature")){Section([Nomenclature]);for a in p("nomenclature").split("\n").filter(a=>a!=""){B(a)}}
  if ok(s("appendix")){Section([Appendix]);s("appendix")}
 }
}
