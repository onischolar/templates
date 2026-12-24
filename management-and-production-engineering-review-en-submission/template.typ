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
 set text(font:latin-serif,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:(amount:5mm,all:true),leading:1.5pt,spacing:1.5pt,justify:true)
 let tx(x,s:10pt)=text(size:s,top-edge:s,bottom-edge:0pt,x)
 let p(x,a:0pt,z:0pt,k:false)=block(width:100%,above:a,below:z,sticky:k,x)
 let base=76.6pt
 let w=442pt
 let rule(s:0.5pt)=line(length:100%,stroke:s)
 set columns(gutter:11.7pt)
 set page(paper:"a4",columns:2,margin:(left:base,right:77pt,top:112.7pt,bottom:75pt),header-ascent:15.9pt,
   header:context {
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    let first=counter(page).get().first()==1
    let labeltext=[Management and Production Engineering Review]
    if first{
     move(dy:3.2pt,{tx(labeltext,s:9pt);v(1.1pt);line(length:210.05pt,stroke:0.4pt)})
    }else{tx(emph(labeltext),s:8pt);v(1.25pt);rule()}
   })
 let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
 let cc=aa.filter(a=>a.at("corresponding",default:false)==true)
 let cnote={
  p(emph(strong[Corresponding author]))
  for a in cc{
   p(emph(a.name))
   let e=a.at("email",default:"")
   if yes(e){p(emph(mail(e)))}
  }
  if yes(field("correspondence_address")){p(emph(field("correspondence_address")))}
 }
 set footnote(numbering:n=>[])
 show footnote.entry:set text(font:latin-sans,size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 let front=block(width:100%,breakable:true,{
  set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
  v(24.4pt)
  p(align(left,tx(meta.title,s:17pt)),k:true)
  if aa.len()>0{
   v(14.5pt)
   p(align(left,aa.map(a=>{
    let k=own(a).map(x=>str(units.position(n=>n==x)+1)).join(",")
    [#a.name#if k!=""{super(k)}]
   }).join([, ])))
   if units.len()>0{v(10.9pt)}
   for (i,k) in units.enumerate(){
    if i>0{v(1.2pt)}
    p(align(left,tx([#super(str(i+1)) #org(k)],s:8pt)))
   }
  }
  if yes(get("abstract")) or kw.len()>0{
   v(10.9pt)
   p(rule(s:1.5pt))
   pad(left:113.4pt,{
    if yes(get("abstract")){
     v(6.9pt)
     p(tx([ABSTRACT],s:9pt),k:true)
     p({set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt);get("abstract")})
    }
    if kw.len()>0{
     p(tx([Keywords],s:9pt),a:7.25pt,k:true)
     p(kw.join(", "))
    }
   })
   v(8pt)
   p(rule(s:1.5pt))
  }
 })
 let head(x,level:1)=p({
  set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  if level==1{stack(dir:ttb,spacing:3.75pt,tx(x,s:12pt),rule(s:1pt))}else{align(left,tx(x,s:11pt))}
 },a:if level==1{12.5pt}else{8pt},z:if level==1{12.15pt}else{4pt},k:true)
 set heading(numbering:none)
 show heading:it=>head(it.body,level:it.level)
 set figure(gap:5pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,tx([
  #if it.kind==table{[Table]}else if it.kind==image{[Fig.]}else{it.supplement} #if it.numbering!=none{it.counter.display(it.numbering)}. #it.body
 ],s:9pt)))
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure(supplement:[Table])
 set table(stroke:(x:0pt,y:0.5pt),inset:2pt)
 show table:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt,justify:false)
 set math.equation(numbering:"(1)",number-align:right,supplement:[Eq.])
 let paper={
  if cc.len()>0{place(top+left,box(width:0pt,clip:true,footnote(cnote)))}
  slots.body
  if named and (yes(get("acknowledgements")) or yes(get("funding"))){
   head([Acknowledgments])
   if yes(get("acknowledgements")){get("acknowledgements")}
   if yes(get("funding")){get("funding")}
  }
  if slots.at("bibliography",default:none) not in (none,[]){
   head([References])
   set text(size:9pt,top-edge:9pt)
   { {set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,hanging-indent:17pt);slots.at("bib_manual",default:none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:17pt,leading:2.5pt,entry-spacing:2.5pt)}}
  }
  if yes(get("appendix")){
   if get("appendix_labels_provided")!=true{head([Appendix])}
   get("appendix")
  }
 }
 context{
  if measure(front,width:w).height + 44pt < 654pt{
   place(top,scope:"parent",float:true,clearance:13pt,front)
   paper
  }else{
   page(columns:1,front)
   paper
  }
 }
}
