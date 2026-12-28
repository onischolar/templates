#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd {"Dissertation"}else{"Thesis"}
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let department=m("department")
 let college=m("college")
 let program=m("program")
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"})
 let date=m("degree-date")
 let advisor=if blind {""}else{m("advisor")}
 let advisor-role=if blind {""}else{m("advisor-title")}
 let committee=if blind {()}else{m("committee").split(regex("\\s*;\\s*")).filter(x=>x!="").map(x=>x.split(regex("\\s*\\|\\s*")))}
 let prog-head=if blind {""}else{m("program-director")}
 let dept-head=if blind {""}else{m("department-chair")}
 let dean=if blind {""}else{m("dean")}
 let provost=if blind {""}else{m("associate-provost")}
 let g=if m("line-spacing",d:"one-half")=="double"{15.6pt}else{8.7pt}
 let bm=(top:1in,bottom:1.35in,left:1in,right:1in)
 let phase=state("umassd-folio","i")
 let flip()=pagebreak(weak:true)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:(left:108pt,right:108pt,top:107.2pt,bottom:108pt),numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:g,spacing:g,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular",top-edge:12pt)
 show heading:set par(first-line-indent:0pt,justify:false,leading:g)
 show heading:set block(above:g,below:g,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:1):set text(size:14pt,weight:"bold",top-edge:13.1pt)
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed,bookmarked:true)
 let para(c)=block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);c})
 let span(c)=block(width:100%,above:0pt,below:0pt,{
   set par(leading:15.6pt,spacing:1.8pt,first-line-indent:0pt)
   align(center,if c=="" {box(height:12pt)}else{c})
 })
 let lines(a)=a.join(linebreak())
 let items=((0pt,span(lines(([University of Massachusetts Dartmouth],if department!="" {[Department of #department]}else{college})))),
  (70.8pt,context{let t=span(title);t;v(calc.max(0pt,32pt - measure(t,width:396pt).height),weak:false)}),
  (70.8pt,span(lines(([A #noun in],program,[by],author)))),
  (84.6pt,span(lines(([Submitted in Partial Fulfillment of the],[Requirements for the Degree of],degree)))),
  (85.5pt,span(date)))
 context{
  let ink=items.map(n=>measure(n.last(),width:396pt).height).sum()
  let air=items.map(n=>n.first()).sum()
  let factor=calc.min(1,calc.max(0,(574pt - ink)/air))
  for (gap,node) in items{if gap>0pt{v(gap*factor,weak:false)};node}
 }
 set page(margin:bm)
 let signature(n,r,k)=block(width:100%,above:0pt,below:0pt,breakable:false,{
  box(width:468pt,height:1pt,{
   place(top+left,line(length:306pt,stroke:.45pt))
   place(top+right,line(length:144pt,stroke:.45pt))
  })
  {set par(spacing:0pt,leading:1.8pt,first-line-indent:0pt);para(lines((n,..if r!="" {(r,)}else{()},..if k!=[] {(k,)}else{()})))}
 })
 let rowz=((advisor,advisor-role,[#noun Advisor]),
   ..committee.map(c=>(c.first(),c.at(1,default:""),[#noun Committee])),
   (prog-head,"",[Graduate Program Director#if program!="" {[, #program]}]),
   (dept-head,"",[Chairperson#if department!="" {[, Department of #department]}]),
   (dean,"",[Dean#if college!="" {[, #college]}]),
   (provost,"",[Associate Provost for Graduate Studies]))
 para([We approve the #lower(noun) of #author])
 place(top+right,dx:-59.4pt,dy:13.8pt,[Date of Signature])
 context{
  let sizes=rowz.map(((n,r,k))=>measure(signature(n,r,k),width:468pt).height)
  let gaps=rowz.enumerate().map(((i,q))=>if i==0 {55.8pt}else{53.2pt})
  let factor=calc.min(1,calc.max(0,(620pt - sizes.sum())/gaps.sum()))
  for (i,(n,r,k)) in rowz.enumerate(){
    v(gaps.at(i)*factor,weak:false)
    signature(n,r,k)
  }
 }
 let folio(style)=context align(center,move(dy:-10.4pt,box(counter(page).display(style))))
 set page(numbering:"i",footer:folio("i"),footer-descent:21pt)
 counter(page).update(3)
 {show heading:set block(below:40.2pt,sticky:true);head([Abstract],listed:false)}
 para(title)
 v(15.6pt,weak:false);para([by #author])
 v(15.6pt,weak:false);s("abstract")
 keyword-note
 if not blind and has("acknowledgements"){flip();{show heading:set block(below:40.2pt,sticky:true);head([Acknowledgments],listed:false)};s("acknowledgements")}
 let f-count(e)=numbering(e.numbering,..e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first()
   let k=phase.at(location)
   block(width:100%,above:0pt,below:g,{
     set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
     grid(columns:(1fr,29pt),gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,numbering(k,p)))
   })
 }
 flip()
 {show heading:set block(below:40.2pt,sticky:true);head([Table of Contents],listed:false)}
 context {
   for e in query(heading.where(outlined:true)).filter(e=>e.level<=3){
     let loc=e.location()
     let capt=if e.numbering==none {e.body}else{[#numbering(e.numbering,..counter(heading).at(loc)) #e.body]}
     row(capt,loc,indent:(e.level - 1)*18pt)
   }
 }
 context {
   for (k,h) in ((image,[List of Figures]),(table,[List of Tables])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip()
       {show heading:set block(below:40.2pt,sticky:true);head(h)}
       for e in elems {
         let n=if e.numbering==none {[]}else{[#e.supplement #f-count(e): ]}
         let raw=e.caption.body
         let flat=raw.fields().at("text",default:none)
         let short=if flat==none {raw}else{
           let words=flat.split(" ")
           let fit(c)=measure(para(c),width:375pt).height <= 26.1pt
           if fit(flat) {raw}else{
             let size=range(words.len(),0,step:-1).find(len=>fit(words.slice(0,len).join(" ")+"…"))
             if size==none {raw}else{words.slice(0,size).join(" ")+"…"}
           }
         }
         let loc=e.location()
         block(width:100%,above:0pt,below:g,breakable:false,{
           set par(first-line-indent:0pt,leading:1.8pt)
           grid(columns:(54pt,1fr,29pt),column-gutter:0pt,align:(left+top,left+top,right+top),
              link(loc,n),link(loc,[#short#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ]),
              link(loc,numbering(phase.at(loc),counter(page).at(loc).first())))
         })
       }
     }
   }
 }
 for (k,slot,h) in (("abbreviations","abbreviations",[Abbreviations]),("preface","foreword",[Preface])){
   if has(slot) or m(k)!=""{flip();{show heading:set block(below:40.2pt,sticky:true);head(h)};if has(slot){s(slot)}else{m(k)}}
 }
 set page(numbering:"1",footer:folio("1"),footer-descent:21pt)
 counter(page).update(1)
 phase.update("1")
 show heading.where(level:1):set block(below:40.2pt,sticky:true)
 show heading.where(level:2):set block(above:2*g+12pt,below:g,sticky:true)
 show heading.where(level:3):set block(above:2*g+12pt,below:g,sticky:true)
 show heading.where(level:4):set block(above:2*g+12pt,below:g,sticky:true)
 set table(align:left+top,stroke:.5pt)
 let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false);c}
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[Table],gap:27.6pt)
 show figure.where(kind:image):set figure(supplement:[Figure],gap:31.4pt)
 show figure.where(kind:table):f=>context{
   let w=468pt
   let ht=measure(f.body,width:w).height
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:w).height+26pt}
   set block(breakable:ht+cap>613.2pt,above:27.6pt,below:27.6pt)
   f
 }
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   let caption=single(context {set text(size:11pt,top-edge:11pt);
     if c.numbering==none {c.body}
     else {[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())): #c.body]}
   })
   block(width:100%,sticky:c.kind==table,if c.kind==table {align(center,caption)}else{pad(left:36pt,right:36pt,align(left,caption))})
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none{block(above:27.6pt,below:27.6pt,f)}
   else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let is-top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let payload=()
   let anchor=none
   for e in nodes {
     if is-top(e){
       let last=payload.enumerate().filter(((j,q))=>q not in ([],[ ]) and q.func()!=parbreak).map(x=>x.first()).last(default:none)
       let carry=if last!=none and payload.at(last).func()==(context []).func(){payload.at(last)}else{none}
       if carry!=none {let removed=payload.remove(last)}
       if h!=none or payload.any(q=>q.func()!=parbreak and q not in ([],[ ])){groups.push((h,payload,anchor))}
       h=e
       payload=()
       anchor=carry
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,payload,anchor))}
   groups
 }
 let chapters=s("body")
 counter(heading).update(())
 {
  set heading(numbering:"1.1")
  show heading.where(level:1):set heading(numbering:n=>[Chapter #n:])
  show heading.where(level:4):set heading(numbering:none)
  for (i,(h,payload,a)) in parts(chapters).enumerate(){
   if i>0{flip()}
   a
   if h!=none{h}
   payload.join()
  }
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip()
   head([References])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:g,hanging-indent:36pt)
 }
 if has("appendix"){
   flip()
   counter(heading).update(())
   set heading(numbering:(..n)=>{
     let values=n.pos()
     let first=numbering("A",values.first())
     if values.len()==1 {[Appendix #first:]}else{[ #first.#values.slice(1).map(str).join(".")]}
   })
   show heading.where(level:4):set heading(numbering:none)
   let groups=parts(s("appendix"))
   if groups.len()>1 and groups.first().at(0)==none{
     let prefix=groups.first().at(1)
     let first=groups.at(1)
     groups=((first.at(0),prefix+first.at(1),first.at(2)),)+groups.slice(2)
   }
   for (i,(h,body,a)) in groups.enumerate(){
     if i>0{flip()}
     a
     if h==none {heading([],level:1)}else{h}
     body.join()
   }
 }
}
