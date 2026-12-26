#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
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
 let doc=m("degree-type",d:"master")=="doctoral"
 let authors=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)}
 let name=if authors.len()==0{""}else{authors.join(", ")}
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Arts"})
 let title=m("title")
 let program=m("program")
 let month=m("submission-month")
 let year=m("submission-year")
 let date=if month!="" and year!=""{month+", "+year}else{(month,year).filter(z).join(" ")}
 let f=latin-sans.slice(0,2)
 let phase=state("queens-folio",0)
 let dp=30pt
 let sp=15pt
 let gap=dp - 11.8pt
 let head-gap=12.4pt
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,fill:black,lang:"en",region:"CA",top-edge:11.8pt,bottom-edge:0pt)
 set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
 show link:set text(fill:black)
 let prose(t,a:left,p:sp,b:false)={
  set text(weight:if b{"bold"}else{"regular"})
  set par(first-line-indent:0pt,leading:p - 11.8pt,spacing:p - 11.8pt,justify:false)
  align(a,t)
 }
 let row(t,a:left,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b))
 let advance(t,H,p:dp)=context{
  let q=row(t,a:center,p:p)
  let h=measure(q,width:468pt).height
  q;v(calc.max(0pt,H - h))
 }
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:1in,header:none,footer-descent:8.8pt,footer:context{
  let k=phase.get()
  if k!=0{move(dy:-.8pt,row(counter(page).display(if k==1{"i"}else{"1"}),a:center))}
 })
 set heading(numbering:none)
 let head(t,level:1,outline:true)=heading(level:level,outlined:outline,supplement:[],numbering:none,t)
 show heading:e=>{
  set text(size:12pt)
  let h=if e.level>=3{emph(e.body)}else{e.body}
  block(width:100%,above:if e.level==1{0pt}else{26.2pt},below:head-gap,sticky:true,row(h,b:true))
 }
 {
  advance(upper(title),76pt)
  advance(if blind{[]}else{[by]},76pt)
  advance(name,76pt)
  advance([A thesis submitted to the Graduate Program in #program#linebreak()in conformity with the requirements for the#linebreak()Degree of #degree],152pt)
  advance([Queen’s University#linebreak()Kingston, Ontario, Canada],76pt)
  advance(date,152pt)
  if not blind and z(name){row([Copyright © #name#if z(year){[, #year]}],a:center,p:dp)}
 }
 flip()
 phase.update(1)
 counter(page).update(1)
 let as-text(t)=t.split(regex("\\n\\s*\\n")).map(v=>text(v.replace(regex("^\\s+|\\s+$"),""))).filter(z).join(parbreak())
 let emit(t,b)=if has(b){head(t);b;flip()}
 emit([Abstract],s("abstract"))
 emit([Lay Abstract],as-text(m("lay-abstract")))
 emit([United Nations Sustainable Development Goals Connections],as-text(m("sdg")))
 if not blind{
  emit([Co-authorship & Statement of Collaboration],as-text(m("contributions")))
  emit([Disclosure of Sources of Funding and Conflicts of Interest],as-text(m("funding-disclosure")))
 }
 let explicit=m("ai-use",d:"unspecified")
 let ai=if explicit=="no"{[In the preparation of this thesis/dissertation, no Artificial Intelligence tools were used.]}else if explicit=="yes" and z(m("ai-disclosure")){as-text(m("ai-disclosure"))}else if not blind{emph([Draft: complete the required disclosure. If you used AI, state the tools, purpose and how you reviewed the output.])}else{[]}
 let disclosure=if blind{[]}else{s("declaration")}
 let combined=if has(disclosure) and has(ai){disclosure+parbreak()+ai}else{disclosure+ai}
 emit([Statement of Originality and Disclosure of Use of Artificial Intelligence],combined)
 if not blind{emit([Acknowledgements],s("acknowledgements"))}
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let entry(t,n,indent:0pt)=block(width:100%,above:0pt,below:6pt,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n])))
 let pn(l)=numbering(if phase.at(l)==1{"i"}else{"1"},counter(page).at(l).first())
 head([Table of Contents],outline:false)
 context{
  for e in query(heading.where(outlined:true)){
   let l=e.location()
   entry(link(l,e.body),pn(l),indent:if e.level > 1{16pt*(e.level - 1)}else{0pt})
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
 emit([List of Abbreviations and Symbols],s("symbols"))
 let body=[]
 let terms=[]
 let glossary=false
 for x in parts(s("body")){
  if lev(x)==1{
   glossary=lower(plain(x.body).replace(regex("^\\s+|\\s+$"),"")) in ("glossary","nomenclature","nomenclature/glossary","nomenclature and glossary")
   if not glossary{body+=x}
  }else if glossary{terms+=x}else{body+=x}
 }
 emit([Nomenclature/Glossary],terms)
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
 set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.45pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)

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
   let token=("queens-table",f0.location())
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
 set par(spacing:gap+8pt)
 let n=0
 let first=true
 for x in parts(body){
  let k=lev(x)
  if k==1{
   if not first{flip()};first=false;n+=1
   let t=if lower(plain(x.body)).starts-with("chapter "){x.body}else{[Chapter #n: #x.body]}
   labelled-heading(x,head(t))
  }else if k > 1{labelled-heading(x,head(x.body,level:k))}
  else{if has(x){first=false};x}
 }
 if has(s("bibliography")){
  flip();head(m("bibliography-title",d:"Reference List"))
  render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let ttl=[]
  let acc=()
  let anchor=[]
  let seen=false
  let groups=()
  for x in parts(s("appendix")){
   if lev(x)==1{

    if seen{groups.push((ttl,acc,anchor));acc=()}
    ttl=x;anchor=[];seen=true
   }else{acc.push(x)}
  }
  if seen or acc.len()>0{groups.push((ttl,acc,anchor))}
  for (i,(ttl,acc,anchor)) in groups.enumerate(){
   flip();anchor
   let pre=[Appendix #numbering("A",i+1)]
   if ttl.func()==heading{labelled-heading(ttl,head([#pre: #ttl.body]))}else{head(pre)}
   for el in acc{if lev(el) > 0{labelled-heading(el,head(el.body,level:calc.max(2,lev(el))))}else{el}}
  }
 }
}
