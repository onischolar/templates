#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let aa=if named{meta.authors}else{()}
 let yes(x)=x!=none and x!="" and x!=[]
 let get(k)=slots.at(k,default:none)
 let member-units(a)=a.at("affiliation_list",default:()).filter(u=>yes(u.at("name",default:"")))
 let own(a)=member-units(a).map(u=>u.name).dedup()
 let all=aa.map(member-units).flatten()
 let units=aa.map(own).flatten().dedup()
 let unit(k)={
  let v=all.find(x=>x.name==k and yes(x.at("name_en",default:"")))
  if v==none{k}else{v.name_en}
 }
 let title=meta.title
 set document(title:title,author:aa.map(a=>a.name))
 set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:right+top)
 set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:(amount:12.7mm,all:true),leading:15.6pt,spacing:15.6pt)
 let clean(x,above:0pt,below:0pt,sticky:false)=block(above:above,below:below,sticky:sticky,[
  #set par(first-line-indent:0pt)
  #x
 ])
 let hd(x)=clean(strong(x),above:15.6pt,sticky:true)
 let fld(k,value)=if yes(value){clean([#strong(k) #value])}
 align(center,clean(strong(title),sticky:true))
 if aa.len()>0{
  align(center,clean(aa.map(a=>{
   let marks=own(a).map(k=>str(units.position(x=>x==k)+1)).join(",")
   [#a.name#if marks not in (none,"",[]){super(marks)}]
  }).join([, ],last:[ and ]),above:15.6pt))
  for (i,k) in units.enumerate() {align(center,clean([#super(str(i+1)) #unit(k)],above:15.6pt))}
  for c in aa.filter(a=>a.at("corresponding",default:false)){
   let mail=c.at("email",default:"")
   hd([Corresponding author])
   clean(c.name)
   fld([Title, degree and position:],meta.at("corresponding_position",default:""))
   fld([Postal address:],meta.at("correspondence_address",default:""))
   fld([Phone:],meta.at("correspondence_phone",default:""))
   fld([Fax:],meta.at("correspondence_fax",default:""))
   if yes(mail){fld([Email:],link("mailto:"+mail,mail))}
  }
 }
 if yes(get("abstract")){hd([Abstract]);clean(get("abstract"))}
 let kw=meta.at("keywords_list",default:())
 if kw.len()>0{fld([Key words:],kw.join(", "))}
 if yes(get("abstract")) or aa.len()>0{pagebreak(weak:true)}
 set heading(numbering:none)
 show heading:it=>hd(it.body)
 show figure.where(kind:table):set figure.caption(position:top)
 set figure(gap:6pt)
 show figure.caption:it=>clean([
  #strong([#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}])#if it.kind==table{linebreak();emph(it.body)}else{[. #it.body]}
 ],sticky:it.kind==table)
 set table(inset:5pt,stroke:(x,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
 show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
 show table:set par(first-line-indent:0pt)
 let dest(k,n)=label("kin-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
 let mark(f)=context{
   let p=oni-parts(f)
   if p==none{return f}
   let n=f.counter.at(f.location()).first()
   let lab=numbering(f.numbering,n)
   pdf.artifact([#metadata((kind:f.kind,n:n,source:f.location(),label:lab,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<kin-display>])
   clean(align(center,[Insert #f.supplement #lab here]),above:15.6pt,below:15.6pt)
 }
 let mark-table(t)=pdf.artifact([#metadata((kind:table,n:none,label:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<kin-display> #clean(align(center,[Insert uncaptioned table here]),above:15.6pt,below:15.6pt)])
 show ref:r=>context{
   let f=r.element
   if f!=none and f.func()==figure and f.kind in (image,table) and query(<kin-display>).any(x=>x.value.at("source",default:none)==f.location()){
     let n=f.counter.at(f.location()).first()
     let sup=if r.supplement==auto{f.supplement}else{r.supplement}
     link(dest(f.kind,n),[#if sup!=none{[#sup ]}#numbering(f.numbering,n)])
   }else{r}
 }
 {
   show figure.where(kind:image):mark
   show figure.where(kind:table):mark
   show table:mark-table
   slots.body
 }

 if named and (yes(get("acknowledgements")) or yes(get("funding"))){
  hd([Acknowledgements])
  if yes(get("acknowledgements")){get("acknowledgements")}
  if yes(get("funding")){get("funding")}
 }
 let disclosure=meta.at(if named{"ai_declaration"}else{"blind_ai_declaration"},default:"")
 if yes(disclosure){hd([AI disclosure]);clean(disclosure)}
 if slots.at("bibliography",default:none) not in (none,[]){
  pagebreak(weak:true)
  hd([References])
  set par(first-line-indent:0pt)
  { {set par(first-line-indent:0pt,hanging-indent:12.7mm);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",hanging-indent:12.7mm,entries:slots.bib_entries)}}
 }
 if yes(get("appendix")){
  pagebreak(weak:true)
  {show figure.where(kind:image):mark;show figure.where(kind:table):mark;show table:mark-table;get("appendix")}
 }

 context{
   for kind in (table,image){
     for it in query(<kin-display>).map(x=>x.value).filter(x=>x.kind==kind){
       pagebreak(weak:true)
       if it.n!=none{[#metadata(none)#dest(kind,it.n)]}
       let caption()=if it.title!=none{clean([#strong([#it.supplement #it.label])#if kind==table{linebreak();emph(it.title)}else{[. #it.title]}],sticky:kind==table)}
       if kind==table{caption()}
       it.body
       if kind==image{v(6pt);caption()}
       if it.translated!=none{clean(it.translated)}
       if it.note!=none{clean(it.note)}
       if it.footnotes!=none{it.footnotes}
     }
   }
 }
}
