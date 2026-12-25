#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 show:oni-academic-defaults
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
 let s(k)={let x=slots.at(k,default:[]);if x==none{[]}else{x}}
 let z(x)=x!=[] and x!=[ ] and x!=none and x!=""
 let parts(x)=if x.has("children"){x.children}else{(x,)}
 let has(x)=if x.has("children"){x.children.any(has)}else if x.func() in (metadata,parbreak,(context []).func()){false}else if x.has("text"){x.text.match(regex("\\S"))!=none}else{z(x)}
 let lev(x)=if x.func()==heading{let k=x.fields().at("level",default:auto);if k==auto{x.fields().at("depth",default:1)}else{k}}else{0}
 let blind=m("is_blind",d:false)
 let doc=m("degree-type",d:"master")=="doctoral"
 let names=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)}
 let name=if names.len()==0{""}else{names.join(", ")}
 let title=m("title")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Arts"})
 let prog=m("program")
 let year=m("year")
 let f=latin-serif.slice(0,2)
 let phase=state("carleton-phase",0)
 let dp=27.6pt
 let sp=13.8pt
 let gap=dp - 11.8pt
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,fill:black,lang:"en",region:"CA",top-edge:11.8pt,bottom-edge:0pt)
 set par(leading:gap,spacing:gap,first-line-indent:36pt,justify:false)
 show link:set text(fill:black)
 let prose(t,a:left,p:sp,b:false)={
  set text(weight:if b{"bold"}else{"regular"})
  set par(first-line-indent:0pt,leading:p - 11.8pt,spacing:p - 11.8pt,justify:false)
  align(a,t)
 }
 let row(t,a:left,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b))
 let cover-at(t,y,size:16pt,p:20pt)={
  set text(size:size,top-edge:size*.95)
  set par(first-line-indent:0pt,leading:p - size*.95,spacing:0pt,justify:false)
  place(top+left,dx:0pt,dy:y - 72pt - size*.95,block(width:396pt,align(center,t)))
 }
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:(left:108pt,right:72pt,top:72pt,bottom:105pt),header:none,footer:context{
  let k=phase.get()
  if k!=0{
   place(top+center,dy:-18pt,pdf.artifact(text(size:12pt,counter(page).display(if k==1{"i"}else{"1"}))))
  }
 })
 set heading(numbering:none)
 let head(t,level:1,outline:true,target:none)=labeled(heading(level:level,outlined:outline,supplement:[],numbering:none,t),target:target)
 show heading:e=>context{
  let k=e.level
  let h=if k==1{row(text(size:14pt,e.body),a:center,b:true,p:dp)}else{row(if k>=3{emph(e.body)}else{e.body},b:true,p:dp)}
  block(width:100%,above:if k==1{0pt}else{15.8pt},below:15.8pt,sticky:true,h)
 }
 block(width:100%,height:604pt,breakable:false,context{
  let t-height=measure({
   set text(size:18pt,top-edge:17.1pt)
   set par(first-line-indent:0pt,leading:3.8pt,spacing:0pt,justify:false)
   align(center,title)
  },width:396pt).height
  let title-y=calc.max(94pt,113.4pt - calc.max(0pt,t-height - 80pt))
  let by-y=calc.max(194.6pt,title-y + t-height + 11.5pt)
  cover-at(title,title-y,size:18pt,p:20.9pt)
  if not blind{cover-at([by],by-y);cover-at(name,calc.max(251.6pt,by-y+45pt),size:18pt)}
  cover-at([A thesis submitted to the Office of Graduate Studies#linebreak()in partial fulfillment of the requirements for the degree of],338.5pt,p:18.3pt)
  cover-at(degree,411.8pt)
  if z(prog) and lower(prog)!=lower(degree){cover-at([in],450.8pt);cover-at(prog,489.4pt)}
  cover-at([Carleton University#linebreak()Ottawa, Ontario],592.1pt,p:18.5pt)
  if not blind and z(name){
   if z(year){cover-at([© #year],665.7pt)}
   cover-at(name,685.9pt,size:18pt)
  }
 })
 flip()
 phase.update(1)
 counter(page).update(2)
 let emit(t,b)=if has(b){head(t);b;flip()}
 emit([Abstract],s("abstract"))
 if not blind{emit([Acknowledgements],s("acknowledgements"))}
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let entry(t,n,indent:0pt)=block(width:100%,above:0pt,below:13.8pt,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n])))
 let pn(l)=numbering(if phase.at(l)==1{"i"}else{"1"},counter(page).at(l).first())
 head([Table of Contents],outline:false)
 context{
  for e in query(heading.where(outlined:true)){
   let l=e.location()
   entry(link(l,e.body),pn(l),indent:18pt*(e.level - 1))
  }
 }
 flip()
 context{
  for (k,t) in ((table,[List of Tables]),(image,[List of Illustrations])){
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
  let aps=query(<carleton-appendix>)
  if aps.len()>0{
   head([List of Appendices])
   for a in aps{entry(link(a.location(),a.value),pn(a.location()))}
   flip()
  }
 }
 phase.update(2)
 counter(page).update(1)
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
 show figure.where(kind:table): f0=>context {
  let bits=if f0.body.func()==table{(f0.body,)}else{parts(f0.body)}
  let t=bits.first()
  let headers=if t.func()==table{t.children.filter(x=>x.func()==table.header)}else{()}
  if f0.caption==none or headers.len()!=1 or t.children.any(x=>x.func()==table.footer){
   show block:set block(breakable:true)
   block(above:dp,below:dp,breakable:true,f0)
  }else{
   let args=t.fields()
   let elems=args.remove("children")
   let n=t.columns.len()
   let all-auto=t.columns.all(x=>x==auto)
   let w=if all-auto{432pt}else{measure(t,width:432pt).width}
   let cols=if all-auto{range(n).map(_=>1fr)}else{t.columns}
   let hc=headers.first().children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
    let a=x.fields()
    grid.cell(colspan:a.at("colspan",default:1),if x.func()==table.cell{a.at("body",default:[])}else{x})
   })
   let hh=measure(grid(columns:cols,inset:(x:5pt,y:0pt),..hc),width:w).height
   let token=("carleton-table",f0.location())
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
     let no=f0.caption.counter.at(f0.location()).first()
     let label=block(width:w,above:0pt,below:0pt,capline([Table #no. Continued]))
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
 show footnote.entry:set par(leading:sp - 11.8pt,spacing:sp - 11.8pt,first-line-indent:0pt)
 show quote.where(block:true):set par(leading:sp - 11.8pt,spacing:gap,first-line-indent:0pt)
 let first=true
 for x in parts(s("body")){
  let k=lev(x)
  if k==1{
   if not first{flip()};first=false
   head(x.body,target:x.at("label",default:none))
  }else if k>1{head(x.body,level:k,target:x.at("label",default:none))}
  else{if has(x){first=false};x}
 }
 if has(s("bibliography")){
  flip();head([Bibliography])
  render-bib(s("bibliography"),size:12pt,leading:sp - 11.8pt,entry-spacing:gap,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let items=parts(s("appendix"))
  let starts=items.enumerate().filter(((_,x))=>lev(x)==1).map(((i,_))=>i)
  let groups=()

  if starts.len()==0{groups.push(([],items.join(),none))}else{for (i,j) in starts.enumerate(){
    let anchor=none
    let stop=starts.at(i+1,default:items.len())
    let end=stop
    let prefix=if i==0{items.slice(0,if anchor==none{j}else{j - 1})}else{()}
    groups.push((items.at(j).body,(prefix+items.slice(j+1,end)).join(),items.at(j).at("label",default:none)))
  }}
  for (i,g) in groups.enumerate(){
   flip()
   let pre=[Appendix #numbering("A",i+1)]
   let t=if has(g.first()){[#pre: #g.first()]}else{pre}
   [#metadata(t)<carleton-appendix>]
   head(t,target:g.at(2))
   for el in parts(g.at(1)){if lev(el)>0{head(el.body,level:calc.max(2,lev(el)),target:el.at("label",default:none))}else{el}}
  }
 }
}