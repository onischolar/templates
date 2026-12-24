#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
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
 let ft(q,s:10pt)=text(size:s,top-edge:s,bottom-edge:0pt,q)
 let p(q,a:0pt,z:0pt,sticky:false)=block(width:100%,above:a,below:z,sticky:sticky,q)
 let w=522.7pt
 set page(paper:"us-letter",columns:2,margin:(left:44.65pt,right:44.65pt,top:54pt,bottom:72pt),
  header-ascent:9.6pt,footer-descent:13.5pt,
  header:context grid(columns:(1fr,40pt),inset:(left:24.45pt,right:34.55pt),
   ft(emph(strong[Engineering, Technology & Applied Science Research]),s:9pt),
   align(right,move(dy:1.8pt,ft(strong(str(counter(page).get().first())),s:11pt)))),
  footer:[#h(34.75pt)#ft(emph(strong[www.etasr.com]),s:9pt)])
 set columns(gutter:18pt)
 set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
 set par(justify:true,first-line-indent:(amount:14.4pt,all:true),leading:0.95pt,spacing:6.95pt)
 let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
 let h5(x)=p(align(center,smallcaps(x)),a:8pt,z:4pt,sticky:true)
 set heading(numbering:(..n)=>{
  let l=n.pos()
  if l.len()==1{numbering("I.",..l)}else if l.len()==2{numbering("A.",l.last())}
  else if l.len()==3{numbering("1)",l.last())}else{numbering("a)",l.last())}
 })
 show heading:it=>context{
  let lem=it.level
  let no=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(4pt)]}
  set par(leading:3.5pt,first-line-indent:0pt)
  p(align(if lem==1{center}else{left},no+(if lem==1{upper(it.body)}else{emph(it.body)})),
  a:if lem==1{8pt}else{6pt},z:if lem==1{4pt}else{3pt},sticky:true)
 }
 set figure(gap:4pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>p(align(center,ft([
  #if it.kind==table{smallcaps([Table])}else if it.kind==image{[Fig.]}else{it.supplement} #if it.numbering!=none{it.counter.display(it.numbering)}. #if it.kind==table{smallcaps(it.body)}else{it.body}
 ],s:8pt)),a:4pt,sticky:it.kind==table)
 set table(stroke:0.5pt,inset:2pt)
 show table:set text(size:8pt,top-edge:8pt)
 show table:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
 set math.equation(numbering:"(1)",number-align:right)
 show math.equation.where(block:true):set block(above:12pt,below:12pt)
 show ref:it=>{
  let e=it.element
  if e!=none and e.func()==figure and e.numbering!=none and (e.kind==table or e.kind==image){
   link(it.target,[#if e.kind==table{[Table]}else{[Fig.]} #numbering(e.numbering,..e.counter.at(e.location()))])
  }else if e!=none and e.func()==math.equation and e.numbering!=none{
   link(it.target,[#numbering(e.numbering,..counter(math.equation).at(e.location()))])
  }else{it}
 }
 let inset(q)=pad(left:56.7pt,right:54.9pt,q)
 let front=block(width:100%,breakable:true,{
  set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  v(5.1pt)
  inset(p({set par(leading:3.6pt);ft(meta.title,s:24pt)},z:6pt,sticky:true))
  if yes(field("subtitle")){v(10.3pt);inset(p(ft(field("subtitle"),s:14pt),sticky:true))}
  if aa.len()>0{
   for (i,a) in aa.enumerate(){
    let e=a.at("email",default:"")
    v(if i==0{23.55pt}else{12.65pt})
    inset(p(ft(strong(a.name),s:11pt),sticky:true))
    v(2pt)
    let uu=own(a)
    if uu.len()>0{inset(p(ft(uu.map(org).join(" | "),s:11pt)))}
    if yes(e){
     inset(p(ft([#mail(e)#if a.at("corresponding",default:false)==true{[ (corresponding author)]}],s:11pt),a:1.65pt))
    }
   }
  }
  if yes(get("abstract")){
   p(align(center,strong[ABSTRACT]),a:9.1pt,z:5.65pt,sticky:true)
   inset(p({set text(size:9pt,top-edge:9pt,weight:"bold");set par(justify:true,leading:1.35pt,spacing:1.35pt);get("abstract")},z:10.35pt))
  }
  if kw.len()>0{inset(p(ft(emph(strong([Keywords-#kw.join("; ")])),s:9pt),z:6pt))}
 })
 let note(heading,k,mandatory:false)={let q=field(k);if yes(q) or mandatory{h5(heading);if yes(q){q}}}
 let paper={
  slots.body
  note([Declaration of Competing Interests],if named{"competing_interests"}else{"blind_competing_interests"},mandatory:yes(get("abstract")))
  if not named{note([Acknowledgment],"blind_acknowledgment",mandatory:yes(get("abstract")))}
  if named and (yes(get("abstract")) or yes(get("acknowledgements")) or yes(get("funding"))){
   h5([Acknowledgment])
   if yes(get("acknowledgements")){get("acknowledgements")}
   if yes(get("funding")){get("funding")}
  }
  note([Data Availability],if named{"data_availability"}else{"blind_data_availability"},mandatory:yes(get("abstract")))
  note([Declaration of Generative AI Use],if named{"ai_declaration"}else{"blind_ai_declaration"})
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
   h5([References])
   set text(size:8pt,top-edge:8pt)
   manual-and-structured-bib(slots,mode:"grid",entries:slots.bib_entries,leading:1pt,entry-spacing:3.5pt)
  }
  if yes(get("appendix")){
   if get("appendix_labels_provided")!=true{h5([Appendix])}
   get("appendix")
  }
  if named{note([Authors Profile],"author_profile")}
 }
 context {
  if measure(front,width:w).height + 40pt < 666pt{
   place(top,scope:"parent",float:true,clearance:4pt,front)
   paper
  }else{
   page(columns:1,front)
   paper
  }
 }
}
