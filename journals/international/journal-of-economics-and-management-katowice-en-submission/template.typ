#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let p(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[],[ ])
 let ink=rgb("#333399")
 let tx(c,z:11pt,b:false,f:black)=text(c,font:zh-serif,size:z,weight:if b{"bold"}else{"regular"},fill:f,top-edge:z,bottom-edge:0pt)
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let H(c)=B(tx(c,z:12pt,b:true,f:ink),above:29pt,below:14.5pt,sticky:true)
 let line(k,v)=B([#strong(k) #v],below:1.55pt)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(top:4cm,bottom:5.7cm,x:4.2cm),header:none,footer:none)
 set text(font:zh-serif,lang:"en",region:"US",size:11pt,top-edge:11pt,bottom-edge:0pt)
 set par(leading:3.5pt,spacing:3.5pt,justify:true,first-line-indent:(amount:0.75cm,all:true))
 B({
  set par(leading:2.15pt,spacing:2.15pt,justify:false,first-line-indent:0pt)
  tx(meta.title,z:14pt,b:true,f:ink)
 },below:14.5pt,sticky:true)
 if authors.len()>0 {
  let units(a)=a.at("affiliation_list",default:()).filter(u=>ok(u.name))
  let names=authors.map(units).flatten().map(u=>u.name).dedup()
  let addr(n)={
   let u=authors.map(units).flatten().find(x=>x.name==n and ok(x.at("name_en",default:"")))
   if u==none {n}else{u.name_en}
  }
  let email(a)=a.at("email",default:"")
  {
   set par(leading:2.1pt,spacing:2.1pt,justify:false,first-line-indent:0pt)
   set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
   B(authors.map(a=>{
    let ns=units(a).map(u=>u.name).dedup().map(n=>str(names.position(x=>x==n)+1))
    let linkid=a.at("orcid",default:"")
    [#a.name#if ns.len()>0{super(ns.join(","))}#if ok(linkid) {[ (#link(if linkid.starts-with("https://orcid.org/"){linkid}else{"https://orcid.org/"+linkid},linkid))]}]
   }).join(", "),below:4pt,sticky:true)
   for (i,n) in names.enumerate(){B([#super(str(i+1)) #addr(n)],below:2.1pt)}
   for a in authors.filter(a=>a.at("corresponding",default:false) and ok(email(a))){
    B([Corresponding author: #a.name, #link("mailto:"+email(a),email(a))],below:2.1pt)
   }
   v(12.4pt)
  }
 }
 let fields=(("aim",[Aim/Purpose –]),("design",[Design/methodology/approach –]),("findings",[Findings –]),
  ("implications",[Research implications/limitations –]),("originality",[Originality/value/contribution –]))
 let filled=fields.any(x=>ok(p(x.first())))
 let key=meta.at("keywords_list",default:())
 if ok(s("abstract")) or filled or key.len()>0 or ok(p("jel_codes")) {
  {
   set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
   set par(leading:1.55pt,spacing:1.55pt,justify:true,first-line-indent:0pt)
   if ok(s("abstract")) or filled {
    B(tx([Abstract],z:12pt,b:true,f:ink),below:13.8pt,sticky:true)
    if filled {
     for (k,l) in fields {if ok(p(k)){line(l,p(k))}}
    }else{B(s("abstract"),below:1.55pt)}
   }
   if key.len()>0 {B([#strong[Keywords:] #key.join("; ")],above:9pt,below:1.55pt)}
   if ok(p("jel_codes")){line([JEL Classification:],p("jel_codes"))}
  }
 }
 set heading(numbering:"1.1.")
 show heading:it=>context{
  let n=if it.numbering==none {[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.55em)]}
  if it.depth==1 {H(n+it.body)}
  else {B(tx(n+it.body,z:12pt,b:true,f:ink),above:14.5pt,below:14.5pt,sticky:true)}
 }
 set math.equation(numbering:"(1)")
 set figure(numbering:"1",gap:5pt)
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure(supplement:[Table])
 set figure.caption(position:top,separator:[. ])
 show figure.caption:set align(left)
 show figure.caption:set par(leading:1.55pt,spacing:1.55pt,justify:false,first-line-indent:0pt,hanging-indent:1.4cm)
 show figure.caption:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
 set table(stroke:.45pt,inset:(x:4pt,y:2.75pt))
 show table.cell:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.55pt,spacing:1.55pt)
 show table.header:set text(weight:"bold")
 show footnote.entry:set par(first-line-indent:0pt)
 show raw:set text(font:mono-stack,size:9pt)
 if ok(s("body")){s("body")}
 if ok(s("abstract")) or filled or ("conflict_public","ethics_public","data_public").any(k=>ok(p(k))){
  set par(first-line-indent:0pt)
  H([Declarations])
  for (k,l) in (("conflict_public",[Conflict of interest]),("ethics_public",[Ethics statement]),("data_public",[Data availability statement])){
   B(tx(l,b:true),above:5.1pt,below:3.5pt,sticky:true)
   if ok(p(k)){B(p(k),below:3.5pt)}
  }
 }
 let bib=slots.at("bib_entries",default:())
 if bib.len()>0 or ok(slots.at("bibliography",default:none)) {
  H([References])
  slots.at("bib_manual",default:none)
  oni-bib-default(mode:"hanging",entries:bib,hanging-indent:0.75cm,leading:3.5pt,entry-spacing:3.5pt)
 }
 if ok(s("appendix")){H([Appendix]);s("appendix")}
}
