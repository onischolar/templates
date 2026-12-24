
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
 set text(font:latin-sans,size:9.5pt,top-edge:9.5pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:(amount:8.65pt,all:true),leading:2.5pt,spacing:2.5pt,justify:true)
 let f(x,s:9.5pt)=text(size:s,top-edge:s,bottom-edge:0pt,x)
 let ser(x,s:10pt)=text(font:latin-serif,size:s,top-edge:s,bottom-edge:0pt,x)
 let p(x,a:0pt,z:0pt,k:false)=block(width:100%,above:a,below:z,sticky:k,x)
 let mail(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
 set columns(gutter:17pt)
 set page(width:595.35pt,height:793.8pt,columns:2,margin:(x:59.55pt,y:65.2pt),
  header-ascent:17.1pt,footer-descent:3.1pt,
  header:context align(center,ser(emph[Journal of Mechanical Science and Technology],s:7.5pt)),
  footer:context{
   let pg=counter(page).get().first()
   align(if calc.rem(pg,2)==1{right}else{left},ser(str(pg)))
  })
 let heading-ink=rgb("#269489")
 let head(x,s:12pt,ital:false)=p(align(left,text(fill:heading-ink,f(strong(if ital{emph(x)}else{x}),s:s))),a:12pt,z:10pt,k:true)
 let line-rule()=line(length:100%,stroke:(paint:black,thickness:0.4pt,dash:"dashed"))
 let front=block(width:100%,breakable:true,{
  set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  v(15.55pt)
  p(align(left,{set par(leading:0pt);text(fill:heading-ink,f(strong(meta.title),s:18pt))}),k:true)
  if aa.len()>0{
   v(12.55pt)
   p(align(left,f(strong(aa.map(a=>{
    let labs=own(a).map(k=>str(units.position(q=>q==k)+1)).join(",")
    [#a.name#if labs!=""{super(labs)}]
   }).join([, ])),s:8.5pt)))
   if units.len()>0{v(6pt)}
   for (i,k) in units.enumerate(){
    if i>0{v(2pt)}
    p(align(left,f([#super(str(i+1)) #org(k)],s:8pt)))
   }
  }
  if kw.len()>0{
   v(8.7pt)
   p(f([Keywords: #kw.sorted(key:x=>lower(x)).join("; ")],s:7pt))
  }
  for a in aa.filter(a=>a.at("corresponding",default:false)==true and yes(a.at("email",default:""))){
   v(8pt)
   p(f([Correspondence to: #a.name / #mail(a.email)],s:7pt))
  }
  if yes(get("abstract")){
   v(15.9pt)
   p(line-rule())
   v(12pt)
   p(text(fill:heading-ink,f(strong[Abstract],s:12pt)),k:true)
   p({set par(justify:true,first-line-indent:0pt,leading:2.5pt,spacing:2.5pt);text(fill:rgb("#231f20"),get("abstract"))})
   v(12pt)
   p(line-rule())
  }
 })
 set heading(numbering:(..n)=>n.pos().map(str).join(".") + if n.pos().len()==1{"."}else{""})
 show heading:it=>context{
  let tag=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(3pt)]}
  head(tag+it.body,s:if it.level==1{12pt}else{11pt},ital:it.level>1)
 }
 set figure(gap:5pt)
 show figure.where(kind:image):set figure(supplement:[Fig.])
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>p(align(left,f([#it.supplement #if it.numbering!=none{it.counter.display(it.numbering)}. #it.body],s:8.5pt)),k:it.kind==table)
 set table(stroke:0.5pt,inset:2pt)
 show table:set text(size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
 set math.equation(numbering:"(1)",number-align:right)
 show ref:it=>{
  let e=it.element
  if e!=none and e.func()==math.equation and e.numbering!=none{
   link(it.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
  }else{it}
 }
 let paper={
  slots.body
  if named and (yes(get("acknowledgements")) or yes(get("funding"))){
   head([Acknowledgments])
   if yes(get("acknowledgements")){get("acknowledgements")}
   if yes(get("funding")){get("funding")}
  }
  if yes(field("nomenclature")){head([Nomenclature]);field("nomenclature")}
  if yes(get("appendix")){
   if get("appendix_labels_provided")!=true{head([Appendix])}
   get("appendix")
  }
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
   head([References])
   slots.at("bib_manual", default: none)
   oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:2.5pt,entry-spacing:2.5pt)
  }
  if named and yes(field("author_biography")){head([Biographies]);field("author_biography")}
 }
 context{
  if measure(front,width:476.25pt).height+46pt < 663.4pt{
   place(top,scope:"parent",float:true,clearance:13pt,front)
   paper
  }else{
   page(columns:1,front)
   paper
  }
 }
}
