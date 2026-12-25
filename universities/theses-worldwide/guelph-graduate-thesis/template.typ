#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
 let s(k)={let a=slots.at(k,default:[]);if a==none{[]}else{a}}
 let z(x)=x!=[] and x!=[ ] and x!=none and x!=""
 let parts(x)=if x.has("children"){x.children}else{(x,)}
 let has(x)=if x.has("children"){x.children.any(has)}else if x.func() in (metadata,parbreak,(context []).func()){false}else if x.has("text"){x.text.match(regex("\\S"))!=none}else{z(x)}
 let lev(x)=if x.func()==heading{let k=x.fields().at("level",default:auto);if k==auto{x.fields().at("depth",default:1)}else{k}}else{0}
 let blind=m("is_blind",d:false)
 let doc=m("degree-type",d:"master")=="doctoral"
 let name=if blind{""}else{let names=m("authors",d:()).map(x=>x.at("name",default:"")).filter(z);if names.len()==0{""}else{names.join(", ")}}
 let title=m("title")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 let prog=m("program")
 let yr=m("year")
 let date=(m("month"),yr).filter(z).join(" ")
 let f=("Arial",) + latin-sans
 let phase=state("guelph-phase",0)
 let chapter=state("guelph-chapter",0)
 let appendix=state("guelph-appendix","")
 let sp=13.8pt
 let dp=if m("line-spacing",d:"single")=="double"{27.6pt}else if m("line-spacing",d:"single")=="one-half"{20.7pt}else{sp}
 let gap=dp - 11.8pt
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,fill:black,lang:"en",region:"CA",top-edge:11.8pt,bottom-edge:0pt)
 set par(leading:gap,spacing:gap+12pt,first-line-indent:0pt,justify:false)
 show link:e=>underline(e)
 let prose(t,a:left,p:sp,b:false)={
  set text(weight:if b{"bold"}else{"regular"})
  set par(first-line-indent:0pt,leading:p - 11.8pt,spacing:p - 11.8pt,justify:false)
  align(a,t)
 }
 let row(t,a:left,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b))
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:1in,header-ascent:10.6pt,header:context{
  let start=query(<guelph-main-start>).first(default:none)
  if phase.get()==1 and counter(page).get().first()>2 and (start==none or here().page() < start.location().page()){
   move(dx:18pt,dy:3pt,row(counter(page).display("i"),a:right))
  }
 },footer-descent:11pt,footer:context{
  if phase.get()==2{move(dy:-7.4pt,row(counter(page).display("1"),a:center))}
 })
 let head(t,level:1,outline:true)=heading(level:level,outlined:outline,supplement:[],numbering:none,t)
 show heading:e=>context{
  let k=e.level
  let p=phase.at(e.location())
  let a=if p!=2 or chapter.at(e.location())==0{center}else{left}
  let sty=if k==1 and p==2 and chapter.at(e.location())>0{text(size:15pt,e.body)}else if k<=2{text(size:14pt,e.body)}else if k==3{text(size:13pt,e.body)}else{e.body}
  block(width:100%,above:if k==1{0pt}else{15.8pt},below:15.8pt,sticky:true,row(sty,a:a,p:26.1pt,b:true))
 }
 let cover(t,y,p:sp)=place(top+left,dy:y - 83.8pt,row(t,a:center,p:p))
 block(width:100%,height:635pt,breakable:false,context{
  let tt=text(size:14pt,weight:"bold",title)
  let ht=measure(row(tt,a:center,p:16.1pt),width:468pt).height
  let by-y=calc.max(199.5pt,109.2pt + ht + 62.3pt)
  let first=by-y + 93.6pt
  cover(tt,109.2pt,p:16.1pt)
  if not blind{cover([by],by-y);cover(name,by-y+25.8pt)}
  cover([A Thesis#linebreak()presented to#linebreak()The University of Guelph],first,p:25.85pt)
  cover([In partial fulfilment of requirements#linebreak()for the degree of],first+125.4pt,p:13.9pt)
  cover([#degree#linebreak()in#linebreak()#prog],first+165pt,p:25.85pt)
  let field=m("program-field")
  let coop=m("collaborative-specialization")
  let next=first+242.4pt
  if z(field){cover([in the field of #field],next)}
  if z(coop){cover([(Collaborative Specialization in #coop)],next + (if z(field){25.8pt}else{0pt}))}
  let city-y=first+290.5pt+(if z(field){25.8pt}else{0pt})+(if z(coop){25.8pt}else{0pt})
  cover([Guelph, Ontario, Canada],city-y)
  if not blind and z(name){
   cover([© #name#if z(date){[, #date]}],city-y + 25.8pt)
   let cc=m("license")
   if z(cc){cover([This work is licensed under a #cc.],city-y + 51.6pt)}
  }
 })
 flip()
 phase.update(1)
 counter(page).update(2)
 let param(k)=m(k).split(regex("\\n\\s*\\n")).map(v=>text(v.replace(regex("^\\s+|\\s+$"),""))).filter(z).join(parbreak())
 if has(s("abstract")){
  v(1.4pt)
  head([Abstract]);row(title,a:center,p:25.9pt)
  if not blind{row(name,a:center,p:25.9pt)}
  let advisor=if blind{()}else{m("advisors").split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(z)}
  let uni=[University of Guelph#if z(yr){[, #yr]}]
  grid(columns:(239.7pt,1fr),gutter:12pt,row(uni),row(if advisor.len()>0{[Advisor(s):#linebreak()#advisor.join(linebreak())]}else{[]},p:25.8pt))
  v(9.5pt)
  {
   set par(leading:15.8pt,spacing:20.1pt)
   s("abstract")
  }
  flip()
 }
 let emit(t,b)=if has(b){v(16.4pt);head(t);b;flip()}
 if not blind{
  emit([Dedication],param("dedication"))
  emit([Acknowledgements],s("acknowledgements"))
  emit([Copyright Acknowledgements],param("copyright-acknowledgements"))
  emit([Declaration of Work],s("declaration"))
 }
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let link-to(l,b)=link(l,b)
 let entry(t,n,indent:0pt)=block(width:100%,above:0pt,below:14pt,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n])))
 let pn(l)=numbering(if phase.at(l)==1{"i"}else{"1"},counter(page).at(l).first())
 let fig-no(n)={
  let a=appendix.get()
  let i=chapter.get()
  if a!=""{[#a.#n]}else if i>0{[#i.#n]}else{[#n]}
 }
 let seen-number(e)={
  let l=e.location()
  let a=appendix.at(l)
  let i=chapter.at(l)
  let j=e.caption.counter.at(l).first()
  if a!=""{[#a.#j]}else if i>0{[#i.#j]}else{[#j]}
 }
 v(16.4pt)
 head([Table of Contents])
 context{
  for e in query(heading.where(outlined:true)){
   let l=e.location()
   entry(link-to(l,e.body),pn(l),indent:16pt*(e.level - 1))
  }
 }
 flip()
 context{
  for (k,t) in ((table,[List of Tables]),(image,[List of Figures]),("illustration",[List of Illustrations]),("plate",[List of Plates])){
   let ls=query(figure.where(kind:k,outlined:true)).filter(x=>x.caption!=none)
   if ls.len()>0{
    v(16.4pt)
    head(t)
    for e in ls{
     let l=e.location()
     entry(link-to(l,[#e.supplement #seen-number(e): #e.caption.body]),pn(l))
    }
    flip()
   }
  }
 }
 emit([List of Symbols, Abbreviations or Nomenclature],s("symbols"))
 emit([List of Multimedia Objects or Files],param("media-list"))
 context{
  let aps=query(<guelph-appendix>)
  if aps.len()>0{
   v(16.4pt)
   head([List of Appendices])
   for a in aps{entry(link-to(a.location(),a.value),pn(a.location()))}
   flip()
  }
 }
 phase.update(2)
 counter(page).update(1)
 [#metadata("guelph-main-start")<guelph-main-start>]
 let capline(t)=block(width:100%,above:0pt,below:0pt,prose(text(size:10pt,t),b:true))
 show figure.caption:e=>context{capline([#e.supplement #e.counter.display(e.numbering): #e.body])}
 show figure.where(kind:table):set figure(supplement:[Table],numbering:fig-no,gap:sp)
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:fig-no,gap:sp)
 show figure.where(kind:"illustration"):set figure(supplement:[Illustration],numbering:fig-no,gap:sp)
 show figure.where(kind:"plate"):set figure(supplement:[Plate],numbering:fig-no,gap:sp)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):e=>if e.placement==none{block(above:dp,below:dp,e)}else{e}
 show figure.where(kind:table):set block(breakable:true)
 set table(align:left+top,inset:(x:5pt,y:4pt),stroke:(left:none,right:none,top:.45pt,bottom:.45pt))
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set math.equation(numbering:fig-no)
 let reset()={
  for k in (table,image,"illustration","plate"){counter(figure.where(kind:k)).update(0)}
  counter(math.equation).update(0)
 }
 show figure.where(kind:table): f0=>context {
  let bits=if f0.body.func()==table{(f0.body,)}else{parts(f0.body)}
  let t=bits.first()
  let headers=if t.func()==table{t.children.filter(x=>x.func()==table.header)}else{()}
  if f0.caption==none or headers.len()!=1 or t.children.any(x=>x.func()==table.footer){
   block(above:dp,below:dp,breakable:false,f0)
  }else if measure(t,width:468pt).height+62pt<=648pt{
   block(above:dp,below:dp,breakable:false,f0)
  }else{
   let args=t.fields()
   let elems=args.remove("children")
   let n=t.columns.len()
   let all-auto=t.columns.all(x=>x==auto)
   let w=if all-auto{468pt}else{measure(t,width:468pt).width}
   let cols=if all-auto{range(n).map(_=>1fr)}else{t.columns}
   let hc=headers.first().children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
    let a=x.fields()
    grid.cell(colspan:a.at("colspan",default:1),if x.func()==table.cell{a.at("body",default:[])}else{x})
   })
   let hh=measure(grid(columns:cols,inset:(x:5pt,y:0pt),..hc),width:w).height
   let token=("guelph-table",f0.location())
   show table.cell: c=>context{
    let is-head=c.y==0
    if not is-head {
      block(width:100%,above:0pt,below:0pt,{
       c
       place(bottom+left,dy:4pt,pdf.artifact(line(length:100%,stroke:.45pt)))
      })
    }
    else{
     set align(left+top)
     let anchor=query(metadata).find(x=>x.value==token)
     let carry=anchor!=none and here().page() > anchor.location().page()
     let no=seen-number(f0)
     let label=block(width:w,above:0pt,below:0pt,capline([Table #no: Continued]))
     let extra=if carry{measure(label,width:w).height+8pt}else{0pt}
     block(width:100%,above:0pt,below:0pt,{
      if c.x==0 {
       if carry{place(top+left,dx:0pt,pdf.artifact(label))}
       place(top+left,dx:0pt,dy:extra - 4pt,pdf.artifact(line(length:w,stroke:.5pt)))
       place(top+left,dx:0pt,dy:extra+hh+8pt,pdf.artifact(line(length:w,stroke:.45pt)))
      }
      if carry{v(extra,weak:false)}
      c
     })
    }
   }
   args.insert("columns",cols)
   args.insert("stroke",none)
   block(above:dp,below:dp,width:100%,breakable:true,{
    block(width:100%,above:0pt,below:8pt,sticky:true,{metadata(token);f0.caption})
    table(..args,..elems)
    if bits.len() > 1{bits.slice(1).join()}
   })
  }
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show quote.where(block:true):set par(leading:sp - 11.8pt,spacing:gap,first-line-indent:0pt)
 let first=true
 let i=0
 let sub=(0,0,0,0,0)
 for x in parts(s("body")){
  let k=lev(x)
  if k==1{
   if not first{flip()}
   first=false
   i+=1
   chapter.update(i)
   reset()
   sub=(0,0,0,0,0)
   v(17.3pt)
   labelled-heading(x,head([Chapter #i: #x.body]))
  }else if k>1{
   let level=calc.min(k,6)
   sub.at(level - 2)+=1
   for j in range(level - 1,5){sub.at(j)=0}
   let number=((i,)+sub.slice(0,level - 1)).map(str).join(".")
   labelled-heading(x,head([#number #x.body],level:level))
  }else{if has(x){first=false};x}
 }
 if has(s("bibliography")){
  flip();chapter.update(0);v(16.4pt);head([Bibliography])
  render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let ttl=[]
  let acc=[]
  let groups=();let started=false;let first-anchor=[]
  for x in parts(s("appendix")){
   if lev(x)==1{
    if started{groups.push((ttl,acc));acc=[]}else{let p=parts(acc);let k=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);
if k!=none{first-anchor=p.at(k);acc=(p.slice(0,k)+p.slice(k+1)).join([])}}
    ttl=x;started=true
   }else{acc+=x}
  }
  if started or has(acc){groups.push((ttl,acc))}
  for (j,g) in groups.enumerate(){
   flip()
   let a=numbering("A",j+1)
   appendix.update(a)
   chapter.update(0)
   reset()
   v(16.4pt)
   let pre=[Appendix #a]
   let t=if has(g.first()){[#pre: #g.first().body]}else{pre}
   [#metadata(t)<guelph-appendix>]
   if j==0{first-anchor};if g.first().func()==heading{labelled-heading(g.first(),head(t))}else{head(t)}
   for x in parts(g.last()){if lev(x)>0{labelled-heading(x,head(x.body,level:calc.max(2,lev(x))))}else{x}}
  }
 }
}