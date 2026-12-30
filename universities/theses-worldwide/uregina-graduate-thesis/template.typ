#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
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
 let names=m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)
 let name=if blind or names.len()==0{""}else{names.join(", ")}
 let title=m("title")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 let prog=m("program")
 let yr=m("year")
 let date=(m("month"),yr).filter(z).join(", ")
 let f=latin-serif.slice(0,2)
 let phase=state("regina-phase",0)
 let chapter=state("regina-chapter",0)
 let appendix=state("regina-appendix","")
 let sp=13.8pt
 let dp=27.6pt
 let gap=dp - 11.8pt
 set document(title:title,author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,fill:black,lang:"en",region:"CA",top-edge:11.8pt,bottom-edge:0pt)
 set par(leading:gap,spacing:gap,first-line-indent:(amount:18pt,all:true),justify:false)
 show link:e=>underline(e)
 let prose(t,a:left,p:sp,b:false)={
  set text(weight:if b{"bold"}else{"regular"})
  set par(first-line-indent:0pt,leading:p - 11.8pt,spacing:p - 11.8pt,justify:false)
  align(a,t)
 }
 let row(t,a:left,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b))
 let flip()=pagebreak(weak:true)
 let physical=m("bound-copy",d:false)
 set page(paper:"us-letter",margin:(left:if physical{1.5in}else{1in},right:1in,top:1in,bottom:1in),header-ascent:11pt,header:context{
  if phase.get()>0 {
   let sh=m("running-title")
   let sn=if blind{""}else{m("running-author")}
   if z(sh) or z(sn) {
    move(dy:-13.8pt,pdf.artifact(grid(columns:(3fr,2fr),gutter:18pt,align:(left+top,right+top),prose(upper(sh)),prose(upper(sn),a:right))))
   }
  }
 },footer-descent:11pt,footer:context{
  if phase.get()==1 {move(dy:10.6pt,row(counter(page).display("i"),a:center))}
  if phase.get()==2 {move(dy:10.6pt,row(counter(page).display("1"),a:right))}
 })
 let head(t,level:1,outline:true)=heading(level:level,outlined:outline,supplement:[],numbering:none,t)
 show heading:e=>{
  let k=e.level
  let sty=if k==3{emph(e.body)}else{e.body}
  block(width:100%,above:if k==1{0pt}else{15.8pt},below:15.8pt,sticky:true,row(sty,a:if k==1{center}else{left},p:dp,b:true))
 }
 let cover(t,y,p:dp)=place(top+left,dy:y - 83.8pt,row(t,a:center,p:p))
 block(width:100%,height:648pt,breakable:false,context{
  let tt=text(title)
  let ht=measure(row(tt,a:center,p:dp),width:if physical{432pt}else{468pt}).height
  let shift=calc.max(0pt,ht - 39.4pt)
  let auth=if blind{""}else{name}
  cover(tt,110.66pt)
  cover([A Thesis#linebreak()Submitted to the Faculty of Graduate Studies and Research#linebreak()in Partial Fulfillment of the Requirements#linebreak()for the Degree of],221.11pt+shift)
  cover([#degree#linebreak()in#linebreak()#prog#linebreak()University of Regina],386.76pt+shift)
  if z(auth){cover([by#linebreak()#auth],524.78pt+shift)}
  cover([Regina, Saskatchewan#linebreak()#date],580.01pt+shift)
  let holder=m("copyright-name",d:name)
  if not blind and z(holder){cover([Copyright © #yr, #holder],710.83pt)}
 })
 flip()
 phase.update(1)
 counter(page).update(1)
 let param(k)=m(k).split(regex("\\n\\s*\\n")).map(v=>text(v.replace(regex("^\\s+|\\s+$"),""))).filter(z).join(parbreak())
 if has(s("abstract")){
  head([Abstract]);{set par(first-line-indent:0pt);s("abstract")}
  let kw=m("keywords_list",d:())
  if kw.len()>0{parbreak();row([#emph[Keywords:] #kw.join(", ")],p:dp)}
  flip()
 }
 let emit(t,b)=if has(b){head(t);b;flip()}
 if not blind{
  emit([Acknowledgements],s("acknowledgements"))
  if m("stage",d:"pre-defense")=="post-defense"{emit([Post-Defense Acknowledgements],param("post-defense-acknowledgements"))}
  emit([Dedication],param("dedication"))
 }
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let link-to(l,b)=link(l,b)
 let entry(t,n,indent:0pt)=block(width:100%,above:0pt,below:15.8pt,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n])))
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
 context{
  let entries=query(heading.where(outlined:true))
  if entries.len()>0{
  head([Table of Contents],outline:false)
  for e in entries{
   let l=e.location()
   entry(link-to(l,e.body),pn(l),indent:12pt*(e.level - 1))
  }
  flip()
  }
 }
 context{
  for (k,t) in ((table,[List of Tables]),(image,[List of Figures]),("plate",[List of Plates])){
   let ls=query(figure.where(kind:k,outlined:true)).filter(x=>x.caption!=none)
   if ls.len()>0{
        head(t)
    for e in ls{
     let l=e.location()
     entry(link-to(l,[#e.supplement #seen-number(e): #e.caption.body]),pn(l))
    }
    flip()
   }
  }
 }
 context{
  let aps=query(<regina-appendix>)
  if aps.len()>0{
      head([List of Appendices])
   for a in aps{entry(link-to(a.location(),a.value),pn(a.location()))}
   flip()
  }
 }
 emit([List of Abbreviations],param("abbreviations"))
 emit([List of Symbols],s("symbols"))
 emit([List of Nomenclature],param("nomenclature"))
 let ai=m("ai-use",d:"")
 if ai=="not-used"{emit([Transparency Statement],[I declare no AI-assisted technology was used in the preparation of this thesis.])}
 if ai=="used"{emit([Transparency Statement],s("declaration"))}
  if ai!="used" and not blind and has(s("declaration")){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",[The supplied declaration is not included in the selected AI-use option. Select “Used” to include your transparency statement if applicable.]))}
 if not blind{emit([Statement of Contributions],param("contributions"))}
 phase.update(2)
 counter(page).update(1)
 [#metadata("regina-main-start")<regina-main-start>]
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
  }else if measure(t,width:(if physical{432pt}else{468pt})).height+62pt<=648pt{
   block(above:dp,below:dp,breakable:false,f0)
  }else{
   let args=t.fields()
   let elems=args.remove("children")
   let n=t.columns.len()
   let all-auto=t.columns.all(x=>x==auto)
   let w=if all-auto{if physical{432pt}else{468pt}}else{measure(t,width:(if physical{432pt}else{468pt})).width}
   let cols=if all-auto{range(n).map(_=>1fr)}else{t.columns}
   let hc=headers.first().children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
    let a=x.fields()
    grid.cell(colspan:a.at("colspan",default:1),if x.func()==table.cell{a.at("body",default:[])}else{x})
   })
   let hh=measure(grid(columns:cols,inset:(x:5pt,y:0pt),..hc),width:w).height
   let token=("regina-table",f0.location())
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
     let extra=if carry{19.8pt}else{0pt}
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
   flip()
   block(above:dp,below:dp,width:100%,breakable:true,{
    block(width:100%,above:0pt,below:8pt,sticky:true,{metadata(token);f0.caption})
    table(..args,..elems)
    if bits.len() > 1{bits.slice(1).join()}
   })
   flip()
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
      rehead(x,[Chapter #i: #x.body])
  }else if k>1{
   let level=calc.min(k,6)
   sub.at(level - 2)+=1
   for j in range(level - 1,5){sub.at(j)=0}
   let number=((i,)+sub.slice(0,level - 1)).map(str).join(".")
   rehead(x,if level==2{[#number.#h(26pt)#text(size:0pt)[ ]#x.body]}else{[#number. #x.body]},level:level)
  }else{if has(x){first=false};x}
 }
 if has(s("bibliography")){
  flip();chapter.update(0);head([References])
  render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let ttl=[];let source=none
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
    if has(ttl){groups.push((ttl,acc,mark,source));acc=()}
    ttl=x.body;mark=anchor;source=x
   }else{acc.push(x)}
  }
  if has(ttl) or acc.len()>0{groups.push((ttl,acc,mark,source))}
  for (j,g) in groups.enumerate(){
   flip()
   let a=numbering("A",j+1)
   appendix.update(a)
   chapter.update(0)
   reset()
      let pre=[Appendix #a]
   let t=if has(g.at(0)){[#pre: #g.at(0)]}else{pre}
   if g.at(2)!=none{g.at(2)}
   [#metadata(t)<regina-appendix>]
   if j==0{head([Appendices])};rehead(g.at(3),t,level:2)
   for x in g.at(1){if lev(x)>0{rehead(x,x.body,level:calc.max(2,lev(x)))}else{x}}
  }
 }
}