
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let g(k,d:"")=meta.at(k,default:d)
 let s(k)=slots.at(k,default:[])
 let ok(v)=v not in ("",none,[],())
 let private=g("is_blind")==true
 let authors=if private{()}else{g("authors",d:())}
 let nm(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.at("name",default:"")}
 let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
 let all=authors.map(units).flatten()
 let names=all.map(u=>u.name).dedup()
 let addr(k)={
   let u=all.find(i=>i.name==k and ok(i.at("name_en",default:"")))
   if u==none{k}else{u.name_en}
 }
 let ids(a)=units(a).map(u=>names.position(k=>k==u.name)).dedup().map(i=>numbering("a",i+1))
 let email(a)=a.at("email",default:"")
 let mail(e)=link("mailto:"+e,e.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
 let T(t,z:14pt,w:"regular",style:"normal")=text(font:latin-serif,size:z,top-edge:z,bottom-edge:0pt,weight:w,style:style,t)
 let line=4.5pt
 let body-p=(leading:line,spacing:line,justify:true)
 let head(t,above:18.5pt,below:line)=block(width:100%,above:above,below:below,sticky:true,T(t,w:"bold"))
 let title=g("title")
 let run=if ok(g("running_title")){g("running_title")}else{title}
 set document(title:title)
 set text(font:latin-serif,size:14pt,top-edge:14pt,bottom-edge:0pt,lang:"en")
 set par(..body-p)
 set page(paper:"a4",margin:25.4mm,header-ascent:8.6mm,footer-descent:8mm,
   header:context {
     let n=counter(page).get().first()
     if n>1 {
       block(width:100%,stroke:(bottom:.7pt+rgb("#c00000")),inset:(bottom:3pt),{
         if calc.odd(n){align(left,T([Journal of Sinology],z:10pt,w:"bold",style:"italic"))}
         else if ok(run){align(right,block(width:96%,{set par(leading:1.5pt,spacing:1.5pt);T(upper(run),z:10pt,w:"bold")}))}
       })
     }
   },footer:context align(right,T(str(counter(page).get().first()),z:10pt)))
 set footnote(numbering:"1")
 show footnote.entry:set text(size:10pt,top-edge:10pt)
 show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
 if ok(title){
   block(width:100%,below:18pt,sticky:true,
    stroke:(top:.65pt+rgb("#c00000"),bottom:2.3pt+rgb("#c00000")),inset:(top:5pt,bottom:7pt),
    align(center,{
      block(below:9pt,T([Journal of Sinology],z:14pt,w:"bold",style:"italic"))
      T([ISSN (Online): 2822-0781],z:14pt,w:"bold",style:"italic")
    }))
   block(width:100%,below:19pt,sticky:true,{
     set text(hyphenate:false)
     T(upper(title),z:18pt,w:"bold")
   })
 }
 if authors.len()>0{
   block(width:100%,below:3pt,{
     set par(leading:1.8pt,spacing:1.8pt)
     T(authors.map(a=>{
       let mark=ids(a)
       let e=email(a)
       [#nm(a)#if mark.len()>0{super(mark.join(","))}#if a.at("corresponding",default:false) and ok(e){footnote([Corresponding author. #linebreak() E-mail address: #mail(e)])}]
     }).join([, ]),z:12pt)
   })
   for (i,k) in names.enumerate(){
     block(width:100%,above:1.5pt,below:1.5pt,{set par(leading:1.5pt,spacing:1.5pt);T([#super(numbering("a",i+1)) #addr(k)],z:10pt,style:"italic")})
   }
 }
 let kw=g("keywords_list",d:()).filter(k=>ok(k))
 if ok(s("abstract")) or kw.len()>0 {
   block(width:100%,above:12pt,below:9pt,stroke:(top:.55pt,bottom:.55pt),inset:(top:4pt,bottom:4pt),{
     set text(size:10pt,top-edge:10pt)
     set par(leading:1.5pt,spacing:1.5pt)
     grid(columns:(135pt,1fr),column-gutter:8.75pt,align:(bottom+left,top+left),
       if kw.len()>0{[#strong[Keywords:] #kw.join("; ")]},
       if ok(s("abstract")){
         block(width:100%,below:3pt,sticky:true,stroke:(bottom:.35pt),inset:(bottom:3pt),strong[ABSTRACT])
         s("abstract")
       })
   })
   if ok(s("body")){pagebreak(weak:true)}
 }
 set heading(numbering:(..n)=>{
   let q=n.pos()
   let v=q.map(str).join(".")
   if q.len()<=2{v+"."}else{v}
 })
 show heading:it=>context {
   let tag=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.2em)]}
   head(tag+it.body,above:if it.level==1{18.5pt}else{line})
 }
 set figure(gap:5pt)
 show figure:set block(above:8pt,below:8pt)
 show figure.where(kind:image):set figure(supplement:[Fig.])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set align(left)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context {
    set par(first-line-indent:0pt,justify:false)
    let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())): #h(.2em)]}
    let v=T(n+it.body,z:12pt)
    if it.kind==table{align(left,v)}else{align(center,v)}
 }
 set table(inset:4pt,stroke:(x,y)=>if y==0{(top:.6pt,bottom:.5pt,left:none,right:none)}else{none})
 show figure.where(kind:table):set text(size:12pt,top-edge:12pt)
 show figure.where(kind:table):set par(leading:3.9pt,spacing:3.9pt)
 show table:it=>block(width:auto,stroke:(bottom:.6pt),it)
 if ok(s("body")){{set par(first-line-indent:(amount:1.15cm,all:true));s("body")}}
 let ai=if private{g("blind_ai_statement")}else{g("ai_statement")}
 if ok(ai){head([Declaration of Generative AI and AI-assisted technologies in the writing process]);block(width:100%,{set par(first-line-indent:(amount:1.15cm,all:true));ai})}
 if not private and ok(s("acknowledgements")){head([Acknowledgment]);s("acknowledgements")}
 let bib=slots.at("bib_entries",default:())
 if slots.bibliography not in (none,[]){head([Reference]);render-bib(slots.at("bib_manual", default: none),hanging-indent:42.55pt,leading:line,entry-spacing:0pt);if bib.len()>0{oni-bib-default(mode:"grid",entries:bib,hanging-indent:42.55pt,leading:line,entry-spacing:0pt)}}
 if ok(s("appendix")){head([Appendix]);s("appendix")}
}
