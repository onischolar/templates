#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
 show:oni-academic-defaults
 let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
 let s(k)={let a=slots.at(k,default:[]);if a==none{[]}else{a}}
 let z(x)=x!=[] and x!=[ ] and x!=none and x!=""
 let parts(x)=if x.has("children"){x.children}else{(x,)}
 let has(x)=if x.has("children"){x.children.any(has)}else if x.func() in (metadata,parbreak,(context []).func()){false}else if x.has("text"){x.text.match(regex("\\S"))!=none}else{z(x)}
 let lev(x)=if x.func()==heading{let k=x.fields().at("level",default:auto);if k==auto{x.fields().at("depth",default:1)}else{k}}else{0}
 let blind=m("is_blind",d:false)
 let kind=m("degree-type",d:"masters-thesis")
 let doc=kind!="masters-thesis"
 let work=if kind=="doctoral-dissertation"{"DISSERTATION"}else{"THESIS"}
 let names=m("authors",d:()).map(x=>x.at("name",default:"")).filter(z)
 let name=if blind or names.len()==0{""}else{names.join(", ")}
 let title=m("title")
 let extra-title=m("title-line-2")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 let yr=m("year")
 let program=m("program")
 let conc=m("concentration")
 let f=latin-serif.slice(0,2)
 let phase=state("uic-phase",0)
 let chapter=state("uic-chapter",0)
 let appendix=state("uic-appendix","")
 let sp=13.8pt
 let dp=27.6pt
 let gap=dp - 11.8pt
 set document(title:if z(extra-title){title+" "+extra-title}else{title},author:if name==""{()}else{(name,)})
 set text(font:f,size:12pt,fill:black,lang:"en",region:"US",top-edge:11.8pt,bottom-edge:0pt)
 set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
 show link:e=>underline(e)
 let prose(t,a:left,p:sp,b:false)={
  set text(weight:if b{"bold"}else{"regular"})
  set par(first-line-indent:0pt,leading:p - 11.8pt,spacing:p - 11.8pt,justify:false)
  align(a,t)
 }
 let row(t,a:left,p:sp,b:false)=block(width:100%,above:0pt,below:0pt,prose(t,a:a,p:p,b:b))
 let flip()=pagebreak(weak:true)
 let wid=468pt
 let topm=72pt
 let bot=72pt
 let prepage()=context{
  let body=query(<uic-main-start>).first(default:none)
  let is-body=body!=none and here().page()>=body.location().page()
  if here().page()>1{row(text(size:10pt,if is-body{str(here().page() - body.location().page() + 1)}else{numbering("i",here().page())}),a:center)}
 }
 set page(paper:"us-letter",margin:1in,footer-descent:12pt,footer:move(dy:8.9pt,prepage()))
 let head(t,level:1,outline:true)=heading(level:level,outlined:outline,supplement:[],numbering:none,t)
 show heading:e=>{
  let k=e.level
  let before=(0pt,24pt,18pt,12pt).at(calc.min(k,4) - 1)
  let after=(12pt,6pt,4pt,3pt).at(calc.min(k,4) - 1)
  let t=if k==1{upper(e.body)}else if k>=3{emph(e.body)}else{e.body}
  block(width:100%,above:if k==1{0pt}else{gap+sp+before},below:gap+after,sticky:true,row(t,a:if k==1{center}else{left},p:dp,b:k < 4))
 }
 let pin(t,y,p:13.8pt,a:center,x:0pt)=place(top+left,dx:x,dy:y - 83.8pt,block(width:wid - x,above:0pt,below:0pt,prose(t,a:a,p:p)))
 let cleanstart(t)=t.replace(regex("^\\s+|\\s+$"),"")
 let lines(k)=m(k).split(regex("[\\n;]+")).map(cleanstart).filter(z)
 let prior=if blind{()}else{lines("previous-degrees")}
 let committee=if blind{()}else{lines("committee")}
 block(width:100%,height:648pt,breakable:false,context{
  let tt=if z(extra-title){[#title#linebreak()#extra-title]}else{text(title)}
  let bold-title=strong(tt)
  let ht=measure(row(bold-title,a:center,p:27.6pt),width:wid).height
  let d=calc.max(0pt,ht - 39.4pt)
  pin(bold-title,155.3pt,p:27.6pt)
  let name-extra=if z(name){calc.max(0pt,measure(row(upper(name),a:center),width:wid).height - 11.8pt)}else{0pt}
  let prior-extra=if prior.len()>0{calc.max(0pt,measure(row(prior.join(linebreak()),a:center),width:wid).height - 25.6pt)}else{0pt}
  if z(name){
   pin([BY],294.6pt+d)
   pin(upper(name),320.4pt+d)
   if prior.len()>0{pin(prior.join(linebreak()),334.1pt+d+name-extra)}
  }
  let deg=[for the degree of #degree#if z(program){[ in #program]}#if z(conc){[ (#conc)]}]
  let delta=calc.max(0pt,measure(row(deg,a:center),width:wid).height - 11.8pt)
  let shift=d+name-extra+prior-extra
  pin(work,421.9pt+shift)
  pin([Submitted as partial fulfillment of the requirements#linebreak()#deg#linebreak()in the Graduate College of the#linebreak()University of Illinois Chicago#if z(yr){[, #yr]}],447.6pt+shift)
  pin([Chicago, Illinois],526.9pt+shift+delta)
  if committee.len()>0{
   pin([Defense Committee:],588.7pt+shift+delta,a:left)
   pin(committee.join(linebreak()),602.5pt+shift+delta,a:left,x:72pt)
  }
 })
 flip()
 phase.update(1)
 counter(page).update(2)
 let clean(t)=t.replace(regex("^\\s+|\\s+$"),"")
 let param(k)=m(k).split(regex("\\n\\s*\\n")).map(v=>text(clean(v))).filter(z).join(parbreak())
 let emit(t,b)=if has(b){head(t,outline:false);b;flip()}
 if not blind and (has(s("dedication")) or has(param("dedication"))){v(253pt);row(if has(s("dedication")){s("dedication")}else{param("dedication")},a:center);flip()}
 if not blind{emit([Acknowledgments],s("acknowledgements"));emit([Preface],s("preface"));emit([Contribution of Authors],param("contributions"))}
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let link-to(l,b)=link(l,b)
 let list-gap=gap
 let entry(t,n,indent:0pt,main:true)=block(width:100%,above:0pt,below:list-gap,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n])))
 let pn(l)=numbering(if phase.at(l)==1{"i"}else{"1"},counter(page).at(l).first())
 let per-chapter=false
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
  head([Table of Contents],outline:false)
 context{
  for e in query(heading.where(outlined:true)).filter(e=>phase.at(e.location())==2){
   let l=e.location()
   entry(link-to(l,e.body),pn(l),indent:if e.level>1{28pt}else{0pt},main:e.level==1)
  }
 }
 flip()
 context{
  for (k,t) in ((table,[List of Tables]),(image,[List of Figures])){
   let ls=query(figure.where(kind:k,outlined:true)).filter(x=>x.caption!=none)
   if ls.len()>0{
    head(t,outline:false)
    for e in ls{
     let l=e.location()
     entry(link-to(l,[#e.supplement #seen-number(e): #e.caption.body]),pn(l))
    }
    flip()
   }
  }
 }
 emit([List of Abbreviations],s("symbols"))
 emit([Summary],s("abstract"))
 phase.update(2)
 counter(page).update(1)
 [#metadata("uic-main-start")<uic-main-start>]
 let capline(t)=block(width:100%,above:0pt,below:0pt,prose(text(size:12pt,t)))
 show figure.caption:e=>context{capline(emph(text(size:10pt,[#e.supplement #e.counter.display(e.numbering). #e.body])))}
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
    }else{
   let args=t.fields()
   let elems=args.remove("children")
   let n=t.columns.len()
   let all-auto=t.columns.all(x=>x==auto)
   let w=if all-auto{wid}else{measure(t,width:wid).width}
   let cols=if all-auto{range(n).map(_=>1fr)}else{t.columns}
   let hc=headers.first().children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
    let a=x.fields()
    grid.cell(colspan:a.at("colspan",default:1),if x.func()==table.cell{a.at("body",default:[])}else{x})
   })
   let hh=measure(grid(columns:cols,inset:(x:5pt,y:0pt),..hc),width:w).height
   let token=("uic-table",f0.location())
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
     let label=block(width:w,above:0pt,below:0pt,capline(emph(text(size:10pt,[Table #no, Continued]))))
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
   block(above:dp,below:dp,width:100%,breakable:true,{
    block(width:100%,above:0pt,below:8pt,sticky:true,{metadata(token);f0.caption})
    table(..args,..elems)
    if bits.len() > 1{bits.slice(1).join()}
   })
  }
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show footnote.entry:set text(size:10pt)
 show quote.where(block:true):set par(leading:sp - 11.8pt,spacing:gap,first-line-indent:0pt)
 let first=true
 let i=0
 let sub=(0,0,0,0,0)
 {
 set par(spacing:gap + dp/2)
 for x in parts(s("body")){
  let k=lev(x)
  if k==1{
   if not first{flip()}
   first=false
   i+=1
   chapter.update(i)
   if per-chapter{reset()}
   sub=(0,0,0,0,0)
   keep-label(x,head(x.body))
  }else if k>1{
   let level=calc.min(k,6)
   sub.at(level - 2)+=1
   for j in range(level - 1,5){sub.at(j)=0}
   let number=((i,)+sub.slice(0,level - 1)).map(str).join(".")
   keep-label(x,head([#number #x.body],level:level))
  }else{if has(x){first=false};x}
 }
 }
 if has(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
  flip();chapter.update(0);head([References])
  render-bib(s("bibliography"),size:12pt,leading:sp - 11.8pt,entry-spacing:gap,hanging-indent:36pt)
 }
 {
  let disclosure=if blind{[]}else{param("ai-disclosure")}
  if has(s("appendix")) or has(disclosure){
  let ttl=none
  let acc=()
  let mark=none
  let groups=()
  for x in parts(s("appendix")){
   if lev(x)==1{
    let last=acc.enumerate().filter(((_,q))=>q not in ([],[ ]) and q.func()!=parbreak).map(y=>y.first()).last(default:none)
    let carry=if last!=none and acc.at(last).func()==(context []).func(){acc.at(last)}else{none}
    if carry!=none{let removed=acc.remove(last)}
    if ttl!=none{groups.push((ttl,acc,mark));acc=()}
    ttl=x;mark=carry
   }else{acc.push(x)}
  }
  if ttl!=none or acc.any(has){groups.push((ttl,acc,mark))}
  if has(disclosure){groups.push((heading([Generative AI Disclosure]),parts(disclosure),none))}
  if groups.len()>1{flip();head([Appendices])}
  for (j,g) in groups.enumerate(){
   flip()
   let a=numbering("A",j+1)
   appendix.update(a)
   chapter.update(0)
   if per-chapter{reset()}
      let pre=if groups.len()==1{[Appendix]}else{[Appendix #a]}
   let topic=if g.first()==none{[]}else{g.first().body}
    let t=if groups.len()==1{pre}else if has(topic){[#pre: #topic]}else{pre}
   [#metadata(t)<uic-appendix>]
   let ap-level=if groups.len()>1{2}else{1}
   g.at(2)
   if groups.len()>1 or not has(topic){keep-label(g.first(),head(t,level:ap-level))}else{head(t,level:ap-level)}
    if groups.len()==1 and has(topic){keep-label(g.first(),head(topic,level:2,outline:false))}
   for x in g.at(1){if lev(x)>0{keep-label(x,head(x.body,level:calc.max(ap-level+1,lev(x))))}else{x}}
  }
  }
 }
 if not blind{
  let vita=if has(s("biography")){s("biography")}else{param("vita")}
  if has(vita){flip();head([Vita]);vita}
 }
}
