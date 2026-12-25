#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
 let s(k)={let x=slots.at(k,default:[]);if x==none{[]}else{x}}
 let z(x)=x!=[] and x!=[ ] and x!=none and x!=""
 let parts(x)=if x.has("children"){x.children}else{(x,)}
 let has(x)=if x.has("children"){x.children.any(has)}else if x.func() in (metadata,parbreak,(context []).func()){false}else if x.has("text"){x.text.match(regex("\\S"))!=none}else{z(x)}
 let plain(x)=if x.func()==[ ].func(){" "}else if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join("")}else if x.has("body"){plain(x.body)}else{""}
 let lev(x)=if x.func()==heading{let k=x.fields().at("level",default:auto);if k==auto{x.fields().at("depth",default:1)}else{k}}else{0}
 let blind=m("is_blind",d:false)
 let kind=m("document-type",d:"thesis")
 let doc=kind=="dissertation"
 let form=if doc{"Dissertation"}else if kind=="major-paper"{"Major Research Paper"}else{"Thesis"}
 let authors=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)}
 let name=if authors.len()==0{""}else{authors.join(", ")}
 let title=m("title")
 let dept=m("department")
 let degree=m("degree")
 let year=m("year")
 let f=latin-sans.slice(0,2)
 let phase=state("windsor-phase",0)
 let dp=21.9pt
 let sp=16.4pt
 let gap=dp - 11.8pt
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,fill:black,lang:"en",region:"CA",top-edge:11.8pt,bottom-edge:0pt)
 set par(leading:gap,spacing:gap+10pt,first-line-indent:36pt,justify:true)
 show link:set text(fill:black)
 let prose(t,a:left,p:sp,b:false)={
  set text(weight:if b{"bold"}else{"regular"})
  set par(first-line-indent:0pt,leading:p - 11.8pt,spacing:p - 11.8pt,justify:false)
  align(a,t)
 }
 let row(t,a:left,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b))
 let advance(t,H,a:center,p:sp,b:false,physical:false)=context{
  let q=row(t,a:a,p:p,b:b)
  let h=measure(q,width:432pt).height
  if physical{move(dx:-18pt,q)}else{q}
  v(calc.max(0pt,H - h - gap - 10pt))
 }
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:(left:108pt,right:72pt,top:72pt,bottom:72pt),header:none,footer-descent:8.8pt,footer:context{
  let k=phase.get()
  if k!=0{
   let number=counter(page).display(if k==1{"i"}else{"1"})
   move(dx:if k==1{-18pt}else{0pt},dy:-.8pt,row(text(size:11pt,number),a:center))
  }
 })
 set heading(numbering:none)
 let head(t,level:1,outline:true,source:none)=preserve-heading(source,heading(level:level,outlined:outline,supplement:[],numbering:none,t))
 let chapter=state("windsor-chapter",0)
 let section=state("windsor-heading-form",0)
 show heading:e=>context{
  let v=section.at(e.location())
  let k=e.level
  let t=if v==2 and k==1{[CHAPTER #chapter.at(e.location())#linebreak()#upper(e.body)]}else if v==2{emph(e.body)}else{e.body}
  let a=if k==1{center}else{left}
  let h=if v==2 and k>=3{pad(left:36pt,row(t,a:a,p:dp,b:true))}else{row(t,a:a,p:dp,b:true)}
  block(width:100%,above:if k==1{0pt}else{20.1pt},below:if k==1{10.1pt}else{20.1pt},sticky:true,h)
 }
 {
  set text(font:latin-serif.slice(0,2))
  advance(title,46.4pt,b:true,physical:true)
  advance(if blind{[]}else{[By]},46.3pt,physical:true)
  advance(name,92.7pt,b:true,physical:true)
  let track=m("department-type",d:"department")
  let by=if track=="school"{[through the School of #dept]}else if track=="faculty"{[through the Faculty of #dept]}else if track=="program"{[through #dept]}else{[through the Department of #dept]}
  advance([A #form#linebreak()Submitted to the Faculty of Graduate Studies#linebreak()#by#linebreak()in Partial Fulfillment of the Requirements for#linebreak()the Degree of #degree#linebreak()at the University of Windsor],165.1pt,physical:true)
  advance([Windsor, Ontario, Canada],46.3pt,physical:true)
  advance(year,46.4pt,physical:true)
  if not blind and z(name){move(dx:-18pt,row([© #year #name],a:center))}
 }
 flip()
 if not blind{
  advance(title,44.8pt,b:true)
  advance([By],44.5pt)
  advance(name,44.8pt,b:true)
  let date=m("defence-date")
  if z(date){advance([Date of final oral defence: #date],29.2pt,a:left)}
  if m("approved",d:false){advance([The document has received final approval by the #if doc{[Doctoral]}else{[Master’s]} Committee:],44.2pt,b:true)}
  else{advance(if doc{[Doctoral Committee]}else{[Master’s Committee]},44.2pt,b:true)}
  let data(k)=m(k).split(regex("\\s*;\\s*")).filter(z)
  let members=()
  if doc and z(m("external-examiner")){members.push(([PhD External Examiner],m("external-examiner")))}
  let advisers=data("supervisors")
  for a in advisers{members.push((if advisers.len()>1{[Co-Supervisor]}else{[Supervisor]},a))}
  for (i,r) in data("readers").enumerate(){members.push((if doc{[Program Reader]}else{[Reader #(i+1)]},r))}
  if doc and z(m("outside-reader")){members.push(([Outside Program Reader],m("outside-reader")))}
  for a in data("additional-members"){members.push(([Special and/or additional member(s)],a))}
  for (r,n) in members{advance([#r: #n],29.3pt,a:left,p:14.7pt)}
  flip()
 }
 phase.update(1)
 counter(page).update(if blind{2}else{3})
 let emit(t,b,extra:0pt)=if has(b){head(t);if extra>0pt{v(extra)};b;flip()}
 let decl=m("declaration-type",d:"originality")
 let dtitle=if decl=="both"{[DECLARATION OF CO-AUTHORSHIP / PREVIOUS PUBLICATION]}else if decl=="coauthorship"{[DECLARATION OF CO-AUTHORSHIP]}else if decl=="publication"{[DECLARATION OF PREVIOUS PUBLICATION]}else{[DECLARATION OF ORIGINALITY]}
 if not blind{emit(dtitle,s("declaration"))}
 emit([ABSTRACT],s("abstract"),extra:37.5pt)
 if not blind{
  let dedication=m("dedication").split(regex("\\n\\s*\\n")).map(v=>text(v.replace(regex("^\\s+|\\s+$"),""))).filter(z).join(parbreak())
  emit([DEDICATION],dedication)
  emit([ACKNOWLEDGEMENTS],s("acknowledgements"),extra:35.5pt)
 }
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let entry(t,n,indent:0pt)=block(width:100%,above:0pt,below:9.4pt,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n])))
 let pn(l)=numbering(if phase.at(l)==1{"i"}else{"1"},counter(page).at(l).first())
 v(29.3pt)
 head([TABLE OF CONTENTS],outline:false)
 context{
  for e in query(heading.where(outlined:true)){
   let l=e.location()
   let lvl=e.level
   let t=if lvl==1 and section.at(l)==2{[CHAPTER #chapter.at(l) #upper(e.body)]}else if lvl>1{emph(e.body)}else{e.body}
   entry(link(l,t),pn(l),indent:11pt*(lvl - 1))
  }
 }
 flip()
 context{
  for (k,t) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
   let ls=query(figure.where(kind:k,outlined:true)).filter(x=>x.caption!=none)
   if ls.len()>0{
    head(t)
    for e in ls{
     let l=e.location()
     let n=numbering(e.numbering,..e.caption.counter.at(l))
     entry(link(l,[#e.supplement #n. #e.caption.body]),pn(l))
    }
    flip()
   }
  }
  let aps=query(<windsor-appendix>)
  if aps.len()>0{
   head([LIST OF APPENDICES])
   for a in aps{entry(link(a.location(),a.value),pn(a.location()))}
   flip()
  }
 }
 emit([LIST OF ABBREVIATIONS/SYMBOLS],s("symbols"))
 let body=[]
 let terms=[]
 let glossary=false
 for x in parts(s("body")){
  if lev(x)==1{
   glossary=lower(plain(x.body).replace(regex("^\\s+|\\s+$"),"")) in ("glossary","nomenclature","nomenclature/glossary","nomenclature and glossary")
   if not glossary{body+=x}
  }else if glossary{terms+=x}else{body+=x}
 }
 emit([NOMENCLATURE],terms)
 phase.update(2)
 counter(page).update(1)
 section.update(2)
 let capline(t)=block(width:100%,above:0pt,below:0pt,prose(t))
 show figure.caption:e=>context{capline([#e.supplement #e.counter.display(e.numbering). #e.body])}
 show figure.where(kind:table):set figure(supplement:[Table],numbering:"1",gap:sp)
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1",gap:sp)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):e=>if e.placement==none{block(above:dp,below:dp,e)}else{e}
 show figure.where(kind:table):set block(breakable:true)
 set table(align:left+top,inset:(x:5pt,y:4pt),stroke:(left:none,right:none,top:.45pt,bottom:.45pt))
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.where(kind:table): f=>context{
   let caption-height=if f.caption==none{0pt}else{measure(capline(f.caption.body),width:432pt).height+14pt}
   let long=measure(f.body,width:432pt).height+caption-height+2*dp>648pt
   set block(above:dp,below:dp,breakable:long)
   f
 }
 show footnote.entry:set par(leading:sp - 11.8pt,spacing:sp - 11.8pt,first-line-indent:0pt)
 show quote.where(block:true):set par(leading:sp - 11.8pt,spacing:gap,first-line-indent:0pt)
 let n=0
 let first=true
 for x in parts(body){
  let k=lev(x)
  if k==1{
   if not first{flip()};first=false;n+=1
   chapter.update(n)
   head(x.body,source:x)
  }else if k>1{head(x.body,level:k,source:x)}
  else{if has(x){first=false};x}
 }
 section.update(3)
 if has(s("bibliography")){
  flip();head([REFERENCES])
  render-bib(s("bibliography"),size:12pt,leading:sp - 11.8pt,entry-spacing:gap,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let ttl=none
  let acc=[]
  let groups=()
  for x in parts(s("appendix")){
   if lev(x)==1{
    if has(acc){groups.push((ttl,acc))}
    ttl=x;acc=[]
   }else{acc+=x}
  }
  if has(acc){groups.push((ttl,acc))}
  let first-anchor=none
  if groups.len()>1 and groups.first().first()==none and groups.at(1).first()!=none{
   let intro=parts(groups.remove(0).last())
   if intro.len()>0 and repr(intro.last().func())=="context"{first-anchor=intro.pop()}
   let (h,b)=groups.first()
   groups.at(0)=(h,intro.join()+b)
  }
  if groups.len()>0{
   flip();head([APPENDICES])
   for (i,g) in groups.enumerate(){
    if i>0{flip()}
    if i==0 and first-anchor!=none{first-anchor}
    let pre=[Appendix #numbering("A",i+1)]
    let t=if g.first()!=none{[#pre: #g.first().body]}else{pre}
    [#metadata(t)<windsor-appendix>]
    head(t,level:2,source:g.first())
    for el in parts(g.last()){if lev(el)>0{head(el.body,level:calc.max(3,lev(el)),source:el)}else{el}}
   }
  }
 }
 if not blind and has(s("biography")){
  flip();head([VITA AUCTORIS])
  s("biography")
 }
}