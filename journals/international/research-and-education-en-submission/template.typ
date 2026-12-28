#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
 show: oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let j="Research and Education"
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let codes(a)=a.affiliation_list.map(unit).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")
 let row(v,n:12pt,a:left,above:0pt,below:0pt,sticky:false,j:false,lead:8.7pt)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(first-line-indent:0pt,justify:j,leading:lead,spacing:lead)
   align(a,text(size:n,v))
 })
 let title=if ok(meta.at("title_en",default:"")){meta.title_en}else{meta.title}
 set document(title:title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:2.5cm,header-ascent:8pt,footer-descent:16pt,
   header:context {
     place(top+left,dy:9pt,image("red-masthead.png",width:147pt,height:41.25pt,alt:j))
     place(top+left,dy:51.4pt,line(length:100%,stroke:3pt+rgb("#b41d2f")))
   },
   footer:context row([#j #h(1fr) #counter(page).display() #linebreak() ISSN 2559-2033],n:9pt))
 set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
 row(strong(title),n:16pt,below:13pt,sticky:true)
 if authors.len()>0{
   row(strong(authors.map(a=>{
     let c=(ok(g("corresponding")) and a.name==g("corresponding")) or a.at("corresponding",default:false)
     let mark=codes(a)+if c{"*"}else{""}
     [#a.name#if ok(mark){super(mark)}]
   }).join([, ])),n:12pt,below:8pt,sticky:true)
   for (i,u) in units.enumerate(){row([#str(i+1). #u],above:0pt,below:4pt)}
   for a in authors{
     let email=a.at("email",default:"")
     let id=a.at("orcid",default:"")
     if ok(email) or ok(id){
       row([#a.name #if ok(email){[| #link("mailto:"+email,email)]} #if ok(id){[| ORCID: #id]}],n:10pt,below:3pt)
     }
   }
   if ok(g("corresponding")) or ok(g("email")){
     row([*Corresponding author:* #g("corresponding") #if ok(g("email")){link("mailto:"+g("email"),g("email"))}],n:11pt,below:4pt)
   }
   if ok(g("orcid")){row([*ORCID:* #g("orcid")],n:10pt,below:4pt)}
 }
 let struct=(("Background / Purpose",g("abstract_purpose")),("Methods",g("abstract_methods")),("Results",g("abstract_results")),("Conclusions",g("abstract_conclusions")))
 let structured=struct.all(z=>ok(z.last())) or (not ok(s("abstract")) and struct.any(z=>ok(z.last())))
 if ok(s("abstract")) or structured{
   row(strong[Abstract],n:14pt,above:12pt,below:5pt,sticky:true)
   if structured {
     for (label,x) in struct{if ok(x){row([*#label:* #x],j:true,below:3pt)}}
   }else{row(s("abstract"),j:true,below:3pt)}
 }
 let kw=meta.at("keywords_list",default:())
 if kw.len()>0{row([*Keywords:* #kw.join("; ")],above:5pt,below:3pt)}
 if ok(g("jel")){row([*JEL Classification:* #g("jel")],above:3pt,below:3pt)}
 set heading(numbering:none)
 show heading:h=>row(strong(h.body),n:if h.level==1{14pt}else{12pt},above:12pt,below:6pt,sticky:true)
 show footnote.entry:set text(size:10pt)
 set figure(numbering:"1")
 show figure.where(kind:table): f=>{set figure.caption(position:bottom); f}
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):set block(above:18pt,below:18pt)
 show figure.caption:c=>context row([#c.supplement #c.counter.display(c.numbering). #c.body],
    n:if c.kind==table{10pt}else{12pt},a:center,above:4pt,below:5pt)
 show table.cell:set align(left+top)
 show table.cell:set par(justify:false,first-line-indent:0pt,leading:4pt)
 show table:set table(inset:5pt,stroke:.45pt)
 let prose(c) = {
   set par(spacing:12pt)
   show table.cell: set par(spacing:6pt)
   show figure.caption: set par(spacing:6pt)
   show footnote.entry: set par(spacing:6pt)
   c
 }
 if ok(s("body")){prose(s("body"))}
 let declaration(label,x)=if ok(x){row(strong(label),above:6pt,below:3pt,sticky:true);x}
 let ack=if blind{none}else{s("acknowledgements")}
 let statements=(
   ("Funding",if blind{g("blind_funding")}else{g("funding")}),
   ("Declaration of Interests",if blind{g("blind_conflict")}else{g("conflict")}),
   ("Ethics Approval and Informed Consent",if blind{g("blind_ethics")}else{g("ethics")}),
   ("Data Availability",if blind{g("blind_data")}else{g("data_availability")}),
   ("Use of Artificial Intelligence",if blind{g("blind_ai")}else{g("ai")}),
   ("CRediT Author Contributions",if blind{""}else{g("contributions")}),
   ("Acknowledgements",ack),
 )
 if statements.any(v=>ok(v.last())){
   heading(level:1)[Declarations]
   for (label,x) in statements{declaration(label,x)}
 }
 if slots.at("bib_entries",default:()).len()>0 or ok(s("bibliography")){heading(level:1)[References];render-bib(s("bibliography"),size:12pt,leading:8.7pt,hanging-indent:.5in,entry-spacing:8.7pt)}
 if ok(s("appendix")){prose(s("appendix"))}
}
