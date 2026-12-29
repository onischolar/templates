#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(v)=v not in (none,"",[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let T(c,z:12pt,w:"regular",sty:"normal")=text(c,font:latin-serif,size:z,top-edge:z,bottom-edge:0pt,weight:w,style:sty,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let wrapped(v)=v.replace(regex("[@._+/-]"),u=>u.text+str(sym.zws))
 let mail(v)=link("mailto:"+v,wrapped(v))
 let orcid(v)={
   let u=if v.starts-with("https://orcid.org/"){v}else if v.starts-with("http://orcid.org/"){"https://"+v.slice(7)}else{"https://orcid.org/"+v}
   if u.match(regex("^https://orcid[.]org/[0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9Xx]$"))!=none{link(u,wrapped(u))}
 }
 let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
 let all=authors.map(units).flatten()
 let keys=all.map(u=>u.name).dedup()
 let addr(k)={let u=all.find(x=>x.name==k and ok(x.at("name_en",default:"")));if u==none{k}else{u.name_en}}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
 set par(leading:15.6pt,spacing:15.6pt,justify:false)
 set par.line(numbering:"1",number-align:left,number-margin:left)
 B(T(meta.title,w:"bold"),below:15.6pt,sticky:true)
 if authors.len()>0{
   B(authors.map(a=>{
     let ids=units(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
     [#a.name#if keys.len()>1 and ids.len()>0{super(ids.join(","))}]
   }).join([, ]),below:15.6pt)
   for (i,k) in keys.enumerate(){
      B([#if keys.len()>1{super(str(i+1));h(.3em)}#addr(k)],below:15.6pt)
   }
   for a in authors{
     let m=a.at("email",default:"")
     let o=a.at("orcid",default:"")
     let address=a.at("address",default:"")
     let details=()
     if ok(address) and not units(a).any(u=>address in (u.name,u.at("name_en",default:""))){details.push([Address: #address])}
     if ok(m){details.push([Email: #mail(m)])}
     if ok(o){details.push([ORCID: #orcid(o)])}
     if details.len()>0{
       B([#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}: #details.join([; ])],below:15.6pt)
     }
   }
 }
 let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
 if ok(s("abstract")){B(T([#strong[Abstract] #s("abstract")]),below:15.6pt)}
 if kw.len()>0{B([#strong[Keywords:] #kw.join("; ")],below:15.6pt)}
 let back(c)=B(T(c,w:"bold"),above:15.6pt,below:15.6pt,sticky:true)
 if ok(s("notation")){back([Notation]);s("notation")}
 set heading(numbering:"1.1.")
 let ap=state("engtrans-appendix",none)
 let number(loc)=context{
    let anchor=ap.at(loc)
    let hs=heading.where(level:1).before(loc,inclusive:true)
    let heads=query(if anchor==none{hs}else{hs.after(anchor)}).filter(x=>x.numbering!=none)
    let start=if heads.len()>0{heads.last().location()}else{anchor}
    let es=math.equation.where(block:true).before(loc,inclusive:true)
    let k=calc.max(1,query(if start==none{es}else{es.after(start)}).filter(x=>x.has("label")).len())
    let h=counter(heading).at(loc).at(0,default:0)
    if anchor!=none{numbering("(A.1)",if h==0{1}else{h},k)}
    else if h==0{numbering("(1)",k)}
    else{numbering("(1.1)",h,k)}
 }
 show heading:it=>context{
   let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.4em)]}
   B(T(n+it.body,w:"bold"),above:25.6pt,below:15.6pt,sticky:true)
 }
 show figure.where(kind:image):set figure(supplement:[Fig.])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure:set block(above:10pt,below:10pt)
 show figure.caption:it=>context{
   let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())). #h(.2em)]}
   align(center,T(n+it.body))
 }
 set figure(gap:6pt)
 set table(inset:4pt,align:center,stroke:.5pt)
 show table.header:set text(weight:"bold")
 set math.equation(numbering:k=>context{number(here())},number-align:left)
 show math.equation.where(block:true):it=>block(above:6pt,below:6pt,if it.has("label"){it}else{align(center,math.equation(it.body,block:false,numbering:none))})
 show ref:it=>if it.element!=none and it.element.func()==math.equation and it.element.numbering!=none{
   let e=it.element
   link(e.location(),number(e.location()))
 }else{it}
 if ok(s("body")){set par(spacing:21.6pt);s("body")}
 if ok(s("appendix")){
   context ap.update(here())
   counter(heading).update(0)
   set heading(numbering:"A.1.")
   back([Appendix])
   {set par(spacing:21.6pt);s("appendix")}
 }
 if named and (ok(s("acknowledgements")) or ok(p("funding"))){
   back([Acknowledgements])
   if ok(s("acknowledgements")){s("acknowledgements")}
   if ok(p("funding")){B(p("funding"))}
 }
 back([Declaration of Conflicting Interest])
 let statement=if named{s("declaration")}else{s("declaration-blind")}
 if ok(statement){statement}
 let bib=slots.at("bib_entries",default:())
 if ok(s("bibliography")){
   back([References])
   {set par(first-line-indent:0pt,leading:15.6pt,spacing:0pt);slots.at("bib_manual",default:none)}
   if bib.len()>0{oni-bib-default(mode:"grid",entries:bib,hanging-indent:22pt,leading:15.6pt,entry-spacing:0pt)}
 }
}
