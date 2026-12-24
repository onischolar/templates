#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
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
 let initials(a)=own(a).map(k=>str(units.position(n=>n==k)+1))
 let kw=meta.at("keywords_list",default:())
 let only=named and field("output_mode",d:"preview")=="title-only"
 set document(title:meta.title,author:aa.map(a=>a.name))
 set page(paper:"a4",margin:(x:56.7pt,y:70.9pt),header-ascent:27.9pt,header:context{
  if query(<transport-first>).any(a=>a.location().page()==here().page()){
   text(size:8pt,top-edge:8pt,bottom-edge:0pt,[TRANSPORT (ISSN 1648-4142 / eISSN 1648-3480)])
  }
 })
 set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:0pt,leading:1.55pt,spacing:4.55pt,justify:true)
 set list(marker:[–])
 let blocktext(x,size:10pt,above:0pt,below:0pt,weight:"regular",italic:false,alignment:left,stick:false)=block(width:100%,above:above,below:below,sticky:stick,[
  #set align(alignment)
  #set text(size:size,top-edge:size,bottom-edge:0pt,weight:weight,style:if italic{"italic"}else{"normal"})
  #set par(leading:size*0.155,first-line-indent:0pt)
  #x
 ])
 let ttl()=blocktext(upper(meta.title),size:12pt,weight:"bold",alignment:center,below:12pt,stick:true)
 let front()={
  [#metadata(none)<transport-first>]
  ttl()
 }
 let frontmatter()={
  if yes(get("abstract")){
   blocktext([#strong[Abstract.] #get("abstract")],size:9pt,alignment:left,above:14pt,below:6pt)
  }
  if kw.len()>0{
   blocktext([#strong[Keywords:] #kw.join(", ")],size:9pt,above:6pt)
  }
  let highlights=field("highlights")
  if yes(highlights){
   blocktext([#strong[Highlights:] #list(marker:[–],tight:true,..highlights.split("\n").filter(yes))],size:9pt,above:6pt)
  }
 }
 let head(x)=blocktext(x,size:11.5pt,above:18pt,below:9pt,weight:"bold",stick:true)
 let declare(k,x)=if yes(x){head(k);x}
 if named{
  front()
  if aa.len()>0{
   blocktext(aa.map(a=>{
    let flag=initials(a).join(",")
    [#a.name#if flag!=""{super(flag)}]
   }).join([, ]),size:11pt,alignment:center,above:14pt,below:12pt)
   for (i,k) in units.enumerate(){blocktext([#super(str(i+1))#org(k)],italic:true,alignment:center)}
   let co=aa.filter(a=>a.at("corresponding",default:false))
   for a in aa{
    let mail=a.at("email",default:"")
    if co.contains(a) or yes(mail){
     blocktext([#if co.contains(a){[Corresponding author: ]}#a.name#if yes(mail){[, #link("mailto:"+mail,mail)]}],italic:true,alignment:center)
    }
   }
   if yes(field("changed_affiliation")){footnote(field("changed_affiliation"))}
  }
  frontmatter()
  declare([Acknowledgements],get("acknowledgements"))
  declare([Funding],get("funding"))
  declare([Author contributions],field("author_contributions"))
  declare([Disclosure statement],field("disclosure"))
  if not only{pagebreak()}
 }
 if not only{
  front();frontmatter()
  set heading(numbering:"1.1.",supplement:[Section])
  let sect=counter("transport-section")
  show heading:it=>context{
   let s=lower(it.body.fields().at("text",default:""))
   let plain=it.level==1 and ("notations","introduction","conclusion","conclusions","acknowledgements","funding","author contributions","references","appendix","declaration on the use of artificial intelligence (ai)").contains(s)
   let counted=it.level==1 and not plain and it.numbering!=none
   if counted{sect.step()}
   let count=sect.get().first()+if counted{1}else{0}
   let no=if it.numbering==none or plain or count < 1{[]}else{
    let n=counter(heading).at(it.location())
    numbering(it.numbering,count,..n.slice(1).filter(v=>v>0))+[ ]
   }
   blocktext(no+it.body,size:if it.level<=2{11.5pt}else{9.5pt},weight:"bold",stick:true,above:if it.level<=2{18pt}else{12pt},below:9pt)
  }
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},text(size:9pt,top-edge:9pt,[
    #it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}. #it.body
  ])))
  show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  let sym=field("notations")
  if yes(sym){head([Notations]);sym}
  slots.body
  declare([Declaration on the Use of Artificial Intelligence (AI)],field(if named{"ai_declaration"}else{"blind_ai_declaration"}))
  if slots.at("bibliography",default:none) not in (none,[]){
   head([References])
   set text(size:9pt,top-edge:9pt)
   { {set par(first-line-indent:0pt,leading:1.35pt,spacing:7.35pt,hanging-indent:14.4pt);(slots.at("bib_manual", default: none))};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:14.4pt,leading:1.35pt,entry-spacing:7.35pt)}}
  }
  if yes(get("appendix")){
   set heading(numbering:none)
   if get("appendix_labels_provided")!=true{head([Appendix])}
   get("appendix")
  }
 }
}
