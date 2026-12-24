#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(v)=v not in (none,"",[],[ ])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let T(c,z:12pt,w:"regular",sty:"normal")=text(c,font:latin-serif,size:z,top-edge:z,bottom-edge:0pt,weight:w,style:sty,lang:"en",region:"GB")
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let wrap(v)=v.replace(regex("[@._+/-]"),u=>u.text+str(sym.zws))
 let mail(v)=link("mailto:"+v,wrap(v))
 let orcid(v)={
   let u=if v.starts-with("https://orcid.org/"){v}else if v.starts-with("http://orcid.org/"){"https://"+v.slice(7)}else{"https://orcid.org/"+v}
   if u.match(regex("^https://orcid[.]org/[0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9Xx]$"))!=none{link(u,wrap(u))}
 }
 let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
 let all=authors.map(units).flatten()
 let keys=all.map(u=>u.name).dedup()
 let addr(k)={let u=all.find(x=>x.name==k and ok(x.at("name_en",default:"")));if u==none{k}else{u.name_en}}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm)
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en",region:"GB")
 set par(leading:8.7pt,spacing:8.7pt,justify:false)
 let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
 B(T(meta.title,z:16pt,w:"bold"),below:12pt,sticky:true)
 if ok(p("short_title")){B([Short title: #p("short_title")],below:8.7pt)}
 if authors.len()>0{
   B(authors.map(a=>{
     let ids=units(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
     [#a.name#if keys.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
   }).join([, ]),below:8.7pt)
   for (i,k) in keys.enumerate(){B([#if keys.len()>1{super(str(i+1));h(.3em)}#addr(k)],below:8.7pt)}
   for a in authors{
     let m=a.at("email",default:"")
     let o=a.at("orcid",default:"")
     if ok(m) or ok(o){
       B([#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}#if ok(m){[: #mail(m)]}#if ok(o){[; ORCID: #orcid(o)]}],below:8.7pt)
     }
   }
   if ok(p("submitting_author_note")){B(p("submitting_author_note"),below:8.7pt)}
 }
 let back(c)=B(T(c,z:14pt,w:"bold"),above:12pt,below:6pt,sticky:true)
 if ok(s("abstract")) or kw.len()>0 or ok(p("index_terms")){
   pagebreak(weak:true)
   if ok(s("abstract")){back([Abstract]);s("abstract")}
   if ok(p("index_terms")){B([#strong[Index terms:] #p("index_terms")],above:8.7pt)}
   if kw.len()>0{B([#strong[Keywords:] #kw.join("; ")],above:8.7pt)}
 }
 let hnum(..ns)={
   let a=ns.pos();let n=a.len()
   if n<=2{a.map(str).join(".")}
   else{a.slice(0,2).map(str).join(".")+numbering("a",a.at(2))+(if n>3{"."+a.slice(3).map(str).join(".")}else{""})}
 }
 set heading(numbering:hnum)
 show heading:it=>context{
   let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.3em)]}
   B(T(n+it.body,z:if it.level<=2{14pt}else{12pt},w:if it.level==1{"bold"}else{"regular"},sty:if it.level==1{"normal"}else{"italic"}),above:12pt,below:6pt,sticky:true)
 }
 let tail=state("jess-tail-figures",false)
 let full-cap(it,loc:none)={
   let n=if it.numbering==none{[]}else{[#it.supplement #numbering(it.numbering,..it.counter.at(if loc==none{it.location()}else{loc})). #h(.15em)]}
   T(n+it.body,sty:if it.kind==table{"italic"}else{"normal"})
 }
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure:set block(above:8.7pt,below:8.7pt)
 show figure.caption:it=>context{
   if not (it.kind==image and tail.get()){full-cap(it)}
 }
 set figure(gap:8.7pt)
 set table(inset:4pt,align:center,stroke:(x,y)=>if y==0{(top:1pt,bottom:.45pt,left:none,right:none)}else{none})
 show table:it=>block(width:auto,inset:0pt,stroke:(bottom:1pt),it)
 show table.header:set text(weight:"bold")
 set math.equation(numbering:"(1)",number-align:right,supplement:none)
 show math.equation.where(block:true):set block(above:20.7pt,below:20.7pt)
 show ref:it=>if it.element!=none and it.element.func()==math.equation and it.element.numbering!=none{
   let e=it.element
   link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))
 }else{it}
 if ok(s("body")){{set par(first-line-indent:(amount:1em,all:true));s("body")}}
 if ok(s("appendix")){
   back([Appendix])
   counter(heading).update(0)
   set heading(numbering:"1.1.")
   s("appendix")
 }
 if named and ok(s("acknowledgements")){back([Acknowledgements]);s("acknowledgements")}
 if named and (ok(s("author-statement")) or ok(s("declaration"))){
   back([Author statement])
   if ok(s("author-statement")){s("author-statement")}else{s("declaration")}
 }
 let bib=slots.at("bibliography",default:none)
 if bib not in (none,[],[ ]){
   back([References])
   manual-and-structured-bib(slots,entries:slots.bib_entries,mode:"grid",hanging-indent:18pt,leading:8.7pt,entry-spacing:0pt)
 }
 if ok(s("tables")){pagebreak(weak:true);back([Tables]);s("tables")}
 if ok(s("figure-captions")) or ok(s("figures")){
   pagebreak(weak:true)
   back([Figure captions])
   if ok(s("figure-captions")){s("figure-captions")}
   else{context {
     let entries=query(figure.where(kind:image)).filter(f=>tail.at(f.location()) and f.caption!=none)
     for f in entries{B(full-cap(f.caption,loc:f.location()),below:8.7pt)}
   }}
   if ok(s("figures")){pagebreak(weak:true);tail.update(true);s("figures");tail.update(false)}
 }
 if ok(s("highlights")){back([Research highlights]);s("highlights")}
}
