#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let mph=m("degree-level",d:"doctoral")=="masters"
 let degree=m("degree",d:if mph {"Master of Arts"}else{"Doctor of Philosophy"})
 let program=m("program")
 let date=m("year")
 let defense=m("defense-date")
 let title=m("title")
 let people=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=people.join(", ")
 let names=if blind {()}else{m("committee",d:"").split(regex("[;\\n]+\\s*")).filter(x=>x!="")}
 let advisor=if blind {""}else{m("supervisor")}
 let coadvisor=if blind {""}else{m("co-supervisor")}
 let phase=state("duke-phase","i")
 let flip()=pagebreak(weak:true)
 let folio-margins=(left:1.5in,right:1in,top:1in,bottom:96pt)
 let marks=(left:1.5in,right:1in,top:1in,bottom:1in)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:people,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set text(font:latin-serif,lang:"en",region:"US",size:11pt,top-edge:1em,bottom-edge:0pt,fill:black)
 set page(paper:"us-letter",margin:marks,numbering:none,header:none,footer:none)
 set par(first-line-indent:(amount:36pt,all:true),justify:false,leading:14.3pt,spacing:14.3pt)
 set heading(numbering:none,bookmarked:false)
 show heading:set text(size:16pt,weight:"bold",top-edge:11pt,bottom-edge:0pt)
 show heading:set par(first-line-indent:0pt,justify:false,leading:1.65pt)
 show heading:set block(above:14.3pt,below:14.3pt,sticky:true)
 show heading.where(level:1):set align(left)
 show heading.where(level:2):set text(size:14pt,style:"italic")
 show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:13pt)
 show heading.where(level:2):set align(left)
 show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set align(left)
 show link:l=>l.body
 let counts(e,pattern,counter-key)=numbering(pattern,..counter-key.at(e.location()))
 show ref:r=>context {
   let e=r.element
   if e==none { r }
   else if r.form=="page" { [p. #numbering(phase.at(e.location()),counter(page).at(e.location()).first())] }
   else if e.func()==figure and e.numbering!=none {
     let supplement=if r.supplement==none {[]}else if r.supplement==auto {e.supplement}else{r.supplement}
     [#supplement #counts(e,e.numbering,e.counter)]
   } else if e.func()==math.equation and e.numbering!=none {
     let supplement=if r.supplement==none {[]}else if r.supplement==auto {e.supplement}else{r.supplement}
     [#supplement #counts(e,e.numbering,counter(math.equation))]
   } else if e.func()==heading { if e.numbering==none {e.body}else{[Section #str(counts(e,e.numbering,counter(heading))).trim(".",at:end)]} }
   else { [p. #numbering(phase.at(e.location()),counter(page).at(e.location()).first())] }
 }
 let single(b)={set par(first-line-indent:0pt,justify:false,leading:1.65pt,spacing:1.65pt);b}
 let centerline(b)=block(width:100%,above:0pt,below:0pt,align(center,single(if b=="" {box(height:12pt)}else{b})))
 let fhead(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed,bookmarked:false)
 let folio(style)=context align(center,counter(page).display(style))
 let label-page(heading-text,leading-text)=context {
   let groups=((if heading-text==none {0pt}else{14.3pt},title),(14.3pt,[by]),(14.3pt,author),(14.3pt,[#program #linebreak() Duke University])).map(((gap,b))=>(gap,centerline(b)))
   let foot=centerline([#leading-text submitted in partial fulfillment of the requirements for the degree of #degree in #program in The Graduate School of Duke University #linebreak() #date])
   let shown=if blind {(("",none),("",none),("",none),..if not mph {(("",none),)}else{()})}else{
     ((advisor,if advisor!="" {if mph {[Thesis Advisor]}else{[Dissertation Advisor]}}else{none}),..if coadvisor!="" {((coadvisor,[Co-Supervisor]),)}else{()},..names.map(n=>(n,none)))
   }
   let committee-area=block(width:53%,above:0pt,below:0pt,align(center,{
     centerline([Defense Date: #if not blind {defense}]);v(39.6pt,weak:false);centerline([Approved:])
     for (n,role) in shown{v(13.3pt,weak:false);pdf.artifact(line(length:72%,stroke:.45pt));v(1pt,weak:false);centerline([#n#if role!=none {[, #role]}])}
   }))
   let heading-row=if heading-text==none {[]} else {centerline(heading-text)}
   let solid=measure(heading-row,width:6in).height+measure(committee-area,width:6in).height+measure(foot,width:6in).height+groups.map(q=>measure(q.last(),width:6in).height).sum()
   let air=groups.map(q=>q.first()).sum()+26pt
   let scale=calc.min(1,calc.max(0,(647pt-solid)/air))
   heading-row
   for (gap,b) in groups {if gap>0pt {v(gap*scale,weak:false)};b}
   v(26pt*scale,weak:false);align(center,committee-area);v(1fr);foot
 }
 label-page(none,if mph {[Thesis]}else{[Dissertation]})
 flip()
 label-page([ABSTRACT],if mph {[An abstract of a thesis]}else{[An abstract of a dissertation]})
 flip()
 v(1fr)
 centerline([Copyright by #linebreak() #author #linebreak() #m("copyright-year",d:date)])
 set page(margin:folio-margins,numbering:"i",footer:folio("i"),footer-descent:13pt)
 counter(page).update(4)
 v(10pt,weak:false)
 fhead([Abstract])
 s("abstract")
 keyword-note
 if not blind and has("dedication"){flip();fhead([Dedication],listed:false);s("dedication")}
 let fmt-page(e)=numbering(phase.at(e.location()),counter(page).at(e.location()).first())
 let entry(body,num,indent)=block(width:100%,above:0pt,below:13.8pt,{
   set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
   block(width:100%,inset:(left:indent),above:0pt,below:0pt,
     grid(columns:(1fr,25pt),gutter:7pt,align:(left+top,right+top),[#body#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:2pt,[.]))) ],str(num)))
 })
 let cap-parts(value)={
   let nodes=if value.has("children") { value.children } else { (value,) }
   let cut=nodes.position(e=>e.func()==parbreak)
   if cut==none { (value,[]) } else { (nodes.slice(0,cut).join(),nodes.slice(cut+1).join()) }
 }
 let names-list(kind)=context {
   for e in query(kind).filter(e=>e.outlined and e.caption!=none){
     let prefix=if e.numbering==none {[]}else{[#e.supplement #counts(e,e.numbering,e.counter). ]}
     entry([#prefix#cap-parts(e.caption.body).first()],fmt-page(e),0pt)
   }
 }
 flip()
 fhead([Table of Contents],listed:false)
 context {for e in query(heading.where(outlined:true)){
   let n=if e.numbering==none {[]}else{[#counts(e,e.numbering,counter(heading)) ]}
   entry([#n#e.body],fmt-page(e),(e.level - 1)*18pt)
 }}
 context {
   for (k,h) in ((table,[List of Tables]),(image,[List of Figures]),("scheme",[List of Schemes])){
     let sel=figure.where(kind:k)
     if query(sel).any(e=>e.outlined){flip();fhead(h);names-list(sel)}
   }
 }
 if has("abbreviations"){flip();fhead([List of Abbreviations]);s("abbreviations")}
 if not blind and has("acknowledgements"){flip();fhead([Acknowledgements]);s("acknowledgements")}
 set page(margin:folio-margins,numbering:"1",footer:folio("1"),footer-descent:13pt)
 phase.update("1")
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
 set footnote.entry(separator:line(length:2in,stroke:.45pt))
 show footnote.entry: set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
 show quote.where(block:true): set par(leading:1.65pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show table: t=>{set align(center);block(width:auto,breakable:true,t)}
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:"scheme"):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image,"scheme"){
   let (title,notes)=cap-parts(c.body)
   block(width:100%,sticky:c.position==top,{
     align(center,single(context{
       if c.numbering==none {title}
       else {[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())): #title]}
     }))
     if notes!=[] {align(left,single(notes))}
   })
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none {block(above:25.3pt,below:25.3pt,f)}
   else {set place(clearance:calc.max(25.3pt,place.clearance.to-absolute()));f}
 }
 set math.equation(numbering:"(1)",supplement:[Equation])
 let first=counter("duke-chapter")
 {
    set heading(numbering:(..ns)=>{let a=ns.pos();a.map(str).join(".")+if a.len()==1 {"."}else{""}}) if m("number-headings",d:true)
    counter(heading).update(0)
    show heading.where(level:1):h=>{
       first.step()
       context{
        if first.get().first()>1 {flip()}
        counter(footnote).update(0)
        h
       }
    }
    s("body")
 }
 let appcount=0
 if has("appendix"){
   let raw=s("appendix")
   let nodes=if raw.has("children"){raw.children}else{(raw,)}
   let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
   flip()
   let n=0
   if not nodes.any(top){fhead([Appendix A])}
   for e in nodes{
     if top(e){
       n+=1
       if n>1{flip()}
       let replacement=fhead([Appendix #numbering("A",n): #e.body])
       let tag=e.at("label",default:none)
       if tag==none {replacement}else{[#replacement#tag]}
     }else{e}
   }
   appcount=calc.max(1,n)
 }
 if has("landscape-appendix") {
   set page(paper:"us-letter",flipped:true,margin:(top:1.5in,bottom:1in,left:96pt,right:1in),footer:none,
     background:context place(top+left,dx:77.85pt,dy:318pt,rotate(90deg,origin:center,box(counter(page).display("1")))))
   fhead([Appendix #numbering("A",appcount+1): #m("landscape-title",d:"Supplementary Material")])
   s("landscape-appendix")
   set page(paper:"us-letter",flipped:false,margin:folio-margins,footer:folio("1"),footer-descent:13pt,background:none)
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
   flip()
   fhead(m("references-heading",d:"References"))
   render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:14.3pt,hanging-indent:36pt)
 }
 if not blind and has("author-bio"){flip();fhead([Biography]);s("author-bio")}
}
