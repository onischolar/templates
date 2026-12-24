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
 let soft(s)=s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws))
 let mail(s)=link("mailto:"+s,soft(s))
 let short=p("short_title")
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",columns:2,margin:(left:65.2pt,right:53.85pt,top:82.2pt,bottom:56.7pt),
  header-ascent:26.05pt,header:context{
   let pg=counter(page).get().first()
   let n=T(str(pg),w:"bold")
   let j=T([Informatica],z:9pt)
   let ah=if named and authors.len()>0{
    let a=authors.first().name
    T(if authors.len()>1{[ #a et al. ]}else{a},z:9pt)
   }else{[]}
   set par(leading:1.55pt,spacing:1.55pt,justify:false)
   if pg==1{grid(columns:(1fr,64pt,auto),[],align(right,j),align(right,n),column-gutter:7.1pt)}
   else if calc.odd(pg){grid(columns:(1fr,auto,auto),if ok(short){T(short,z:9pt)}else{[]},j,n,column-gutter:7.1pt,align:horizon)}
   else{grid(columns:(auto,auto,1fr),n,j,align(right,ah),column-gutter:7.1pt,align:horizon)}
  })
 set columns(gutter:14.2pt)
 set text(font:zh-serif,size:10pt,lang:"en",top-edge:10pt,bottom-edge:0pt)
 set par(leading:1.55pt,spacing:1.55pt,justify:true)
 let front={
 B(align(left,{set par(leading:2.45pt,spacing:2.45pt);T(meta.title,z:16pt,w:"bold")}),below:14.8pt,sticky:true)
 if authors.len()>0{
  let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
  let us=authors.map(units).flatten()
  let addr(n)={let u=us.find(v=>v.name==n and ok(v.at("name_en",default:"")));if u==none{n}else{u.name_en}}
  let done=()
  for a in authors{
   let ids=units(a).map(u=>u.name).dedup().sorted()
   if ids not in done{
    done.push(ids)
    let group=authors.filter(u=>units(u).map(v=>v.name).dedup().sorted()==ids)
    B(align(left,group.map(a=>a.name).join(", ")),below:1.55pt,sticky:true)
    for id in units(a).map(u=>u.name).dedup(){B(align(left,addr(id)),below:1.55pt,sticky:true)}
    let contacts=group.filter(a=>ok(a.at("email",default:"")))
    if contacts.len()>0{
     B(align(left,[#contacts.map(a=>[#if a.at("corresponding",default:false){[Corresponding author: ]}#mail(a.email)]).join("; ")]))
    }
    v(11.55pt)
   }
  }
 }
 let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
 if kw.len()>0{B([*Keywords:* #kw.join(", ")],above:11.55pt,below:11.55pt)}
 if ok(s("abstract")){
  block(inset:(x:28.1pt),above:12pt,below:3pt,text(style:"italic",s("abstract")))
 }
 if ok(p("abstract_sl")){
  block(inset:(x:28.1pt),above:3pt,below:12pt,text(style:"italic",lang:"sl",[Povzetek: #p("abstract_sl")]))
 }
 }
 place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
 let sec(c)=B(T(c,z:14pt,w:"bold"),above:12pt,below:3pt,sticky:true)
 set heading(numbering:"1.1")
 show heading:it=>context{
  let size=if it.level==1{14pt}else if it.level==2{12pt}else{11pt}
  let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(if it.level==1{1em}else{.65em})]}
  B(T(n+it.body,z:size,w:"bold"),above:12pt,below:3pt,sticky:true)
 }
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context{
  let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())): ]}
  align(if it.supplement==[Table]{center}else{left},T(n+it.body))
 }
 show table:set text(size:10pt,top-edge:10pt)
 set table(inset:3pt,stroke:.5pt)
 set math.equation(numbering:"(1)",number-align:right)
 {
  if ok(s("body")){
   set par(first-line-indent:(amount:17.3pt,all:false))
   s("body")
  }
  if named and ok(s("acknowledgements")){sec([Acknowledgements]);s("acknowledgements")}
  if named and ok(p("funding")){sec([Funding]);p("funding")}
  let d=if named{p("data_statement")}else{p("data_statement_blind")}
  if ok(d){sec([Data Availability Statement]);d}
  let ai=if named{p("ai_statement")}else{p("ai_statement_blind")}
  if ok(ai){sec([Declaration of AI use]);ai}
  let bib=slots.at("bib_entries",default:())
  if bib.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){sec([References]);
{set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt);slots.at("bib_manual", default: none)};
if bib.len()>0{oni-bib-default(mode:"grid",entries:bib,hanging-indent:21.6pt,leading:1.55pt,entry-spacing:1.55pt)}}
  if ok(s("appendix")){sec([Appendix]);s("appendix")}
 }
}
