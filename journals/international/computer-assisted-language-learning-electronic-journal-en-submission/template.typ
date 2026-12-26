#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let p(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let orange=rgb("#ed7d31")
 let blue=rgb("#4472c4")
 let B(c,width:100%,above:0pt,below:0pt,sticky:false)=block(width:width,above:above,below:below,sticky:sticky,c)
 let H(c,z:13pt,ink:orange,style:"normal",weight:"bold")=B(text(c,size:z,fill:ink,weight:weight,style:style,top-edge:z,bottom-edge:0pt),above:6pt,below:6pt,sticky:true)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(top:79.4pt,bottom:79.4pt,x:70.9pt),header-ascent:27.1pt,footer-descent:13.7pt,
  header:context{
   let n=counter(page).get().first()
   set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
   if n==1{
    move(dy:5.3pt,{
     B(grid(columns:(99.2pt,1fr),[CALL-EJ],[Computer-Assisted Language Learning Electronic Journal]),below:4.3pt)
     line(length:100%,stroke:.75pt)
    })
   }
   else if calc.rem(n,2)==0 {
    B([#text("https://callej.org") #h(1fr) #if named and ok(p("short_author")){p("short_author")}#h(1fr)])
   }else{[E-ISSN: 2187-9036 #h(1fr) CALL-EJ]}
  },
  footer:context{
   let n=counter(page).get().first()
   if n>1{align(center,text(str(n),font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt))}
  })
 set text(font:zh-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(leading:3.6pt,spacing:9.6pt,justify:true,first-line-indent:0pt)
 v(11.7pt)
 B(align(center,text(meta.title,size:13pt,weight:"bold",fill:orange,top-edge:13pt,bottom-edge:0pt)),below:13.6pt,sticky:true)
 if authors.len()>0 {
  let units(a)=a.at("affiliation_list",default:()).filter(v=>ok(v.name))
  let all=authors.map(units).flatten()
  let names=all.map(v=>v.name).dedup()
  let addr(n)={
   let a=all.find(x=>x.name==n and ok(x.at("name_en",default:"")))
   if a==none{n}else{a.name_en}
  }
  let corr(a)=a.at("corresponding",default:false)
  B(align(center,authors.map(a=>{
   let ns=units(a).map(x=>x.name).dedup().map(n=>str(names.position(x=>x==n)+1))
   [#a.name#if ns.len()>0 or corr(a){super(ns.join(",")+if corr(a){"*"}else{""})}]
  }).join(", ")),below:20.7pt,sticky:true)
  {
   set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
   set par(leading:1pt,spacing:1pt,justify:false)
   for n in names{B([#super(str(names.position(v=>v==n)+1)) #addr(n)],below:5pt)}
   for a in authors.filter(a=>corr(a) and ok(a.at("email",default:""))){
    B([\*Corresponding author’s email: #link("mailto:"+a.email,a.email)],below:5pt)
   }
   for a in authors.filter(a=>ok(a.at("orcid",default:""))){
    let id=a.orcid
    B([#if corr(a){[\*]}ORCID: #link(if id.starts-with("https://orcid.org/"){id}else{"https://orcid.org/"+id},id)],below:5pt)
   }
  }
 }
 let kw=meta.at("keywords_list",default:())
 if ok(s("abstract")) or kw.len()>0 {
  B(width:100%,{
   let abstract-head=align(center,text([ABSTRACT],fill:orange,weight:"bold"))
   table(columns:(118.4pt,1fr,11.1pt),inset:(x:5.4pt,y:3.5pt),stroke:none,
    table.hline(y:0,stroke:.5pt),
    [],if ok(s("abstract")){abstract-head}else{[]},[],
    table.hline(y:1,stroke:1pt),
    table.cell(align:bottom+left,inset:(left:0.3pt,right:5.4pt,top:3.5pt,bottom:9.5pt),{
     set par(leading:1.8pt,spacing:1.8pt,justify:false)
     if kw.len()>0{[#text([Keywords],fill:orange,weight:"bold"): #kw.join(", ")]}
    }),
    table.cell(inset:(left:5.4pt,right:5.4pt,top:3.5pt,bottom:9.5pt),{
     set par(leading:1.8pt,spacing:1.8pt,justify:true)
     if ok(s("abstract")){s("abstract")}
    }),[],
    table.hline(y:2,stroke:1pt),
   )
  },above:9pt,below:12pt)
 }
 set heading(numbering:none)
 show heading:it=>if it.depth==1{H(it.body)}else{
  H(it.body,z:12pt,ink:blue,style:"italic",weight:"regular")
 }
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context{
  let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())).]}
  B([#strong(n)#linebreak()#emph(it.body)],below:6pt)
 }
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table.header:set text(weight:"bold")
 show table.cell:set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
 show table.cell:set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
 if ok(s("body")){s("body")}
 let ack=if named{s("acknowledgements")}else{p("blind_ack")}
 if ok(ack){H([Acknowledgments]);B(ack)}
 let bib=slots.at("bib_entries",default:())
 if bib.len()>0 or slots.at("bibliography",default:none) not in (none,[],[ ]){H([References]);{set par(first-line-indent:0pt,hanging-indent:24pt,leading:3.6pt,spacing:9.6pt);slots.at("bib_manual",default:none)};if bib.len()>0{oni-bib-default(mode:"hanging",entries:bib,hanging-indent:24pt,leading:3.6pt,entry-spacing:9.6pt)}}
 if ok(s("appendix")){H([Appendix]);s("appendix")}
 if named and ok(p("author_biodata")){H([Biodata]);B(emph(p("author_biodata")))}
}
