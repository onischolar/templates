
#import "/__oni__/prelude.typ": latin-serif, zh-serif, zh-sans, zh-kai
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let g(k,d:"")=meta.at(k,default:d)
 let s(k)=slots.at(k,default:[])
 let ok(v)=v not in ("",none,[],())
 let named=g("is_blind")!=true
 let aa=if named{g("authors",d:())}else{()}
 let u(a)=a.at("affiliation_list",default:()).filter(x=>ok(x.name))
 let units=aa.map(u).flatten()
 let keys=units.map(x=>x.name).dedup()
 let n(a,zh:false)={
   let raw=a.at("name",default:"")
   let e=a.at("name_en",default:"")
   if zh or not ok(e){raw}else{e}
 }
 let addr(k,zh:false)={
   let item=units.find(x=>x.name==k and ok(x.at("name_en",default:"")))
   if zh or item==none{k}else{item.name_en}
 }
 let marks(a)=u(a).map(x=>str(keys.position(k=>k==x.name)+1)).dedup().join(",") + if a.at("corresponding",default:false)==true{"*"}else{""}
 let dec(c,z:10.5pt)=text(c,size:z,top-edge:z,bottom-edge:0pt)
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let Z(k,v,z:10.5pt)=B({
   set par(leading:16pt-z,spacing:16pt-z,first-line-indent:0pt)
   dec([#h(21.1pt)#strong(k)#v],z:z)
 },below:5.5pt)
 let H(c,a:14.55pt)=B(c,above:a,below:10.05pt,sticky:true)
 let authors(zh:false)=aa.map(a=>[#n(a,zh:zh)#if ok(marks(a)){super(marks(a))}]).join(if zh{[，]}else{[, ]})
 let address-body(zh:false)={
   set text(font:if zh{zh-serif+latin-serif}else{latin-serif},size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(leading:4pt,spacing:4pt,justify:false)
   for (i,k) in keys.enumerate(){
     B([#str(i+1) #addr(k,zh:zh)],below:4pt)
   }
 }
 let title=g("title")
 let lead=4.05pt
 set document(title:title,author:aa.map(n))
 set page(paper:"a4",margin:(x:53.85pt,y:70.9pt))
 set text(font:latin-serif,size:10.5pt,lang:"en",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:10.5pt,all:true))
 if ok(g("paper_type")){B([#h(18pt)#g("paper_type")],below:7pt)}
 if ok(title){
   B(align(center,{
     set par(first-line-indent:0pt,leading:13.1pt,spacing:13.1pt,justify:false)
     dec(title,z:16pt)
   }),below:17.9pt,sticky:true)
 }
 let fund=if named{g("funding")}else{""}
 let corr=aa.filter(a=>a.at("corresponding",default:false)==true and ok(a.at("email",default:"")))
 if aa.len()>0{
   B(align(center,{
     set par(first-line-indent:0pt,leading:5.8pt,spacing:5.8pt,justify:false)
     dec(authors(),z:12pt)
     if ok(fund) or corr.len()>0{
       footnote(numbering:_=>[],{
         set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
         set par(first-line-indent:0pt,leading:1.1pt,spacing:1.1pt,justify:false)
         if ok(fund){B(fund)}
         for a in corr{
           let e=a.email
           B([\*Corresponding author: #n(a), email: #link("mailto:"+e,e.replace(regex("[@._+-]"),x=>x.text+str(sym.zws)))])
         }
       })
     }
   }),below:8.7pt,sticky:true)
   align(center,address-body())
   if ok(fund) or corr.len()>0{counter(footnote).update(0)}
 }
 if ok(s("abstract")){v(20pt);Z([Abstract: ],s("abstract"))}
 let kw=g("keywords_list",d:()).filter(ok)
 if kw.len()>0{Z([Keywords: ],kw.join("; "))}
 set heading(numbering:(..c)=>{
   let p=c.pos()
   ( (str(p.first()-1),)+p.slice(1).map(str) ).join(".")
 })
 show heading:set block(above:0pt,below:0pt)
 show heading:it=>{
   let m=if it.numbering==none{[]}else{context [#counter(heading).display(it.numbering) #h(2pt)]}
   block(width:100%,above:if it.level==1{23.5pt}else{4.05pt},below:0pt,sticky:true,dec(m+it.body))
 }
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Fig.])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:it=>context{
   align(center,dec([
     #if it.numbering!=none{[#it.supplement #numbering(it.numbering,..it.counter.at(it.location()))#h(6pt)]}#it.body
   ],z:9pt))
 }
 set table(inset:4pt,align:center,stroke:none)
 show table.cell:set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 set table(stroke:(x,y)=>if y==0{(top:1pt,bottom:.5pt)}else{(bottom:.5pt)})
 show figure:set block(above:8pt,below:8pt)
 set figure(gap:5pt)
 set math.equation(numbering:"(1)",number-align:right)
 if ok(s("body")){s("body")}
 if named and ok(s("acknowledgements")){H([Acknowledgements]);s("acknowledgements")}
 if ok(g("additional_information")) or (named and ok(s("declaration"))){
   H([Additional information])
   if ok(g("additional_information")){g("additional_information")}
   if named and ok(s("declaration")){s("declaration")}
 }
 if ok(s("appendix")){H([Appendices]);s("appendix")}
 if slots.bibliography not in (none,[],[ ]){
   H([References])
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   {
     slots.at("bib_manual", default: none)
     if slots.bib_entries.len()>0 {
       oni-bib-default(mode:"grid",entries:slots.bib_entries,hanging-indent:20.9pt,leading:4pt,entry-spacing:4pt)
     }
   }
 }
 if (g("title_zh"),g("abstract_zh"),g("keywords_zh"),g("clc")).any(ok){
   set text(font:zh-serif+latin-serif,lang:"zh",size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(leading:5.5pt,spacing:5.5pt,justify:false,first-line-indent:0pt)
   B({
     if ok(g("title_zh")){B(align(center,text(g("title_zh"),font:zh-sans+latin-serif,size:18pt,weight:"bold")),below:7pt,sticky:true)}
     if aa.len()>0{
       B(align(center,text(authors(zh:true),font:zh-kai+latin-serif,size:12pt)),below:5pt,sticky:true)
       align(center,address-body(zh:true))
     }
   },above:19pt,below:6pt)
   if ok(g("abstract_zh")){Z([摘要：],g("abstract_zh"),z:9pt)}
   if ok(g("keywords_zh")){Z([关键词：],g("keywords_zh"),z:9pt)}
   if ok(g("clc")){Z([中图分类号：],g("clc"),z:9pt)}
 }
}
