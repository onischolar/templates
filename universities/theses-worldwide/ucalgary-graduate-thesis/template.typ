#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 show:oni-academic-defaults
 let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
 let s(k)={let a=slots.at(k,default:[]);if a==none{[]}else{a}}
 let z(x)=x!=[] and x!=[ ] and x!=none and x!=""
 let parts(x)=if x.has("children"){x.children}else{(x,)}
 let has(x)=if x.has("children"){x.children.any(has)}else if x.func() in (metadata,parbreak,(context []).func()){false}else if x.has("text"){x.text.match(regex("\\S"))!=none}else{z(x)}
 let lev(x)=if x.func()==heading{let k=x.fields().at("level",default:auto);if k==auto{x.fields().at("depth",default:1)}else{k}}else{0}
 let blind=m("is_blind",d:false)
 let doc=m("degree-type",d:"master")=="doctoral"
 let names=m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)
 let name=if blind or names.len()==0{""}else{names.join(", ")}
 let title=m("title")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 let prog=m("program")
 let second=m("second-program")
 let doccat=if doc{"doctoral"}else{"master"}
 let yr=m("year")
 let date=(m("month"),yr).filter(z).join(", ")
 let f=latin-serif.slice(0,2)
 let phase=state("calgary-phase",0)
 let chapter=state("calgary-chapter",0)
 let appendix=state("calgary-appendix","")
 let sp=13.8pt
 let dp=if m("line-spacing",d:"double")=="one-half"{20.7pt}else{27.6pt}
 let gap=dp - 11.8pt
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,fill:black,lang:"en",region:"CA",top-edge:11.8pt,bottom-edge:0pt)
 set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
 show link:e=>underline(e)
 let prose(t,a:left,p:sp,b:false)={
  set text(weight:if b{"bold"}else{"regular"})
  set par(first-line-indent:0pt,leading:p - 11.8pt,spacing:p - 11.8pt,justify:false)
  align(a,t)
 }
 let row(t,a:left,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b))
 let flip()=pagebreak(weak:true)
 let binding=m("bound-copy",d:false)
 let wid=if binding{432pt}else{468pt}
 let topm=72pt
 let bot=topm
 let folio-dx=if binding{-18pt}else{0pt}
 let prepage()=context{
  let body=query(<calgary-main-start>).first(default:none)
  let is-body=body!=none and here().page()>=body.location().page()
  if here().page()>1{
   row(if is-body{str(here().page() - body.location().page() + 1)}else{numbering("i",here().page())},a:center)
  }
 }
 set page(paper:"us-letter",margin:(top:topm,bottom:bot,left:if binding{1.5in}else{1in},right:1in),footer-descent:12pt,footer:move(dx:folio-dx,dy:-8pt,prepage()))
 let head(t,level:1,outline:true,target:none)=labeled(heading(level:level,outlined:outline,supplement:[],numbering:none,t),target:target)
 show heading:e=>{
  let k=e.level
  block(width:100%,above:if k==1{0pt}else{gap+12pt},below:gap,sticky:true,row(e.body,a:if k==1{center}else{left},p:dp,b:true))
 }
 let pin(t,y,p:27.6pt)=place(top+left,dy:y - 83.8pt,row(t,a:center,p:p))
 let date=(m("month"),yr).filter(z).join(", ")
 let pname=if z(second){prog+" and "+second}else{prog}
 block(width:100%,height:647pt,breakable:false,context{
  let ht=measure(row(title,a:center,p:27.6pt),width:wid).height
  let tt-shift=calc.max(0pt,ht - 39.4pt)
  let pt=if z(pname){[GRADUATE PROGRAM IN #upper(pname)]}else{[]}
  let hp=measure(row(pt,a:center,p:27.6pt),width:wid).height
  let p-shift=calc.max(0pt,hp - 11.8pt)
  let band=calc.max(0pt,tt-shift - 27.6pt)
  let sh=calc.max(0pt,band + p-shift - 27.6pt)
  pin([UNIVERSITY OF CALGARY],83.2pt)
  pin(title,166.0pt)
  if not blind and z(name){pin([by],248.8pt + tt-shift);pin(name,304pt + tt-shift)}
  pin([A THESIS#linebreak()SUBMITTED TO THE FACULTY OF GRADUATE STUDIES#linebreak()IN PARTIAL FULFILMENT OF THE REQUIREMENTS FOR THE#linebreak()DEGREE OF #upper(degree)],386.8pt + band)
  if z(pname){pin(pt,524.8pt + band)}
  pin([CALGARY, ALBERTA],580pt + sh)
  pin(upper(date),635.2pt + sh)
  if not blind and z(name){pin([© #name #yr],690.4pt + sh)}
 })
 flip()
 phase.update(1)
 counter(page).update(2)
 let param(k)=m(k).split(regex("\\n\\s*\\n")).map(v=>text(v.replace(regex("^\\s+|\\s+$"),""))).filter(z).join(parbreak())
 let emit(t,b)=if has(b){head(t);b;flip()}
 if has(s("abstract")){
  head([Abstract]);s("abstract");
  let kw=m("keywords_list",d:())
  if kw.len()>0{parbreak();[#strong[Keywords:] #kw.join(", ")]}
  flip()
 }
 let pf=if has(s("declaration")){s("declaration")}else{param("preface")}
 if not blind{emit([Preface],pf);emit([Acknowledgments],s("acknowledgements"));emit([Dedication],param("dedication"))}
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let link-to(l,b)=link(l,b)
 let list-gap=if m("compact-lists",d:false){2pt}else{gap}
 let entry(t,n,indent:0pt,main:true)=block(width:100%,above:0pt,below:list-gap,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n])))
 let pn(l)=numbering(if phase.at(l)==1{"i"}else{"1"},counter(page).at(l).first())
 let per-chapter=true
 let fig-no(n)={
  let a=appendix.get()
  let i=chapter.get()
  if not per-chapter{[#n]}else if a!=""{[#a.#n]}else if i>0{[#i.#n]}else{[#n]}
 }
 let seen-number(e)={
  let l=e.location()
  let a=appendix.at(l)
  let i=chapter.at(l)
  let j=e.caption.counter.at(l).first()
  if not per-chapter{[#j]}else if a!=""{[#a.#j]}else if i>0{[#i.#j]}else{[#j]}
 }
 context{
  let entries=query(heading.where(outlined:true))
  if entries.any(e=>e.body!=[Table of Contents]){
  head([Table of Contents])
  for e in entries{
   let l=e.location()
   entry(link-to(l,e.body),pn(l),indent:if e.level>1{28pt}else{0pt},main:e.level==1)
  }
  flip()
  }
 }
 context{
  for (k,t) in ((table,[List of Tables]),(image,[List of Figures]),("plate",[List of Plates])){
   let ls=query(figure.where(kind:k,outlined:true)).filter(x=>x.caption!=none)
   if ls.len()>0{
    head(t);v(14pt)
    for e in ls{
     let l=e.location()
     entry(link-to(l,[#e.supplement #seen-number(e): #e.caption.body]),pn(l))
    }
    flip()
   }
  }
 }
 emit([List of Abbreviations and Symbols],s("symbols"))
 phase.update(2)
 counter(page).update(1)
 [#metadata("calgary-main-start")<calgary-main-start>]
 let capline(t)=block(width:100%,above:0pt,below:0pt,prose(text(size:12pt,t)))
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
  }else if measure(t,width:wid).height+62pt<=(792pt - topm - bot){
   block(above:dp,below:dp,breakable:false,f0)
  }else{
   let args=t.fields()
   let elems=args.remove("children")
   let n=t.columns.len()
   let all-auto=t.columns.all(x=>x==auto)
   let w=if all-auto{wid}else{measure(t,width:468pt).width}
   let cols=if all-auto{range(n).map(_=>1fr)}else{t.columns}
   let hc=headers.first().children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
    let a=x.fields()
    grid.cell(colspan:a.at("colspan",default:1),if x.func()==table.cell{a.at("body",default:[])}else{x})
   })
   let hh=measure(grid(columns:cols,inset:(x:5pt,y:0pt),..hc),width:w).height
   let token=("calgary-table",f0.location())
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
 set par(spacing:gap+6pt)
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
   if per-chapter{reset()}
   sub=(0,0,0,0,0)
      v(55.8pt)
    head(x.body,target:x.at("label",default:none))
  }else if k>1{
   let level=calc.min(k,6)
   sub.at(level - 2)+=1
   for j in range(level - 1,5){sub.at(j)=0}
   let number=((i,)+sub.slice(0,level - 1)).map(str).join(".")
   head([#number #x.body],level:level,target:x.at("label",default:none))
  }else{if has(x){first=false};x}
 }
 if has(s("bibliography")){
  flip();chapter.update(0);head([References])
  render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let ttl=[]
  let target=none
  let acc=()
  let mark=none
  let groups=()
  for x in parts(s("appendix")){
   if lev(x)==1{
    let anchor=none
    let k=acc.len()-1
    while k>=0{
     let q=acc.at(k)
     if q.func()==(context []).func(){anchor=q;let removed=acc.remove(k);break}
     if q.func()!=parbreak and q not in ([],[ ]){break}
     k -= 1
    }
    if has(ttl){groups.push((ttl,acc,mark,target));acc=()}
    ttl=x.body;mark=anchor;target=x.at("label",default:none)
   }else{acc.push(x)}
  }
  if has(ttl) or acc.len()>0{groups.push((ttl,acc,mark,target))}
  for (j,g) in groups.enumerate(){
   flip()
   let a=numbering("A",j+1)
   appendix.update(a)
   chapter.update(0)
   if per-chapter{reset()}
      let pre=if groups.len()==1{[Appendix]}else{[Appendix #a]}
   let t=if has(g.at(0)){[#pre: #g.at(0)]}else{pre}
   if g.at(2)!=none{g.at(2)}
   [#metadata(t)<calgary-appendix>]
   head(t,target:g.at(3))
   for x in g.at(1){if lev(x)>0{head(x.body,level:calc.max(2,lev(x)),target:x.at("label",default:none))}else{x}}
  }
 }
}