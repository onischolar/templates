#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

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
 let prog=m("department")
 let abbr=m("degree-abbreviation",d:if doc{"Ph.D."}else{"M.Sc."})
 let past=m("previous-degrees")
 let yr=m("year")
 let date=(m("month"),yr).filter(z).join(" ")
 let f=latin-serif.slice(0,2)
 let phase=state("mcmaster-phase",0)
 let chapter=state("mcmaster-chapter",0)
 let appendix=state("mcmaster-appendix","")
 let sp=13.8pt
 let dp=if m("line-spacing",d:"double")=="single"{sp}else{27.6pt}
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
 let w=612pt - 3.8cm - 2.5cm
 let short=m("short-title")
 let half=if z(short){short}else if not z(title){""}else{short-word(title, 60)}
 let cover-author=if z(past){[#{name}, #past]}else{[#{name}]}
 let run-name=if blind{""}else{m("running-author",d:name)}
 let sponsor=if blind{""}else{m("supervisor")}
 set page(paper:"us-letter",margin:(top:3.8cm,left:3.8cm,right:2.5cm,bottom:2.5cm),header-ascent:12pt,header:context{
   let start=query(<mcmaster-main-start>).first(default:none)
   if start!=none and here().page()>=start.location().page(){
    let label=abbr+" Thesis"+(if z(run-name){" - "+run-name}else{""})+"; McMaster University"+(if z(prog){" - "+prog}else{""})
    move(dy:-49pt,pdf.artifact(row(label,p:sp)))
   }
 },footer-descent:11pt,footer:context{
   if phase.get()>0{
    move(dx:-18.4pt,dy:10.2pt,row(counter(page).display(if phase.get()==1{"i"}else{"1"}),a:center))
   }
 })
 let head(t,level:1,outline:true,target:none)=labeled(heading(level:level,outlined:outline,supplement:[],numbering:none,t),target:target)
 show heading:e=>context{
  let k=e.level
  block(width:100%,above:if k==1{0pt}else{gap},below:gap,sticky:true,row(e.body,a:if k==1{center}else{left},p:dp,b:true))
 }
 let cover(t,y,p:27.6pt)=place(top+left,dy:y - (3.8cm+11.8pt),row(t,a:center,p:p))
 block(width:100%,height:605pt,breakable:false,{
  cover(upper(half),294.5pt)
 })
 flip()
 block(width:100%,height:605pt,breakable:false,context{
  let tt=text(upper(title))
  let ht=measure(row(tt,a:center,p:27.6pt),width:w).height
  let dy=calc.max(0pt,ht - 39.4pt)
  cover(tt,205pt)
  if not blind and z(name){cover([By #upper(name)#if z(past){[, #upper(past)]}],286.6pt + dy)}
  cover([A Thesis Submitted to the School of Graduate Studies in Partial Fulfilment of the Requirements for#linebreak()the Degree #degree],368.3pt + dy)
  if not blind and z(name){cover([McMaster University © Copyright by #name#if z(date){[, #date]}],452pt + dy)}
 })
 flip()
 phase.update(1)
 counter(page).update(2)
 context{
  let start=query(<mcmaster-main-start>).first(default:none)
  let last=query(<mcmaster-last>).first(default:none)
  let counts=if start==none or last==none{""}else{numbering("i",start.location().page() - 2)+", "+str(last.location().page() - start.location().page() + 1)}
  v(77.6pt)
  row([McMaster University #upper(degree)#if z(yr){[ (#yr)]} Hamilton, Ontario#if z(prog){[ (#prog)]}],p:27.6pt)
  v(27.6pt)
  row([TITLE: #title#if not blind and z(name){[ AUTHOR: #cover-author]}#if z(sponsor){[ SUPERVISOR: #sponsor]}#if z(counts){[ NUMBER OF PAGES: #counts]}],p:27.6pt)
 }
 flip()
 let param(k)=if not z(m(k)){[]}else{m(k).split(regex("\\n\\s*\\n")).map(v=>text(v.replace(regex("^\\s+|\\s+$"),""))).filter(z).join(parbreak())}
 let lay=param("lay-abstract")
 head([Lay Abstract]);lay;flip()
 if has(s("abstract")){
  head([Abstract]);s("abstract");flip()
 }
 let emit(t,b)=if has(b){head(t);b;flip()}
 if not blind{emit([Acknowledgements],s("acknowledgements"))}
 let y=box(width:1fr,pdf.artifact(repeat([.],gap:.9pt)))
 let link-to(l,b)=link(l,b)
 let entry(t,n,indent:0pt)=block(width:100%,above:0pt,below:gap,breakable:false,pad(left:indent,prose([#t#h(2pt)#y#h(2pt)#n])))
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
   entry(link-to(l,e.body),pn(l),indent:12pt*(e.level - 1))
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
     entry(link-to(l,[#e.supplement #seen-number(e): #e.caption.body]),pn(l))
    }
    flip()
   }
  }
 }
 emit([List of Abbreviations and Symbols],s("symbols"))
 if not blind{emit([Declaration of Academic Achievement],s("declaration"))}
 phase.update(2)
 counter(page).update(1)
 [#metadata("mcmaster-main-start")<mcmaster-main-start>]
 let capline(t)=block(width:100%,above:0pt,below:0pt,prose(t))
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
  }else if measure(t,width:w).height+62pt<=613pt{
   block(above:dp,below:dp,breakable:false,f0)
  }else{
   let args=t.fields()
   let elems=args.remove("children")
   let n=t.columns.len()
   let all-auto=t.columns.all(x=>x==auto)
   let wide=if all-auto{w}else{measure(t,width:w).width}
   let cols=if all-auto{range(n).map(_=>1fr)}else{t.columns}
   let hc=headers.first().children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
    let a=x.fields()
    grid.cell(colspan:a.at("colspan",default:1),if x.func()==table.cell{a.at("body",default:[])}else{x})
   })
   let hh=measure(grid(columns:cols,inset:(x:5pt,y:0pt),..hc),width:wide).height
   let token=("mcmaster-table",f0.location())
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
     let label=block(width:wide,above:0pt,below:0pt,capline([Table #no: Continued]))
     let extra=if carry{measure(label,width:wide).height+8pt}else{0pt}
     block(width:100%,above:0pt,below:0pt,{
      if c.x==0 {
       if carry{place(top+left,dx:0pt,pdf.artifact(label))}
       place(top+left,dx:0pt,dy:extra - 4pt,pdf.artifact(line(length:wide,stroke:.5pt)))
       place(top+left,dx:0pt,dy:extra+hh+8pt,pdf.artifact(line(length:wide,stroke:.45pt)))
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
      head([Chapter #i: #x.body],target:x.at("label",default:none))
  }else if k>1{
   let level=calc.min(k,6)
   sub.at(level - 2)+=1
   for j in range(level - 1,5){sub.at(j)=0}
   let number=((i,)+sub.slice(0,level - 1)).map(str).join(".")
   head(if level==2{[#number.#h(26pt)#text(size:0pt)[ ]#x.body]}else{[#number. #x.body]},level:level,target:x.at("label",default:none))
  }else{if has(x){first=false};x}
 }
 if has(s("bibliography")){
  flip();chapter.update(0);head([References])
  render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
 }
 if has(s("appendix")){
  let ttl=[]
  let target=none
  let acc=[]
  let groups=()
  for x in parts(s("appendix")){
   if lev(x)==1{
    if has(acc){groups.push((ttl,acc,target))}
    ttl=x.body;target=x.at("label",default:none);acc=[]
   }else{acc+=x}
  }
  if has(acc){groups.push((ttl,acc,target))}
  for (j,g) in groups.enumerate(){
   flip()
   let a=numbering("A",j+1)
   appendix.update(a)
   chapter.update(0)
   reset()
      let pre=[Appendix #a]
   let t=if has(g.first()){[#pre: #g.first()]}else{pre}
   [#metadata(t)<mcmaster-appendix>]
   head(t,target:g.at(2))
   for x in parts(g.at(1)){if lev(x)>0{head(x.body,level:calc.max(2,lev(x)),target:x.at("label",default:none))}else{x}}
  }
 }
 [#metadata("mcmaster-last")<mcmaster-last>]
}
