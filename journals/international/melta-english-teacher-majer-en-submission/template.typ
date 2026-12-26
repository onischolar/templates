#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let s(k)=slots.at(k,default:none)
 let g(k)=meta.at(k,default:"")
 let ok(v)=v not in ("",none,[])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units(a)=a.affiliation_list.map(unit).filter(ok).dedup()
 let row(v,n:12pt,p:left,top:0pt,bot:0pt,sticky:false)=block(width:100%,above:top,below:bot,sticky:sticky,{
  set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  align(p,text(size:n,v))
 })
 let hdr(v)=row(strong(v),top:9pt,bot:4pt,sticky:true)
 let email=g("correspondence_email")
 let running=if ok(g("running_title")){g("running_title")}else{meta.title}
 let orcid(v)={
  let b="https://orcid.org/"
  let id=v.replace(b,"").replace("http://orcid.org/","")
  link(b+id,id)
 }
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:1in,header:context row(grid(columns:(1fr,auto),gutter:12pt,running,counter(page).display("1")),n:10pt))
 set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
 row(strong([Article]),bot:1pt,sticky:true)
 line(length:100%,stroke:.8pt)
 v(9pt)
 row(strong(meta.title),n:14pt,p:center,bot:10pt,sticky:true)
 if named and authors.len()>0{
   for a in authors{
    row(strong(a.name),p:center,top:4pt,sticky:true)
    for u in units(a){row(u,p:center)}
   }
   let ids=authors.filter(a=>ok(a.at("orcid",default:"")))
   for a in ids{row([#a.name: #orcid(a.orcid)],n:10pt,p:right)}
   if ok(email){row([Correspondence: #link("mailto:"+email,email)],n:10pt,p:right)}
 }
 if ok(s("abstract")){row(strong([ABSTRACT]),p:center,top:10pt,bot:4pt,sticky:true);s("abstract")}
 if meta.keywords_list.len()>0{row([#strong[KEYWORDS:] #meta.keywords_list.join(", ")],top:5pt,bot:8pt,sticky:true)}
 set heading(numbering:none)
 show heading: h=>if h.level==1{hdr(upper(h.body))}else if h.level==2{row(emph(h.body),top:7pt,bot:3pt,sticky:true)}else{row(strong(emph(h.body)),top:5pt,bot:3pt,sticky:true)}
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
 show figure.where(kind:table): it=>{set figure.caption(position:bottom);it}
 show figure.caption:c=>context{
  if c.supplement==[Table]{row([#c.supplement #c.counter.display(c.numbering): #c.body],p:center,top:3pt)}else{
   block(width:100%,sticky:true,{
    row(strong([#c.supplement #c.counter.display(c.numbering)]),sticky:true)
    row(emph(c.body),bot:4pt,sticky:true)
   })
  }
 }
 show figure.where(kind:image):it=>context {let gap=text.size+par.leading; if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
 show table:set par(first-line-indent:0pt,leading:2pt,justify:false)
 show table.cell:set align(left+top)
 if ok(s("body")){set par(spacing:10pt);s("body")}
 if named and ok(s("acknowledgements")){hdr([ACKNOWLEDGEMENTS]);s("acknowledgements")}
 if ok(s("bibliography")){hdr([REFERENCES]);render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:.5in,entry-spacing:2pt)}
 if named and ok(g("bio")){hdr([AUTHOR BIODATA]);row(g("bio"))}
 if ok(s("appendix")){set par(spacing:10pt);s("appendix")}
}
