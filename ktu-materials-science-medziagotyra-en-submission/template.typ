#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let aa=if named{meta.authors}else{()}
 let get(k)=slots.at(k,default:none)
 let field(k,d:"")=meta.at(k,default:d)
 let yes(x)=x!=none and x!="" and x!=[]
 let use(a)=a.at("affiliation_list",default:()).filter(u=>yes(u.at("name",default:"")))
 let all=aa.map(use).flatten()
 let own(a)=use(a).map(u=>u.name).dedup()
 let units=all.map(u=>u.name).dedup()
 let org(k)={
  let u=all.find(x=>x.name==k and yes(x.at("name_en",default:"")))
  if u==none{k}else{u.name_en}
 }
 let kw=meta.at("keywords_list",default:())
 set document(title:meta.title,author:aa.map(a=>a.name))
 set page(paper:"a4",columns:2,margin:(x:18mm,top:20mm,bottom:25mm))
 set columns(gutter:6mm)
 set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
 set par(justify:true,first-line-indent:(amount:6mm,all:true),leading:1.55pt,spacing:1.55pt)
 let tx(x,s:10pt)=text(size:s,top-edge:s,bottom-edge:0pt,x)
 let p(x,a:0pt,z:0pt,k:false)=block(width:100%,above:a,below:z,sticky:k,x)
 let head(x)=p(align(left,tx(strong(x),s:11pt)),a:12pt,z:6pt,k:true)
 let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
 let c=aa.filter(a=>a.at("corresponding",default:false)==true)
 let contact={
  for (i,a) in c.enumerate(){
   let email=a.at("email",default:"")
   let phone=a.at("phone",default:"")
   let fax=a.at("fax",default:"")
   let line=p([Corresponding author: #a.name#if yes(phone){[; Tel.: #phone]}#if yes(fax){[; Fax: #fax]}])
   if i==0{[#line <ktu-correspondence>]}else{line}
   if yes(email){p([E-mail: #emph(mail(email))])}
  }
  if yes(field("corresponding_contact")){p(field("corresponding_contact"))}
 }
 set footnote(numbering:n=>[\*])
 show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
 let front=block(width:100%,breakable:true,{
  set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt,justify:false)
  v(33.6pt)
  p(align(left,{set par(leading:2.1pt);tx(strong(meta.title),s:14pt)}),z:18.3pt,k:true)
  if aa.len()>0{
   p(align(left,tx(strong(aa.map(a=>{
    let ids=own(a).map(k=>str(units.position(n=>n==k)+1)).join(",")
    [#a.name#if ids!=""{super(ids)}#if c.len()>0 and a==c.first(){super(link(<ktu-correspondence>,[\*]))}else if a.at("corresponding",default:false)==true{super([\*])}]
   }).join([, ])),s:12pt)),z:15.75pt,k:true)
   for (i,k) in units.enumerate(){
    if i>0{v(1.55pt)}
    p(align(left,[#super(str(i+1)) #emph(org(k))]))
   }
  }
  if yes(get("abstract")) or kw.len()>0{
   pad(x:10mm,{
    set par(justify:true,first-line-indent:0pt,leading:1.55pt,spacing:1.55pt)
    if yes(get("abstract")){v(6.6pt);p(get("abstract"),k:true)}
    if kw.len()>0{p([#emph[Keywords:] #kw.join(", ")])}
   })
  }
 })
 set heading(numbering:(..n)=>n.pos().map(str).join(".")+".")
 show heading:it=>context{
  let num=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(3pt)]}
  head(num+(if it.level==1{upper(it.body)}else{it.body}))
 }
 set figure(gap:4pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>block(width:100%,sticky:it.kind==table,{
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,hanging-indent:if it.kind==image{9.5mm}else{0pt},leading:1.35pt,spacing:1.35pt)
  [#strong([#if it.kind==table{[Table]}else if it.kind==image{[Fig.]}else{it.supplement} #if it.numbering!=none{it.counter.display(it.numbering)}.]) #it.body]
 })
 show table:set text(size:9pt,top-edge:9pt)
 show table:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
 set math.equation(numbering:"(1)",number-align:right)
 show ref:it=>{
  let e=it.element
  if e!=none and e.func()==figure and e.numbering!=none and (e.kind==table or e.kind==image){
   link(it.target,[#if e.kind==table{[Table]}else{[Fig.]} #numbering(e.numbering,..e.counter.at(e.location()))])
  }else if e!=none and e.func()==math.equation and e.numbering!=none{
   link(it.target,[#numbering(e.numbering,..counter(math.equation).at(e.location()))])
  }else{it}
 }
 let paper={
  if c.len()>0{place(top+left,box(width:0pt,clip:true,footnote(contact)))}
  slots.body
  if named and (yes(get("acknowledgements")) or yes(get("funding"))){
   head([Acknowledgments])
   if yes(get("acknowledgements")){get("acknowledgements")}
   if yes(get("funding")){get("funding")}
  }
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
   head([REFERENCES])
   slots.at("bib_manual", default: none);oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:1.55pt,entry-spacing:1.55pt)
  }
  if yes(get("appendix")){
   if get("appendix_labels_provided")!=true{head([APPENDIX])}
   get("appendix")
  }
 }
 context{
  if measure(front,width:174mm).height + 44pt < 252mm{
   place(top,scope:"parent",float:true,clearance:12pt,front)
   paper
  }else{
   page(columns:1,front)
   paper
  }
 }
}
