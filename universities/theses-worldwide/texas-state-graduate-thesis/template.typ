#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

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
 let work=if doc{"dissertation"}else{"thesis"}
 let title=m("title")
 let authors=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)}
 let name=if authors.len()==0{""}else{authors.join(", ")}
 let major=m("major")
 let uni="Texas State University"
 let chair=if blind{""}else{m("chair")}
 let year=m("graduation-year")
 let mo=m("graduation-month",d:"")
 let date=(mo,year).filter(z).join(" ")
 let f=latin-serif.slice(0,2)
 let dp=27.6pt
 let sp=13.8pt
 let gap=dp - 11.2pt
 let phase=state("txst-folio",0)
 let capalign=center
 let app=state("txst-appendix","")
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,lang:"en",region:"US",fill:black,top-edge:11.2pt,bottom-edge:.8pt)
 set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
 show link:set text(fill:black)
 let run(t,a:left,p:sp,b:false,ital:false)={
  set text(weight:if b{"bold"}else{"regular"},style:if ital{"italic"}else{"normal"})
  set par(leading:p - 11.2pt,spacing:p - 11.2pt,first-line-indent:0pt,justify:false)
  align(a,t)
 }
 let row(t,a:center,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,run(t,a:a,p:p,b:b))
 let advance(t,h,a:center,p:sp,b:false)=context{
  let q=row(t,a:a,p:p,b:b)
  let n=measure(q,width:468pt).height
  q; v(calc.max(0pt,h - n))
 }
 let nonempty-lines(t)=t.split(regex("\\s*\\n\\s*")).filter(z)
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
      if measure(text(cand)).width > width{break}
      if j==0 and rest.len()==used+2 and measure(text(line)).width>285pt{break}
      line=cand;used+=1
     }
     ls.push(line);rest=rest.slice(used)
    }
   }
   if rest.len() > 0{ls.push(rest.join(" "))}
  }
  row(ls.map(l=>text(l)).join(linebreak()),p:dp)
 }
 let flip()=pagebreak(weak:true)
 set page(paper:"us-letter",margin:1in,header:none,footer-descent:25pt,footer:context{
  let p=phase.get()
  if p in (1,2){move(dy:-16.5pt,row(counter(page).display(if p==1{"i"}else{"1"})))}
 })
 set heading(numbering:none)
 let head(t,level:1,outline:true,mark:[],target:none)=labeled(heading(level:level,outlined:outline,supplement:mark,numbering:none,t),target:target)
 show heading: e=>{
  let tag=e.supplement
  let mark=tag!=[] and tag!=none and tag!=auto
  let t=if mark{[#tag. #e.body]}else{e.body}
  if e.level==1{block(width:100%,above:0pt,below:gap,sticky:true,row(upper(t),p:sp,b:true))}
  else if e.level==2{block(width:100%,above:gap,below:gap,sticky:true,row(t,p:sp,b:true,a:center))}
  else{block(width:100%,above:gap,below:gap,sticky:true,if e.level==3{row(t,p:sp,b:true,a:left)}else{pad(left:(if e.level==4{36pt}else{54pt}),row(emph(t),p:sp,b:e.level==4,a:left))})}
 }
 let nc=m("numbered-subheads",d:true)
 let style=if nc{"1"}else{if m("chapter-numbers",d:"arabic")=="roman"{"I"}else{"1"}}
 let dlabel=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 let committee=if blind{()}else{nonempty-lines(m("committee"))}
 let team=(if z(chair){([#chair, Chair],)}else{()})+committee.map(x=>[#x])
 {
  v(0pt)
  context{let q=pyramid(upper(title));let y=measure(q,width:468pt).height;q;v(calc.max(15.6pt,110.4pt-y))}
  advance(if blind{[]}else{[by]},55.2pt)
  let prior=m("prior-degrees")
  advance(if blind{[]}else{(name,prior).filter(z).join(", ")},55.2pt)
  advance([A #work submitted to the Graduate Council of#linebreak()#uni in partial fulfillment#linebreak()of the requirements for the degree of#linebreak()#dlabel#linebreak()with a Major in #major],69pt)
  advance(date,205.8pt)
  block(width:100%,above:0pt,below:0pt,{row([Committee Members:],a:left,p:dp);if team.len()>0{v(gap);pad(left:18pt,row(team.join(linebreak()),a:left,p:dp))}})
 }
 flip()
 if not blind and z(name){
  head([COPYRIGHT],outline:false)
  row([by#linebreak()#name#linebreak()#year],p:dp)
  flip()
 }
 if not blind and z(m("dedication")){head([DEDICATION],outline:false);m("dedication");flip()}
 if not blind and has(s("acknowledgements")){head([ACKNOWLEDGMENTS],outline:false);s("acknowledgements");flip()}
 phase.update(1)
 let leader=box(width:1fr,pdf.artifact(repeat([.],gap:.66pt)))
 let list-row(t,p,pad-l:0pt,sep:gap,before:0pt)=block(width:100%,above:before,below:sep,breakable:false,pad(left:pad-l,run([#t#leader#h(3pt)#p])))
 let page-head()=block(width:100%,above:0pt,below:gap,row([Page],a:right,b:true))
 head([TABLE OF CONTENTS],outline:false)
 page-head()
 context{
  let first=true
  let ents=query(heading.where(outlined:true))
  for e in ents{
   let loc=e.location()
   let p=phase.at(loc)
   let tag=e.supplement
   let chap=e.level==1 and tag!=[] and tag!=none and tag!=auto
   if chap and first{first=false;block(width:100%,above:0pt,below:gap,run([CHAPTER],b:true))}
   let plain-title=if e.level==1{upper(e.body)}else{e.body}
   let val=if tag!=[] and tag!=none and tag!=auto{[#tag. #plain-title]}else{plain-title}
   let page=numbering(if p==1{"i"}else{"1"},counter(page).at(loc).first())
   list-row(link(loc,val),page,pad-l:if chap{25pt}else{if e.level>1{36pt+(e.level - 2)*18pt}else{0pt}},sep:if e.level>1{sp - 11.2pt}else{gap},before:if e.level==1{gap}else{0pt})
  }
 }
 flip()
 let mkf(k)=figure.where(kind:k,outlined:true)
 context{
  for (k,label) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
   let xs=query(mkf(k)).filter(x=>x.caption!=none and app.at(x.location())=="")
   if xs.len()>0{
    head(label)
    page-head()
    for e in xs{
     let l=e.location()
     let no=numbering(e.numbering,..e.caption.counter.at(l))
     list-row(link(l,[#e.supplement #no: #e.caption.body]),numbering("1",counter(page).at(l).first()))
    }
    flip()
   }
  }
 }
 if has(s("symbols")){
  head([LIST OF ABBREVIATIONS])
  if not parts(s("symbols")).any(x=>x.func()==table or x.func()==figure){
   grid(columns:(45%,55%),align:left+top,row([Abbreviation],a:left,b:true),row([Description],a:left,b:true))
   v(gap)
  }
  s("symbols");flip()
 }
 if has(s("abstract")){head([ABSTRACT]);s("abstract");flip()}
 phase.update(2)
 counter(page).update(1)
 let fig-no(n)={let a=app.get();if a!=""{[#a#n]}else{[#n]}}
 let capline(t)=block(width:100%,above:0pt,below:0pt,run(t,a:capalign))
 show figure.caption:it=>context{capline([#it.supplement #it.counter.display(it.numbering): #it.body])}
 show figure.where(kind:table):set figure(supplement:[Table],numbering:fig-no,gap:sp)
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:fig-no,gap:sp)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):it=>if it.placement==none{block(above:dp,below:dp,it)}else{it}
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
   let token=("txst-table",f0.location())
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
     let no=numbering(f0.numbering,..f0.caption.counter.at(f0.location()))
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
 show quote.where(block:true):set par(leading:1.8pt,spacing:gap,first-line-indent:0pt)
 let n=0
 let first=true
 let idx=(0,0,0,0,0,0,0)
 for x in parts(s("body")){
  let k=lev(x)
  if k==1{
   if not first{flip()};first=false
   n+=1;idx=(0,0,0,0,0,0,0)
   let t=plain(x.body).replace(regex("^\\s+|\\s+$"),"")
   let explicit=t.match(regex("^(?:[0-9]+|[IVXLCDM]+)\\.\\s+")) 
   let body=if explicit==none{x.body}else{text(t.slice(explicit.end))}
   head(body,mark:text(numbering(style,n)),target:x.at("label",default:none))
  }else if k > 1{
   let d=calc.min(7,k)
   idx.at(d - 2)+=1
   for j in range(d - 1,7){idx.at(j)=0}
   let tag=if nc{text(((str(calc.max(1,n)),)+idx.slice(0,d - 1).map(str)).join("."))}else{[]}
   let div=plain(x.body).replace(regex("^\\s+|\\s+$"),"")
   let repeated=div.match(regex("^[0-9]+(?:\\.[0-9]+)+\\.?\\s+"))
   head(if repeated==none{x.body}else{text(div.slice(repeated.end))},level:d,mark:tag,outline:d<=3,target:x.at("label",default:none))
  }else{
   if has(x){first=false}
   x
  }
 }
 if has(s("appendix")){
  let items=parts(s("appendix"))
  let starts=items.enumerate().filter(((_,x))=>lev(x)==1).map(((i,_))=>i)
  let groups=()
  let anchor-at(i)=if i > 0 and items.at(i - 1).func()==(context {}).func(){items.at(i - 1)}else{none}
  if starts.len()==0{groups.push(([],items.join(),none,none))}else{for (i,j) in starts.enumerate(){
    let anchor=anchor-at(j)
    let stop=starts.at(i+1,default:items.len())
    let end=if i + 1 < starts.len() and anchor-at(stop)!=none{stop - 1}else{stop}
    let prefix=if i==0{items.slice(0,if anchor==none{j}else{j - 1})}else{()}
    groups.push((items.at(j).body,(prefix+items.slice(j+1,end)).join(),anchor,items.at(j).at("label",default:none)))
  }}
  if groups.len() > 0{
   flip()
   head([APPENDIX SECTION])
   for (i,g) in groups.enumerate(){
    if i>0{flip()}
    let a=numbering("A",i+1)
    app.update(a)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    if g.at(2)!=none{g.at(2)}
    if has(g.first()){head([APPENDIX #a – #g.first()],level:2,outline:false,target:g.at(3))}
    else{head([APPENDIX #a],level:2,outline:false)}
    for x in parts(g.at(1)){
     if lev(x) > 0{head(x.body,level:calc.max(3,lev(x)),outline:false,target:x.at("label",default:none))}else{x}
    }
   }
  }
 }
 if has(s("bibliography")){
  flip()
  head(m("reference-title",d:"References"))
  {
   render-bib(s("bibliography"),size:12pt,leading:sp - 12pt,entry-spacing:gap,hanging-indent:36pt)
  }
 }
}
