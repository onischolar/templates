#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Arts"})
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=if names.len()==0 {""}else{names.join(", ")}
 let split(x)=x.split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")
 let advisors=if blind{()}else{split(m("directors"))}
 let members=if blind{()}else{split(m("committee"))}
 let prog=m("program")
 let year=m("year")
 let month=m("month")
 let date=(month,year).filter(x=>x!="").join(" ")
 let prelim=true
 let phase=state("odu-roman",true)
 let flip()=pagebreak(weak:true)
 let gap=if m("line-spacing",d:"double")=="one-and-half"{8.7pt}else{15.6pt}
 let step=12pt+gap
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",hyphenate:false,top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:gap,justify:false)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed)
 let flush(c,leading:1.8pt)={
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
   c
 }
 let lines(a,align-to:center,leading:1.8pt)=block(width:100%,above:0pt,below:0pt,breakable:false,align(align-to,flush(a.join(linebreak()),leading:leading)))
 let inst=[Old Dominion University]
 let prior=if blind{()}else{split(m("previous-degrees"))}
 let chair-role=if advisors.len()>1{"Co-Director"}else{"Director"}
 let abstract-role=if advisors.len()>1{"Co-Directors"}else{"Director"}
 let director-title=m("director-title",d:"Dr.")
 let approved=advisors.map(n=>[#n (#chair-role)])+members.map(n=>[#n (Member)])
 let folio(f)=context{
   let l=if f=="1"{query(<odu-body-start>).first().location()}else{none}
   let n=if f=="1"{here().page()-l.page()+1}else{here().page()}
   if f=="1" or n>2{
     align(right,move(dy:10.2pt,box(numbering(f,n))))
   }
 }
 set page(numbering:"i",header:folio("i"),header-ascent:36pt)
 context{
   let panels=(
     (3.7pt,lines((upper(title),),leading:15.6pt)),
     (15.6pt,lines(([by],author),leading:15.6pt)),
     (1.8pt,if prior.len()>0{lines(prior)}else{[]}),
     (43.2pt,lines(([A #(if phd{"Dissertation"}else{"Thesis"}) Submitted to the Faculty of],[#inst in Partial Fulfillment of the],[Requirements for the Degree of]))),
     (15.6pt,lines((upper(degree),))),
     (15.6pt,if prog!=""{lines((upper(prog),))}else{[]}),
     (15.6pt,lines((upper(inst),date))),
     (57.1pt,if approved.len()>0{
        block(width:100%,above:0pt,below:0pt,inset:(left:288pt),lines(([Approved by:],)+approved,align-to:left,leading:15.6pt))
     }else{[]}),
   ).filter(x=>x.last()!=[])
   let heights=panels.map(x=>measure(x.last(),width:468pt).height).sum()
   let total=panels.map(x=>x.first()).sum()
   let ratio=calc.max(0,calc.min(1,(644pt-heights)/total))
   for (g,c) in panels{v(g*ratio,weak:false);c}
 }
 flip();v(3.7pt,weak:false);head([ABSTRACT],listed:false)
 lines((upper(title),))
 v(15.6pt,weak:false)
 lines(((if blind{[]}else{author}),[#inst#if year!=""{[, #year]}])+if advisors.len()>0{
   advisors.enumerate().map(((i,n))=>if i==0{[#abstract-role: #director-title #n]}else{[#director-title #n]})
 }else{()})
 v(43.2pt,weak:false)
 if has("abstract-en"){s("abstract-en")}else{s("abstract")}
 keyword-note
 if m("copyright",d:false) and not blind and author!=""{
   flip();align(center+horizon,flush([Copyright, #year, by #m("rights-owner",d:author), All Rights Reserved.]))
 }
 if not blind and m("dedication")!=""{flip();v(28pt,weak:false);lines((m("dedication"),),leading:gap)}
 if not blind and (has("acknowledgements") or m("ai-disclosure")!=""){
   flip();head([ACKNOWLEDGMENTS],listed:false)
   s("acknowledgements")
   if m("ai-disclosure")!=""{parbreak();m("ai-disclosure")}
 }
 if m("nomenclature")!=""{flip();head([NOMENCLATURE],listed:false);m("nomenclature")}
 let row(c,l,depth:0,toc:false)=context{
   let fr=phase.at(l)
   let p=numbering(if fr{"i"}else{"1"},counter(page).at(l).first())
   block(width:100%,above:if toc and depth==0{15.6pt}else{0pt},below:if not toc and depth==0{15.6pt}else{1.8pt},breakable:false,flush(
      grid(columns:(1fr,28pt),column-gutter:2pt,align:(left+top,right+bottom),
        block(inset:(left:18pt*depth),above:0pt,below:0pt,link(l,[#c#if p!=[]{h(.3em);box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) }])),
        link(l,p))))
 }
 flip();head([TABLE OF CONTENTS],listed:false)
 v(27.2pt,weak:false)
 block(width:100%,above:0pt,below:15.6pt,align(right,flush([Page])))
 context{
   let seen=false
   for h in query(heading.where(outlined:true)){
     let raw=h.body
     let children=raw.fields().at("children",default:(raw,))
     let prefix=children.slice(0,children.position(x=>x.func()==linebreak)).map(x=>x.fields().at("text",default:"")).join()
     let is-chapter=prefix.starts-with("CHAPTER ")
     if is-chapter and not seen{
       block(width:100%,above:0pt,below:15.6pt,flush([Chapter]))
       seen=true
     }
     let b=if is-chapter{
       let first=prefix.replace("CHAPTER ","")
       let cut=children.position(x=>x.func()==linebreak)
       if cut!=none{
         let num=[#first.]
         [#num #children.slice(cut+1).join()]
       }else{raw}
     }else{children.map(q=>if q.func()==linebreak{[ – ]}else{q}).join()}
     row(upper(b),h.location(),depth:h.level - 1,toc:true)
   }
 }
 context{
   for (k,h,tag) in ((table,[LIST OF TABLES],[Table]),(image,[LIST OF FIGURES],[Figure])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>1{
       flip();head(h)
       v(27.2pt,weak:false)
       block(width:100%,above:0pt,below:gap,grid(columns:(1fr,30pt),align:(left,right),flush(tag),flush([Page])))
       for e in elems{
         let n=if e.numbering==none{[]}else{[#numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 set page(numbering:"1",header:folio("1"))
 [#metadata(none)<odu-body-start>]
 counter(page).update(1)
 phase.update(false)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:12pt)
 set figure.caption(separator:[. ])
 show figure.where(kind:table):set align(left)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,flush(c)))
 }else{c}
 show figure.where(kind:table):f=>context{
   let w=468pt
   let h=if f.caption==none{40pt}else{measure(flush(f.caption.body),width:w).height+27pt}
   let t=if f.body.func()==table{f.body}else{f.body.fields().at("children",default:(f.body,)).first()}
   let hdr=t.fields().at("children",default:()).find(x=>x.func()==table.header)
   let long=measure(f.body,width:w).height+h>648pt
   set block(breakable:long,above:2*step,below:2*step)
   if long and f.caption!=none and f.numbering!=none and hdr!=none{
     let eq=t.columns.all(c=>c==auto)
     let tw=if eq{w}else{measure(t,width:w).width}
     let anchor=f.location()
     let num=numbering(f.numbering,..f.caption.counter.at(anchor))
     let continuation=block(width:w,above:0pt,below:0pt,flush([#f.supplement #num Continued]))
     set table(stroke:(_,y)=>(bottom:if y==0{.5pt}else{none}))
     show table.cell:cell=>context{
       let header=cell.y==0
       let continued=header and here().page()>anchor.page()
       let g=if continued{measure(continuation,width:w).height+10pt}else{0pt}
       block(above:0pt,below:0pt,width:if eq{tw*cell.colspan/t.columns.len()}else{auto},{
         if header and cell.x==0{
           if continued{place(top+left,pdf.artifact(continuation))}
           place(top+left,dy:g - 3pt,line(length:tw,stroke:.55pt))
         }
         if continued{v(g,weak:false)}
         flush(cell)
       })
     }
     f
     block(width:tw,above:0pt,below:0pt,height:0pt,place(top+left,dy:2.7pt-2*step,pdf.artifact(line(length:tw,stroke:.55pt))))
   }else{f}
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:27.6pt,below:27.6pt,f)
 }else{set place(clearance:calc.max(2*step,place.clearance.to-absolute()));f}
 set math.equation(numbering:"(1)",supplement:[Equation])
 let parts(c,appendix:false)={
   let body=()
   let h=none
   let all=()
   let useful(x)=x.func() not in (parbreak,metadata,(context []).func()) and x not in ([],[ ])
   for e in if c.has("children"){c.children}else{(c,)}{
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1{
       let marker=none
       let j=body.len() - 1
       while j>=0{
         let x=body.at(j)
         if x.func()==(context []).func(){marker=x;let removed=body.remove(j);break}
         if useful(x){break}
         j -= 1
       }
       if appendix and h==none and all.len()==0{
         h=e;body=(if marker==none{()}else{(marker,)})+body
       }else{
         if h!=none or body.any(useful){all.push((h,body))}
         h=e;body=if marker==none {()}else{(marker,)}
       }
     }else{body.push(e)}
   }
   if h!=none or body.any(useful){all.push((h,body))}
   all
 }
 for (i,(h,c)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
   if anchor {c.first()}
   if h!=none{labelled-heading(h,head([CHAPTER #numbering("I",i+1) #linebreak()#upper(h.body)]))}
   (if anchor {c.slice(1)}else{c}).join()
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head(upper(m("references-title",d:"References")))
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   for (i,(h,c)) in parts(s("appendix"),appendix:true).enumerate(){
     flip()
     let tag=[APPENDIX #numbering("A",i+1)]
     let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
     if anchor {c.first()}
     if h==none{head(tag)}else{labelled-heading(h,head([#tag #linebreak()#upper(h.body)]))}
     (if anchor {c.slice(1)}else{c}).join()
   }
 }
 if not blind and m("vita")!=""{
   flip();head([VITA]);m("vita")
 }
}
