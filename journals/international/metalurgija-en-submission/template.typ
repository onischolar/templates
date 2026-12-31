#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_use: meta.at("ai_use_blind", default: "")) } else { meta }
 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(v)=v not in (none,"",[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let T(c,z:10pt,w:"regular",sty:"normal")=text(c,font:("Palatino Linotype",)+latin-serif,size:z,top-edge:z,bottom-edge:0pt,weight:w,style:sty,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let mail(v)=link("mailto:"+v,v.replace(regex("[@._+/-]"),u=>u.text+str(sym.zws)))
 let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
 let all=authors.map(units).flatten()
 let keys=all.map(u=>u.name).dedup()
 let addr(k)={let u=all.find(x=>x.name==k and ok(x.at("name_en",default:"")));if u==none{k}else{u.name_en}}
 let contacts=authors.filter(a=>a.at("corresponding",default:false))
 let pg-head=context{
   let first=counter(page).get().first()==1
   let rule=line(length:100%,stroke:.5pt)
   if first{
      B(move(dy:2.8pt,pad(left:75.8pt,T([Metalurgija/Metallurgy],z:16pt,w:"bold",sty:"italic"))))
   }else{
      move(dy:-3.5pt,{B(T([Metalurgija / Metallurgy],z:8pt,sty:"italic"),below:4pt);rule})
   }
 }
 let page-no=context{
   let n=counter(page).get().first()
   move(dy:if n==1{.6pt}else{-1.8pt},block(width:100%,align(center,T(str(n)))))
 }
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:54pt,y:72pt),header:pg-head,header-ascent:21pt,footer:page-no,footer-descent:18.5pt)
 set text(font:("Palatino Linotype",)+latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
 set par(leading:4pt,spacing:4pt,justify:true)
 context{
   if counter(page).get().first()==1{
      v(24pt)
      line(length:100%,stroke:.65pt)
      v(8.8pt)
   }
 }
 B({set par(leading:3pt,spacing:3pt,justify:false);T(meta.title,z:18pt,w:"bold")},below:12pt,sticky:true)
 if authors.len()>0{
   B({set par(leading:3pt,spacing:3pt,justify:false);T(authors.map(a=>{
     let ids=units(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
     [#a.name#if keys.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){text("*")}]
   }).join([, ]),w:"bold")},below:18pt,sticky:true)
   if keys.len()>0 or contacts.len()>0{
    pad(left:127.6pt,{
      set text(size:8pt,top-edge:8pt)
      set par(leading:2pt,spacing:2pt,justify:false)
      for (i,k) in keys.enumerate(){
        B(grid(columns:(9.9pt,1fr),if keys.len()>1{super(str(i+1))}else{[]},addr(k)),below:2pt)
      }
      for a in contacts{
        let em=a.at("email",default:"")
        B(grid(columns:(9.9pt,1fr),text("*"),[Correspondence: #a.name#if ok(em){[; #mail(em)]}]),below:2pt)
      }
      if ok(p("correspondence_note")){B(pad(left:9.9pt,p("correspondence_note")))}
    })
   }
 }
 else if named and ok(p("correspondence_note")) {
   pad(left:127.6pt,{
     set text(size:8pt,top-edge:8pt)
     set par(leading:2pt,spacing:2pt,justify:false)
     B(pad(left:9.9pt,p("correspondence_note")))
   })
 }
 let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
 if ok(s("abstract")) or kw.len()>0{
   B(pad(left:127.6pt,{
     if ok(s("abstract")){[ #strong[Abstract:] #s("abstract")]}
     if kw.len()>0{B([#strong[Keywords:] #kw.join("; ")],above:12pt)}
   }),above:12pt,below:28pt)
 }
 set heading(numbering:"1.1.")
 show heading:it=>context{
   let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.25em)]}
   B(T(n+it.body,z:if it.level==1{12pt}else{10pt},w:if it.level==1{"bold"}else{"regular"},sty:if it.level==2{"italic"}else{"normal"}),above:if it.level==1{12pt}else{3pt},below:3pt,sticky:true)
 }
 let back(c)=B(T(c,z:12pt,w:"bold"),above:12pt,below:3pt,sticky:true)
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:table):set align(left)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure:set block(above:9pt,below:9pt)
 show figure.caption:it=>context{
   let n=if it.numbering==none{[]}else{[#strong[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())).] #h(.15em)]}
   if it.kind==table{pad(left:21.25pt,T(n+it.body,z:9pt))}
   else{align(center,T(n+it.body,z:9pt))}
 }
 set figure(gap:6pt)
 set table(inset:3pt,align:center,stroke:(top:.45pt,bottom:.45pt,left:none,right:none))
 show table.header:set text(weight:"bold")
 show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
 set list(indent:0pt,body-indent:17pt,spacing:4pt)
 set enum(indent:0pt,body-indent:13pt,spacing:4pt)
 set math.equation(numbering:"(1)",number-align:right,supplement:none)
 show math.equation.where(block:true):it=>block(width:100%,above:6pt,below:6pt,it)
 show ref:it=>if it.element!=none and it.element.func()==math.equation and it.element.numbering!=none{
   let e=it.element
   link(e.location(),[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
 }else{it}
 if ok(s("body")){{set par(first-line-indent:(amount:21.25pt,all:true));s("body")}}
 if named and (ok(s("acknowledgements")) or ok(p("funding"))){B(T([#strong[Acknowledgments:] #if ok(s("acknowledgements")){s("acknowledgements")}#if ok(p("funding")){linebreak();p("funding")}],z:9pt),above:24pt,below:6pt)}
 if named and ok(s("declaration")){B(T(s("declaration"),z:9pt),above:12pt)}
 if ok(p("ai_use")){B(T([#strong[AI assistance:] #p("ai_use")],z:9pt),above:12pt)}
 let bib=slots.at("bib_entries",default:())
 if slots.bibliography not in (none,[]){
   back([References])
   set text(size:9pt,top-edge:9pt)
   render-bib(slots.at("bib_manual",default:none),hanging-indent:25.5pt,leading:5pt,entry-spacing:0pt);if bib.len()>0{oni-bib-default(mode:"grid",entries:bib,hanging-indent:25.5pt,leading:5pt,entry-spacing:0pt)}
 }
 if ok(s("appendix")){pagebreak(weak:true);back([Appendix]);s("appendix")}
}
