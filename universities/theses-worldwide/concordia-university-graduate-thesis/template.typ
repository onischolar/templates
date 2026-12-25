#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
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
 let list-authors=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)}
 let name=if list-authors.len()==0{""}else{list-authors.join(", ")}
 let title=m("title")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Arts"})
 let prog=m("program")
 let dept=m("department")
 let yr=m("year")
 let date=(m("month"),yr).filter(z).join(" ")
 let qual=[#degree#if z(prog){[ (#prog)]}]
 let f=latin-serif.slice(0,2)
 let phase=state("concordia-phase",0)
 let chapter=state("concordia-chapter",0)
 let appendix=state("concordia-appendix","")
 let dp=27.6pt
 let sp=13.8pt
 let gap=sp - 11.8pt
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,fill:black,lang:"en",region:"CA",top-edge:11.8pt,bottom-edge:0pt)
 set par(leading:gap,spacing:sp,first-line-indent:0pt,justify:false)
 show link:set text(fill:black)
 let prose(t,a:left,p:sp,b:false)={
  set text(weight:if b{"bold"}else{"regular"})
  set par(first-line-indent:0pt,leading:p - 11.8pt,spacing:p - 11.8pt,justify:false)
  align(a,t)
 }
 let row(t,a:left,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b))
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:1in,header:none,footer-descent:8.8pt,footer:context{
  let k=phase.get()
  if k!=0{move(dy:-.8pt,row(text(size:11pt,counter(page).display(if k==1{"i"}else{"1"})),a:center))}
 })
 let head(t,level:1,outline:true,source:none)=preserve-heading(source,heading(level:level,outlined:outline,supplement:[],numbering:none,t))
 show heading:e=>context{
  let k=e.level
  let a=if phase.at(e.location())==1 and k==1{center}else{left}
  block(width:100%,above:if k==1{0pt}else{12pt},below:12pt,sticky:true,row(if k>=3{emph(e.body)}else{e.body},a:a,b:true))
 }
 let cover(t,y,p:20.8pt)=place(top+left,dy:y - 83.8pt,row(t,a:center,p:p))
 block(width:100%,height:635pt,breakable:false,context{
  let ht=measure(row(title,a:center,p:20.8pt),width:468pt).height
  let ty=if doc{123.4pt}else{133.2pt}
  let ny=calc.max(if doc{185.5pt}else{215.8pt},ty+ht+19pt)
  cover(title,ty)
  if not blind{cover(name,ny)}
  let dy=if doc{290.3pt}else{299.6pt}
  cover([A Thesis#linebreak()In the Department of#linebreak()#dept],calc.max(dy,ny+50pt))
  if doc{
   cover([Presented in Partial Fulfillment of the Requirements#linebreak()For the Degree of#linebreak()#qual at#linebreak()Concordia University#linebreak()Montréal, Québec, Canada],458.5pt)
  }else{
   cover([Presented in Partial Fulfillment of the#linebreak()Requirements for the Degree of #degree#linebreak()#if z(prog){[(#prog) ]}at Concordia University#linebreak()Montréal, Québec, Canada],424.4pt)
  }
  cover(date,if doc{603.6pt}else{590.6pt})
  if not blind and z(name){cover([© #name#if z(yr){[, #yr]}],if doc{645.2pt}else{661.4pt})}
 })
 flip()
 if not blind{
  v(if doc{11.4pt}else{50pt})
  let sr(t,a:left,b:false)=block(width:100%,above:0pt,below:12pt,row(t,a:a,b:b))
  sr([CONCORDIA UNIVERSITY],a:center,b:true)
  sr([SCHOOL OF GRADUATE STUDIES],a:center,b:true)
  sr([This is to certify that the thesis prepared])
  let value(k,v)=block(width:100%,above:0pt,below:11pt,grid(columns:(92pt,1fr),gutter:8pt,row(k),row(v)))
  value([By:],name)
  value([Entitled:],title)
  sr([and submitted in partial fulfillment of the requirements for the degree of])
  sr(qual,a:center,b:true)
  sr([complies with the regulations of the University and meets the accepted standards with respect to originality and quality.])
  sr([Signed by the final examining committee:])
  let blank(n,r)=block(width:100%,breakable:false,above:0pt,below:17pt,{
   set par(spacing:0pt,leading:gap)
   align(left,pad(left:72pt,grid(columns:(if doc{280pt}else{184pt},1fr),gutter:8pt,{
    pdf.artifact(line(length:100%,stroke:.5pt));v(4pt);row(n)
   },row(r))))
  })
  let names(k)=m(k).split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(z)
  blank(m("chair"),[Chair])
  if doc{
   blank(m("external-examiner"),[External Examiner])
   blank(m("arms-length"),[Arm’s Length Examiner])
  }
  let ex=names("examiners")
  for a in if ex.len()==0{("", "")}else{ex}{blank(a,[Examiner])}
  let su=names("supervisors")
  for a in if su.len()==0{("",)}else{su}{blank(a,[Thesis Supervisor])}
  value([Approved by],{
   pdf.artifact(line(length:100%,stroke:.5pt))
   row([#m("program-director")#if z(m("program-director")){[, ]}Graduate Program Director])
  })
  value(m("defence-date"),{
   pdf.artifact(line(length:100%,stroke:.5pt))
   row([#m("dean")#if z(m("dean")){[, ]}Dean of Faculty])
  })
  flip()
 }
 phase.update(1)
 counter(page).update(if blind{2}else{3})
 if has(s("abstract")){
  v(if doc{48.6pt}else{98.5pt})
  head([Abstract],outline:false)
  row(title,a:center,b:true,p:sp)
  if not blind{
   row([#name#if doc{[, #m("degree-abbreviation",d:"Ph.D.")]}],a:if doc{left}else{center})
  }
  if doc{row([Concordia University#if z(yr){[, #yr]}])}
  v(if doc{16pt}else{30pt})
  s("abstract")
  flip()
 }
 let emit(t,b)=if has(b){head(t,outline:false);b;flip()}
 let param(k)=m(k).split(regex("\\n\\s*\\n")).map(v=>text(v.replace(regex("^\\s+|\\s+$"),""))).filter(z).join(parbreak())
 if not blind{
  emit([Acknowledgements],s("acknowledgements"))
  emit([Dedication],param("dedication"))
  emit([Contribution of Authors],param("contributions"))
 }
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let entry(t,n,indent:0pt)=block(width:100%,above:0pt,below:4pt,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n])))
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
 head([Table of Contents],outline:false)
 context{
  for e in query(heading.where(outlined:true)){
   let l=e.location()
   entry(link(l,e.body),pn(l),indent:16pt*(e.level - 1))
  }
 }
 flip()
 context{
  for (k,t) in ((image,[List of Figures]),(table,[List of Tables])){
   let ls=query(figure.where(kind:k,outlined:true)).filter(x=>x.caption!=none)
   if ls.len()>0{
    head(t)
    for e in ls{
     let l=e.location()
     entry(link(l,[#e.supplement #seen-number(e) #e.caption.body]),pn(l))
    }
    flip()
   }
  }
 }
 if has(s("symbols")){head([List of Abbreviations]);s("symbols");flip()}
 phase.update(2)
 counter(page).update(1)
 let capline(t)=block(width:100%,above:0pt,below:0pt,prose(t))
 show figure.caption:e=>context{capline([#e.supplement #e.counter.display(e.numbering) #e.body])}
 show figure.where(kind:table):set figure(supplement:[Table],numbering:fig-no,gap:sp)
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:fig-no,gap:sp)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):e=>if e.placement==none{block(above:dp,below:dp,e)}else{e}
 show figure.where(kind:table):set block(breakable:true)
 set table(align:left+top,inset:(x:5pt,y:4pt),stroke:(left:none,right:none,top:.45pt,bottom:.45pt))
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set math.equation(numbering:fig-no)
 let reset()={
  counter(figure.where(kind:table)).update(0)
  counter(figure.where(kind:image)).update(0)
  counter(math.equation).update(0)
 }
 show figure.where(kind:table): f0=>context {
  let bits=if f0.body.func()==table{(f0.body,)}else{parts(f0.body)}
  let t=bits.first()
  let headers=if t.func()==table{t.children.filter(x=>x.func()==table.header)}else{()}
  if f0.caption==none or headers.len()!=1 or t.children.any(x=>x.func()==table.footer){
   block(above:dp,below:dp,breakable:measure(t,width:468pt).height+62pt>648pt,f0)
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
   let token=("concordia-table",f0.location())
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
     let continuation=block(width:w,above:0pt,below:0pt,capline([Table #no. Continued]))
     let original=block(width:w,above:0pt,below:0pt,f0.caption)
     // Stable header height on every page. The actual first caption occupies the same band.
     let extra=calc.max(measure(continuation,width:w).height,measure(original,width:w).height)+8pt
     block(width:100%,above:0pt,below:0pt,{
      if c.x==0 {
       metadata(token)
       place(top+left,dx:0pt,if carry{pdf.artifact(continuation)}else{original})
       place(top+left,dx:0pt,dy:extra - 4pt,pdf.artifact(line(length:w,stroke:.5pt)))
       place(top+left,dx:0pt,dy:extra+hh+8pt,pdf.artifact(line(length:w,stroke:.45pt)))
      }
      v(extra,weak:false)
      c
     })
    }
   }
   args.insert("columns",cols)
   args.insert("stroke",none)
   block(above:dp,below:dp,width:100%,breakable:true,{
    table(..args,..elems)
    if bits.len() > 1{bits.slice(1).join()}
   })
  }
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show quote.where(block:true):set par(leading:gap,spacing:gap,first-line-indent:0pt)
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
   head([Chapter #i: #x.body],source:x)
  }else if k>1{
   let level=calc.min(k,6)
   sub.at(level - 2)+=1
   for j in range(level - 1,5){sub.at(j)=0}
   let number=((i,)+sub.slice(0,level - 1)).map(str).join(".")
   head([#number #x.body],level:level,source:x)
  }else{if has(x){first=false};x}
 }
 if has(s("bibliography")){
  flip();head([Bibliography])
  render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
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
  for (j,g) in groups.enumerate(){
   flip()
   if j==0 and first-anchor!=none{first-anchor}
   let a=numbering("A",j+1)
   appendix.update(a)
   reset()
   let pre=[Appendix #a]
   let t=if g.first()!=none{[#pre: #g.first().body]}else{pre}
   head(t,source:g.first())
   for x in parts(g.last()){if lev(x)>0{head(x.body,level:calc.max(2,lev(x)),source:x)}else{x}}
  }
 }
}