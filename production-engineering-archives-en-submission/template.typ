#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    if it.placement == none {
      set block(above: 5pt, below: 6pt);it
    } else {
      set place(clearance: calc.max(6pt, place.clearance.to-absolute()))
      it
    }
  }
 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(x)=x not in ("",none,[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let F=latin-serif.filter(f=>f=="Caladea")+latin-serif
 let T(c,z:11pt,w:"regular",style:"normal")=text(c,font:F,size:z,weight:w,style:style,top-edge:z,bottom-edge:0pt,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let J=[Production Engineering Archives]
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:20mm,top:22mm,bottom:15mm),header-ascent:0pt,footer-descent:13.13pt,
  header:context{
   if counter(page).get().first()>1{
    let lead=if named and authors.len()>0{[#authors.first().name#if authors.len()>1{[ et al.]} / ]}else{[]}
    set par(leading:2pt,spacing:2pt,justify:false)
    move(dy:-6.71pt,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:5.25pt),align(center,T(lead+J,z:8.5pt,style:"italic"))))
   }
  },
  footer:context{align(center,T(str(counter(page).get().first()),z:9pt))})
 set text(font:F,size:11pt,lang:"en",top-edge:11pt,bottom-edge:0pt)
 set par(leading:4.46pt,spacing:4.46pt,justify:true)
 let labels(n)=T(str(n),z:7pt)
 v(-19.84pt)
 line(length:100%,stroke:.75pt)
 v(5pt)
 align(center,T(smallcaps(J),z:20pt,w:"bold",style:"italic"))
 v(8pt)
 grid(columns:(1fr,1fr),row-gutter:2pt,
  T([ISSN 2353-5156 (print)],z:8pt),align(right,T([Exist since 4#super[th] quarter 2013],z:8pt)),
  T([ISSN 2353-7779 (online)],z:8pt),align(right,T([Available online at #link("https://pea-journal.eu")],z:8pt)))
 v(4pt)
 line(length:100%,stroke:2pt)
 v(6pt)
 set par.line(numbering:labels,number-margin:left,number-clearance:18pt,numbering-scope:"document")
 if ok(p("article_type")){B(T(p("article_type"),z:9.5pt,style:"italic"),below:3.1pt,sticky:true)}
 B({set par(leading:4.56pt,spacing:4.56pt,justify:false);T(meta.title,z:20pt,w:"bold")},above:2pt,below:7.5pt,sticky:true)
 if authors.len()>0{
  let u(a)=a.at("affiliation_list",default:()).filter(x=>ok(x.name))
  let all=authors.map(u).flatten()
  let keys=all.map(v=>v.name).dedup()
  let num(k)=str(keys.position(v=>v==k)+1)
  let addr(k)={let v=all.find(x=>x.name==k and ok(x.at("name_en",default:"")));if v==none{k}else{v.name_en}}
  let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let names=authors.map(a=>{
   let marks=u(a).map(x=>x.name).dedup().map(num)+(if a.at("corresponding",default:false){("*",)}else{()})
   let id=a.at("orcid",default:"")
   [#a.name#if marks.len()>0{super(marks.join(","))}#if ok(id){
     let url=if id.starts-with("https://orcid.org/"){id}else{"https://orcid.org/"+id}
     if regex("^https://orcid[.]org/[0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9X]$") in url{[ #link(url,T([ORCID],z:7.5pt))]}
    }]
  })
  B(T(names.join(", ",last:" and "),w:"bold"),below:4.5pt)
  for k in keys{B(T([#super(num(k)) #addr(k)],z:9.5pt),below:4pt)}
  for a in authors.filter(v=>v.at("corresponding",default:false) and ok(v.at("email",default:""))){
   B(T([*\* Correspondence:* #mail(a.email)],z:9.5pt),below:4pt)
  }
 }
 if ok(s("abstract")){
  B(T([Abstract],z:10pt,w:"bold"),above:4pt,below:4.7pt,sticky:true)
  {set text(size:10pt,top-edge:10pt);set par(leading:4pt,spacing:4pt);s("abstract")}
 }
 let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
 if kw.len()>0{
  B(T([*Keywords:* #kw.join("; ")],z:10pt),above:8pt,below:4pt)
  line(length:100%,stroke:.5pt)
 }
 let hfmt(c,l)={
  let z=if l==1{13pt}else if l==2{12pt}else{11pt}
  B(block(inset:(left:if l==1{0pt}else if l==2{5mm}else{10mm}),T(c,z:z,w:"bold",style:if l>=3{"italic"}else{"normal"})),above:if l==1{7pt}else{5pt},below:if l==1{3pt}else{2.5pt},sticky:true)
 }
 set heading(numbering:"1.1.")
 show heading:it=>context{
  let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) ]}
  hfmt(n+it.body,it.level)
 }
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context{
  let n=if it.numbering==none{[]}else{[#strong([#it.supplement #numbering(it.numbering,..it.counter.at(it.location())).]) ]}
  block(width:100%,sticky:it.kind==table,align(left,T(n+it.body,z:10pt)))
 }
 set figure(gap:6pt)
 show table:set text(size:10pt,top-edge:10pt)
 set table(inset:3.25pt,stroke:(x,y)=>if y==0{(bottom:.5pt)}else{none})
 show table:it=>block(stroke:(top:1pt,bottom:1pt),it)
 show list:set text(size:10pt,top-edge:10pt)
 show enum:set text(size:10pt,top-edge:10pt)
 set math.equation(numbering:"(1)",number-align:right,supplement:[Equation])
 show ref:it=>if it.element!=none and it.element.func()==math.equation and it.element.numbering!=none{
  let el=it.element
  link(el.location(),[Equation #numbering(el.numbering,..counter(math.equation).at(el.location()))])
 }else{it}
 if ok(s("body")){{set par(first-line-indent:(amount:7.5mm,all:true));s("body")}}
 let statements=((p("contributions"),[Author Contributions]),(p("funding"),[Funding]),
  (if named{p("conflicts")}else{p("conflicts_blind")},[Conflicts of Interest]),
  (if named{p("availability")}else{p("availability_blind")},[Data Availability]),
  (if named{s("acknowledgements")}else{none},[Acknowledgements]),
  (if named{p("ethics")}else{p("ethics_blind")},[Ethics and Consent]),
  (if named{p("ai_use")}else{p("ai_use_blind")},[AI Disclosure]),
  (if named{p("supplements")}else{p("supplements_blind")},[Supplementary Materials]))
 if statements.any(v=>ok(v.first())){
  hfmt([Declarations],1)
  for (x,l) in statements{if ok(x){B(T([#strong(l): #x],z:10pt),below:3pt)}}
 }
 if ok(p("abbreviations")){hfmt([Abbreviations],1);T(p("abbreviations"),z:10pt)}
 if ok(s("appendix")){
  set heading(numbering:(..n)=>{
   let v=n.pos()
   if v.len()==1{[Appendix #numbering("A",v.first()).]}else{numbering("A.1.",..v)}
  })
  counter(heading).update(0)
  s("appendix")
 }
 let bib=slots.at("bib_entries",default:())
 if slots.at("bibliography",default:none) not in (none,[],[ ]) {
  hfmt([References],1)
  set text(size:9pt,top-edge:9pt)
  {render-bib((slots.at("bib_manual", default: none)),hanging-indent:14.2pt,leading:2.6pt,entry-spacing:2.6pt);if bib.len()>0{oni-bib-default(mode:"hanging",entries:bib,hanging-indent:14.2pt,leading:2.6pt,entry-spacing:2.6pt)}}
 }
}
