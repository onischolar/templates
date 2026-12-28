#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let s(k)=slots.at(k,default:none)
 let p(k)=meta.at(k,default:"")
 let ok(v)=v not in (none,"",[],[ ])
 let part = p("manuscript_part")
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let T(c,z:10pt,w:"regular",sty:"normal")=text(c,font:latin-serif,size:z,top-edge:z,bottom-edge:0pt,weight:w,style:sty,lang:"en")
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
 set page(paper:"us-letter",margin:(x:70.9pt,top:70.9pt,bottom:56.7pt))
 set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
 set par(leading:2pt,spacing:6pt,justify:false)
 let title()=B(align(center,{set par(leading:4pt,spacing:4pt,justify:false);T(meta.title,z:16pt)}),above:10pt,below:10pt,sticky:true)
 let back(c)=B(T(c,w:"bold"),above:6pt,below:6pt,sticky:true)
 let details()={
   if authors.len()>0{
     let by=authors.map(a=>{
       let ids=units(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
       [#a.name#if ids.len()>0{super(ids.join(","))}]
     })
     B(align(center,by.join([, ],last:[ & ])),below:6pt)
     for (i,k) in keys.enumerate(){B([#super(str(i+1)) #addr(k)],below:6pt)}
     for a in authors{
       let m=a.at("email",default:"")
       let o=a.at("orcid",default:"")
       let corr=a.at("corresponding",default:false)
       if ok(o) or corr{
         let ads=units(a).map(u=>addr(u.name)).dedup()
         B([#if corr{[Correspondence: ]}#a.name#if corr and ads.len()>0{[, #ads.join("; ")]}#if corr and ok(m){[. E-mail: #mail(m)]}#if ok(o){[; ORCID: #orcid(o)]}],below:6pt)
       }
     }
   }
 }
 let statements()={
   if ok(s("author-statements")) or ok(s("declaration")){
      back([Author Statements])
      if ok(s("author-statements")){s("author-statements")}
      if ok(s("declaration")) and s("declaration")!=s("author-statements"){s("declaration")}
   }
   if ok(s("acknowledgements")){back([Acknowledgements]);s("acknowledgements")}
   if ok(p("funding")){back([Funding]);p("funding")}
 }
 if part=="title-page"{
   if named{B(T([Section 1: Article Title and Author’s Information],z:11pt,w:"bold"),below:10.9pt,sticky:true)}
   title()
   if named{
      details()
      statements()
      let rs=range(1,6).map(i=>p("reviewer_"+str(i))).filter(ok)
      if rs.len()>0{
        B(T([Section 2: Suggested Reviewers],z:11pt,w:"bold"),above:15.6pt,below:9pt,sticky:true)
        for reviewer in rs{
           let fields=reviewer.split("|")
           let f(n)=fields.at(n,default:"").replace(regex("^\\s+|\\s+$"),"")
           B(grid(columns:(1fr,1fr),inset:5pt,stroke:.5pt,gutter:0pt,
             [Name: #f(0)], [E-mail: #if ok(f(1)){mail(f(1))}],
             grid.cell(colspan:2)[Affiliation: #f(2)],
             grid.cell(colspan:2)[Research Area: #f(3)],
             grid.cell(colspan:2)[ORCID: #if ok(f(4)){orcid(f(4))}]),below:9pt)
        }
      }
      if ok(p("excluded_reviewers")){back([Suggested Excluded Reviewers]);[Names: #p("excluded_reviewers")]}
   }
 }else{
   v(9.8pt)
   title()
   if named{details();statements()}
   if ok(s("abstract")){back([Abstract]);s("abstract")}
   let kw=meta.at("keywords_list",default:()).filter(k=>ok(k))
   if kw.len()>0{B([#strong[Keywords:] #kw.join(", ")],above:6pt)}
   let hnum(..ns)={
      let v=ns.pos()
      if v.len()==1{str(v.first())+"."}else{v.map(str).join(".")}
   }
   set heading(numbering:hnum)
   show heading:it=>context{
      let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(.15em)]}
      B(T(n+it.body,w:if it.level==1{"bold"}else{"regular"},sty:if it.level==2{"italic"}else{"normal"}),above:6pt,below:6pt,sticky:true)
   }
   show figure.where(kind:image):set figure(supplement:[Figure])
   show figure.where(kind:table):set figure(supplement:[Table])
   show figure.where(kind:table):set align(left)
   show figure.where(kind:image):set figure.caption(position:bottom)
   show figure.where(kind:table):set figure.caption(position:top)
   show figure:set block(above:8pt,below:8pt)
   show figure.caption:it=>context{
     let n=if it.numbering==none{[]}else{[#strong[#it.supplement #numbering(it.numbering,..it.counter.at(it.location()))]#linebreak()]}
     let cap=n+emph(it.body)
     if it.kind==table{align(left,cap)}else{align(center,cap)}
   }
   set figure(gap:6pt)
   set table(inset:4pt,align:center,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt,left:none,right:none)}else{none})
   show table:it=>block(width:auto,inset:0pt,stroke:(bottom:.5pt),it)
   set math.equation(numbering:"(1)",number-align:right,supplement:none)
   show math.equation.where(block:true):set block(above:6pt,below:6pt)
   show ref:it=>if it.element!=none and it.element.func()==math.equation and it.element.numbering!=none{
     let e=it.element
     link(e.location(),[Equation #numbering(e.numbering,..counter(math.equation).at(e.location()))])
   }else{it}
   if ok(s("body")){s("body")}
   let bib=slots.at("bib_entries",default:())
   if slots.bibliography not in (none,[],[ ]){
     back([References])
     (slots.at("bib_manual", default: none))
     oni-bib-default(mode:"grid",entries:bib,hanging-indent:20pt,leading:2pt,entry-spacing:4pt)
   }
   if ok(s("notes")){back([Notes]);s("notes")}
   if ok(s("appendix")){
     let q=s("appendix")
     let a=counter("ccse-appendix")
     counter(heading).update(0)
     set heading(numbering:"A.1",supplement:[Appendix])
     show heading.where(level:1):it=>{a.step();context B([#T([Appendix #numbering("A",a.get().first())],w:"bold")#linebreak()#T(it.body)],above:6pt,below:6pt,sticky:true)}
     let top(x)=x.func()==heading and x.at("depth",default:1)==1
     if not top(q) and not (q.has("children") and q.children.any(top)){back([Appendix])}
     q
   }
 }
}
