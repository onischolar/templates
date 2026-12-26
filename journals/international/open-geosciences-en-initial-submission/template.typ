#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let g(k,d:"")=meta.at(k,default:d)
 let s(k)=slots.at(k,default:[])
 let ok(v)=v not in ("",none,[],())
 let named=g("is_blind")!=true
 let authors=if named{g("authors",d:())}else{()}
 let nm(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.at("name",default:"")}
 let own(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
 let all=authors.map(own).flatten()
 let keys=all.map(u=>u.name).dedup()
 let addr(k)={let u=all.find(u=>u.name==k and ok(u.at("name_en",default:"")));if u==none{k}else{u.name_en}}
 let ids(a)=own(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
 let corr(a)=a.at("corresponding",default:false)==true
 let email(a)=a.at("email",default:"")
 let mail(v)=link("mailto:"+v,v.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
 let title=g("title")
 let lead=15.6pt
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let H(t)=B(strong(t),above:43.2pt,below:lead,sticky:true)
 let T(c,z:12pt,w:"regular",sty:"normal")=text(c,size:z,top-edge:z,bottom-edge:0pt,weight:w,style:sty)
 set document(title:title,author:authors.map(nm))
 set page(paper:"a4",margin:25mm,footer-descent:7.4mm,
   footer:context align(center,T(str(counter(page).get().first()),z:12pt)))
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
 set par(leading:lead,spacing:lead,justify:true)
 set par.line(numbering:n=>T(str(n),z:10pt),number-align:right,number-margin:left,number-clearance:14pt)
 if ok(title){B(align(center,{set par(justify:false);T(title,z:16pt,w:"bold")}),below:18pt,sticky:true)}
 if ok(g("running_title")){B(align(center,{set par(justify:false);strong(g("running_title"))}),below:14pt)}
 if authors.len()>0{
   B({
     set par(leading:3pt,spacing:3pt,justify:false)
     T(authors.map(a=>{
       let ix=ids(a)+(if corr(a){("*",)}else{()})
       [#nm(a)#if ix.len()>0{super(ix.join(","))}]
     }).join([, ]),z:10pt,w:"bold")
   },below:6pt)
   for (i,k) in keys.enumerate(){
     B({
       set par(leading:2pt,spacing:2pt,hanging-indent:10pt,justify:false)
       h(5.7pt)
       T([#super(str(i+1)) #h(3.2pt)#addr(k)],z:9pt)
     },below:2pt)
   }
   for a in authors{
     let e=email(a)
     if corr(a) and ok(e){
       B({
         set par(leading:2pt,spacing:2pt,justify:false)
         T([#super("*")Corresponding author: #mail(e)],z:9pt)
       },below:3pt)
     }
   }
 }
 let kw=g("keywords_list",d:()).filter(k=>ok(k))
 if ok(s("abstract")){B([#strong[Abstract:] #s("abstract")],above:16pt,below:lead)}
 if kw.len()>0{B([#strong[Keywords:] #kw.join(", ")],below:lead)}
 set heading(numbering:none)
 show heading:it=>if it.level==1{H(it.body)}else{B(T(it.body,w:"bold",sty:if it.level>2{"italic"}else{"normal"}),above:25.6pt,below:lead,sticky:true)}
 let tails=state("og-end-figures",false)
 let caption(it,at:none)={
   let k=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(if at==none{it.location()}else{at})): ]}
   k+it.body
 }
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>context{
   if not tails.get(){
     align(if it.kind==table{left}else{center},caption(it))
   }
 }
 show figure:set block(above:10pt,below:10pt)
 set figure(gap:6pt)
 set table(inset:4pt,stroke:.5pt,align:center)
 show table.header:set text(weight:"bold")
 set math.equation(numbering:"(1)",number-align:right)
 if ok(s("body")){set par(spacing:lead+6pt);s("body")}
 if ok(s("appendix")){H([Appendix]);{set par(spacing:lead+6pt);s("appendix")}}
 let fields=(
   ("author_contribution",[Author Contributions]),("conflict",[Conflicts of Interest]),("funding",[Funding Statement]),
 )
 for (k,head) in fields{
   let v=g(if named{k}else{"anonymous_"+k})
   if ok(v){H(head);B(v)}
 }
 if named and ok(s("acknowledgements")){H([Acknowledgments]);s("acknowledgements")}
 for (k,head) in (("ethics",[Ethical Approval]),("consent",[Informed Consent]),("data",[Data Availability Statement])){
   let v=g(if named{k}else{"anonymous_"+k})
   if ok(v){H(head);B(v)}
 }
 if named and ok(s("declaration")){H([Author’s Statements]);s("declaration")}
 if slots.bibliography not in (none,[],[ ]){
   H([References])
   {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"grid",entries:slots.bib_entries,hanging-indent:22pt,leading:lead,entry-spacing:lead)}}
 }
 if ok(s("figures")) or ok(s("tables")) or ok(s("figure-captions")){
   H([Figure legends and table captions])
   if ok(s("figure-captions")){s("figure-captions")}
   else{context{
     let q=query(figure).filter(f=>f.kind in (image,table) and f.caption!=none and tails.at(f.location()))
     for k in (image,table){
       for f in q.filter(f=>f.kind==k){
         B(link(f.location(),caption(f.caption,at:f.location())),below:lead)
       }
     }
   }}
   tails.update(true)
   show figure.where(kind:table):it=>{pagebreak(weak:true);it}
   show figure.where(kind:image):it=>{pagebreak(weak:true);it}
   if ok(s("tables")){s("tables")}
   if ok(s("figures")){s("figures")}
   tails.update(false)
 }
 if ok(s("supplementary")){H([Supplemental data]);s("supplementary")}
}
