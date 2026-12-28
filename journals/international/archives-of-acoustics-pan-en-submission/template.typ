#import "/__oni__/prelude.typ": latin-serif, latin-sans
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let g(k,d:"")=meta.at(k,default:d)
 let s(k)=slots.at(k,default:[])
 let ok(v)=v not in ("",none,[],())
 let blind=g("is_blind")==true
 let authors=if blind{()}else{g("authors",d:())}
 let name(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.at("name",default:"")}
 let own(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
 let pool=authors.map(own).flatten()
 let keys=pool.map(u=>u.name).dedup()
 let addr(k)={let u=pool.find(u=>u.name==k and ok(u.at("name_en",default:"")));if u==none{k}else{u.name_en}}
 let units(a)=own(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
 let email(a)=a.at("email",default:"")
 let corr(a)=a.at("corresponding",default:false)==true
 let wrap(v)=v.replace(regex("[@._+/-]"),m=>m.text+str(sym.zws))
 let mail(v)=link("mailto:"+v,wrap(v))
 let orcid(v)={
   let u=if v.starts-with("https://orcid.org/"){v}else if v.starts-with("http://orcid.org/"){"https://"+v.slice(7)}else{"https://orcid.org/"+v}
   if u.match(regex("^https://orcid[.]org/[0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9Xx]$"))!=none{link(u,wrap(u))}
 }
 let T(c,z:12pt,w:"regular",sty:"normal",font:latin-serif)=text(c,font:font,size:z,top-edge:z,bottom-edge:0pt,weight:w,style:sty,lang:"en")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let title=g("title")
 set document(title:title,author:authors.map(name))
 set page(paper:"a4",margin:25mm,header-ascent:8.8mm,footer-descent:2.9mm,
   header:align(right,T([Archives of Acoustics],z:11pt,sty:"italic",font:latin-sans)),
   footer:context align(center,T(str(counter(page).get().first()),z:11pt,font:latin-sans)))
 set text(size:12pt,font:latin-serif,top-edge:12pt,bottom-edge:0pt,lang:"en")
 set par(leading:15.6pt,spacing:27.6pt,justify:true)
 set par.line(numbering:n=>T(str(n),z:11pt,font:latin-sans),number-align:right,number-margin:left,number-clearance:14pt)
 if ok(title){B(align(center,T(title,z:14pt,w:"bold")),below:18.3pt,sticky:true)}
 if authors.len()>0{
   B(align(center,{
     set par(leading:15.6pt,spacing:15.6pt)
     authors.map(a=>{
       let ix=units(a)+(if corr(a){("*",)}else{()})
       [#name(a)#if ix.len()>0{super(ix.join(","))}]
     }).join([, ])
   }),below:15.6pt)
   for (i,k) in keys.enumerate(){
     B(align(center,T([#super(str(i+1)) #addr(k)],z:11pt)),below:8pt)
   }
   for a in authors{
     let e=email(a)
     let o=a.at("orcid",default:"")
     if (corr(a) and ok(e)) or ok(o){
       B(align(center,{
         set par(leading:5pt,spacing:5pt)
         T([#if corr(a) and ok(e){[#super("*")Corresponding Author e-mail: #mail(e)]}#if corr(a) and ok(e) and ok(o){[; ]}#if ok(o){[#name(a) · ORCID: #orcid(o)]}],z:10pt)
       }),below:8pt)
     }
   }
 }
 let back(t,where:left,weight:"bold")=B(align(where,T(t,w:weight)),above:18pt,below:14pt,sticky:true)
 if ok(s("abstract")){
   B({
     set par(leading:8.7pt,spacing:8.7pt)
     [#strong[Abstract]#linebreak()#s("abstract")]
   },above:12pt,below:10pt)
 }
 let kw=g("keywords_list",d:()).filter(k=>ok(k))
 if kw.len()>0{B([#strong[Keywords:] #kw.join("; ")],below:12pt)}
 if ok(s("notation")){back([Acronyms]);s("notation")}
 set heading(numbering:"1.1.")
 show heading:it=>context{
   let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.24em)]}
   let c=T(n+it.body,w:if it.level==1{"bold"}else{"regular"},sty:if it.level==1{"normal"}else{"italic"})
   B(align(if it.level==1{left}else{center},c),above:27.6pt,below:20.1pt,sticky:true)
 }
 show figure.where(kind:image):set figure(supplement:[Fig.])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure.caption(position:top)
 set figure(gap:5pt)
 show figure:set block(above:10pt,below:10pt)
 show figure.caption:it=>context{
   let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location())). ]}
   align(center,T(n+it.body))
 }
 show figure.where(kind:table):set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
 show figure.where(kind:table):set par(leading:1.5pt,spacing:1.5pt)
 set table(inset:3.5pt,stroke:.5pt,align:center)
 set enum(numbering:"1)")
 set list(marker:[–])
 show enum:set par(leading:3.9pt,spacing:15.9pt)
 show list:set par(leading:3.9pt,spacing:15.9pt)
 set math.equation(numbering:"(1)",number-align:right)
 if ok(s("body")){s("body")}
 if ok(s("appendix")){
   back([Appendix],where:center)
   counter(heading).update(0)
   set heading(numbering:"A.1.",supplement:[Appendix])
   show heading.where(level:1):it=>context{
     let n=if it.numbering==none{[]}else{[Appendix #numbering("A",counter(heading).at(it.location()).first()). ]}
     back(n+it.body,where:center)
   }
   s("appendix")
 }
 let statements=(
   ("funding",[Fundings]),("conflict",[Conflict of interest]),("contributions",[Authors’ contributions]),
   ("ai",[Use of AI tools]),("ethics",[Ethical approval]),("data",[Data availability statement]),
 )
 for (k,label) in statements {
   let val=g(if blind{"anon_"+k}else{k})
   if ok(val){back(label,where:center,weight:"regular");B(val)}
 }
 if not blind and ok(s("acknowledgements")){back([Acknowledgments],where:center,weight:"regular");s("acknowledgements")}
 let bib=slots.at("bib_entries",default:())
 if slots.bibliography not in (none,[],[ ]){
   back([References])
   let listed=if bib.any(e=>e.label!=none){bib}else{bib.sorted(key:e=>e.at("order",default:e.index)).enumerate().map(((i,e))=>(..e,label:[#str(i+1).]))}
   slots.at("bib_manual", default: none)
   oni-bib-default(mode:"grid",entries:listed,hanging-indent:20pt,leading:15.6pt,entry-spacing:27.6pt)
 }
}
