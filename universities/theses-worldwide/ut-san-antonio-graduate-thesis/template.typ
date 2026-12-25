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
 let parts(x)=x.fields().at("children",default:(x,))
 let has(x)=if x.has("children"){x.children.any(has)}else if x.func() in (metadata,parbreak,(context []).func()){false}else if x.has("text"){x.text.match(regex("\\S"))!=none}else{z(x)}
 let plain(x)=if x.func()==[ ].func(){" "}else if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join("")}else if x.has("body"){plain(x.body)}else{""}
 let lev(x)=if x.func()==heading{let k=x.fields().at("level",default:auto);if k==auto{x.fields().at("depth",default:1)}else{k}}else{0}
 let blind=m("is_blind",d:false)
 let doc=m("degree-type",d:"master")=="doctoral"
 let work=if doc{"DISSERTATION"}else{"THESIS"}
 let title=m("title")
 let authors=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)}
 let name=if authors.len()==0{""}else{authors.join(", ")}
 let uni="The University of Texas at San Antonio"
 let chair=if blind{""}else{m("chair")}
 let year=m("conferral-year")
 let date=(m("conferral-month"),year).filter(z).join(" ")
 let f=latin-serif.slice(0,2)
 let dp=27.6pt
 let sp=13.8pt
 let gap=dp - 12pt
 let phase=state("utsa-folio",0)
 let capalign=if m("caption-align",d:"left")=="center"{center}else{left}
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,lang:"en",region:"US",fill:black,top-edge:11.2pt,bottom-edge:.8pt)
 set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
 let run(t,a:left,p:sp,b:false,ital:false)={
  set text(weight:if b{"bold"}else{"regular"},style:if ital{"italic"}else{"normal"})
  set par(leading:p - 12pt,spacing:p - 12pt,first-line-indent:0pt,justify:false)
  align(a,t)
 }
 let row(t,a:center,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,run(t,a:a,p:p,b:b))
 let advance(t,h,a:center,p:sp,b:false)=context{
  let q=row(t,a:a,p:p,b:b)
  q;v(calc.max(0pt,h - measure(q,width:468pt).height))
 }
 let nonempty-lines(t)=t.split("\n").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(z)
 let pyramid(t)=context{
  let ls=nonempty-lines(t)
  if ls.len() < 2 {
   ls=()
   let rest=t.split(regex("\\s+")).filter(z)
   for (j,width) in (468pt,437pt,406pt,375pt,344pt,313pt,282pt,251pt,220pt,190pt).enumerate(){
    if rest.len() > 0 {
     let line=rest.first()
     rest=rest.slice(1)
     let used=0
     for w in rest {
      let cand=line+" "+w
      if measure(text(weight:"bold",cand)).width > width{break}
      if j==0 and rest.len()==used+2 and measure(text(weight:"bold",line)).width>285pt{break}
      line=cand;used+=1
     }
     ls.push(line);rest=rest.slice(used)
    }
   }
   if rest.len() > 0{ls.push(rest.join(" "))}
  }
  row(ls.map(l=>text(l)).join(linebreak()),p:dp,b:true)
 }
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:1in,header:none,footer-descent:25pt,footer:context{
  let p=phase.get()
  if p in (1,2){move(dy:-.3pt,row(counter(page).display(if p==1{"i"}else{"1"})))}
 })
 set heading(numbering:none)
 let head(t,level:1,outline:true)=heading(level:level,outlined:outline,supplement:[],numbering:none,t)
 show heading: e=>{
  let label=e.supplement
  let t=if label!=auto and label!=none and label!=[]{text(plain(label)+": "+plain(e.body))}else{e.body}
  if e.level==1 {
   let st=plain(t)
   block(width:100%,above:0pt,below:gap,sticky:true,if st!=""{pyramid(upper(st))}else{row(upper(t),p:dp,b:true)})
  } else {
   block(width:100%,above:gap,below:gap,sticky:true,row(t,p:sp,b:true,a:if e.level==2{center}else{left}))
  }
 }
 let pos(t)=metadata(("utsa-toc",t))
 let sig=(chair,).filter(z)+if blind{()}else{nonempty-lines(m("committee"))}
 let dlabel=m("degree-name",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 {
  v(2.8pt)
  context{let t=pyramid(upper(title));let h=measure(t,width:468pt).height;t;v(calc.max(0pt,131.5pt - h))}
  advance(if blind{[]}else{[by]},41.4pt)
  let prev=m("prior-degree")
  advance(if blind{[]}else{upper((name,prev).filter(z).join(", "))},80.1pt)
  advance([#work#linebreak()Presented to the Graduate Faculty of#linebreak()#uni#linebreak()in Partial Fulfillment#linebreak()of the Requirements#linebreak()for the Degree of],101pt)
  advance(upper(dlabel),77.5pt)
  advance((([COMMITTEE MEMBERS:],)+sig.enumerate().map(((i,n))=>if i==0 and z(chair){[#n, Chair]}else{[#n]})).join(linebreak()),153.2pt)
  row([#upper(uni)#linebreak()#m("college")#linebreak()#m("department")#linebreak()#date])
 }
 flip()
 if not blind and m("copyright",d:false) and z(name) and z(year){
  v(124.2pt);row([Copyright #year #name#linebreak()All Rights Reserved]);flip()
 }
 if not blind and z(m("dedication")){
  head([DEDICATION],outline:false)
  run(m("dedication"),ital:true);flip()
 }
 phase.update(1)
 if not blind and has(s("acknowledgements")){
  pos("Acknowledgements");head([ACKNOWLEDGEMENTS],outline:false)
  s("acknowledgements")
  if date!="" { place(bottom,dy:-16pt,row(date)) }
  flip()
 }
 pos("Abstract")
 head(upper(title),outline:false)
 v(12.2pt)
 let suffix=m("degree-abbreviation")
 row([#if not blind and z(name){[#name#if z(suffix){[, #suffix]}#linebreak()]}#uni#if z(year){[, #year]}])
 if z(chair){v(26.8pt);row([Supervising Professor: #chair])}
 v(27.6pt)
 s("abstract")
 flip()
 let mkf(kind)=figure.where(kind:kind,outlined:true)
 let fmt=if m("caption-size",d:"12")=="10"{10pt}else{12pt}
 let leader=box(width:1fr,pdf.artifact(repeat([.],gap:1.05pt)))
 let list-row(t,p,indent:0pt)=block(width:100%,above:0pt,below:gap,breakable:false,pad(left:indent,run({
  t
  if p!=none {h(4pt);leader;h(4pt);p}
 })))
 head([TABLE OF CONTENTS],outline:false)
 context {
  let ms=query(metadata).filter(x=>{let v=x.value; repr(v).starts-with("(\"utsa-toc\",")})
  let qs=(ms+query(heading.where(outlined:true))).sorted(key:v=>{let p=v.location().position();(p.page,p.y,p.x)})
  for x in qs{
   let loc=x.location()
   let mark=x.func()==metadata
   let h=if mark{x.value.last()}else{x.body}
   let roman=phase.at(loc)==1
   let tag=if mark{[]}else{x.supplement}
   let t=if tag!=[] and tag!=auto and tag!=none{[#tag: #h]}else{h}
   let n=if mark and h=="Vita"{none}else{numbering(if roman{"i"}else{"1"},counter(page).at(loc).first())}
   list-row(t,n,indent:if not mark and x.level > 1{36pt}else{0pt})
  }
 }
 flip()
 context {
  for (kind,label) in ((table,"Tables"),(image,"Figures")){
   let xs=query(mkf(kind)).filter(x=>x.caption!=none)
   if xs.len() > 0{
    pos("List of "+label)
    head(upper("List of "+label),outline:false)
    for x in xs{
      let loc=x.location()
      let idx=numbering(if x.numbering==none{"1"}else{x.numbering},..x.caption.counter.at(loc))
      list-row([#box(width:72pt,[#x.supplement #idx])#x.caption.body],numbering("1",counter(page).at(loc).first()))
    }
    flip()
   }
  }
 }
 phase.update(2)
 counter(page).update(1)
 let capline(t)=block(width:100%,above:0pt,below:0pt,{
  set text(size:fmt,top-edge:fmt - .8pt,bottom-edge:.8pt)
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
  align(capalign,t)
 })
 show figure.caption:it=>context {capline([#it.supplement #it.counter.display(it.numbering): #it.body])}
 show figure.where(kind:table):set figure(supplement:[Table],numbering:"1",gap:sp)
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1",gap:sp)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):it=>if it.placement==none{block(above:dp,below:dp,it)}else{it}
 show figure.where(kind:table):set block(breakable:true)
 set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.45pt)
 show table.cell: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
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
   let token=("utsa-table",f0.location())
   show table.cell: c=>context{
    let is-head=c.y==0
    if not is-head {
      block(width:100%,above:0pt,below:0pt,{
       c
       place(bottom+left,dx:-5pt,dy:4pt,pdf.artifact(line(length:100% + 10pt,stroke:.45pt)))
      })
    }
    else{
     set align(left+top)
     let anchor=query(metadata).find(x=>x.value==token)
     let carry=anchor!=none and here().page() > anchor.location().page()
     let no=numbering(if f0.numbering==none{"1"}else{f0.numbering},..f0.caption.counter.at(f0.location()))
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
 show footnote.entry: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show quote.where(block:true):set par(leading:gap,spacing:gap,first-line-indent:0pt)
 let words=("One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten","Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen","Twenty")
 let chapter-name(n)="Chapter "+words.at(n - 1,default:str(n))
 let first=true
 let n=0
 let tail=[]
 let endmode=false
 for p in parts(s("body")){
  let k=lev(p)
  if k==1 and lower(plain(p.body).replace(regex("^\\s+|\\s+$"),"")) in ("endnotes","end notes"){endmode=true}
  else if endmode{tail+=p}
  else if k==1 {
   if not first{flip()};first=false
   let h=plain(p.body).replace(regex("^\\s+|\\s+$"),"")
   if lower(h) in ("preface","introduction","conclusion") or lower(h).starts-with("chapter "){
    labelled-heading(p,head(p.body))
   }else{
    n+=1
    labelled-heading(p,heading(level:1,outlined:true,supplement:text(chapter-name(n)),numbering:none,p.body))
   }
  }else if k > 1{labelled-heading(p,head(p.body,level:k))}
  else{
   if has(p) {first=false}
   p
  }
 }
 if has(tail){flip();head([ENDNOTES]);tail}
 if has(s("appendix")){
  let ttl=[]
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
  if groups.len()>1 and not has(groups.first().first()) and has(groups.at(1).first()){
   let intro=parts(groups.remove(0).last())
   if intro.len()>0 and repr(intro.last().func())=="context"{first-anchor=intro.pop()}
   let (h,b)=groups.first()
   groups.at(0)=(h,intro.join()+b)
  }
  for (i,g) in groups.enumerate(){
   flip()
   if i==0 and first-anchor!=none{first-anchor}
   let pre=if groups.len()==1{[Appendix]}else{[Appendix #numbering("A",i+1)]}
   if g.first().func()==heading{labelled-heading(g.first(),heading(level:1,outlined:true,supplement:pre,numbering:none,g.first().body))}else{head(pre)}
   for x in parts(g.last()){if lev(x) > 0{labelled-heading(x,head(x.body,level:calc.max(2,lev(x))))}else{x}}
  }
 }
 if has(s("bibliography")){
  flip()
  head(upper(m("references-title",d:"References")))
  render-bib(s("bibliography"),size:12pt,leading:sp - 12pt,entry-spacing:gap,hanging-indent:36pt)
 }
 if not blind and has(s("biography")){
  flip()
  phase.update(0)
  pos("Vita")
  head([VITA],outline:false)
  s("biography")
 }
}
