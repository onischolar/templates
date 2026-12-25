#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
 let s(k)={let x=slots.at(k,default:[]);if x==none{[]}else{x}}
 let z(x)=x!=[] and x!=[ ] and x!=none and x!=""
 let parts(x)=if x.has("children"){x.children}else{(x,)}
 let has(x)=if x.has("children"){x.children.any(has)}else if x.func() in (metadata,parbreak,(context []).func()){false}else if x.has("text"){x.text.match(regex("\\S"))!=none}else{z(x)}
 let lev(x)=if x.func()==heading{let k=x.fields().at("level",default:auto);if k==auto{x.fields().at("depth",default:1)}else{k}}else{0}
 let blind=m("is_blind",d:false)
 let option=m("document-type",d:"master")
 let doc=option=="doctoral"
 let form=if option=="practicum"{"Practicum"}else{"Thesis"}
 let names=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)}
 let name=if names.len()==0{""}else{names.join(", ")}
 let title=m("title")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 let unit=m("academic-unit")
 let year=m("year")
 let f=latin-sans.slice(0,2)
 let phase=state("manitoba-phase",0)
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
 let cover(t,y)=place(top+left,dy:y - 83.8pt,row(t,a:center,p:dp,b:true))
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),header:none,footer-descent:8.8pt,footer:context{
  let k=phase.get()
  if k!=0{move(dy:-.8pt,row(counter(page).display(if k==1{"i"}else{"1"}),a:center))}
 })
 let head(t,level:1,outline:true,old:none)=tagged-h(old,heading(level:level,outlined:outline,supplement:[],numbering:none,t))
 let piece=state("manitoba-piece",0)
 show heading:e=>context{
  let k=e.level
  let mode=piece.at(e.location())
  let a=if k==1 and mode!=2{center}else{left}
  let h=row(if k>=3{emph(e.body)}else{e.body},a:a,b:true)
  block(width:100%,above:if k==1{0pt}else{15.8pt},below:15.8pt,sticky:true,h)
 }
 block(width:100%,height:635pt,breakable:false,context{
  let h-title=measure(row(title,a:center,p:dp,b:true),width:432pt).height
  let y-by=calc.max(140.4pt,85.2pt+h-title+11pt)
  let y-name=calc.max(195.6pt,y-by+34pt)
  let h-name=measure(row(name,a:center,p:dp,b:true),width:432pt).height
  cover(title,85.2pt)
  if not blind{cover([by],y-by);cover(name,y-name)}
  cover([A #form submitted to the#linebreak()Faculty of Graduate and Postdoctoral Studies#linebreak()of the University of Manitoba#linebreak()in partial fulfilment of the requirements of the degree of],calc.max(278.5pt,y-name+h-name+18pt))
  cover(degree,444.1pt)
  cover(unit,526.9pt)
  let h-unit=measure(row(unit,a:center,p:dp,b:true),width:432pt).height
  let uni-y=calc.max(554.5pt,526.9pt+h-unit+5pt)
  cover([University of Manitoba#linebreak()Winnipeg],uni-y)
  if not blind and z(name){cover([Copyright © #year by #name],calc.max(664.9pt,uni-y+55pt))}
 })
 flip()
 phase.update(1)
 counter(page).update(1)
 let emit(t,b)=if has(b){head(t);b;flip()}
 emit([Abstract],s("abstract"))
 if not blind{
  emit([Acknowledgements],s("acknowledgements"))
  let dedication=m("dedication").split(regex("\\n\\s*\\n")).map(v=>text(v.replace(regex("^\\s+|\\s+$"),""))).filter(z).join(parbreak())
  emit([Dedication],dedication)
 }
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let entry(t,n,indent:0pt,b:false)=block(width:100%,above:0pt,below:9.7pt,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n],b:b)))
 let pn(l)=numbering(if phase.at(l)==1{"i"}else{"1"},counter(page).at(l).first())
 head([Table of Contents],outline:false)
 context{
  for e in query(heading.where(outlined:true)){
   let l=e.location()
   entry(link(l,e.body),pn(l),indent:18pt*(e.level - 1),b:e.level==1 and piece.at(l)==2)
  }
 }
 flip()
 context{
  for (k,t) in ((table,[List of Tables]),(image,[List of Figures])){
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
 }
 emit([List of Abbreviations],s("symbols"))
 phase.update(2)
 piece.update(2)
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
 set math.equation(numbering:"(1)")
 show figure.where(kind:table): f0=>context {
  let bits=if f0.body.func()==table{(f0.body,)}else{parts(f0.body)}
  let t=bits.first()
  let headers=if t.func()==table{t.children.filter(x=>x.func()==table.header)}else{()}
  if f0.caption==none or headers.len()!=1 or t.children.any(x=>x.func()==table.footer){
   block(above:dp,below:dp,breakable:false,f0)
  }else if measure(t,width:432pt).height+62pt<=648pt{
   block(above:dp,below:dp,breakable:false,f0)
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
   let token=("manitoba-table",f0.location())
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
 let ii=0
 for x in parts(s("body")){
  let k=lev(x)
  if k==1{
   if not first{flip()};first=false
   ii+=1
   head([Chapter #numbering("I",ii): #x.body],old:x)
  }else if k>1{head(x.body,level:k,old:x)}
  else{if has(x){first=false};x}
 }
 piece.update(3)
 if has(s("bibliography")){
  flip();head([Literature Cited])
  render-bib(s("bibliography"),size:12pt,leading:sp - 11.8pt,entry-spacing:gap,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let ttl=none
  let acc=[]
  let groups=();let started=false;let first-anchor=[]
  for x in parts(s("appendix")){
   if lev(x)==1{
    if started{groups.push((ttl,acc));acc=[]}else{let p=parts(acc);let k=p.enumerate().filter(((_,v))=>v.func()==(context []).func()).map(v=>v.first()).last(default:none);if k!=none{first-anchor=p.at(k);acc=(p.slice(0,k)+p.slice(k+1)).join([])}}
    ttl=x;started=true
   }else{acc+=x}
  }
  if started or has(acc){groups.push((ttl,acc))}
  for (i,g) in groups.enumerate(){
   flip()
   let pre=[Appendix #numbering("A",i+1)]
   let t=if g.first()!=none{[#pre: #g.first().body]}else{pre}
   if i==0{first-anchor};head(t,old:g.first())
   for el in parts(g.last()){if lev(el)>0{head(el.body,level:calc.max(2,lev(el)),old:el)}else{el}}
  }
 }
}
