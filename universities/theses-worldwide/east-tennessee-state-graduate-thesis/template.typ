#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

 let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let split(x)=x.split(";").map(v=>v.replace(regex("^\\s+|\\s+$"),"")).filter(v=>v!="")
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=names.join(", ")
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})
 let dept=m("department")
 let prog=m("program")
 let month=m("month")
 let year=m("year")
 let date=(month,year).filter(v=>v!="").join(" ")
 let keywords=m("keywords_list",d:())
 let chair=if blind{()}else{split(m("committee-chair"))}
 let members=if blind{()}else{split(m("committee"))}
 let abstract=m("plain-abstract")
 let disclosure=m("ai-disclosure")
 let gap=15.6pt
 let W=468pt
 let flip()=pagebreak(weak:true)
 set document(title:title,author:names,keywords:keywords)
 set page(paper:"us-letter",margin:72pt,numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black,hyphenate:false)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
      show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
 show heading.where(level:2):set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
 show heading.where(level:3):set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
 show heading:set text(size:12pt,weight:"bold")
 show heading.where(level:1):set align(center)
 show heading.where(level:3):set text(style:"italic")
 let ending(c)=if c.fields().at("text",default:"").ends-with("."){c}else{[#c.]}
 show heading.where(level:4):hd=>[#strong(ending(hd.body))#h(.35em)]
 show heading.where(level:5):hd=>[#strong(emph(ending(hd.body)))#h(.35em)]
 let txt(c,leading:gap,spacing:none)={
   set par(first-line-indent:0pt,leading:leading,spacing:if spacing==none{leading}else{spacing},justify:false)
   c
 }
 let cl(c)=block(width:100%,above:0pt,below:0pt,align(center,txt(c)))
 let ruled(l)=pdf.artifact(line(length:l,stroke:.5pt))
 let hdr(c,listed:true)=heading(text(weight:"regular",c),level:1,outlined:listed)
 let major(c,source:none)=preserve-heading(source,heading(c,level:1))
 let group(q)=q.join(linebreak())
 let writing(x)={x.split("\n").map(y=>y.replace(regex("^\\s+|\\s+$"),"")).filter(y=>y!="").map(y=>par(y)).join()}
 context{
   let sign=chair.map(v=>[#v, Chair])+members
   let blocks=(
     (0pt,cl(title)),
     (23pt,cl(ruled(144pt))),
     (55.2pt,cl(group(([A #(if phd{"dissertation"}else{"thesis"})],[presented to],
       [the faculty#if dept!=""{[ of the Department of #dept]}],[East Tennessee State University])))),
     (193.2pt,cl(group(([In partial fulfillment],[of the requirements for the degree],[#degree#if prog!=""{[ in #prog]}])))),
     (271.8pt,cl(ruled(132pt))),
     (303.6pt,cl(group(([by],[#author],[#date])))),
     (382.2pt,cl(ruled(126pt))),
     (414pt,cl(group(sign))),
     (607.2pt,if keywords.len()>0{cl([Keywords: #keywords.join(", ")])}else{[]})
   )
   let y=0pt
   for (p,c) in blocks{
     if c!=[]{
       let z=calc.max(y,p)
       v(z - y,weak:false)
       c
       y=z+measure(c,width:W).height
     }
   }
 }
 set page(numbering:"1",footer-descent:7.6pt,footer:context {
   if here().page()>1{align(center,text(size:12pt,str(here().page())))}
 })
 if abstract!=""{
   flip();hdr([PLAIN LANGUAGE ABSTRACT]);txt(writing(abstract),spacing:43.2pt)
 }
 if has("abstract"){
   flip();hdr([ABSTRACT]);cl(group(([#title],[by],[#author])))
   v(gap,weak:true)
   txt(s("abstract"),spacing:43.2pt)
 }
 if not blind and m("copyright",d:false) and author!=""{
   flip();v(276pt,weak:false)
   cl(group(([Copyright #year by #author],)+if m("rights-reserved",d:false){([All Rights Reserved],)}else{()}))
 }
 if disclosure!=""{
   flip();hdr([GENERATIVE ARTIFICIAL INTELLIGENCE DISCLOSURE]);txt(writing(disclosure),spacing:43.2pt)
 }
 if not blind{
   for (k,h) in (("dedication",[DEDICATION]),("acknowledgements",[ACKNOWLEDGEMENTS])){
     if has(k) or m(k)!=""{flip();hdr(h);if has(k){s(k)}else{writing(m(k))}}
   }
 }
 let spread(c)=if c.has("children"){c.children.map(e=>if e.func()==linebreak{[ ]}else{e}).join()}else{c}
 let row(c,l,depth:0)=context{
   block(width:100%,above:0pt,below:gap,breakable:false,txt(
     grid(columns:(1fr,27pt),column-gutter:1pt,align:(left+top,right+bottom),
       block(inset:(left:18pt*calc.min(6,depth)),above:0pt,below:0pt,
         link(l,[#c #box(width:1fr,pdf.artifact(repeat(gap:1.3pt,[.]))) ])),
       link(l,str(l.page()))),leading:1.8pt))
 }
 let toc-depth=state("etsu-toc-depth",0)
 context{
   let entries=query(heading.where(outlined:true))
   if entries.len()>0{
   flip();hdr([TABLE OF CONTENTS],listed:false)
   for h in entries{
     row(spread(h.body),h.location(),depth:h.level - 1 + toc-depth.at(h.location()))
   }
   }
 }
 context{
   for (k,h,param) in ((table,[LIST OF TABLES],"list-tables"),(image,[LIST OF FIGURES],"list-figures")){
     let fs=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if fs.len()>5 or (m(param,d:false) and fs.len()>1){
       flip();hdr(h)
       for f in fs{
         let n=if f.numbering==none{[]}else{numbering(f.numbering,..f.counter.at(f.location()))}
         row([#f.supplement #n. #spread(f.caption.body)],f.location())
       }
     }
   }
 }
 toc-depth.update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:12pt)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.caption:c=>if c.kind in (table,image){context{
   let n=if c.numbering==none{[]}else{numbering(c.numbering,..c.counter.at(c.location()))}
   let caption=[#strong([#c.supplement #n])#linebreak()#emph(c.body)]
   block(width:100%,above:0pt,below:0pt,sticky:true,align(left,txt(caption)))
 }}else{c}
 show figure.where(kind:table):f=>context{
   let h=if f.caption==none{14pt}else{measure(txt(f.caption.body),width:W).height+42pt}
   set block(breakable:measure(f.body,width:W).height+h>625pt,above:36pt,below:36pt)
   align(center,f)
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:36pt,below:36pt,align(center,f))
 }else{set place(clearance:calc.max(36pt,place.clearance.to-absolute()));f}
 set math.equation(numbering:"(1)",supplement:[Equation])
 let parts(c,app:false)={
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
       let lead=if app and h==none and all.len()==0{body}else{()}
       if h!=none or (not app and body.any(useful)){all.push((h,body))}
       h=e;body=(if marker==none {()}else{(marker,)})+lead
     }else{body.push(e)}
   }
   if h!=none or body.any(useful){all.push((h,body))}
   all
 }
 for (i,(h,a)) in parts(s("body")).enumerate(){
   flip()
   let anchor=h!=none and a.len()>0 and a.first().func()==(context []).func()
   if anchor {a.first()}
   if h!=none{major([Chapter #str(i+1). #h.body],source:h)}
   oni-run-in-headings((if anchor {a.slice(1)}else{a}).join())
 }
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
   flip();major(upper(m("references-title",d:"References")))
   render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
 }
 if has("appendix"){
   let all=parts(s("appendix"),app:true)
   if all.len()>0{
     flip();toc-depth.update(0);hdr([APPENDICES])
     for (i,(h,a)) in all.enumerate(){
       if i>0{flip()}
       let label=if all.len()==1{[APPENDIX]}else{[Appendix #numbering("A",i+1)]}
       show heading.where(level:2):set align(center)
       let anchor=h!=none and a.len()>0 and a.first().func()==(context []).func()
       if anchor {a.first()}
       if h!=none{preserve-heading(h,heading([#label: #h.body],level:2))}
       oni-run-in-headings((if anchor {a.slice(1)}else{a}).join())
     }
   }
 }
 if not blind and (has("vita") or m("vita")!="" or ("vita-education","vita-experience","vita-publications","vita-awards").any(k=>m(k)!="")){
   flip();toc-depth.update(0);hdr([VITA])
   if author!=""{cl(upper(author));v(gap,weak:true)}
   for (k,h) in (("vita-education",[Education:]),("vita-experience",[Professional Experience:]),("vita-publications",[Publications:]),("vita-awards",[Honors and Awards:])){
     if m(k)!=""{
       block(width:100%,above:0pt,below:gap,breakable:true,txt(
         grid(columns:(144pt,1fr),align:(left+top,left+top),h,
           m(k).split("\n").map(v=>par(v,hanging-indent:36pt)).join())))
     }
   }
   if has("vita"){s("vita")}else if m("vita")!=""{writing(m("vita"))}
 }
}
